{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_479, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5 * _484.x) + ((0.5 * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6391 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _727, thread float4& gl_FragCoord)\n{\n    float2 _7671;\n    if (_727.fa_retro_b.z > 0.5)\n    {\n        _7671 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7671 = uv;\n    }\n    return _7671;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1676 = _727.fa_cl_info.x < 0.0;\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = _727.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1691;\n    if (!_1683)\n    {\n        _1691 = _727.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1691 = _1683;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = _727.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = _727.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        return float4(0.0);\n    }\n    float4 _1715 = float4(world_pos, 1.0);\n    float _1721 = dot(_727.fa_cl_vpw, _1715);\n    if (!(_1721 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1743 = float2(dot(_727.fa_cl_vpx, _1715), dot(_727.fa_cl_vpy, _1715)) / float2(_1721);\n    int _1747 = int(_727.fa_cl_grid.x);\n    int _1751 = int(_727.fa_cl_grid.y);\n    int param = (int(_727.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_727.fa_cl_fwd.xyz, world_pos) + _727.fa_cl_fwd.w, _727.fa_cl_grid.w) / _727.fa_cl_grid.w) * _727.fa_cl_grid.z)), 0, int(_727.fa_cl_info.y) - 1) * _1751) + clamp(int(floor(((_1743.y * 0.5) + 0.5) * _727.fa_cl_grid.y)), 0, _1751 - 1)) * _1747)) + clamp(int(floor(((_1743.x * 0.5) + 0.5) * _727.fa_cl_grid.x)), 0, _1747 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1827 = fa_cluster_texel(param, _727, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1827.x), int(_1827.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _7374 = dot(_727.fa_ct_fwd.xyz, world_pos) + _727.fa_ct_fwd.w;\n    float _7377 = fwidth(_7374);\n    bool _7380 = _727.fa_ct_b.y > 0.5;\n    bool _7387;\n    if (!_7380)\n    {\n        _7387 = _727.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _7387 = _7380;\n    }\n    if (_7387)\n    {\n        fa_rt_slope = fast::min(1.5 * _7377, 0.100000001490116119384765625 * _7374);\n    }\n    fa_cl_ndir = int(_727.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7402 = fa_cluster_lookup(param, _727, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _7402.x;\n    fa_cl_local = _7402.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _7655 = fa_linear_to_srgb(param);\n        c = _7655;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _7663 = fa_srgb_to_linear(param_1);\n            c = _7663;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _535;\n    if (bool(i.front_facing))\n    {\n        _535 = i.world_normal;\n    }\n    else\n    {\n        _535 = -i.world_normal;\n    }\n    float3 _559 = fast::normalize(i.world_tangent.xyz - (_535 * dot(_535, i.world_tangent.xyz)));\n    float3 _586 = fast::normalize(((_559 * m.x) + ((cross(_535, _559) * i.world_tangent.w) * m.y)) + (_535 * m.z));\n    float3 _589;\n    if (bool(i.front_facing))\n    {\n        _589 = _586;\n    }\n    else\n    {\n        _589 = -_586;\n    }\n    return _589;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _727, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_727.fa_env_horizon.w));\n    float param = _727.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7817 = fa_tex_fix(param_2, param_3);\n    float4 _12131 = base_t;\n    _12131.x = _7817.x;\n    _12131.y = _7817.y;\n    _12131.z = _7817.z;\n    base_t = _12131;\n    float4 _7831 = (_12131 * _727.fa_base_color) * i.vertex_color;\n    float3 _11839 = i.world_normal;\n    float2 _11862 = float2(0.0);\n    if (_727.fa_maps.z > 0.5)\n    {\n        float param_4 = _727.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_727.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7866 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7866 * 2.0) - float3(1.0);\n        bool _7873 = _727.fa_layers_f.w > 0.5;\n        bool _7880;\n        if (_7873)\n        {\n            _7880 = _727.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _7880 = _7873;\n        }\n        if (_7880)\n        {\n            _11862 = m.xy;\n        }\n        else\n        {\n            float3 _7889 = m;\n            float2 _7891 = _7889.xy * _727.fa_maps.x;\n            float3 _12139 = _7889;\n            _12139.x = _7891.x;\n            _12139.y = _7891.y;\n            m = _12139;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12139;\n            _11839 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_727.fa_env_horizon.w));\n    float param_10 = _727.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7921 = fa_tex_fix(param_12, param_13);\n    float4 _12142 = mrt;\n    _12142.x = _7921.x;\n    _12142.y = _7921.y;\n    _12142.z = _7921.z;\n    mrt = _12142;\n    float4 _7951 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_727.fa_env_horizon.w));\n    float param_14 = _727.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _7951.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7962 = fa_tex_fix(param_16, param_17);\n    float param_18 = _727.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_727.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7994 = fa_tex_fix(param_20, param_21);\n    float _11844 = _727.fa_layers_a.x;\n    float _11845 = _727.fa_layers_a.y;\n    float _11848 = _727.fa_layers_a.z;\n    float _11847 = _727.fa_layers_b.w;\n    float _11850 = _727.fa_layers_c.x;\n    if (_727.fa_layers_c.z > 0.5)\n    {\n        if (mod(_727.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11844 *= _7962.y;\n            _11845 *= _7962.z;\n            _11847 *= _7951.w;\n        }\n        if (_727.fa_layers_c.z > 1.5)\n        {\n            _11848 *= mrt.x;\n            _11850 *= mrt.w;\n        }\n    }\n    return Surface{ _7831.xyz, _7831.w, _11839, fast::clamp(_727.fa_pbr.x * _7921.z, 0.0, 1.0), fast::clamp(_727.fa_pbr.y * _7921.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_727.fa_maps.y * (_7962.x - 1.0)), _727.fa_emissive.xyz + (_727.fa_model_emissive.xyz * _7994), _11844, _11845, _727.fa_layers_b.xyz, _11847, _11848, _727.fa_layers_a.w, _11850, _727.fa_layers_c.y, _727.fa_layers_d.xyz, _727.fa_tr_a.x, _727.fa_tr_a.y, _727.fa_tr_b.xyz, _727.fa_tr_a.z, _727.fa_layers_e.x, _727.fa_layers_e.y, _727.fa_layers_e.z, _727.fa_layers_f.xyz, _727.fa_layers_e.w, _11862 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1907 = rect.zw - rect.xy;\n    float2 _1911 = _1907 * atlas;\n    float2 _1915 = ddx * _1911;\n    float2 _1919 = ddy * _1911;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1907)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1915, _1915), dot(_1919, _1919)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1952 = _727.fa_counts.y < 0.5;\n    bool _1959;\n    if (!_1952)\n    {\n        _1959 = _727.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1959 = _1952;\n    }\n    if (_1959)\n    {\n        return;\n    }\n    float3 _1965 = dfdx(world_pos);\n    float3 _1968 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1972 = fa_cluster_texel(param, _727, fa_light_tex, fa_shadow_smp);\n    int _1976 = int(_1972.w);\n    if (_1976 < 1)\n    {\n        return;\n    }\n    int _1986 = int(_727.fa_counts.y + 0.5);\n    int param_1 = _1986;\n    float4 _1990 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1993 = _1990.yz;\n    int _1997 = int(_1990.w);\n    int param_2 = _1986 + 1;\n    float4 _2002 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2003 = _2002.x;\n    int _2009 = int(_727.fa_counts.w + 0.5) - 1;\n    int _2013 = int(_1972.z);\n    float3 _2278;\n    for (int k = 0; k < _1976; k++)\n    {\n        int _2026 = _2013 + k;\n        int param_3 = _1997 + (_2026 >> 2);\n        int _2043 = (_1986 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2026 & 3]) * 7);\n        int param_4 = _2043 + 6;\n        float4 _2048 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2048.w + 0.5) >> _2009) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2043;\n        float4 _2063 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2043 + 1;\n        float4 _2068 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2043 + 2;\n        float4 _2073 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2076 = _2063.xyz;\n        float _2081 = dot(_2076, world_pos) + _2063.w;\n        float3 _2083 = _2068.xyz;\n        float _2088 = dot(_2083, world_pos) + _2068.w;\n        float3 _2090 = _2073.xyz;\n        float _2095 = dot(_2090, world_pos) + _2073.w;\n        bool _2100 = abs(_2081) > 0.5;\n        bool _2108;\n        if (!_2100)\n        {\n            _2108 = abs(_2088) > 0.5;\n        }\n        else\n        {\n            _2108 = _2100;\n        }\n        bool _2116;\n        if (!_2108)\n        {\n            _2116 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2116 = _2108;\n        }\n        if (_2116)\n        {\n            continue;\n        }\n        float _2131 = fast::clamp(dot(geo_normal, fast::normalize(_2090)) * _2048.z, 0.0, 1.0);\n        if (_2131 <= 0.0)\n        {\n            continue;\n        }\n        float _2151 = (fast::clamp((0.5 - abs(_2095)) * 10.0, 0.0, 1.0) * _2131) * _2048.x;\n        float2 _2159 = float2(_2081 + 0.5, 0.5 - _2088);\n        float2 _2169 = float2(dot(_2076, _1965), dot(_2083, _1965));\n        float2 _2179 = float2(dot(_2076, _1968), dot(_2083, _1968));\n        int param_8 = _2043 + 5;\n        float4 _2184 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2043 + 3;\n        float4 _2189 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2043 + 4;\n        float4 _2194 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2184.xyz;\n        bool _2204 = _2189.z > _2189.x;\n        if (_2204)\n        {\n            float4 param_11 = _2189;\n            float2 param_12 = _2159;\n            float2 param_13 = _1993;\n            float2 param_14 = _2169;\n            float2 param_15 = _2179;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2003 > 0.5) && (_2003 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2230 = fa_dc_to_linear(param_16);\n                float4 _11940 = tx;\n                _11940.x = _2230.x;\n                _11940.y = _2230.y;\n                _11940.z = _2230.z;\n                tx = _11940;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2151 * tex_a) * _2184.w, 0.0, 1.0)));\n        if (_2194.z > _2194.x)\n        {\n            float4 param_17 = _2194;\n            float2 param_18 = _2159;\n            float2 param_19 = _1993;\n            float2 param_20 = _2169;\n            float2 param_21 = _2179;\n            float4 _2274 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2003 > 1.5)\n            {\n                float3 param_22 = _2274.xyz;\n                float3 _2284 = fa_dc_to_srgb(param_22);\n                _2278 = _2284;\n            }\n            else\n            {\n                _2278 = _2274.xyz;\n            }\n            float3 _2293 = (_2278 * 2.0) - float3(1.0);\n            float2 _2298 = _2293.xy * _2048.y;\n            float3 _2320 = (fast::normalize(_2076) * _2298.x) + (fast::normalize(_2083) * _2298.y);\n            float3 _2323 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2323, fast::normalize((_2323 * fast::max(_2293.z, 0.0500000007450580596923828125)) + (_2320 - (_2323 * dot(_2323, _2320)))), float3(fast::clamp(_2151 * (_2204 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8325 = ix < org.x;\n    bool _8334;\n    if (!_8325)\n    {\n        _8334 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8334 = _8325;\n    }\n    bool _8342;\n    if (!_8334)\n    {\n        _8342 = iz < org.y;\n    }\n    else\n    {\n        _8342 = _8334;\n    }\n    bool _8351;\n    if (!_8342)\n    {\n        _8351 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8351 = _8342;\n    }\n    if (_8351)\n    {\n        return 0.0;\n    }\n    int _8361 = ((ix & 31) * 32) + (iz & 31);\n    int _8366 = base + (_8361 >> 2);\n    float4 _8377 = fa_light_tex.read(uint2(int2(_8366 & 1023, _8366 >> 10)), 0);\n    int _8380 = _8361 & 3;\n    float _8384;\n    if (_8380 == 0)\n    {\n        _8384 = _8377.x;\n    }\n    else\n    {\n        float _8392;\n        if (_8380 == 1)\n        {\n            _8392 = _8377.y;\n        }\n        else\n        {\n            float _8400;\n            if (_8380 == 2)\n            {\n                _8400 = _8377.z;\n            }\n            else\n            {\n                _8400 = _8377.w;\n            }\n            _8392 = _8400;\n        }\n        _8384 = _8392;\n    }\n    return float(y < (_8384 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_727.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8430 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8435 = _8430.xz - float2(0.5);\n    float2 _8438 = floor(_8435);\n    float2 _8442 = _8435 - _8438;\n    int _8446 = int(_8438.x);\n    int _8450 = int(_8438.y);\n    int _8454 = int(_727.fa_weather3.x);\n    int2 _8462 = int2(int(_727.fa_weather3.y), int(_727.fa_weather3.z));\n    int param = _8446;\n    int param_1 = _8450;\n    float _8470 = _8430.y;\n    float param_2 = _8470;\n    int param_3 = _8454;\n    int2 param_4 = _8462;\n    int _8478 = _8446 + 1;\n    int param_5 = _8478;\n    int param_6 = _8450;\n    float param_7 = _8470;\n    int param_8 = _8454;\n    int2 param_9 = _8462;\n    int _8492 = _8450 + 1;\n    int param_10 = _8446;\n    int param_11 = _8492;\n    float param_12 = _8470;\n    int param_13 = _8454;\n    int2 param_14 = _8462;\n    int param_15 = _8478;\n    int param_16 = _8492;\n    float param_17 = _8470;\n    int param_18 = _8454;\n    int2 param_19 = _8462;\n    float _8522 = _8442.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8522), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8522), _8442.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _727)\n{\n    return _727.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8112 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8122 = _8112 + float3(dot(_8112, _8112.yzx + float3(33.3300018310546875)));\n    return fract((_8122.x + _8122.y) * _8122.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8136 = floor(p);\n    float2 _8139 = fract(p);\n    float2 _8147 = (_8139 * _8139) * (float2(3.0) - (_8139 * 2.0));\n    float2 _8152 = mod(_8136, float2(period));\n    float2 _8159 = mod(_8136 + float2(1.0), float2(period));\n    float2 param = _8152;\n    float2 param_1 = float2(_8159.x, _8152.y);\n    float _8171 = _8147.x;\n    float2 param_2 = float2(_8152.x, _8159.y);\n    float2 param_3 = _8159;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8171), mix(fa_hash21(param_2), fa_hash21(param_3), _8171), _8147.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _727)\n{\n    float _8214 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8214 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8222 = xz * 3.0;\n    float2 _8228 = mod(floor(_8222), float2(3840.0));\n    float2 param = _8228 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8246 = fract(_8222) - float2(0.5);\n    float2 param_1 = _8228 + float2(3.0);\n    float2 param_2 = _8228 + float2(29.0);\n    float2 _8264 = _8246 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8228 + float2(17.0);\n    float _8276 = fract((_727.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8279 = length(_8264);\n    float _8284 = _8279 - (_8276 * 0.3499999940395355224609375);\n    return (_8264 / float2(fast::max(_8279, 9.9999997473787516355514526367188e-05))) * ((sin(_8284 * 70.0) * (((1.0 - _8276) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8284)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8246.x), abs(_8246.y))))) * _8214);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _8538 = fast::clamp(_727.fa_weather.x, 0.0, 1.0);\n    float wet = _8538;\n    float _8542 = fast::clamp(_727.fa_weather.y, 0.0, 1.0);\n    float snow = _8542;\n    float _8546 = fast::clamp(_727.fa_weather.w, 0.0, 1.0);\n    float pud = _8546;\n    if (((_8538 <= 0.0) && (_8542 <= 0.0)) && (_8546 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8564 = 1.0 - fa_shelter(param, _727, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _8566 = wet;\n    float _8567 = _8566 * _8564;\n    wet = _8567;\n    float _8569 = snow;\n    float _8570 = _8569 * _8564;\n    snow = _8570;\n    float _8572 = pud;\n    float _8573 = _8572 * _8564;\n    pud = _8573;\n    if (((_8567 <= 0.0) && (_8570 <= 0.0)) && (_8573 <= 0.0))\n    {\n        return;\n    }\n    float3 _8588 = s.normal;\n    float _8592 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8588).y);\n    float _8595 = s.metallic;\n    float _8597 = 1.0 - fast::clamp(_8595, 0.0, 1.0);\n    float _8601 = 1.0 - _8592;\n    float _8602 = wet * _8601;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8602) * _8597));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8602);\n    float _8625 = (0.300000011920928955078125 * _8602) * _8597;\n    if (_8625 > s.clearcoat)\n    {\n        s.clearcoat = _8625;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8638;\n    if (pud > 0.0)\n    {\n        _8638 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8638 = 0.0;\n    }\n    if (_8638 > 0.0)\n    {\n        float2 _8656 = fa_world_pos.xz + fa_weather_origin(_727);\n        float2 param_1 = _8656 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_8656 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8690 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8638) * _8601;\n        if (_8690 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8690));\n            float _8705 = fast::clamp(_727.fa_weather2.x, 0.0, 1.0);\n            if (_8705 > 0.0)\n            {\n                float2 param_5 = _8656;\n                float param_6 = _8705;\n                float param_7 = fa_footprint;\n                float2 _8717 = fa_ripples(param_5, param_6, param_7, _727);\n                n += (float3(_8717.x, 0.0, _8717.y) * _8690);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8690));\n            s.metallic *= (1.0 - _8690);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8690);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8690);\n            s.clearcoat = fast::max(s.clearcoat, _8690);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_727.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8592 * 0.949999988079071044921875));\n    s.metallic *= _8601;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8592);\n    s.clearcoat *= _8601;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9421 = float(3 << rootLevel);\n    float span = _9421;\n    float3 _9427 = floor(rel / float3(_9421));\n    bool _9430 = any(_9427 < float3(0.0));\n    bool _9438;\n    if (!_9430)\n    {\n        _9438 = any(_9427 >= dims);\n    }\n    else\n    {\n        _9438 = _9430;\n    }\n    if (_9438)\n    {\n        return 0;\n    }\n    int _9458 = int((_9427.x + (dims.x * (_9427.y + (dims.y * _9427.z)))) + 0.5);\n    int param = base + (_9458 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_9458 & 3]);\n    float3 org = _9427 * span;\n    int _9476 = rootLevel + 2;\n    for (int k = 0; (k < _9476) && (code > 0); k++)\n    {\n        float _9489 = span;\n        float _9490 = _9489 * 0.5;\n        span = _9490;\n        float3 _9492 = org;\n        float3 _9497 = step(_9492 + float3(_9490), rel);\n        org = _9492 + (_9497 * _9490);\n        int _9515 = int(((_9497.x + (2.0 * _9497.y)) + (4.0 * _9497.z)) + 0.5);\n        int param_1 = (base + code) + (_9515 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_9515 & 3]);\n    }\n    int _9532;\n    if (code < 0)\n    {\n        _9532 = -code;\n    }\n    else\n    {\n        _9532 = 0;\n    }\n    return _9532;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5496 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5499 = _5496.x;\n    float _5501 = _5496.z;\n    float2 e = float2(_5499, _5501);\n    if (_5496.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5501)) * ((_5499 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5499)) * ((_5501 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _9547 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9555 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9563 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _9567 = fast::max(_9547.w, 9.9999997473787516355514526367188e-05);\n    float3 _9575 = (fa_world_pos - _9547.xyz) / float3(_9567);\n    int _9582 = region + int(_9563.x + 0.5);\n    int param_3 = _9582;\n    float3 param_4 = _9575;\n    float3 param_5 = _9555.xyz;\n    int param_6 = int(_9555.w + 0.5);\n    int _9596 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_9596 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _9610 = _9575 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9614 = _9582 + _9596;\n    int param_7 = _9614;\n    float4 _9616 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _9620 = _9616.x < 0.0;\n    int _9623;\n    if (_9620)\n    {\n        _9623 = min(int(_9616.y + 0.5), 8);\n    }\n    else\n    {\n        _9623 = 1;\n    }\n    float _9637 = 0.3257350027561187744140625 * n.y;\n    float _9641 = 0.3257350027561187744140625 * n.z;\n    float _9645 = 0.3257350027561187744140625 * n.x;\n    float _9652 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9659 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9668 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9675 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9688 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9698 = 8 + int(_9563.w);\n    int _9710;\n    float _9866;\n    float _9879;\n    float _9893;\n    for (int i = 0; i < _9623; i++)\n    {\n        if (_9620)\n        {\n            int param_8 = (_9614 + 1) + (i / 4);\n            _9710 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _9710 = _9596;\n        }\n        float4 brick = _9616;\n        if (_9620)\n        {\n            int param_9 = _9582 + _9710;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _9743 = int(brick.x + 0.5);\n        int _9746 = _9743 & 15;\n        float _9750 = float(1 << _9746);\n        bool _9753 = !_9620;\n        bool _9759;\n        if (_9753)\n        {\n            _9759 = (_9743 & 16) != 0;\n        }\n        else\n        {\n            _9759 = _9753;\n        }\n        bool _9763 = (_9743 & 32) != 0;\n        float3 spot = _9575;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9620)\n        {\n            float3 _9772 = spot;\n            float3 _9781 = fast::clamp(_9772, brick.yzw, brick.yzw + float3(3.0 * _9750));\n            float _9788 = 1.0 - (length(_9772 - _9781) / _9750);\n            within = _9788;\n            spot = _9781;\n            if (!(_9788 > 0.0))\n            {\n                continue;\n            }\n            float _9798 = 1.0 - within;\n            pull = within / fast::max(_9798 * _9798, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9567 * _9750;\n            info.x = float(_9746);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _9825 = (spot - brick.yzw) / float3(_9750);\n        float3 _9828 = floor(_9825);\n        float3 _9829 = fast::clamp(_9828, float3(0.0), float3(2.0));\n        float3 _9834 = fast::clamp(_9825 - _9829, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _9698; k++)\n        {\n            float _9852 = float(k & 1);\n            float _9856 = float((k >> 1) & 1);\n            float _9860 = float((k >> 2) & 1);\n            if (_9852 > 0.5)\n            {\n                _9866 = _9834.x;\n            }\n            else\n            {\n                _9866 = 1.0 - _9834.x;\n            }\n            if (_9856 > 0.5)\n            {\n                _9879 = _9834.y;\n            }\n            else\n            {\n                _9879 = 1.0 - _9834.y;\n            }\n            if (_9860 > 0.5)\n            {\n                _9893 = _9834.z;\n            }\n            else\n            {\n                _9893 = 1.0 - _9834.z;\n            }\n            float w = (_9866 * _9879) * _9893;\n            float3 _9907 = _9829 + float3(_9852, _9856, _9860);\n            int _9920 = int(((_9907.x + (4.0 * _9907.y)) + (16.0 * _9907.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9582 + _9710) + 1) + (_9920 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _9940 = int(blocks[_9920 & 3]);\n            if (_9940 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9940 < 0))\n            {\n                continue;\n            }\n            float2 _9967 = float2(float(_9940 % 102) * 10.0, 1024.0 + (float(_9940 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_9763)\n            {\n                float2 param_11 = _9967 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _9990 = ((_9610 - (brick.yzw + (_9907 * _9750))) * _9567) - moved;\n            float _9993 = length(_9990);\n            if (_9993 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _10002 = _9990 / float3(_9993);\n                float _10009 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10002, n)) * 0.5);\n                w *= (_10009 * _10009);\n                if (!_9759)\n                {\n                    float3 param_12 = _10002;\n                    float2 param_13 = (_9967 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _10030 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _10037 = fast::min(_9993 / _9563.y, 1.0);\n                    float _10040 = _10030.x;\n                    if (_10037 > _10040)\n                    {\n                        float _10053 = fast::max(_10030.y - (_10040 * _10040), 0.0);\n                        float _10058 = _10037 - _10040;\n                        float _10067 = _10053 / fast::max(_10053 + (_10058 * _10058), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10067 * _10067) * _10067);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _9967 + float2(0.5, 10.5);\n            float4 _10087 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _9967 + float2(1.5, 10.5);\n            float4 _10092 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _9967 + float2(2.5, 10.5);\n            float4 _10097 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _9967 + float2(3.5, 10.5);\n            float4 _10102 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _9967 + float2(4.5, 10.5);\n            float4 _10107 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _9967 + float2(5.5, 10.5);\n            float4 _10112 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _9967 + float2(6.5, 10.5);\n            here += ((((((((((_10087.xyz * 0.2820948064327239990234375) + (float3(_10087.w, _10092.xy) * _9637)) + (float3(_10092.zw, _10097.x) * _9641)) + (_10097.yzw * _9645)) + (_10102.xyz * _9652)) + (float3(_10102.w, _10107.xy) * _9659)) + (float3(_10107.zw, _10112.x) * _9668)) + (_10112.yzw * _9675)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _9688)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10203 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10203 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10203 / total));\n        weights += _10203;\n        if (_9753 || (_10203 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9828, float3(1.0)), 2.0);\n        }\n        if (_9620 && (_10203 > strongest))\n        {\n            strongest = _10203;\n            spacing = _9567 * _9750;\n            info.x = float(_9746);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _9563.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _10277 = !moving;\n    bool _10284;\n    if (_10277)\n    {\n        _10284 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10284 = _10277;\n    }\n    if (_10284)\n    {\n        return;\n    }\n    float4 _10289 = slot;\n    float _10291 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10289;\n    spacing = _10291;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _10300 = left * layer.w;\n    bool _10303 = !(left > 0.001000000047497451305389404296875);\n    bool _10310;\n    if (!_10303)\n    {\n        _10310 = !(_10300 > 0.0);\n    }\n    else\n    {\n        _10310 = _10303;\n    }\n    if (_10310)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10300);\n    left -= _10300;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _10328 = int(_727.fa_gi_px.y + 0.5);\n    int _10333 = int(_727.fa_gi_px.z + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10333) && (i < 8); i++)\n    {\n        int param = _10328;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10375 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _10375;\n        if (!(_10375.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10333 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _727, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_727.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5476 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5476;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _727)\n{\n    return 1.0 + (3.0 * fast::clamp(_727.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _727, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6128 = (1.0 - _727.fa_rpa_tile.w) - _727.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6133 = _727.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6128 > 0.0005000000237487256526947021484375)\n    {\n        if (_6133)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _727.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _727, fa_env_smp, fa_probe_atlas) * _6128;\n            }\n        }\n        else\n        {\n            amb = _727.fa_ambient.xyz * _6128;\n        }\n    }\n    bool _6183 = _727.fa_rpa_tile.w > 0.0;\n    if (_6183)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _727.fa_rpa_tile.xy;\n            float param_4 = _727.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _727, fa_env_smp, fa_probe_atlas) * _727.fa_rpa_tile.w);\n        }\n    }\n    bool _6214 = _727.fa_rpb_tile.w > 0.0;\n    if (_6214)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _727.fa_rpb_tile.xy;\n            float param_7 = _727.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _727, fa_env_smp, fa_probe_atlas) * _727.fa_rpb_tile.w);\n        }\n    }\n    if ((_6133 || _6183) || _6214)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_727);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8806 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8811 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8816 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8821 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _8824 = _8821.z < 0.5;\n    bool _8832;\n    if (!_8824)\n    {\n        _8832 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8832 = _8824;\n    }\n    if (_8832)\n    {\n        return float3(0.0);\n    }\n    float _8839 = fast::max(_8806.w, 9.9999997473787516355514526367188e-05);\n    float3 _8842 = _8811.xyz;\n    float3 _8846 = _8806.xyz;\n    float3 _8850 = (fa_world_pos - _8846) / float3(_8839);\n    float3 _8859 = fast::min(_8850 + float3(0.5), (_8842 - float3(0.5)) - _8850);\n    float _8868 = fast::min(_8859.x, fast::min(_8859.y, _8859.z));\n    if (!(_8868 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _8883 = _8842 - float3(1.0);\n    float3 _8884 = fast::clamp(_8850, float3(0.0), _8883);\n    float3 _8892 = fast::min(floor(_8884), fast::max(_8842 - float3(2.0), float3(0.0)));\n    float3 _8896 = _8884 - _8892;\n    float3 _8907 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8839));\n    int _8912 = int(_8816.y + 0.5);\n    float _8917 = 0.3257350027561187744140625 * n.y;\n    float _8921 = 0.3257350027561187744140625 * n.z;\n    float _8925 = 0.3257350027561187744140625 * n.x;\n    float _8932 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8939 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8948 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8955 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8968 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _8975 = 8 + int(_8821.w);\n    float _9002;\n    float _9015;\n    float _9029;\n    for (int k = 0; k < _8975; k++)\n    {\n        float _8988 = float(k & 1);\n        float _8992 = float((k >> 1) & 1);\n        float _8996 = float((k >> 2) & 1);\n        if (_8988 > 0.5)\n        {\n            _9002 = _8896.x;\n        }\n        else\n        {\n            _9002 = 1.0 - _8896.x;\n        }\n        if (_8992 > 0.5)\n        {\n            _9015 = _8896.y;\n        }\n        else\n        {\n            _9015 = 1.0 - _8896.y;\n        }\n        if (_8996 > 0.5)\n        {\n            _9029 = _8896.z;\n        }\n        else\n        {\n            _9029 = 1.0 - _8896.z;\n        }\n        float _9039 = (_9002 * _9015) * _9029;\n        if (!(_9039 > 0.0))\n        {\n            continue;\n        }\n        float3 _9052 = fast::min(_8892 + float3(_8988, _8992, _8996), _8883);\n        int _9072 = int(((_8816.x + _9052.x) + (_8811.x * (_9052.y + (_8811.y * _9052.z)))) + 0.5);\n        float2 _9086 = float2(float(_9072 % _8912) * 10.0, 1024.0 + (float(_9072 / _8912) * 11.0));\n        float2 param_4 = _9086 + float2(9.5, 10.5);\n        float4 _9094 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9097 = _9094.y < 0.5;\n        bool _9106;\n        if (!_9097)\n        {\n            _9106 = _9094.x > _8821.y;\n        }\n        else\n        {\n            _9106 = _9097;\n        }\n        if (_9106)\n        {\n            continue;\n        }\n        float3 _9118 = _8907 - (_8846 + (_9052 * _8839));\n        float _9121 = length(_9118);\n        float3 _9127 = _9118 / float3(fast::max(_9121, 9.9999997473787516355514526367188e-05));\n        float _9137 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9127, n) + 1.0) * 0.5);\n        float w = _9039 * (_9137 * _9137);\n        float3 param_5 = _9127;\n        float2 param_6 = (_9086 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9156 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9163 = _9121 / fast::max(_8816.z, 9.9999997473787516355514526367188e-05);\n        float _9166 = _9156.x;\n        if (_9163 > _9166)\n        {\n            float _9179 = fast::max(_9156.y - (_9166 * _9166), 0.0);\n            float _9184 = _9163 - _9166;\n            float _9193 = _9179 / fast::max(_9179 + (_9184 * _9184), 9.9999999600419720025001879548654e-13);\n            w *= ((_9193 * _9193) * _9193);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9086 + float2(0.5, 10.5);\n        float2 param_8 = _9086 + float2(1.5, 10.5);\n        float2 param_9 = _9086 + float2(2.5, 10.5);\n        float2 param_10 = _9086 + float2(3.5, 10.5);\n        float2 param_11 = _9086 + float2(4.5, 10.5);\n        float2 param_12 = _9086 + float2(5.5, 10.5);\n        float2 param_13 = _9086 + float2(6.5, 10.5);\n        float2 param_14 = _9086 + float2(7.5, 10.5);\n        float2 param_15 = _9086 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _8917)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _8921)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _8925)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _8932)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _8939)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _8948)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _8955)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _8968)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8868 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9318;\n    if (_727.fa_gi.z > 0.5)\n    {\n        _9318 = _8821.x;\n    }\n    else\n    {\n        _9318 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8816.w * _9318);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _9338 = _727.fa_stereo_px.x > 0.0;\n    bool _9346;\n    if (_9338)\n    {\n        _9346 = gl_FragCoord.x >= _727.fa_stereo_px.x;\n    }\n    else\n    {\n        _9346 = _9338;\n    }\n    float4 _9347;\n    if (_9346)\n    {\n        _9347 = _727.fa_camera_pos_r;\n    }\n    else\n    {\n        _9347 = _727.fa_camera_pos;\n    }\n    float3 _9359 = fast::normalize(_9347.xyz - fa_world_pos);\n    int _9364 = int(_727.fa_gi.x + 0.5);\n    int _9369 = int(_727.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9369) && (k < 8); k++)\n    {\n        int param = _9364 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9359;\n        float3 _9394 = fa_gi_grid(param, param_1, param_2, param_3, _727, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9399 = param_3 * left;\n        acc += (_9394 * _9399);\n        left -= _9399;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _10675 = 1.0 - fa_pv_cover;\n    float left = _10675;\n    if ((_727.fa_gi.y > 0.5) && (_10675 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10690 = fa_gi_light(param, param_1, param_2, _727, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _10690;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _727, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_727.fa_gi_px.x > 0.5)\n    {\n        float4 _10731 = float4(fa_world_pos, 1.0);\n        float2 _10750 = float2(dot(_727.fa_ct_vpx, _10731), dot(_727.fa_ct_vpy, _10731)) / float2(fast::max(dot(_727.fa_ct_vpw, _10731), 9.9999997473787516355514526367188e-05));\n        float _10759;\n        if (_727.fa_ct_a.y > 0.5)\n        {\n            _10759 = (_10750.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10759 = 0.5 - (_10750.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_10750.x * 0.5) + 0.5, _10759) * _727.fa_ct_a.zw), int2(0), int2(_727.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_727.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _727.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _727, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_727.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _727, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6316 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6324 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6327 = int(_6316);\n    int _6330 = int(_6324);\n    float _6340 = _6324 - float(_6330);\n    int _6395 = (_6327 * 9) + _6330;\n    int _6415 = ((_6327 + 1) * 9) + _6330;\n    return mix(mix(_6391[_6395], _6391[_6395 + 1], _6340), mix(_6391[_6415], _6391[_6415 + 1], _6340), _6316 - float(_6327));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _11663 = false;\n    float _11664 = 1.0;\n    float _11665 = 1.0;\n    float _11666 = 1.0;\n    float _11667 = 0.0;\n    float _11668 = 0.0;\n    float _11669 = 0.0;\n    float _11670 = 0.0;\n    float _11672 = 1.0;\n    bool _11673 = false;\n    float3 _11674 = float3(0.0);\n    float _11675 = 1.0;\n    float _11676 = 1.0;\n    float _11677 = 1.0;\n    float _11678 = 0.0;\n    float _11679 = 0.0;\n    float3 _11680 = float3(1.0, 0.0, 0.0);\n    float3 _11681 = float3(0.0, 0.0, 1.0);\n    float _11682 = 1.0;\n    float _11683 = 1.0;\n    bool _11684 = false;\n    float _11685 = 0.0;\n    float3 _11686 = float3(1.0, 0.0, 0.0);\n    float _11687 = 0.0;\n    float _11688 = 0.0;\n    float3 _11689 = float3(1.0);\n    float _11690 = 0.0;\n    float _6474 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6478 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6483 = (_6474 != 1.0) || (_6478 != 1.5);\n    bool _6491;\n    if (!_6483)\n    {\n        _6491 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6491 = _6483;\n    }\n    if (_6491)\n    {\n        float _6499 = (_6478 - 1.0) / (_6478 + 1.0);\n        f0 = mix(fast::min(float3(_6499 * _6499) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6474, s.albedo, float3(metallic));\n        _11664 = mix(_6474, 1.0, metallic);\n        _11663 = true;\n    }\n    float _6526 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6526 > 0.0)\n    {\n        float _6534 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11667 = _6526;\n        _11668 = _6534;\n        float _6541 = _6534 * _6534;\n        _11669 = _6541;\n        _11670 = _6541 * _6541;\n        float _6553 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11672 = _6553;\n        _11665 = 1.0 - (_6526 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6553, 0.0, 1.0), 5.0))));\n        _11663 = true;\n    }\n    float3 _6572 = fast::max(s.sheen_color, float3(0.0));\n    float _6581 = fast::max(_6572.x, fast::max(_6572.y, _6572.z));\n    if (_6581 > 0.0)\n    {\n        float _6589 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11673 = true;\n        _11674 = _6572;\n        _11675 = _6589;\n        _11676 = _6589 * _6589;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6589;\n        float _6606 = fa_sheen_albedo(param, param_1);\n        _11678 = _6606;\n        _11677 = 1.0 - fast::min(_6581 * _6606, 1.0);\n        _11663 = true;\n    }\n    _11666 = _11665 * _11677;\n    float _6625 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6625 != 0.0)\n    {\n        float3 _6640 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6640;\n        if (dot(_6640, _6640) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6656 = t;\n        float3 _6657 = fast::normalize(_6656);\n        t = _6657;\n        float3 _6682 = fast::normalize((_6657 * cos(s.anisotropy_rotation)) + ((cross(n, _6657) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11680 = _6682;\n        _11681 = cross(n, _6682);\n        float _6692 = roughness * roughness;\n        float _6698 = mix(_6692, 1.0, _6625 * _6625);\n        bool _6700 = _6625 > 0.0;\n        _11682 = _6700 ? _6698 : _6692;\n        _11683 = _6700 ? _6692 : _6698;\n        _11679 = _6625;\n        _11663 = true;\n    }\n    float _6717 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6717 > 0.0)\n    {\n        float3 _6732 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6732;\n        if (dot(_6732, _6732) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6747 = t_1;\n        float3 _6748 = fast::normalize(_6747);\n        t_1 = _6748;\n        float3 _6757 = cross(n, _6748) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11686 = fast::normalize((t_1 * s.hair_flow.x) + (_6757 * s.hair_flow.y));\n        }\n        else\n        {\n            _11686 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6757 * sin(s.anisotropy_rotation)));\n        }\n        _11684 = true;\n        _11685 = _6717;\n        _11687 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _11688 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11689 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _11690 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6717;\n        _11663 = true;\n    }\n    return FaLayers{ short(_11663), _11664, _11665, _11666, _11667, _11668, _11669, _11670, i.world_normal, _11672, short(_11673), _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, short(_11684), _11685, _11686, _11687, _11688, _11689, _11690 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6280 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6283 = _6280.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6283 * _6283, exp2((-9.27999973297119140625) * ndv)) * _6283) + _6280.y)) + _6280.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5715 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5722 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5729 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5735 = dot(bx.xyz, d);\n    float _5739 = dot(by.xyz, d);\n    float _5743 = dot(bz.xyz, d);\n    float _5749;\n    if (_5735 > 9.9999999747524270787835121154785e-07)\n    {\n        _5749 = (1.0 - _5715) / _5735;\n    }\n    else\n    {\n        float _5763;\n        if (_5735 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5763 = ((-1.0) - _5715) / _5735;\n        }\n        else\n        {\n            _5763 = 1000000015047466219876688855040.0;\n        }\n        _5749 = _5763;\n    }\n    float tx = _5749;\n    float _5780;\n    if (_5739 > 9.9999999747524270787835121154785e-07)\n    {\n        _5780 = (1.0 - _5722) / _5739;\n    }\n    else\n    {\n        float _5793;\n        if (_5739 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5793 = ((-1.0) - _5722) / _5739;\n        }\n        else\n        {\n            _5793 = 1000000015047466219876688855040.0;\n        }\n        _5780 = _5793;\n    }\n    float ty = _5780;\n    float _5809;\n    if (_5743 > 9.9999999747524270787835121154785e-07)\n    {\n        _5809 = (1.0 - _5729) / _5743;\n    }\n    else\n    {\n        float _5822;\n        if (_5743 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5822 = ((-1.0) - _5729) / _5743;\n        }\n        else\n        {\n            _5822 = 1000000015047466219876688855040.0;\n        }\n        _5809 = _5822;\n    }\n    float _5834 = tx;\n    float _5837 = (_5834 > 0.0) ? _5834 : 1000000015047466219876688855040.0;\n    tx = _5837;\n    float _5838 = ty;\n    float _5841 = (_5838 > 0.0) ? _5838 : 1000000015047466219876688855040.0;\n    ty = _5841;\n    float _5851 = fast::min(_5837, fast::min(_5841, (_5809 > 0.0) ? _5809 : 1000000015047466219876688855040.0));\n    if (_5851 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _5867 = (fa_world_pos + (d * _5851)) - posw.xyz;\n    float3 _5872;\n    if (dot(_5867, _5867) > 1.0000000133514319600180897396058e-10)\n    {\n        _5872 = fast::normalize(_5867);\n    }\n    else\n    {\n        _5872 = d;\n    }\n    return _5872;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5548;\n    if (lv == 0)\n    {\n        _5548 = 0.0;\n    }\n    else\n    {\n        _5548 = res + 2.0;\n    }\n    float _5558;\n    if (lv == 0)\n    {\n        _5558 = 0.0;\n    }\n    else\n    {\n        _5558 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5548, _5558)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5604;\n    if (res > 64.5)\n    {\n        _5604 = 5.0;\n    }\n    else\n    {\n        _5604 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5619 = fast::clamp(rough, 0.0, 1.0) * (_5604 - 1.0);\n    int _5626 = int(fast::min(floor(_5619), _5604 - 2.0));\n    float _5631 = _5619 - float(_5626);\n    float3 param = d;\n    float2 _5635 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5626;\n    float2 param_4 = _5635;\n    float3 _5645 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5631 < 0.00200000009499490261077880859375)\n    {\n        return _5645;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5626 + 1;\n    float2 param_8 = _5635;\n    return mix(_5645, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5631));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _727, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _5898 = (1.0 - _727.fa_rpa_tile.w) - _727.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _5902 = _5898 > 0.0005000000237487256526947021484375;\n    bool _5908;\n    if (_5902)\n    {\n        _5908 = _727.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _5908 = _5902;\n    }\n    if (_5908)\n    {\n        float _5914 = rough * rough;\n        float _5943 = 0.60000002384185791015625 * _5914;\n        outc = mix(mix(_727.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_727.fa_env_horizon.xyz, _727.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _5914)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _5943, 0.0500000007450580596923828125 + _5943, d.y))), ((_727.fa_env_sky.xyz + _727.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_5914 * 0.60000002384185791015625)) * _5898;\n    }\n    float4 _6007;\n    float4 _6028;\n    float4 _6042;\n    float4 _6056;\n    float4 _6070;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _727.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _5898;\n        bool _5997;\n        if (_5902)\n        {\n            _5997 = _727.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _5997 = _5902;\n        }\n        bool run = _5997;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6007 = _727.fa_rpa_tile;\n            }\n            else\n            {\n                _6007 = _727.fa_rpb_tile;\n            }\n            origin = _6007.xy;\n            res = _6007.z;\n            wgt = _6007.w;\n            run = _6007.w > 0.0;\n            if (t == 1)\n            {\n                _6028 = _727.fa_rpa_pos;\n            }\n            else\n            {\n                _6028 = _727.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6042 = _727.fa_rpa_bx;\n            }\n            else\n            {\n                _6042 = _727.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6056 = _727.fa_rpa_by;\n            }\n            else\n            {\n                _6056 = _727.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6070 = _727.fa_rpa_bz;\n            }\n            else\n            {\n                _6070 = _727.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6028;\n                float4 param_2 = _6042;\n                float4 param_3 = _6056;\n                float4 param_4 = _6070;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_727);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _727, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6836 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6836, _6836) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6836), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _6864;\n            if (L.aniso >= 0.0)\n            {\n                _6864 = L.b;\n            }\n            else\n            {\n                _6864 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_6864, v), _6864), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _6895 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6895.x) + (float3(L.f90) * _6895.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6965 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _6965.x) + _6965.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _727, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sky_light(thread const SurfaceInput& i, thread const Surface& s, constant fa_mesh_fs_params& _727, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _7016 = fast::clamp(s.metallic, 0.0, 1.0);\n    float _7020 = fast::clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    float3 _7031 = fast::normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _7031;\n    float3 param_3 = i.view_dir;\n    float param_4 = _7016;\n    float param_5 = _7020;\n    float3 param_6 = mix(float3(0.039999999105930328369140625), s.albedo, float3(_7016));\n    FaLayers _7048 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7048;\n    float3 param_8 = _7031;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _7020;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12, _727, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor, constant fa_mesh_fs_params& _727, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1, _727, fa_env_smp, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_727.fa_cl_info.x) + int(_727.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _727, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _727)\n{\n    return li * ((_727.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _727) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _7342;\n    if (fa_lm.z > 0.5)\n    {\n        _7342 = 0.0;\n    }\n    else\n    {\n        _7342 = (1.0 - fast::clamp(_727.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7355 = _7342 < 1.0;\n    bool _7361;\n    if (_7355)\n    {\n        int param = li;\n        _7361 = fa_light_baked(param, _727, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _7361 = _7355;\n    }\n    return _7361 ? _7342 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _727) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _905 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _918 = (c - (ru * hx)) - p;\n        float3 _924 = ru * (2.0 * hx);\n        float _930 = fast::max(dot(_924, _924), 9.9999999392252902907785028219223e-09);\n        float _934 = dot(_918, _924);\n        float t = fast::clamp((-_934) / _930, 0.0, 1.0);\n        if (_905)\n        {\n            float _949 = dot(r, _924);\n            float _955 = _930 - (_949 * _949);\n            if (abs(_955) > (9.9999997473787516355514526367188e-06 * _930))\n            {\n                t = fast::clamp(((dot(r, _918) * _949) - _934) / _955, 0.0, 1.0);\n            }\n        }\n        return (p + _918) + (_924 * t);\n    }\n    float3 q = p;\n    float _987 = dot(r, axis);\n    bool _995;\n    if (_905)\n    {\n        _995 = abs(_987) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _995 = _905;\n    }\n    if (_995)\n    {\n        float _1005 = dot(c - p, axis) / _987;\n        if (_1005 > 0.0)\n        {\n            q = p + (r * _1005);\n        }\n    }\n    float3 _1018 = q - c;\n    float2 xy = float2(dot(_1018, ru), dot(_1018, uu));\n    if (shape > 0.5)\n    {\n        float _1033 = length(xy);\n        if (_1033 > hx)\n        {\n            xy *= (hx / _1033);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _825 = dot(d, right);\n    float _829 = dot(d, up);\n    float _840;\n    if (((_825 * _825) + (_829 * _829)) > 1.0000000133514319600180897396058e-10)\n    {\n        _840 = precise::atan2(_829, _825) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _840 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_840 - floor(_840)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _601 = abs(d);\n    float _603 = _601.x;\n    float _605 = _601.y;\n    bool _606 = _603 >= _605;\n    bool _614;\n    if (_606)\n    {\n        _614 = _603 >= _601.z;\n    }\n    else\n    {\n        _614 = _606;\n    }\n    int _615;\n    if (_614)\n    {\n        _615 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _629;\n        if (_605 >= _601.z)\n        {\n            _629 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _629 = (d.z > 0.0) ? 4 : 5;\n        }\n        _615 = _629;\n    }\n    return _615;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1071 = fa_light_base(param, _727);\n    bool _1075 = _727.fa_ambient.w > 4.5;\n    int param_1 = _1071;\n    float4 _1079 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1071 + 1;\n    float4 _1084 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1087 = _1084.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1098 = _1075 && (_1087 > 2.5);\n    fa_light_is_area = _1098;\n    bool _1100 = _1087 < 0.5;\n    float3 l;\n    if (_1100)\n    {\n        l = fast::normalize(_1079.xyz);\n        if (_1075)\n        {\n            int param_3 = _1071 + 6;\n            float4 _1114 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1114.z > 0.5)\n            {\n                int param_4 = _1071 + 4;\n                float4 _1124 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1071 + 5;\n                float4 _1129 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1114.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1124.xyz) * _1124.w, (-dot(world_pos, _1129.xyz)) * _1129.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1159 = _1079.xyz;\n        float3 _1161 = _1159 - world_pos;\n        float3 to_light = _1161;\n        float _1164 = length(_1161);\n        float reach = _1164;\n        bool front = true;\n        if (_1098)\n        {\n            int param_8 = _1071 + 7;\n            reach = fast::max(_1164 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1071 + 4;\n            float4 _1188 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1071 + 5;\n            float4 _1193 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1071 + 6;\n            float4 _1198 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1199 = _1198.w;\n            int param_12 = _1071 + 2;\n            float3 _1206 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1208 = _1199 > 1.5;\n            bool _1216;\n            if (!_1208)\n            {\n                _1216 = dot(_1206, to_light) < 0.0;\n            }\n            else\n            {\n                _1216 = _1208;\n            }\n            front = _1216;\n            float3 r = float3(0.0);\n            bool _1222 = _727.fa_stereo_px.x > 0.0;\n            bool _1233;\n            if (_1222)\n            {\n                _1233 = gl_FragCoord.x >= _727.fa_stereo_px.x;\n            }\n            else\n            {\n                _1233 = _1222;\n            }\n            float4 _1234;\n            if (_1233)\n            {\n                _1234 = _727.fa_camera_pos_r;\n            }\n            else\n            {\n                _1234 = _727.fa_camera_pos;\n            }\n            float3 _1247 = _1234.xyz - world_pos;\n            bool _1251 = dot(n, n) > 0.5;\n            bool _1259;\n            if (_1251)\n            {\n                _1259 = dot(_1247, _1247) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1259 = _1251;\n            }\n            if (_1259)\n            {\n                r = reflect(-fast::normalize(_1247), fast::normalize(n));\n            }\n            float3 param_13 = _1159;\n            float3 param_14 = _1206;\n            float3 param_15 = _1188.xyz;\n            float3 param_16 = _1193.xyz;\n            float param_17 = _1188.w;\n            float param_18 = _1193.w;\n            float param_19 = _1199;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1295 = length(to_light);\n        dist = _1295;\n        l = to_light / float3(fast::max(_1295, 9.9999997473787516355514526367188e-05));\n        float _1309 = reach / fast::max(_1079.w, 0.001000000047497451305389404296875);\n        float _1315 = fast::clamp(1.0 - (_1309 * _1309), 0.0, 1.0);\n        float _1317;\n        if (front)\n        {\n            _1317 = _1315 * _1315;\n        }\n        else\n        {\n            _1317 = 0.0;\n        }\n        atten = _1317;\n        bool _1328 = _1087 < 2.5;\n        if ((_1087 > 1.5) && _1328)\n        {\n            int param_22 = _1071 + 2;\n            float4 _1336 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1346 = _1336.w;\n            int param_23 = _1071 + 3;\n            float4 _1351 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1352 = _1351.x;\n            float cos_inner = _1352;\n            if (_1352 > 1.5)\n            {\n                cos_inner = mix(_1346, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1346, cos_inner, dot(-l, fast::normalize(_1336.xyz)));\n        }\n        if (_1075 && (_1087 < 1.5))\n        {\n            int param_24 = _1071 + 6;\n            float4 _1376 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1376.z > 0.5)\n            {\n                float3 _1384 = -to_light;\n                int param_25 = _1071 + 4;\n                int param_26 = _1071 + 5;\n                float3 _1398 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1402 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1411 = float3(dot(_1384, _1398), dot(_1384, _1402), dot(_1384, cross(_1398, _1402)));\n                float3 param_27 = _1411;\n                int _1415 = fa_cube_face(param_27);\n                int param_28 = _1415;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1442 = float2(dot(_1411, cross(param_29, param_30)), dot(_1411, param_30)) / float2(fast::max(dot(_1411, param_29), 9.9999997473787516355514526367188e-05));\n                int _1446 = _1415 / 3;\n                float2 param_31 = _1376.xy + (float2(float(_1415 - (_1446 * 3)), float(_1446)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1442.x), 0.5 - (0.5 * _1442.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1071 + 7;\n            float4 _1476 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1476.z > 0.5)\n            {\n                int param_34 = _1071 + 2;\n                int param_35 = _1071 + 4;\n                int param_36 = _1071 + 5;\n                float2 param_37 = _1476.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1075 && _1328)\n            {\n                int param_42 = _1071 + 6;\n                float4 _1523 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1071 + 7;\n                float4 _1528 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1531 = _1523.z > 0.5;\n                bool _1538;\n                if (!_1531)\n                {\n                    _1538 = _1528.z > 0.5;\n                }\n                else\n                {\n                    _1538 = _1531;\n                }\n                if (_1538)\n                {\n                    int param_44 = _1071 + 2;\n                    float4 _1545 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1549 = fast::normalize(_1545.xyz);\n                    int param_45 = _1071 + 4;\n                    float4 _1554 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1071 + 5;\n                    float4 _1559 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1531)\n                    {\n                        float3 _1567 = -to_light;\n                        float _1574 = _1545.w;\n                        float _1590 = 0.5 / fast::max(dot(_1567, _1549) * (sqrt(fast::max(1.0 - (_1574 * _1574), 0.0)) / fast::max(_1574, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1523.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1567, _1554.xyz) * _1590), 0.5 - (dot(_1567, _1559.xyz) * _1590));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1528.z > 0.5)\n                    {\n                        float2 param_49 = _1528.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1549;\n                        float3 param_52 = _1554.xyz;\n                        float3 param_53 = _1559.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11651 = _1084.xyz * atten;\n    if (_1075)\n    {\n        _11651 *= fa_light_tint;\n    }\n    int _1658;\n    if (_1100)\n    {\n        _1658 = 0;\n    }\n    else\n    {\n        _1658 = ((_1087 > 1.5) && (_1087 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11651, atten, 1.0, dist, _1658 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5019 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5022 = _5019.w > 0.5;\n    bool _5032;\n    if (_5022)\n    {\n        _5032 = abs(d - _5019.x) <= tol;\n    }\n    else\n    {\n        _5032 = _5022;\n    }\n    if (_5032)\n    {\n        best = fast::min(best, mod(floor(_5019.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2414)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3249 = int(face.y + 0.5);\n    int _3260 = 32 >> _3249;\n    int _3263 = 32 >> ((want < _3249) ? _3249 : want);\n    int n = _3263;\n    float2 _3275 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3287 = int2(fast::clamp(floor(_3275 * float(_3263)), float2(0.0), float2(float(_3263 - 1))));\n    int2 page = _3287;\n    int _3305 = (((((_3260 * _3260) - (_3263 * _3263)) * 4) / 3) + (_3287.y * _3263)) + _3287.x;\n    int param = int(face.x + 0.5) + (_3305 >> 2);\n    float4 _3315 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3318 = _3305 & 3;\n    float _3322;\n    if (_3318 == 0)\n    {\n        _3322 = _3315.x;\n    }\n    else\n    {\n        float _3330;\n        if (_3318 == 1)\n        {\n            _3330 = _3315.y;\n        }\n        else\n        {\n            float _3338;\n            if (_3318 == 2)\n            {\n                _3338 = _3315.z;\n            }\n            else\n            {\n                _3338 = _3315.w;\n            }\n            _3330 = _3338;\n        }\n        _3322 = _3330;\n    }\n    if (_3322 < 0.5)\n    {\n        return -1;\n    }\n    int _3357 = int(_3322 + 0.5);\n    int _3361 = (_3357 >> 14) & 15;\n    int _3363 = 32 >> _3361;\n    n = _3363;\n    float _3366 = float(_3363);\n    page = int2(fast::clamp(floor(_3275 * _3366), float2(0.0), float2(float(_3363 - 1))));\n    int _3378 = (_3357 & 16383) - 1;\n    int _3383 = int(_2414.fa_vsm_az.w + 0.5);\n    float _3394 = ((2.0 * face.z) * q.z) / (_3366 * 128.0);\n    float _3399;\n    if (biases.y > 0.0)\n    {\n        _3399 = biases.y;\n    }\n    else\n    {\n        _3399 = 1.5 * _3394;\n    }\n    float3 _3413 = q + (dq * _3399);\n    float _3421 = _3413.z;\n    int _3441 = _3378 / _3383;\n    float2 _3451 = float2(float(_3378 - (_3441 * _3383)), float(_3441)) * 136.0;\n    uv = ((_3451 + float2(4.0)) + fast::clamp(((((_3413.xy / float2((2.0 * face.z) * fast::max(_3421, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2414.fa_vsm_atlas.xy;\n    rect = float4((_3451 + float2(0.5)) / _2414.fa_vsm_atlas.xy, (_3451 + float2(135.5)) / _2414.fa_vsm_atlas.xy);\n    float _3481;\n    if (biases.x > 0.0)\n    {\n        _3481 = biases.x;\n    }\n    else\n    {\n        _3481 = 1.5 * _3394;\n    }\n    z = float4(_3421 - (_3481 * (1.0 + (0.5 * biases.z))), _3394, (_3394 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3357 >> 18);\n    return _3361;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2461 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2465;\n    if (conv.x < 0.5)\n    {\n        _2465 = _2461;\n    }\n    else\n    {\n        _2465 = (conv.y * conv.z) / (conv.z - (_2461 * (conv.z - conv.y)));\n    }\n    return _2465;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _727, thread float4& gl_FragCoord)\n{\n    float _2363;\n    if (gl_FragCoord.x >= _727.fa_stereo_px.x)\n    {\n        _2363 = _727.fa_stereo_px.x;\n    }\n    else\n    {\n        _2363 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2363, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _727, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2414, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2511 = fa_shadow_noise(_727, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2517 = float2(cos(_2511), sin(_2511));\n    float2 dir = _2517;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2526;\n        if (k < 0.0)\n        {\n            _2526 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2526 = k;\n        }\n        float _2549 = fast::clamp((_2526 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2567 = sqrt((float(i) + 0.5) * 0.0625) * _2549;\n            float2 param_3 = uv + (dir * (_2414.fa_shadow_bias.zw * _2567));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2581 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2581 < (zr - (_2567 * plane)))\n            {\n                sum += _2581;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2609 = sum / cnt;\n        float _2619;\n        if (k < 0.0)\n        {\n            _2619 = (-k) / fast::max(_2609, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2619 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2609, 0.0) * unit) * _2619) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2517;\n    }\n    float lit = 0.0;\n    int _2653 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2653; i_1++)\n    {\n        float _2672 = sqrt((float(i_1) + 0.5) / float(_2653)) * radius;\n        float2 param_7 = uv + (dir * (_2414.fa_shadow_bias.zw * _2672));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2672 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2653);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2414, texture2d<float> fa_shadow_tex)\n{\n    bool _3515 = _727.fa_pbr.z < 0.5;\n    bool _3522;\n    if (!_3515)\n    {\n        _3522 = _2414.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3522 = _3515;\n    }\n    if (_3522)\n    {\n        return 1.0;\n    }\n    int param = (int(_2414.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3535 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3536 = _3535.x;\n    if (_3536 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3545 = int(_3536 + 0.5);\n    int param_1 = _3545;\n    float4 _3549 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3545 + 1;\n    float4 _3554 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3557 = _3549.y;\n    if (_3557 > 0.0)\n    {\n        float _3574 = 1.0 - smoothstep(0.75 * _3557, _3557, length(world - _2414.fa_shadow_eye.xyz));\n        fade = _3574;\n        if (_3574 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3582 = _3549.x;\n    bool _3583 = _3582 > 2.5;\n    int face = 0;\n    bool _3587 = _3582 > 3.5;\n    bool _3599;\n    if (!_3587)\n    {\n        bool _3592 = !_3583;\n        bool _3598;\n        if (_3592)\n        {\n            _3598 = _3582 > 1.5;\n        }\n        else\n        {\n            _3598 = _3592;\n        }\n        _3599 = _3598;\n    }\n    else\n    {\n        _3599 = _3587;\n    }\n    if (_3599)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3613 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3619 = sqrt(1.0 - (_3613 * _3613));\n    int _3624 = int(_3549.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3583)\n    {\n        int param_4 = _3545 + 2;\n        float4 _3643 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3545 + 3) + face;\n        float4 _3650 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3650.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3661 = world - lpos;\n        float3 axis;\n        if (_3587)\n        {\n            int param_6 = face;\n            float3 param_7 = _3661;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3619;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3545 + 4;\n            float3 _3691 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3545 + 5;\n            float3 _3697 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3545 + 6;\n            float3 _3703 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3661, _3691), dot(_3661, _3697), dot(_3661, _3703));\n            float3 _3723 = float3(dot(n, _3691), dot(n, _3697), dot(n, _3703));\n            axis = _3723;\n            dq = _3723 * _3619;\n        }\n        planes = _3643.xy;\n        bool _3733 = q.z < _3643.x;\n        bool _3742;\n        if (!_3733)\n        {\n            _3742 = q.z > planes.y;\n        }\n        else\n        {\n            _3742 = _3733;\n        }\n        bool _3755;\n        if (!_3742)\n        {\n            _3755 = abs(q.x) > (_3643.w * q.z);\n        }\n        else\n        {\n            _3755 = _3742;\n        }\n        bool _3768;\n        if (!_3755)\n        {\n            _3768 = abs(q.y) > (_3643.w * q.z);\n        }\n        else\n        {\n            _3768 = _3755;\n        }\n        if (_3768)\n        {\n            return 1.0;\n        }\n        float _3775 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3554.xy, fast::min(sqrt(1.0 - (_3775 * _3775)) / fast::max(abs(dot(n, _3661)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3650.xy, _3643.w, 0.0);\n        int _3848 = clamp(int(floor(log2(fast::max(fast::max((_2414.fa_vsm_sel.x * dot(world - _2414.fa_shadow_eye.xyz, _2414.fa_shadow_fwd.xyz)) + _2414.fa_vsm_sel.y, 0.0) / fast::max(_3643.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3554.z)), int(_3650.z + 0.5), 5);\n        own = _3848;\n        bool _3853 = (_3624 == 2) && (_3848 < 5);\n        wide = _3853;\n        tries = _3853 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3862 = (_3545 + 2) + (face * 6);\n        int param_15 = _3862;\n        int param_16 = _3862 + 1;\n        int param_17 = _3862 + 3;\n        float4 _3876 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3862 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3862 + 5;\n        float4 _3885 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3897 = _3885.x * fast::max(dot(_3876, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3914 = fast::clamp(dot(n, _3876.xyz), -1.0, 1.0);\n        float _3933 = fast::min(sqrt(1.0 - (_3914 * _3914)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3876, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3936 = _3554.y;\n        float _3938;\n        if (_3936 > 0.0)\n        {\n            _3938 = _3936;\n        }\n        else\n        {\n            _3938 = 1.5 * _3897;\n        }\n        float4 _3958 = float4(world + (n * (_3938 * _3619)), 1.0);\n        float _3962 = dot(_3876, _3958);\n        if (_3962 < _3885.y)\n        {\n            return 1.0;\n        }\n        float2 _3979 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3958), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3958)) / float2(_3962);\n        uv = _3979;\n        bool _3984 = _3979.x < rect.x;\n        bool _3993;\n        if (!_3984)\n        {\n            _3993 = uv.x > rect.z;\n        }\n        else\n        {\n            _3993 = _3984;\n        }\n        bool _4002;\n        if (!_3993)\n        {\n            _4002 = uv.y < rect.y;\n        }\n        else\n        {\n            _4002 = _3993;\n        }\n        bool _4011;\n        if (!_4002)\n        {\n            _4011 = uv.y > rect.w;\n        }\n        else\n        {\n            _4011 = _4002;\n        }\n        if (_4011)\n        {\n            return 1.0;\n        }\n        float _4017 = _3554.x;\n        float _4019;\n        if (_4017 > 0.0)\n        {\n            _4019 = _4017;\n        }\n        else\n        {\n            _4019 = 1.5 * _3897;\n        }\n        z = float4(_3962 - (_4019 * (1.0 + (0.5 * _3933))), _3897, (_3897 * fast::min(_3933, 3.0)) * 0.5, 0.0);\n        planes = _3885.yz;\n    }\n    float s = -1.0;\n    int _4059;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4091;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3583)\n        {\n            if (wide)\n            {\n                _4059 = min((own + 2), 5);\n            }\n            else\n            {\n                _4059 = own;\n            }\n            int param_20 = _4059;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4080 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2414);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4080;\n            if (_4080 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4091 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4091 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3624;\n        float param_37 = _3549.w;\n        float param_38 = _4091;\n        float _4134 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _727, fa_shadow_smp, gl_FragCoord, _2414, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4134 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4134;\n        if (_3583)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4154;\n    if (s < 0.0)\n    {\n        _4154 = 1.0;\n    }\n    else\n    {\n        _4154 = mix(1.0, s, fade);\n    }\n    return _4154;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2414, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5052 = _727.fa_ct_b.w > 0.5;\n    bool _5058;\n    if (_5052)\n    {\n        _5058 = _727.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5058 = _5052;\n    }\n    bool _5064;\n    if (_5058)\n    {\n        _5064 = _2414.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5064 = _5058;\n    }\n    if (_5064)\n    {\n        int param = (int(_2414.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5076 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5077 = _5076.z;\n        if (_5077 > 0.5)\n        {\n            traced = true;\n            float _5090 = dot(_727.fa_ct_fwd.xyz, world) + _727.fa_ct_fwd.w;\n            float _5096 = ((0.00200000009499490261077880859375 * _5090) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5102 = float4(world, 1.0);\n            float _5107 = dot(_727.fa_ct_vpw, _5102);\n            if (_5107 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5124 = float2(dot(_727.fa_ct_vpx, _5102), dot(_727.fa_ct_vpy, _5102)) / float2(_5107);\n                float _5129 = (_5124.x * 0.5) + 0.5;\n                float _5133;\n                if (_727.fa_ct_a.y > 0.5)\n                {\n                    _5133 = (_5124.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5133 = 0.5 - (_5124.y * 0.5);\n                }\n                bool _5149 = _5129 >= 0.0;\n                bool _5155;\n                if (_5149)\n                {\n                    _5155 = _5129 < 1.0;\n                }\n                else\n                {\n                    _5155 = _5149;\n                }\n                bool _5161;\n                if (_5155)\n                {\n                    _5161 = _5133 >= 0.0;\n                }\n                else\n                {\n                    _5161 = _5155;\n                }\n                bool _5167;\n                if (_5161)\n                {\n                    _5167 = _5133 < 1.0;\n                }\n                else\n                {\n                    _5167 = _5161;\n                }\n                if (_5167)\n                {\n                    int2 _5174 = int2(_727.fa_ct_a.zw);\n                    int2 _5185 = clamp(int2(float2(_5129, _5133) * _727.fa_ct_a.zw), int2(0), _5174 - int2(1));\n                    float _5189;\n                    if (_5077 < 1.5)\n                    {\n                        _5189 = 1.0;\n                    }\n                    else\n                    {\n                        _5189 = (_5077 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5204 = fa_screen_tex.read(uint2(_5185), 0);\n                    bool _5207 = _5204.w > 0.5;\n                    bool _5217;\n                    if (_5207)\n                    {\n                        _5217 = abs(_5090 - _5204.x) <= _5096;\n                    }\n                    else\n                    {\n                        _5217 = _5207;\n                    }\n                    if (_5217)\n                    {\n                        best = mod(floor(_5204.z / _5189), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5185 + int2(-1);\n                        int2 param_2 = _5174;\n                        float param_3 = _5090;\n                        float param_4 = _5096;\n                        float param_5 = _5189;\n                        float param_6 = best;\n                        float _5242 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5242;\n                        int2 param_7 = _5185 + int2(0, -1);\n                        int2 param_8 = _5174;\n                        float param_9 = _5090;\n                        float param_10 = _5096;\n                        float param_11 = _5189;\n                        float param_12 = _5242;\n                        float _5257 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5257;\n                        int2 param_13 = _5185 + int2(1, -1);\n                        int2 param_14 = _5174;\n                        float param_15 = _5090;\n                        float param_16 = _5096;\n                        float param_17 = _5189;\n                        float param_18 = _5257;\n                        float _5272 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5272;\n                        int2 param_19 = _5185 + int2(-1, 0);\n                        int2 param_20 = _5174;\n                        float param_21 = _5090;\n                        float param_22 = _5096;\n                        float param_23 = _5189;\n                        float param_24 = _5272;\n                        float _5287 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5287;\n                        int2 param_25 = _5185 + int2(1, 0);\n                        int2 param_26 = _5174;\n                        float param_27 = _5090;\n                        float param_28 = _5096;\n                        float param_29 = _5189;\n                        float param_30 = _5287;\n                        float _5302 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5302;\n                        int2 param_31 = _5185 + int2(-1, 1);\n                        int2 param_32 = _5174;\n                        float param_33 = _5090;\n                        float param_34 = _5096;\n                        float param_35 = _5189;\n                        float param_36 = _5302;\n                        float _5317 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5317;\n                        int2 param_37 = _5185 + int2(0, 1);\n                        int2 param_38 = _5174;\n                        float param_39 = _5090;\n                        float param_40 = _5096;\n                        float param_41 = _5189;\n                        float param_42 = _5317;\n                        float _5332 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5332;\n                        int2 param_43 = _5185 + int2(1);\n                        int2 param_44 = _5174;\n                        float param_45 = _5090;\n                        float param_46 = _5096;\n                        float param_47 = _5189;\n                        float param_48 = _5332;\n                        float _5347 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5347;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5350 = !traced;\n    bool _5357;\n    if (!_5350)\n    {\n        _5357 = _727.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5357 = _5350;\n    }\n    if (_5357)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5370 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _727, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2414, fa_shadow_tex);\n        m = _5370;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2414)\n{\n    float _2402;\n    if (i == 0)\n    {\n        _2402 = _2414.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2420;\n        if (i == 1)\n        {\n            _2420 = _2414.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2428;\n            if (i == 2)\n            {\n                _2428 = _2414.fa_shadow_split.z;\n            }\n            else\n            {\n                _2428 = _2414.fa_shadow_split.w;\n            }\n            _2420 = _2428;\n        }\n        _2402 = _2420;\n    }\n    return _2402;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2414)\n{\n    float _2718 = fast::max(_2414.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2723 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2729 = sqrt(1.0 - (_2723 * _2723));\n    float _2737 = fast::min(_2729 / fast::max(_2723, 0.20000000298023223876953125), 4.0);\n    float _2742;\n    if (_2414.fa_shadow_bias.y > 0.0)\n    {\n        _2742 = _2414.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2742 = 1.5 * _2414.fa_shadow_info[ci].x;\n    }\n    float4 _2767 = _2414.fa_shadow_mat[ci] * float4(world + (n * (_2742 * _2729)), 1.0);\n    rect = _2414.fa_shadow_rect[ci];\n    uv = _2767.xy;\n    z = float4(0.0);\n    float _2775 = _2767.x;\n    bool _2778 = _2775 < rect.x;\n    bool _2787;\n    if (!_2778)\n    {\n        _2787 = _2775 > rect.z;\n    }\n    else\n    {\n        _2787 = _2778;\n    }\n    bool _2796;\n    if (!_2787)\n    {\n        _2796 = _2767.y < rect.y;\n    }\n    else\n    {\n        _2796 = _2787;\n    }\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2767.y > rect.w;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2812;\n    if (!_2805)\n    {\n        _2812 = _2767.z > 1.0;\n    }\n    else\n    {\n        _2812 = _2805;\n    }\n    if (_2812)\n    {\n        return false;\n    }\n    float _2821;\n    if (_2414.fa_shadow_bias.x > 0.0)\n    {\n        _2821 = _2414.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2821 = 1.5 * _2414.fa_shadow_info[ci].x;\n    }\n    z = float4(_2767.z - ((_2821 * (1.0 + (0.5 * _2737))) / _2718), _2414.fa_shadow_info[ci].x, _2718, ((_2414.fa_shadow_info[ci].x * fast::min(_2737, 3.0)) * 0.5) / _2718);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2414)\n{\n    int param = (int(_2414.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2414)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2871 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2414);\n    int _2874 = entry & 3;\n    float _2877;\n    if (_2874 == 0)\n    {\n        _2877 = _2871.x;\n    }\n    else\n    {\n        float _2885;\n        if (_2874 == 1)\n        {\n            _2885 = _2871.y;\n        }\n        else\n        {\n            float _2893;\n            if (_2874 == 2)\n            {\n                _2893 = _2871.z;\n            }\n            else\n            {\n                _2893 = _2871.w;\n            }\n            _2885 = _2893;\n        }\n        _2877 = _2885;\n    }\n    return _2877;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2414)\n{\n    float _2920 = 0.125 * exp2(float(level0));\n    float _2926 = exp2(float(got - level0));\n    float _2949 = _2920 * _2926;\n    return float4(_2414.fa_vsm_win[got].xy + (floor((page + floor(((_2414.fa_vsm_win[level0].xy - _2414.fa_vsm_win[got].xy) / float2(_2920)) + float2(0.5))) / float2(_2926)) * _2949), _2949, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2414)\n{\n    float _2968 = 0.125 * exp2(float(level0));\n    float2 _2977 = floor((at - _2414.fa_vsm_win[level0].xy) / float2(_2968));\n    float _2979 = _2977.x;\n    bool _2980 = _2979 < 0.0;\n    bool _2987;\n    if (!_2980)\n    {\n        _2987 = _2977.y < 0.0;\n    }\n    else\n    {\n        _2987 = _2980;\n    }\n    bool _2994;\n    if (!_2987)\n    {\n        _2994 = _2979 >= 64.0;\n    }\n    else\n    {\n        _2994 = _2987;\n    }\n    bool _3001;\n    if (!_2994)\n    {\n        _3001 = _2977.y >= 64.0;\n    }\n    else\n    {\n        _3001 = _2994;\n    }\n    if (_3001)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3017 = (int2(_2414.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2977)) & int2(63);\n    int param = level0;\n    int param_1 = (_3017.y * 64) + _3017.x;\n    float _3029 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2414);\n    if (_3029 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3041 = (int(_3029 + 0.5) >> 14) & 15;\n    if (_3041 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3041;\n        float2 param_4 = _2977;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2414).xyz, _3029);\n    }\n    return float4(_2414.fa_vsm_win[level0].xy + (_2977 * _2968), _2968, _3029);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2414)\n{\n    int _3078 = int(found.w + 0.5);\n    int _3086 = (_3078 & 16383) - 1;\n    int _3092 = int(_2414.fa_vsm_az.w + 0.5);\n    float _3096 = found.z * 0.0078125;\n    float _3101;\n    if (_2414.fa_shadow_bias.y > 0.0)\n    {\n        _3101 = _2414.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3101 = found.z * 0.01171875;\n    }\n    float _3114 = _3101 * b.z;\n    int _3140 = _3086 / _3092;\n    float2 _3151 = float2(float(_3086 - (_3140 * _3092)), float(_3140)) * 136.0;\n    uv = ((_3151 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3114)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2414.fa_vsm_atlas.xy;\n    rect = float4((_3151 + float2(0.5)) / _2414.fa_vsm_atlas.xy, (_3151 + float2(135.5)) / _2414.fa_vsm_atlas.xy);\n    float _3185 = fast::max(_2414.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3190;\n    if (_2414.fa_shadow_bias.x > 0.0)\n    {\n        _3190 = _2414.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3190 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3114)) - _2414.fa_vsm_ax.w) * _2414.fa_vsm_ay.w, 0.0, 1.0) - ((_3190 * (1.0 + (0.5 * b.w))) / _3185), _3096, _3185, ((_3096 * fast::min(b.w, 3.0)) * 0.5) / _3185);\n    fa_vsm_fresh = float(_3078 >> 18);\n    return (_3078 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2414, texture2d<float> fa_shadow_tex)\n{\n    if (_727.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4174 = int(_2414.fa_shadow_cfg.x + 0.5);\n    if (_4174 < 1)\n    {\n        return 1.0;\n    }\n    bool _4183 = _2414.fa_shadow_lcfg.y > 0.5;\n    float _4193 = dot(world - _2414.fa_shadow_eye.xyz, _2414.fa_shadow_fwd.xyz);\n    float _4196;\n    if (_4183)\n    {\n        _4196 = _2414.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4174 - 1;\n        _4196 = fa_shadow_split_at(param, _2414);\n    }\n    if (_4193 > _4196)\n    {\n        return 1.0;\n    }\n    int _4218 = int(_2414.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4183)\n    {\n        int _4235 = int(_2414.fa_vsm_sel.w + 0.5);\n        float _4250 = log2(fast::max(((_2414.fa_vsm_sel.x * _4193) + _2414.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2414.fa_vsm_sel.z;\n        int _4255 = clamp(int(floor(_4250)), 0, _4235);\n        own = _4255;\n        if (((_2414.fa_shadow_cfg.y > 0.0) && (_4250 > 0.0)) && (_4255 < _4235))\n        {\n            t = fast::clamp((fract(_4250) - (1.0 - _2414.fa_shadow_cfg.y)) / _2414.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4280 = (_4218 == 2) && (own < _4235);\n        wide = _4280;\n        int _4282;\n        if (_4280)\n        {\n            _4282 = min((own + 2), _4235);\n        }\n        else\n        {\n            _4282 = own;\n        }\n        m = _4282;\n        end = _4235 + 1;\n        tries = _4235 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4298 = _4174 > 1;\n        bool _4305;\n        if (_4298)\n        {\n            _4305 = _4193 > _2414.fa_shadow_split.x;\n        }\n        else\n        {\n            _4305 = _4298;\n        }\n        if (_4305)\n        {\n            m = 1;\n        }\n        bool _4309 = _4174 > 2;\n        bool _4316;\n        if (_4309)\n        {\n            _4316 = _4193 > _2414.fa_shadow_split.y;\n        }\n        else\n        {\n            _4316 = _4309;\n        }\n        if (_4316)\n        {\n            m = 2;\n        }\n        bool _4320 = _4174 > 3;\n        bool _4327;\n        if (_4320)\n        {\n            _4327 = _4193 > _2414.fa_shadow_split.z;\n        }\n        else\n        {\n            _4327 = _4320;\n        }\n        if (_4327)\n        {\n            m = 3;\n        }\n        int _4331 = min(_4174, 4);\n        end = _4331;\n        tries = _4331;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4183)\n    {\n        pa = float4(dot(world, _2414.fa_vsm_ax.xyz), dot(world, _2414.fa_vsm_ay.xyz), dot(n, _2414.fa_vsm_ax.xyz), dot(n, _2414.fa_vsm_ay.xyz));\n        float _4367 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4373 = sqrt(1.0 - (_4367 * _4367));\n        pb = float4(dot(world, _2414.fa_vsm_az.xyz), dot(n, _2414.fa_vsm_az.xyz), _4373, fast::min(_4373 / fast::max(_4367, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4466;\n    int _4537;\n    float _4565;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4183)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4420 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2414);\n            float _4422 = _4420.w;\n            bool _4423 = _4422 >= 0.0;\n            has = _4423;\n            none = (_4422 > (-1.5)) && (!_4423);\n            if (_4423)\n            {\n                float4 param_3 = _4420;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4443 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2414);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4443;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4459 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2414);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4459;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4466 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4466 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4218;\n            float param_25 = _2414.fa_shadow_cfg.w;\n            float param_26 = _4466;\n            float _4508 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _727, fa_shadow_smp, gl_FragCoord, _2414, fa_shadow_tex);\n            v = _4508;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4537 = end;\n            }\n            else\n            {\n                _4537 = m + 1;\n            }\n            m = _4537;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4183)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2414.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4565 = fa_shadow_split_at(param_27, _2414);\n                }\n                else\n                {\n                    _4565 = _2414.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4584 = _2414.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2414) - _4565, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4193 - (fa_shadow_split_at(param_29, _2414) - _4584)) / _4584, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4183)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4183)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4633 = fast::max(_2414.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2414.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4193 - (_2414.fa_shadow_split.x - _4633)) / _4633, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4654;\n        if ((found + 1) < _4174)\n        {\n            _4654 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4654 = 1.0;\n        }\n        s = mix(s, _4654, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2414, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4826 = _727.fa_ct_b.y > 0.5;\n    bool _4832;\n    if (_4826)\n    {\n        _4832 = _727.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4832 = _4826;\n    }\n    if (_4832)\n    {\n        float _4846 = dot(_727.fa_ct_fwd.xyz, fa_world_pos) + _727.fa_ct_fwd.w;\n        float4 _4854 = float4(fa_world_pos, 1.0);\n        float _4860 = dot(_727.fa_ct_vpw, _4854);\n        if (_4860 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4879 = float2(dot(_727.fa_ct_vpx, _4854), dot(_727.fa_ct_vpy, _4854)) / float2(_4860);\n            float _4884 = (_4879.x * 0.5) + 0.5;\n            float _4888;\n            if (_727.fa_ct_a.y > 0.5)\n            {\n                _4888 = (_4879.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4888 = 0.5 - (_4879.y * 0.5);\n            }\n            bool _4904 = _4884 >= 0.0;\n            bool _4910;\n            if (_4904)\n            {\n                _4910 = _4884 < 1.0;\n            }\n            else\n            {\n                _4910 = _4904;\n            }\n            bool _4916;\n            if (_4910)\n            {\n                _4916 = _4888 >= 0.0;\n            }\n            else\n            {\n                _4916 = _4910;\n            }\n            bool _4922;\n            if (_4916)\n            {\n                _4922 = _4888 < 1.0;\n            }\n            else\n            {\n                _4922 = _4916;\n            }\n            if (_4922)\n            {\n                float4 _4947 = fa_screen_tex.read(uint2(clamp(int2(float2(_4884, _4888) * _727.fa_ct_a.zw), int2(0), int2(_727.fa_ct_a.zw) - int2(1))), 0);\n                bool _4950 = _4947.w > 0.5;\n                bool _4966;\n                if (_4950)\n                {\n                    _4966 = abs(_4846 - _4947.x) <= (((0.00200000009499490261077880859375 * _4846) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4966 = _4950;\n                }\n                if (_4966)\n                {\n                    rt_hit = true;\n                    rt_vis = _4947.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4973 = !rt_hit;\n    bool _4980;\n    if (!_4973)\n    {\n        _4980 = _727.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4980 = _4973;\n    }\n    if (_4980)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4989 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _727, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2414, fa_shadow_tex);\n        sun = _4989;\n    }\n    if (rt_hit)\n    {\n        float _4996;\n        if (_727.fa_ct_b.z > 0.5)\n        {\n            _4996 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _4996 = rt_vis;\n        }\n        return _4996;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2414, texture2d<float> fa_screen_tex)\n{\n    bool _7069 = _727.fa_ct_a.x < 0.5;\n    bool _7076;\n    if (!_7069)\n    {\n        _7076 = _2414.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7076 = _7069;\n    }\n    if (_7076)\n    {\n        return 1.0;\n    }\n    int param = (int(_2414.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7089 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7090 = _7089.y;\n    float len = _7090;\n    if (_7090 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7100 = _727.fa_stereo_px.x > 0.0;\n    bool _7108;\n    if (_7100)\n    {\n        _7108 = gl_FragCoord.x >= _727.fa_stereo_px.x;\n    }\n    else\n    {\n        _7108 = _7100;\n    }\n    float4 _7109;\n    if (_7108)\n    {\n        _7109 = _727.fa_camera_pos_r;\n    }\n    else\n    {\n        _7109 = _727.fa_camera_pos;\n    }\n    float _7120 = length(world - _7109.xyz);\n    float _7129 = 1.0 - smoothstep(0.5 * _727.fa_ct_b.x, _727.fa_ct_b.x, _7120);\n    if (_7129 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7135 = len;\n    float _7138 = fast::min(_7135, 0.89999997615814208984375 * dist);\n    len = _7138;\n    float _7143 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7120);\n    float _7148 = _7143 + (0.5 * _7138);\n    float3 _7154 = world + (gn * _7143);\n    float _7156 = fa_shadow_noise(_727, gl_FragCoord);\n    float occ = 0.0;\n    float _7217;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7171 = (float(k) + _7156) * 0.083333335816860198974609375;\n        float3 _7179 = _7154 + (l * (_7171 * len));\n        float4 _7185 = float4(_7179, 1.0);\n        float _7190 = dot(_727.fa_ct_vpw, _7185);\n        if (_7190 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7208 = float2(dot(_727.fa_ct_vpx, _7185), dot(_727.fa_ct_vpy, _7185)) / float2(_7190);\n        float _7212 = _7208.x * 0.5;\n        float _7213 = _7212 + 0.5;\n        if (_727.fa_ct_a.y > 0.5)\n        {\n            _7217 = (_7208.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7217 = 0.5 - (_7208.y * 0.5);\n        }\n        bool _7233 = _7213 < 0.0;\n        bool _7240;\n        if (!_7233)\n        {\n            _7240 = _7213 >= 1.0;\n        }\n        else\n        {\n            _7240 = _7233;\n        }\n        bool _7247;\n        if (!_7240)\n        {\n            _7247 = _7217 < 0.0;\n        }\n        else\n        {\n            _7247 = _7240;\n        }\n        bool _7254;\n        if (!_7247)\n        {\n            _7254 = _7217 >= 1.0;\n        }\n        else\n        {\n            _7254 = _7247;\n        }\n        if (_7254)\n        {\n            break;\n        }\n        float4 _7278 = fa_screen_tex.read(uint2(clamp(int2(float2(_7213, _7217) * _727.fa_ct_a.zw), int2(0), int2(_727.fa_ct_a.zw) - int2(1))), 0);\n        if (_7278.w < 0.5)\n        {\n            continue;\n        }\n        float _7296 = (dot(_727.fa_ct_fwd.xyz, _7179) + _727.fa_ct_fwd.w) - _7278.x;\n        if ((_7296 > _7143) && (_7296 < _7148))\n        {\n            occ = fast::max(occ, (1.0 - (_7171 * _7171)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7213, 0.5 - _7212), fast::min(_7217, 1.0 - _7217))));\n        }\n    }\n    return 1.0 - (occ * _7129);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _727, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2414, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _7428 = fa_baked_keep(param, fa_pv_cover, _727, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_7428 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _727, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7454 = fa_light_sample_n(param_2, param_3, param_4, _727, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _11819 = _7454.color;\n    float _11820 = _7454.attenuation;\n    float _11821 = _7454.shadow;\n    bool _7458 = shadow_always || fa_light_is_area;\n    bool _7465;\n    if (!_7458)\n    {\n        _7465 = _2414.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _7465 = _7458;\n    }\n    bool _7474;\n    if (!_7465)\n    {\n        _7474 = dot(seen, _7454.direction) > 0.0;\n    }\n    else\n    {\n        _7474 = _7465;\n    }\n    bool _7483;\n    if (!_7474)\n    {\n        _7483 = dot(coat, _7454.direction) > 0.0;\n    }\n    else\n    {\n        _7483 = _7474;\n    }\n    bool _7490;\n    if (_7483)\n    {\n        _7490 = _7454.type == 0;\n    }\n    else\n    {\n        _7490 = _7483;\n    }\n    if (_7490 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7454.direction;\n        float _7501 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _727, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2414, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _11821 = _7501;\n        _11819 *= _7501;\n    }\n    else\n    {\n        bool _7516;\n        if (_7483)\n        {\n            _7516 = _7454.type != 0;\n        }\n        else\n        {\n            _7516 = _7483;\n        }\n        bool _7522;\n        if (_7516)\n        {\n            _7522 = _11820 > 0.0;\n        }\n        else\n        {\n            _7522 = _7516;\n        }\n        if (_7522)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _727);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7454.direction;\n            float _7541 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _727, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2414, fa_shadow_tex, fa_screen_tex);\n            _11821 = _7541;\n            _11819 *= _7541;\n        }\n    }\n    bool _7555;\n    if (_7483)\n    {\n        _7555 = _727.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _7555 = _7483;\n    }\n    bool _7561;\n    if (_7555)\n    {\n        _7561 = _11820 > 0.0;\n    }\n    else\n    {\n        _7561 = _7555;\n    }\n    if (_7561)\n    {\n        float _7568;\n        if (_7454.type == 0)\n        {\n            _7568 = 1000000000.0;\n        }\n        else\n        {\n            _7568 = _7454._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7454.direction;\n        float param_18 = _7568;\n        float _7586 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _727, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2414, fa_screen_tex);\n        _11821 *= _7586;\n        _11819 *= _7586;\n    }\n    float _7599 = _11820;\n    float _7600 = _7599 * _7428;\n    _11820 = _7600;\n    float3 _7604 = _11819;\n    float3 _7605 = _7604 * _7428;\n    _11819 = _7605;\n    return LightSample{ _7454.direction, _7605, _7600, _11821, _7454._distance, _7454.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2414)\n{\n    if (_2414.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2414.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4698 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4701;\n            if (_4698 == 0)\n            {\n                _4701 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4709;\n                if (_4698 == 1)\n                {\n                    _4709 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4717;\n                    if (_4698 == 2)\n                    {\n                        _4717 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4725;\n                        if (_4698 == 3)\n                        {\n                            _4725 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4725 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4698 == 4));\n                        }\n                        _4717 = _4725;\n                    }\n                    _4709 = _4717;\n                }\n                _4701 = _4709;\n            }\n            paint = mix(_4701, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4757 = int(_2414.fa_shadow_cfg.x + 0.5);\n    float _4767 = dot(world - _2414.fa_shadow_eye.xyz, _2414.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4770 = _4757 > 0;\n    bool _4779;\n    if (_4770)\n    {\n        int param = _4757 - 1;\n        _4779 = _4767 <= fa_shadow_split_at(param, _2414);\n    }\n    else\n    {\n        _4779 = _4770;\n    }\n    if (_4779)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4783 = _4757 > 1;\n        bool _4790;\n        if (_4783)\n        {\n            _4790 = _4767 > _2414.fa_shadow_split.x;\n        }\n        else\n        {\n            _4790 = _4783;\n        }\n        if (_4790)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4794 = _4757 > 2;\n        bool _4801;\n        if (_4794)\n        {\n            _4801 = _4767 > _2414.fa_shadow_split.y;\n        }\n        else\n        {\n            _4801 = _4794;\n        }\n        if (_4801)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4805 = _4757 > 3;\n        bool _4812;\n        if (_4805)\n        {\n            _4812 = _4767 > _2414.fa_shadow_split.z;\n        }\n        else\n        {\n            _4812 = _4805;\n        }\n        if (_4812)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _727)\n{\n    if (_727.fa_gi_px.w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10624 = int(fa_pv_info.x + 0.5);\n    float3 _10628;\n    if (_10624 == 0)\n    {\n        _10628 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _10635;\n        if (_10624 == 1)\n        {\n            _10635 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _10635 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_10624 == 2));\n        }\n        _10628 = _10635;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10628 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _7687 = int2(frag) & int2(3);\n    int _7690 = _7687.x;\n    int _7693 = _7687.y;\n    int _7694 = _7693 & 1;\n    int _7707 = _7693 >> 1;\n    return (float((4 * ((2 * ((_7690 & 1) ^ _7694)) + _7694)) + ((2 * ((_7690 >> 1) ^ _7707)) + _7707)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _727, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _7730 = _727.fa_retro.z > 0.5;\n    if (_7730)\n    {\n        float3 param = c;\n        float3 _7735 = fa_linear_to_srgb(param);\n        c = _7735;\n    }\n    float _7740 = exp2(_727.fa_retro.x) - 1.0;\n    float _7745;\n    if (_727.fa_retro.y > 0.5)\n    {\n        float _7755;\n        if (gl_FragCoord.x >= _727.fa_stereo_px.x)\n        {\n            _7755 = _727.fa_stereo_px.x;\n        }\n        else\n        {\n            _7755 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7755, 0.0);\n        _7745 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7745 = 0.5;\n    }\n    c = floor((c * _7740) + float3(_7745)) / float3(_7740);\n    if (_7730)\n    {\n        float3 param_2 = c;\n        float3 _7785 = fa_srgb_to_linear(param_2);\n        c = _7785;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _727 [[buffer(1)]], constant fa_shadows& _2414 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11380 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11380 = -_11380;\n    }\n    float2 param = in.fa_uv;\n    float2 _10877 = fa_retro_uv(param, _727, gl_FragCoord);\n    bool _10884 = _727.fa_stereo_px.x > 0.0;\n    bool _10892;\n    if (_10884)\n    {\n        _10892 = gl_FragCoord.x >= _727.fa_stereo_px.x;\n    }\n    else\n    {\n        _10892 = _10884;\n    }\n    float4 _10893;\n    if (_10892)\n    {\n        _10893 = _727.fa_camera_pos_r;\n    }\n    else\n    {\n        _10893 = _727.fa_camera_pos;\n    }\n    float3 _10905 = fast::normalize(_10893.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _727, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11380, in.fa_world_tangent, _10877, in.fa_vertex_color, _10905, short(gl_FrontFacing) };\n    Surface _10913 = fa_standard_surface(param_2, _727, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11419 = _10913.albedo;\n    float _11420 = _10913.alpha;\n    float3 _11421 = _10913.normal;\n    float _11422 = _10913.metallic;\n    float _11423 = _10913.roughness;\n    float _11424 = _10913.occlusion;\n    float3 _11425 = _10913.emission;\n    float _11426 = _10913.clearcoat;\n    float _11427 = _10913.clearcoat_roughness;\n    float3 _11428 = _10913.sheen_color;\n    float _11429 = _10913.sheen_roughness;\n    float _11430 = _10913.anisotropy;\n    float _11431 = _10913.anisotropy_rotation;\n    float _11432 = _10913.specular;\n    float _11433 = _10913.ior;\n    float3 _11434 = _10913.specular_color;\n    float _11435 = _10913.transmission;\n    float _11436 = _10913.thickness;\n    float3 _11437 = _10913.attenuation_color;\n    float _11438 = _10913.attenuation_distance;\n    float _11439 = _10913.hair;\n    float _11440 = _10913.hair_shift;\n    float _11441 = _10913.hair_secondary_shift;\n    float3 _11442 = _10913.hair_secondary_color;\n    float _11443 = _10913.hair_wrap;\n    float2 _11444 = _10913.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11380, in.fa_world_tangent, _10877, in.fa_vertex_color, _10905, short(gl_FrontFacing) };\n    Surface param_4 = _10913;\n    surface(param_3, param_4);\n    _11419 = param_4.albedo;\n    _11420 = param_4.alpha;\n    _11421 = param_4.normal;\n    _11422 = param_4.metallic;\n    _11423 = param_4.roughness;\n    _11424 = param_4.occlusion;\n    _11425 = param_4.emission;\n    _11426 = param_4.clearcoat;\n    _11427 = param_4.clearcoat_roughness;\n    _11428 = param_4.sheen_color;\n    _11429 = param_4.sheen_roughness;\n    _11430 = param_4.anisotropy;\n    _11431 = param_4.anisotropy_rotation;\n    _11432 = param_4.specular;\n    _11433 = param_4.ior;\n    _11434 = param_4.specular_color;\n    _11435 = param_4.transmission;\n    _11436 = param_4.thickness;\n    _11437 = param_4.attenuation_color;\n    _11438 = param_4.attenuation_distance;\n    _11439 = param_4.hair;\n    _11440 = param_4.hair_shift;\n    _11441 = param_4.hair_secondary_shift;\n    _11442 = param_4.hair_secondary_color;\n    _11443 = param_4.hair_wrap;\n    _11444 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _11380;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _727, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11419 = param_7;\n    _11421 = param_8;\n    if (_727.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436, _11437, _11438, _11439, _11440, _11441, _11442, _11443, _11444 };\n        float3 param_10 = _11380;\n        fa_apply_weather(param_9, param_10, fa_footprint, _727, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11419 = param_9.albedo;\n        _11420 = param_9.alpha;\n        _11421 = param_9.normal;\n        _11422 = param_9.metallic;\n        _11423 = param_9.roughness;\n        _11424 = param_9.occlusion;\n        _11425 = param_9.emission;\n        _11426 = param_9.clearcoat;\n        _11427 = param_9.clearcoat_roughness;\n        _11428 = param_9.sheen_color;\n        _11429 = param_9.sheen_roughness;\n        _11430 = param_9.anisotropy;\n        _11431 = param_9.anisotropy_rotation;\n        _11432 = param_9.specular;\n        _11433 = param_9.ior;\n        _11434 = param_9.specular_color;\n        _11435 = param_9.transmission;\n        _11436 = param_9.thickness;\n        _11437 = param_9.attenuation_color;\n        _11438 = param_9.attenuation_distance;\n        _11439 = param_9.hair;\n        _11440 = param_9.hair_shift;\n        _11441 = param_9.hair_secondary_shift;\n        _11442 = param_9.hair_secondary_color;\n        _11443 = param_9.hair_wrap;\n        _11444 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_727.fa_emissive.w > 0.5)\n    {\n        result = _11419;\n    }\n    else\n    {\n        float3 _10964 = _11421;\n        float3 _10965 = fast::normalize(_10964);\n        bool _10971 = _727.fa_gi_px.z > 0.5;\n        bool _10977;\n        if (_10971)\n        {\n            _10977 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _10977 = _10971;\n        }\n        if (_10977)\n        {\n            float3 param_11 = _10965;\n            float3 param_12 = _10905;\n            fa_pv_apply(param_11, param_12, fa_pv_light, fa_pv_cover, fa_pv_info, _727, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        _11421 = _10965;\n        float3 param_13 = _10965;\n        SurfaceInput param_14 = SurfaceInput{ in.fa_world_pos, _11380, in.fa_world_tangent, _10877, in.fa_vertex_color, _10905, short(gl_FrontFacing) };\n        Surface param_15 = Surface{ _11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436, _11437, _11438, _11439, _11440, _11441, _11442, _11443, _11444 };\n        float3 param_16 = fa_indirect_diffuse(param_13, fa_pv_light, fa_pv_cover, _727, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_14, param_15, param_16, _727, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        int _11000 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11000; ln++)\n        {\n            int param_17 = ln;\n            int _11013 = fa_cl_light(param_17, _727, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_18 = _11013;\n            if (fa_baked_keep(param_18, fa_pv_cover, _727, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _11013;\n            float3 param_20 = in.fa_world_pos;\n            float3 param_21 = _11380;\n            float3 param_22 = _11380;\n            float3 param_23 = _11380;\n            bool param_24 = true;\n            LightSample _11034 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _727, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2414, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_25 = SurfaceInput{ in.fa_world_pos, _11380, in.fa_world_tangent, _10877, in.fa_vertex_color, _10905, short(gl_FrontFacing) };\n            Surface param_26 = Surface{ _11419, _11420, _11421, _11422, _11423, _11424, _11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, _11433, _11434, _11435, _11436, _11437, _11438, _11439, _11440, _11441, _11442, _11443, _11444 };\n            LightSample param_27 = _11034;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    float3 _11049 = result;\n    float3 _11050 = _11049 + _11425;\n    result = _11050;\n    float3 param_28 = _11050;\n    float3 param_29 = in.fa_world_pos;\n    float3 _11056 = fa_shadow_debug(param_28, param_29, fa_vsm_level, fa_vsm_fresh, _2414);\n    result = _11056;\n    float3 param_30 = _11056;\n    result = fa_pv_debug(param_30, fa_pv_cover, fa_pv_info, _727);\n    bool _11062 = _727.fa_fog.w > 0.0;\n    bool _11069;\n    if (!_11062)\n    {\n        _11069 = _727.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _11069 = _11062;\n    }\n    if (_11069)\n    {\n        bool _11085;\n        if (_10884)\n        {\n            _11085 = gl_FragCoord.x >= _727.fa_stereo_px.x;\n        }\n        else\n        {\n            _11085 = _10884;\n        }\n        float4 _11086;\n        if (_11085)\n        {\n            _11086 = _727.fa_camera_pos_r;\n        }\n        else\n        {\n            _11086 = _727.fa_camera_pos;\n        }\n        float3 _11096 = in.fa_world_pos - _11086.xyz;\n        float _11102 = dot(_11096, _727.fa_fog_c.xyz);\n        bool _11106 = _727.fa_fog_c.w > 0.5;\n        float _11107;\n        if (_11106)\n        {\n            _11107 = _11102;\n        }\n        else\n        {\n            _11107 = length(_11096);\n        }\n        float _11119 = _11107 - _727.fa_fog_b.x;\n        if (_11119 > 0.0)\n        {\n            float _11128 = _727.fa_fog.w * _11119;\n            float tau = _11128 * _11128;\n            if (_727.fa_fog_b.y > 0.0)\n            {\n                float _11144;\n                if (_11106)\n                {\n                    _11144 = in.fa_world_pos.y - (_727.fa_fog_c.y * _11102);\n                }\n                else\n                {\n                    bool _11164;\n                    if (_10884)\n                    {\n                        _11164 = gl_FragCoord.x >= _727.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11164 = _10884;\n                    }\n                    float4 _11165;\n                    if (_11164)\n                    {\n                        _11165 = _727.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11165 = _727.fa_camera_pos;\n                    }\n                    _11144 = _11165.y;\n                }\n                float _11184 = mix(_11144, in.fa_world_pos.y, fast::clamp(_727.fa_fog_b.x / _11107, 0.0, 1.0));\n                float _11188 = in.fa_world_pos.y - _11184;\n                float _11193 = _11184 - _727.fa_fog_b.z;\n                float _11198 = in.fa_world_pos.y - _727.fa_fog_b.z;\n                bool _11201 = _11193 <= 0.0;\n                bool _11202 = !_11201;\n                bool _11208;\n                if (_11202)\n                {\n                    _11208 = _727.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11208 = _11201;\n                }\n                float _11209;\n                if (_11208)\n                {\n                    _11209 = _727.fa_fog_b.y;\n                }\n                else\n                {\n                    _11209 = _727.fa_fog_b.y * exp(-fast::min(_727.fa_fog_b.w * _11193, 80.0));\n                }\n                bool _11236;\n                if (_11202)\n                {\n                    _11236 = _727.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11236 = _11201;\n                }\n                float _11237;\n                if (_11236)\n                {\n                    _11237 = _727.fa_fog_b.y * _11193;\n                }\n                else\n                {\n                    _11237 = (_727.fa_fog_b.y * (1.0 - exp(-fast::min(_727.fa_fog_b.w * _11193, 80.0)))) / _727.fa_fog_b.w;\n                }\n                bool _11262 = _11198 <= 0.0;\n                bool _11269;\n                if (!_11262)\n                {\n                    _11269 = _727.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11269 = _11262;\n                }\n                float _11270;\n                if (_11269)\n                {\n                    _11270 = _727.fa_fog_b.y * _11198;\n                }\n                else\n                {\n                    _11270 = (_727.fa_fog_b.y * (1.0 - exp(-fast::min(_727.fa_fog_b.w * _11198, 80.0)))) / _727.fa_fog_b.w;\n                }\n                float _11297;\n                if (abs(_11188) < 0.001000000047497451305389404296875)\n                {\n                    _11297 = _11209;\n                }\n                else\n                {\n                    _11297 = (_11270 - _11237) / _11188;\n                }\n                tau += (_11119 * fast::max(_11297, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_727.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_11107 - _727.fa_retro_b.x) / fast::max(_727.fa_retro_b.y - _727.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _727.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_727.fa_retro.x > 0.0)\n    {\n        float3 param_31 = result;\n        float3 _11367 = fa_retro_depth(param_31, _727, gl_FragCoord);\n        result = _11367;\n    }\n    out.fa_frag_color = float4(result, _11420);\n    return out;\n}\n\n",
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
            "inst_name": "_727",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2414",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _364)\n{\n    int _367 = int(_364.fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    int _377 = fa_morph_header(fa_anim_header, _364);\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _396)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + int(gl_VertexIndex)) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(fast::max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _364, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _93.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _93)\n{\n    bool _130 = _93.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93.fa_retro.x * _93.fa_retro.y, _93.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _93)\n{\n    float2 _178;\n    if (_93.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _93, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _93);\n    float3 _790 = _602.world_pos;\n    fa_world_pos = _790;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = fa_view_proj_eye(_93, gl_InstanceIndex) * float4(_790, 1.0);\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6, _93);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _93);\n    float inside = 1.0;\n    if (_93.fa_stereo.x > 0.5)\n    {\n        float _649 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _803 = clip;\n        inside = _803.w + (_649 * _803.x);\n        _803.x = (0.5 * _803.x) + ((0.5 * _649) * _803.w);\n        clip = _803;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _93 [[buffer(0)]], constant fa_skin& _364 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _364, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _93, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_727",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2414",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_727",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2414",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _401)\n{\n    int _626 = int(_401.fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _636 = fa_morph_header(fa_anim_header, _401);\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _655)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + int(gl_VertexIndex)) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(fast::max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _401)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_401.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _414 = int(_401.fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = as_type<float>(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0))\n        {\n            float4 _547 = float4(total);\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex)\n{\n    bool _116 = _109.fa_stereo.x > 0.5;\n    bool _126;\n    if (_116)\n    {\n        _126 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109.fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109.fa_view_proj;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _109)\n{\n    bool _145 = _109.fa_retro.x > 0.0;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109.fa_retro.x * _109.fa_retro.y, _109.fa_retro.x) * 0.5;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / float2(_169)) * _165) + float2(0.5)) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _109)\n{\n    float2 _193;\n    if (_109.fa_retro.z > 0.5)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _109);\n    float3 _1059 = _861.world_pos;\n    fa_world_pos = _1059;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = fa_view_proj_eye(_109, gl_InstanceIndex) * float4(_1059, 1.0);\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6, _109);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _109);\n    float inside = 1.0;\n    if (_109.fa_stereo.x > 0.5)\n    {\n        float _908 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1084 = clip;\n        inside = _1084.w + (_908 * _1084.x);\n        _1084.x = (0.5 * _1084.x) + ((0.5 * _908) * _1084.w);\n        clip = _1084;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _401 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _401, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _401);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1022;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _109, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_727",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2414",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _203, thread float4& gl_FragCoord)\n{\n    float2 _209;\n    if (_203.fa_retro_b.z > 0.5)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _72;\n    if (bool(i.front_facing))\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = fast::normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = fast::normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (bool(i.front_facing))\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _203, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_203.fa_env_horizon.w));\n    float param = _203.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _262 = fa_tex_fix(param_2, param_3);\n    float4 _1024 = base_t;\n    _1024.x = _262.x;\n    _1024.y = _262.y;\n    _1024.z = _262.z;\n    base_t = _1024;\n    float4 _278 = (_1024 * _203.fa_base_color) * i.vertex_color;\n    float3 _967 = i.world_normal;\n    float2 _990 = float2(0.0);\n    if (_203.fa_maps.z > 0.5)\n    {\n        float param_4 = _203.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_203.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _317 = fa_tex_fix(param_6, param_7);\n        float3 m = (_317 * 2.0) - float3(1.0);\n        bool _325 = _203.fa_layers_f.w > 0.5;\n        bool _332;\n        if (_325)\n        {\n            _332 = _203.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _990 = m.xy;\n        }\n        else\n        {\n            float3 _341 = m;\n            float2 _343 = _341.xy * _203.fa_maps.x;\n            float3 _1032 = _341;\n            _1032.x = _343.x;\n            _1032.y = _343.y;\n            m = _1032;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1032;\n            _967 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_203.fa_env_horizon.w));\n    float param_10 = _203.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _374 = fa_tex_fix(param_12, param_13);\n    float4 _1035 = mrt;\n    _1035.x = _374.x;\n    _1035.y = _374.y;\n    _1035.z = _374.z;\n    mrt = _1035;\n    float4 _406 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_203.fa_env_horizon.w));\n    float param_14 = _203.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = _203.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_203.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _450 = fa_tex_fix(param_20, param_21);\n    float _972 = _203.fa_layers_a.x;\n    float _973 = _203.fa_layers_a.y;\n    float _976 = _203.fa_layers_a.z;\n    float _975 = _203.fa_layers_b.w;\n    float _978 = _203.fa_layers_c.x;\n    if (_203.fa_layers_c.z > 0.5)\n    {\n        if (mod(_203.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _972 *= _418.y;\n            _973 *= _418.z;\n            _975 *= _406.w;\n        }\n        if (_203.fa_layers_c.z > 1.5)\n        {\n            _976 *= mrt.x;\n            _978 *= mrt.w;\n        }\n    }\n    return Surface{ _278.xyz, _278.w, _967, fast::clamp(_203.fa_pbr.x * _374.z, 0.0, 1.0), fast::clamp(_203.fa_pbr.y * _374.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_203.fa_maps.y * (_418.x - 1.0)), _203.fa_emissive.xyz + (_203.fa_model_emissive.xyz * _450), _972, _973, _203.fa_layers_b.xyz, _975, _976, _203.fa_layers_a.w, _978, _203.fa_layers_c.y, _203.fa_layers_d.xyz, _203.fa_tr_a.x, _203.fa_tr_a.y, _203.fa_tr_b.xyz, _203.fa_tr_a.z, _203.fa_layers_e.x, _203.fa_layers_e.y, _203.fa_layers_e.z, _203.fa_layers_f.xyz, _203.fa_layers_e.w, _990 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _203 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _838 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _838 = -_838;\n    }\n    float2 param = in.fa_uv;\n    float2 _620 = fa_retro_uv(param, _203, gl_FragCoord);\n    bool _628 = _203.fa_stereo_px.x > 0.0;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= _203.fa_stereo_px.x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    float4 _637;\n    if (_636)\n    {\n        _637 = _203.fa_camera_pos_r;\n    }\n    else\n    {\n        _637 = _203.fa_camera_pos;\n    }\n    float3 _650 = fast::normalize(_637.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _838, in.fa_world_tangent, _620, in.fa_vertex_color, _650, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _838, in.fa_world_tangent, _620, in.fa_vertex_color, _650, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _203, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _665 = fast::normalize(param_3.normal);\n    float3 _680 = fast::normalize(float3(dot(in.fa_pre_r0, _665), dot(in.fa_pre_r1, _665), dot(in.fa_pre_r2, _665)));\n    float _692 = _680.z;\n    float2 e = _680.xy / float2((abs(_680.x) + abs(_680.y)) + abs(_692));\n    if (_692 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _735 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _742;\n    if (_735)\n    {\n        _742 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_203",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _389)\n{\n    int _392 = int(_389.fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _402 = fa_morph_header(fa_anim_header, _389);\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _421)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + int(gl_VertexIndex)) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(fast::max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _115)\n{\n    return _115.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _115)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex)\n{\n    bool _123 = _115.fa_stereo.x > 0.5;\n    bool _133;\n    if (_123)\n    {\n        _133 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115.fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115.fa_view_proj;\n    }\n    return _135;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _115)\n{\n    bool _151 = _115.fa_retro.x > 0.0;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115.fa_retro.x * _115.fa_retro.y, _115.fa_retro.x) * 0.5;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / float2(_175)) * _171) + float2(0.5)) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _115)\n{\n    float2 _199;\n    if (_115.fa_retro.z > 0.5)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _631)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + int(gl_VertexIndex)) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _679.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex)\n{\n    int _715 = int(_389.fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _389);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _115, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _389, thread uint& gl_VertexIndex, constant fa_vel_params& _824, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now(_115);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _115);\n    float3 _1113 = _843.world_pos;\n    float4 _853 = float4(_1113, 1.0);\n    fa_world_pos = _1113;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = fa_view_proj_eye(_115, gl_InstanceIndex) * _853;\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6, _115);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _115);\n    fa_pre_depth = -(_115.fa_light_vp * _853).z;\n    fa_pre_r0 = float3(_115.fa_light_vp[0].x, _115.fa_light_vp[1].x, _115.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115.fa_light_vp[0].y, _115.fa_light_vp[1].y, _115.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115.fa_light_vp[0].z, _115.fa_light_vp[1].z, _115.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0);\n        fa_vel_cur = float3((_824.fa_vel_vp * _853).xyw);\n        fa_vel_prev = float3((_824.fa_vel_prev_vp * float4((_1113 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _940).xyz) - (model * _940).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _115 [[buffer(0)]], constant fa_vel_params& _824 [[buffer(2)]], constant fa_skin& _389 [[buffer(3)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _115, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, fa_morph_tex, _389, gl_VertexIndex, _824, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_203",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _434)\n{\n    int _875 = int(_434.fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _885 = fa_morph_header(fa_anim_header, _434);\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _904)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + int(gl_VertexIndex)) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(fast::max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _446 = int(_434.fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = as_type<float>(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0))\n        {\n            float4 _579 = float4(total);\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _139)\n{\n    return _139.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _139)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex)\n{\n    bool _146 = _139.fa_stereo.x > 0.5;\n    bool _156;\n    if (_146)\n    {\n        _156 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139.fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139.fa_view_proj;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _139)\n{\n    bool _174 = _139.fa_retro.x > 0.0;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139.fa_retro.x * _139.fa_retro.y, _139.fa_retro.x) * 0.5;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / float2(_198)) * _194) + float2(0.5)) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _139)\n{\n    float2 _222;\n    if (_139.fa_retro.z > 0.5)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_434.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _664 = int(_434.fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = as_type<float>(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0))\n        {\n            float4 _796 = float4(total);\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1114)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + int(gl_VertexIndex)) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1162.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1198 = int(_434.fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _434);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _434, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1489) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _139, thread uint& gl_InstanceIndex, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _434, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1302, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now(_139);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _139);\n    float3 _1612 = _1321.world_pos;\n    float4 _1331 = float4(_1612, 1.0);\n    fa_world_pos = _1612;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = fa_view_proj_eye(_139, gl_InstanceIndex) * _1331;\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6, _139);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _139);\n    fa_pre_depth = -(_139.fa_light_vp * _1331).z;\n    fa_pre_r0 = float3(_139.fa_light_vp[0].x, _139.fa_light_vp[1].x, _139.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139.fa_light_vp[0].y, _139.fa_light_vp[1].y, _139.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139.fa_light_vp[0].z, _139.fa_light_vp[1].z, _139.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0);\n        fa_vel_cur = float3((_1302.fa_vel_vp * _1331).xyw);\n        fa_vel_prev = float3((_1302.fa_vel_prev_vp * float4((_1612 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1418).xyz) - (model * _1418).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _139 [[buffer(0)]], constant fa_vel_params& _1302 [[buffer(2)]], constant fa_skin& _434 [[buffer(3)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _434, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _434);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1571;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _139, gl_InstanceIndex, fa_pal_tex, fa_pal_smp, _434, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1302, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_203",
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
    }
  }
}
