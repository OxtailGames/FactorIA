{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ee87336b721b3f92fdff6e34cbb593b4913e474c021ac277b9ac506fcdc5e5b2",
  "slang": "metal_macos",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67)\n{\n    float3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * _67.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _67, constant fa_material_vs& _202)\n{\n    v.world_pos.x += (_67.fa_time.x * _202.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex)\n{\n    bool _76 = _67.fa_stereo.x > 0.5;\n    bool _86;\n    if (_76)\n    {\n        _86 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67.fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67.fa_view_proj;\n    }\n    return _88;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _67)\n{\n    bool _105 = _67.fa_retro.x > 0.0;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67.fa_retro.x * _67.fa_retro.y, _67.fa_retro.x) * 0.5;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / float2(_129)) * _125) + float2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _67)\n{\n    float2 _153;\n    if (_67.fa_retro.z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _67, thread uint& gl_InstanceIndex, constant fa_material_vs& _202, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _325 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67);\n    float2 _496 = _325.uv;\n    VertexData param_6 = _325;\n    vertex0(param_6, _67, _202);\n    _496 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _354 = fa_view_proj_eye(_67, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _354;\n    float4 param_7 = _354;\n    float4 _357 = fa_retro_snap(param_7, _67);\n    clip = _357;\n    float2 param_8 = _496;\n    float4 param_9 = _357;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _67);\n    float inside = 1.0;\n    if (_67.fa_stereo.x > 0.5)\n    {\n        float _376 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _518 = clip;\n        inside = _518.w + (_376 * _518.x);\n        _518.x = (0.5 * _518.x) + ((0.5 * _376) * _518.w);\n        clip = _518;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _67 [[buffer(0)]], constant fa_material_vs& _202 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _67, gl_InstanceIndex, _202, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    short on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    short sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    short hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nconstant spvUnsafeArray<float, 63> _6552 = spvUnsafeArray<float, 63>({ 1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875 });\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _851, thread float4& gl_FragCoord)\n{\n    float2 _9782;\n    if (_851.fa_retro_b.z > 0.5)\n    {\n        _9782 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9782 = uv;\n    }\n    return _9782;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1837 = _851.fa_cl_info.x < 0.0;\n    bool _1844;\n    if (!_1837)\n    {\n        _1844 = _851.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1844 = _1837;\n    }\n    bool _1852;\n    if (!_1844)\n    {\n        _1852 = _851.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1852 = _1844;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = _851.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    bool _1866;\n    if (!_1859)\n    {\n        _1866 = _851.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1866 = _1859;\n    }\n    if (_1866)\n    {\n        return float4(0.0);\n    }\n    float4 _1876 = float4(world_pos, 1.0);\n    float _1882 = dot(_851.fa_cl_vpw, _1876);\n    if (!(_1882 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1904 = float2(dot(_851.fa_cl_vpx, _1876), dot(_851.fa_cl_vpy, _1876)) / float2(_1882);\n    int _1908 = int(_851.fa_cl_grid.x);\n    int _1912 = int(_851.fa_cl_grid.y);\n    int param = (int(_851.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_851.fa_cl_fwd.xyz, world_pos) + _851.fa_cl_fwd.w, _851.fa_cl_grid.w) / _851.fa_cl_grid.w) * _851.fa_cl_grid.z)), 0, int(_851.fa_cl_info.y) - 1) * _1912) + clamp(int(floor(((_1904.y * 0.5) + 0.5) * _851.fa_cl_grid.y)), 0, _1912 - 1)) * _1908)) + clamp(int(floor(((_1904.x * 0.5) + 0.5) * _851.fa_cl_grid.x)), 0, _1908 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1988 = fa_cluster_texel(param, _851, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1988.x), int(_1988.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _8501 = dot(_851.fa_ct_fwd.xyz, world_pos) + _851.fa_ct_fwd.w;\n    float _8504 = fwidth(_8501);\n    bool _8507 = _851.fa_ct_b.y > 0.5;\n    bool _8514;\n    if (!_8507)\n    {\n        _8514 = _851.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _8514 = _8507;\n    }\n    if (_8514)\n    {\n        fa_rt_slope = fast::min(1.5 * _8504, 0.100000001490116119384765625 * _8501);\n    }\n    fa_cl_ndir = int(_851.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8529 = fa_cluster_lookup(param, _851, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _8529.x;\n    fa_cl_local = _8529.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _9766 = fa_linear_to_srgb(param);\n        c = _9766;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _9774 = fa_srgb_to_linear(param_1);\n            c = _9774;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _659;\n    if (bool(i.front_facing))\n    {\n        _659 = i.world_normal;\n    }\n    else\n    {\n        _659 = -i.world_normal;\n    }\n    float3 _683 = fast::normalize(i.world_tangent.xyz - (_659 * dot(_659, i.world_tangent.xyz)));\n    float3 _710 = fast::normalize(((_683 * m.x) + ((cross(_659, _683) * i.world_tangent.w) * m.y)) + (_659 * m.z));\n    float3 _713;\n    if (bool(i.front_facing))\n    {\n        _713 = _710;\n    }\n    else\n    {\n        _713 = -_710;\n    }\n    return _713;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _851, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_851.fa_env_horizon.w));\n    float param = _851.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9928 = fa_tex_fix(param_2, param_3);\n    float4 _13433 = base_t;\n    _13433.x = _9928.x;\n    _13433.y = _9928.y;\n    _13433.z = _9928.z;\n    base_t = _13433;\n    float4 _9942 = (_13433 * _851.fa_base_color) * i.vertex_color;\n    float3 _13106 = i.world_normal;\n    float2 _13129 = float2(0.0);\n    if (_851.fa_maps.z > 0.5)\n    {\n        float param_4 = _851.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_851.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9977 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9977 * 2.0) - float3(1.0);\n        bool _9984 = _851.fa_layers_f.w > 0.5;\n        bool _9991;\n        if (_9984)\n        {\n            _9991 = _851.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _9991 = _9984;\n        }\n        if (_9991)\n        {\n            _13129 = m.xy;\n        }\n        else\n        {\n            float3 _10000 = m;\n            float2 _10002 = _10000.xy * _851.fa_maps.x;\n            float3 _13441 = _10000;\n            _13441.x = _10002.x;\n            _13441.y = _10002.y;\n            m = _13441;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13441;\n            _13106 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_851.fa_env_horizon.w));\n    float param_10 = _851.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10032 = fa_tex_fix(param_12, param_13);\n    float4 _13444 = mrt;\n    _13444.x = _10032.x;\n    _13444.y = _10032.y;\n    _13444.z = _10032.z;\n    mrt = _13444;\n    float4 _10062 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_851.fa_env_horizon.w));\n    float param_14 = _851.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _10062.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10073 = fa_tex_fix(param_16, param_17);\n    float param_18 = _851.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_851.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10105 = fa_tex_fix(param_20, param_21);\n    float _13111 = _851.fa_layers_a.x;\n    float _13112 = _851.fa_layers_a.y;\n    float _13115 = _851.fa_layers_a.z;\n    float _13114 = _851.fa_layers_b.w;\n    float _13117 = _851.fa_layers_c.x;\n    if (_851.fa_layers_c.z > 0.5)\n    {\n        if (mod(_851.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _13111 *= _10073.y;\n            _13112 *= _10073.z;\n            _13114 *= _10062.w;\n        }\n        if (_851.fa_layers_c.z > 1.5)\n        {\n            _13115 *= mrt.x;\n            _13117 *= mrt.w;\n        }\n    }\n    return Surface{ _9942.xyz, _9942.w, _13106, fast::clamp(_851.fa_pbr.x * _10032.z, 0.0, 1.0), fast::clamp(_851.fa_pbr.y * _10032.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_851.fa_maps.y * (_10073.x - 1.0)), _851.fa_emissive.xyz + (_851.fa_model_emissive.xyz * _10105), _13111, _13112, _851.fa_layers_b.xyz, _13114, _13115, _851.fa_layers_a.w, _13117, _851.fa_layers_c.y, _851.fa_layers_d.xyz, _851.fa_tr_a.x, _851.fa_tr_a.y, _851.fa_tr_b.xyz, _851.fa_tr_a.z, _851.fa_layers_e.x, _851.fa_layers_e.y, _851.fa_layers_e.z, _851.fa_layers_f.xyz, _851.fa_layers_e.w, _13129 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2068 = rect.zw - rect.xy;\n    float2 _2072 = _2068 * atlas;\n    float2 _2076 = ddx * _2072;\n    float2 _2080 = ddy * _2072;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2068)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2076, _2076), dot(_2080, _2080)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2113 = _851.fa_counts.y < 0.5;\n    bool _2120;\n    if (!_2113)\n    {\n        _2120 = _851.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2120 = _2113;\n    }\n    if (_2120)\n    {\n        return;\n    }\n    float3 _2126 = dfdx(world_pos);\n    float3 _2129 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2133 = fa_cluster_texel(param, _851, fa_light_tex, fa_shadow_smp);\n    int _2137 = int(_2133.w);\n    if (_2137 < 1)\n    {\n        return;\n    }\n    int _2147 = int(_851.fa_counts.y + 0.5);\n    int param_1 = _2147;\n    float4 _2151 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _2154 = _2151.yz;\n    int _2158 = int(_2151.w);\n    int param_2 = _2147 + 1;\n    float4 _2163 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _2164 = _2163.x;\n    int _2170 = int(_851.fa_counts.w + 0.5) - 1;\n    int _2174 = int(_2133.z);\n    float3 _2439;\n    for (int k = 0; k < _2137; k++)\n    {\n        int _2187 = _2174 + k;\n        int param_3 = _2158 + (_2187 >> 2);\n        int _2204 = (_2147 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2187 & 3]) * 7);\n        int param_4 = _2204 + 6;\n        float4 _2209 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2209.w + 0.5) >> _2170) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2204;\n        float4 _2224 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2204 + 1;\n        float4 _2229 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2204 + 2;\n        float4 _2234 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2237 = _2224.xyz;\n        float _2242 = dot(_2237, world_pos) + _2224.w;\n        float3 _2244 = _2229.xyz;\n        float _2249 = dot(_2244, world_pos) + _2229.w;\n        float3 _2251 = _2234.xyz;\n        float _2256 = dot(_2251, world_pos) + _2234.w;\n        bool _2261 = abs(_2242) > 0.5;\n        bool _2269;\n        if (!_2261)\n        {\n            _2269 = abs(_2249) > 0.5;\n        }\n        else\n        {\n            _2269 = _2261;\n        }\n        bool _2277;\n        if (!_2269)\n        {\n            _2277 = abs(_2256) > 0.5;\n        }\n        else\n        {\n            _2277 = _2269;\n        }\n        if (_2277)\n        {\n            continue;\n        }\n        float _2292 = fast::clamp(dot(geo_normal, fast::normalize(_2251)) * _2209.z, 0.0, 1.0);\n        if (_2292 <= 0.0)\n        {\n            continue;\n        }\n        float _2312 = (fast::clamp((0.5 - abs(_2256)) * 10.0, 0.0, 1.0) * _2292) * _2209.x;\n        float2 _2320 = float2(_2242 + 0.5, 0.5 - _2249);\n        float2 _2330 = float2(dot(_2237, _2126), dot(_2244, _2126));\n        float2 _2340 = float2(dot(_2237, _2129), dot(_2244, _2129));\n        int param_8 = _2204 + 5;\n        float4 _2345 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2204 + 3;\n        float4 _2350 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2204 + 4;\n        float4 _2355 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2345.xyz;\n        bool _2365 = _2350.z > _2350.x;\n        if (_2365)\n        {\n            float4 param_11 = _2350;\n            float2 param_12 = _2320;\n            float2 param_13 = _2154;\n            float2 param_14 = _2330;\n            float2 param_15 = _2340;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2164 > 0.5) && (_2164 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2391 = fa_dc_to_linear(param_16);\n                float4 _13207 = tx;\n                _13207.x = _2391.x;\n                _13207.y = _2391.y;\n                _13207.z = _2391.z;\n                tx = _13207;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2312 * tex_a) * _2345.w, 0.0, 1.0)));\n        if (_2355.z > _2355.x)\n        {\n            float4 param_17 = _2355;\n            float2 param_18 = _2320;\n            float2 param_19 = _2154;\n            float2 param_20 = _2330;\n            float2 param_21 = _2340;\n            float4 _2435 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2164 > 1.5)\n            {\n                float3 param_22 = _2435.xyz;\n                float3 _2445 = fa_dc_to_srgb(param_22);\n                _2439 = _2445;\n            }\n            else\n            {\n                _2439 = _2435.xyz;\n            }\n            float3 _2454 = (_2439 * 2.0) - float3(1.0);\n            float2 _2459 = _2454.xy * _2209.y;\n            float3 _2481 = (fast::normalize(_2237) * _2459.x) + (fast::normalize(_2244) * _2459.y);\n            float3 _2484 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2484, fast::normalize((_2484 * fast::max(_2454.z, 0.0500000007450580596923828125)) + (_2481 - (_2484 * dot(_2484, _2481)))), float3(fast::clamp(_2312 * (_2365 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _10434 = ix < org.x;\n    bool _10443;\n    if (!_10434)\n    {\n        _10443 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10443 = _10434;\n    }\n    bool _10451;\n    if (!_10443)\n    {\n        _10451 = iz < org.y;\n    }\n    else\n    {\n        _10451 = _10443;\n    }\n    bool _10460;\n    if (!_10451)\n    {\n        _10460 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10460 = _10451;\n    }\n    if (_10460)\n    {\n        return 0.0;\n    }\n    int _10470 = ((ix & 31) * 32) + (iz & 31);\n    int _10475 = base + (_10470 >> 2);\n    float4 _10486 = fa_light_tex.read(uint2(int2(_10475 & 1023, _10475 >> 10)), 0);\n    int _10489 = _10470 & 3;\n    float _10493;\n    if (_10489 == 0)\n    {\n        _10493 = _10486.x;\n    }\n    else\n    {\n        float _10501;\n        if (_10489 == 1)\n        {\n            _10501 = _10486.y;\n        }\n        else\n        {\n            float _10509;\n            if (_10489 == 2)\n            {\n                _10509 = _10486.z;\n            }\n            else\n            {\n                _10509 = _10486.w;\n            }\n            _10501 = _10509;\n        }\n        _10493 = _10501;\n    }\n    return float(y < (_10493 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_851.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _10539 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _10544 = _10539.xz - float2(0.5);\n    float2 _10547 = floor(_10544);\n    float2 _10551 = _10544 - _10547;\n    int _10555 = int(_10547.x);\n    int _10559 = int(_10547.y);\n    int _10563 = int(_851.fa_weather3.x);\n    int2 _10571 = int2(int(_851.fa_weather3.y), int(_851.fa_weather3.z));\n    int param = _10555;\n    int param_1 = _10559;\n    float _10579 = _10539.y;\n    float param_2 = _10579;\n    int param_3 = _10563;\n    int2 param_4 = _10571;\n    int _10587 = _10555 + 1;\n    int param_5 = _10587;\n    int param_6 = _10559;\n    float param_7 = _10579;\n    int param_8 = _10563;\n    int2 param_9 = _10571;\n    int _10601 = _10559 + 1;\n    int param_10 = _10555;\n    int param_11 = _10601;\n    float param_12 = _10579;\n    int param_13 = _10563;\n    int2 param_14 = _10571;\n    int param_15 = _10587;\n    int param_16 = _10601;\n    float param_17 = _10579;\n    int param_18 = _10563;\n    int2 param_19 = _10571;\n    float _10631 = _10551.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _10631), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _10631), _10551.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _851)\n{\n    return _851.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _10221 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _10231 = _10221 + float3(dot(_10221, _10221.yzx + float3(33.3300018310546875)));\n    return fract((_10231.x + _10231.y) * _10231.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _10245 = floor(p);\n    float2 _10248 = fract(p);\n    float2 _10256 = (_10248 * _10248) * (float2(3.0) - (_10248 * 2.0));\n    float2 _10261 = mod(_10245, float2(period));\n    float2 _10268 = mod(_10245 + float2(1.0), float2(period));\n    float2 param = _10261;\n    float2 param_1 = float2(_10268.x, _10261.y);\n    float _10280 = _10256.x;\n    float2 param_2 = float2(_10261.x, _10268.y);\n    float2 param_3 = _10268;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10280), mix(fa_hash21(param_2), fa_hash21(param_3), _10280), _10256.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _851)\n{\n    float _10323 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10323 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _10331 = xz * 3.0;\n    float2 _10337 = mod(floor(_10331), float2(3840.0));\n    float2 param = _10337 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _10355 = fract(_10331) - float2(0.5);\n    float2 param_1 = _10337 + float2(3.0);\n    float2 param_2 = _10337 + float2(29.0);\n    float2 _10373 = _10355 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _10337 + float2(17.0);\n    float _10385 = fract((_851.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _10388 = length(_10373);\n    float _10393 = _10388 - (_10385 * 0.3499999940395355224609375);\n    return (_10373 / float2(fast::max(_10388, 9.9999997473787516355514526367188e-05))) * ((sin(_10393 * 70.0) * (((1.0 - _10385) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10393)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_10355.x), abs(_10355.y))))) * _10323);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _10647 = fast::clamp(_851.fa_weather.x, 0.0, 1.0);\n    float wet = _10647;\n    float _10651 = fast::clamp(_851.fa_weather.y, 0.0, 1.0);\n    float snow = _10651;\n    float _10655 = fast::clamp(_851.fa_weather.w, 0.0, 1.0);\n    float pud = _10655;\n    if (((_10647 <= 0.0) && (_10651 <= 0.0)) && (_10655 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10673 = 1.0 - fa_shelter(param, _851, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _10675 = wet;\n    float _10676 = _10675 * _10673;\n    wet = _10676;\n    float _10678 = snow;\n    float _10679 = _10678 * _10673;\n    snow = _10679;\n    float _10681 = pud;\n    float _10682 = _10681 * _10673;\n    pud = _10682;\n    if (((_10676 <= 0.0) && (_10679 <= 0.0)) && (_10682 <= 0.0))\n    {\n        return;\n    }\n    float3 _10697 = s.normal;\n    float _10701 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_10697).y);\n    float _10704 = s.metallic;\n    float _10706 = 1.0 - fast::clamp(_10704, 0.0, 1.0);\n    float _10710 = 1.0 - _10701;\n    float _10711 = wet * _10710;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10711) * _10706));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _10711);\n    float _10734 = (0.300000011920928955078125 * _10711) * _10706;\n    if (_10734 > s.clearcoat)\n    {\n        s.clearcoat = _10734;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10747;\n    if (pud > 0.0)\n    {\n        _10747 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10747 = 0.0;\n    }\n    if (_10747 > 0.0)\n    {\n        float2 _10765 = fa_world_pos.xz + fa_weather_origin(_851);\n        float2 param_1 = _10765 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_10765 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10798 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10747) * _10710;\n        if (_10798 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_10798));\n            float _10813 = fast::clamp(_851.fa_weather2.x, 0.0, 1.0);\n            if (_10813 > 0.0)\n            {\n                float2 param_5 = _10765;\n                float param_6 = _10813;\n                float param_7 = fa_footprint;\n                float2 _10825 = fa_ripples(param_5, param_6, param_7, _851);\n                n += (float3(_10825.x, 0.0, _10825.y) * _10798);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10798));\n            s.metallic *= (1.0 - _10798);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10798);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10798);\n            s.clearcoat = fast::max(s.clearcoat, _10798);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_851.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_10701 * 0.949999988079071044921875));\n    s.metallic *= _10710;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10701);\n    s.clearcoat *= _10710;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_sheen_albedo(thread const float& ndv, thread const float& rough)\n{\n    float _6477 = fast::min(sqrt(fast::max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6485 = fast::min(sqrt(fast::clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6488 = int(_6477);\n    int _6491 = int(_6485);\n    float _6501 = _6485 - float(_6491);\n    int _6556 = (_6488 * 9) + _6491;\n    int _6576 = ((_6488 + 1) * 9) + _6491;\n    return mix(mix(_6552[_6556], _6552[_6556 + 1], _6501), mix(_6552[_6576], _6552[_6576 + 1], _6501), _6477 - float(_6488));\n}\n\nstatic inline __attribute__((always_inline))\nFaLayers fa_layers_setup(thread const SurfaceInput& i, thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& metallic, thread const float& roughness, thread float3& f0)\n{\n    bool _13015 = false;\n    float _13016 = 1.0;\n    float _13017 = 1.0;\n    float _13018 = 1.0;\n    float _13019 = 0.0;\n    float _13020 = 0.0;\n    float _13021 = 0.0;\n    float _13022 = 0.0;\n    float _13024 = 1.0;\n    bool _13025 = false;\n    float3 _13026 = float3(0.0);\n    float _13027 = 1.0;\n    float _13028 = 1.0;\n    float _13029 = 1.0;\n    float _13030 = 0.0;\n    float _13031 = 0.0;\n    float3 _13032 = float3(1.0, 0.0, 0.0);\n    float3 _13033 = float3(0.0, 0.0, 1.0);\n    float _13034 = 1.0;\n    float _13035 = 1.0;\n    bool _13036 = false;\n    float _13037 = 0.0;\n    float3 _13038 = float3(1.0, 0.0, 0.0);\n    float _13039 = 0.0;\n    float _13040 = 0.0;\n    float3 _13041 = float3(1.0);\n    float _13042 = 0.0;\n    float _6635 = fast::clamp(s.specular, 0.0, 1.0);\n    float _6639 = fast::clamp(s.ior, 1.0, 3.0);\n    bool _6644 = (_6635 != 1.0) || (_6639 != 1.5);\n    bool _6652;\n    if (!_6644)\n    {\n        _6652 = any(s.specular_color != float3(1.0));\n    }\n    else\n    {\n        _6652 = _6644;\n    }\n    if (_6652)\n    {\n        float _6660 = (_6639 - 1.0) / (_6639 + 1.0);\n        f0 = mix(fast::min(float3(_6660 * _6660) * fast::max(s.specular_color, float3(0.0)), float3(1.0)) * _6635, s.albedo, float3(metallic));\n        _13016 = mix(_6635, 1.0, metallic);\n        _13015 = true;\n    }\n    float _6687 = fast::clamp(s.clearcoat, 0.0, 1.0);\n    if (_6687 > 0.0)\n    {\n        float _6695 = fast::clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13019 = _6687;\n        _13020 = _6695;\n        float _6702 = _6695 * _6695;\n        _13021 = _6702;\n        _13022 = _6702 * _6702;\n        float _6714 = fast::max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13024 = _6714;\n        _13017 = 1.0 - (_6687 * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - _6714, 0.0, 1.0), 5.0))));\n        _13015 = true;\n    }\n    float3 _6733 = fast::max(s.sheen_color, float3(0.0));\n    float _6742 = fast::max(_6733.x, fast::max(_6733.y, _6733.z));\n    if (_6742 > 0.0)\n    {\n        float _6750 = fast::clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13025 = true;\n        _13026 = _6733;\n        _13027 = _6750;\n        _13028 = _6750 * _6750;\n        float param = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6750;\n        float _6767 = fa_sheen_albedo(param, param_1);\n        _13030 = _6767;\n        _13029 = 1.0 - fast::min(_6742 * _6767, 1.0);\n        _13015 = true;\n    }\n    _13018 = _13017 * _13029;\n    float _6786 = fast::clamp(s.anisotropy, -1.0, 1.0);\n    if (_6786 != 0.0)\n    {\n        float3 _6801 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6801;\n        if (dot(_6801, _6801) < 9.9999999392252902907785028219223e-09)\n        {\n            t = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6817 = t;\n        float3 _6818 = fast::normalize(_6817);\n        t = _6818;\n        float3 _6843 = fast::normalize((_6818 * cos(s.anisotropy_rotation)) + ((cross(n, _6818) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13032 = _6843;\n        _13033 = cross(n, _6843);\n        float _6853 = roughness * roughness;\n        float _6859 = mix(_6853, 1.0, _6786 * _6786);\n        bool _6861 = _6786 > 0.0;\n        _13034 = _6861 ? _6859 : _6853;\n        _13035 = _6861 ? _6853 : _6859;\n        _13031 = _6786;\n        _13015 = true;\n    }\n    float _6878 = fast::clamp(s.hair, 0.0, 1.0);\n    if (_6878 > 0.0)\n    {\n        float3 _6893 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6893;\n        if (dot(_6893, _6893) < 9.9999999392252902907785028219223e-09)\n        {\n            t_1 = cross(select(float3(1.0, 0.0, 0.0), float3(0.0, 1.0, 0.0), bool3(abs(n.y) < 0.9900000095367431640625)), n);\n        }\n        float3 _6908 = t_1;\n        float3 _6909 = fast::normalize(_6908);\n        t_1 = _6909;\n        float3 _6918 = cross(n, _6909) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13038 = fast::normalize((t_1 * s.hair_flow.x) + (_6918 * s.hair_flow.y));\n        }\n        else\n        {\n            _13038 = fast::normalize((t_1 * cos(s.anisotropy_rotation)) + (_6918 * sin(s.anisotropy_rotation)));\n        }\n        _13036 = true;\n        _13037 = _6878;\n        _13039 = fast::clamp(s.hair_shift, -1.0, 1.0);\n        _13040 = fast::clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13041 = fast::clamp(s.hair_secondary_color, float3(0.0), float3(4.0));\n        _13042 = fast::clamp(s.hair_wrap, 0.0, 1.0) * _6878;\n        _13015 = true;\n    }\n    return FaLayers{ short(_13015), _13016, _13017, _13018, _13019, _13020, _13021, _13022, i.world_normal, _13024, short(_13025), _13026, _13027, _13028, _13029, _13030, _13031, _13032, _13033, _13034, _13035, short(_13036), _13037, _13038, _13039, _13040, _13041, _13042 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _851, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_851.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5637 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5637;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _851)\n{\n    return 1.0 + (3.0 * fast::clamp(_851.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _851, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6289 = (1.0 - _851.fa_rpa_tile.w) - _851.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6294 = _851.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6289 > 0.0005000000237487256526947021484375)\n    {\n        if (_6294)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _851.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _851, fa_env_smp, fa_probe_atlas) * _6289;\n            }\n        }\n        else\n        {\n            amb = _851.fa_ambient.xyz * _6289;\n        }\n    }\n    bool _6344 = _851.fa_rpa_tile.w > 0.0;\n    if (_6344)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _851.fa_rpa_tile.xy;\n            float param_4 = _851.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _851, fa_env_smp, fa_probe_atlas) * _851.fa_rpa_tile.w);\n        }\n    }\n    bool _6375 = _851.fa_rpb_tile.w > 0.0;\n    if (_6375)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _851.fa_rpb_tile.xy;\n            float param_7 = _851.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _851, fa_env_smp, fa_probe_atlas) * _851.fa_rpb_tile.w);\n        }\n    }\n    if ((_6294 || _6344) || _6375)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_851);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5657 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5660 = _5657.x;\n    float _5662 = _5657.z;\n    float2 e = float2(_5660, _5662);\n    if (_5657.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5662)) * ((_5660 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5660)) * ((_5662 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _10913 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _10918 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _10923 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _10928 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _10931 = _10928.z < 0.5;\n    bool _10939;\n    if (!_10931)\n    {\n        _10939 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _10939 = _10931;\n    }\n    if (_10939)\n    {\n        return float3(0.0);\n    }\n    float _10946 = fast::max(_10913.w, 9.9999997473787516355514526367188e-05);\n    float3 _10949 = _10918.xyz;\n    float3 _10953 = _10913.xyz;\n    float3 _10957 = (fa_world_pos - _10953) / float3(_10946);\n    float3 _10966 = fast::min(_10957 + float3(0.5), (_10949 - float3(0.5)) - _10957);\n    float _10975 = fast::min(_10966.x, fast::min(_10966.y, _10966.z));\n    if (!(_10975 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _10990 = _10949 - float3(1.0);\n    float3 _10991 = fast::clamp(_10957, float3(0.0), _10990);\n    float3 _10999 = fast::min(floor(_10991), fast::max(_10949 - float3(2.0), float3(0.0)));\n    float3 _11003 = _10991 - _10999;\n    float3 _11014 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10946));\n    int _11019 = int(_10923.y + 0.5);\n    float _11024 = 0.3257350027561187744140625 * n.y;\n    float _11028 = 0.3257350027561187744140625 * n.z;\n    float _11032 = 0.3257350027561187744140625 * n.x;\n    float _11039 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11046 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11055 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11062 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11075 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _11082 = 8 + int(_10928.w);\n    float _11109;\n    float _11122;\n    float _11136;\n    for (int k = 0; k < _11082; k++)\n    {\n        float _11095 = float(k & 1);\n        float _11099 = float((k >> 1) & 1);\n        float _11103 = float((k >> 2) & 1);\n        if (_11095 > 0.5)\n        {\n            _11109 = _11003.x;\n        }\n        else\n        {\n            _11109 = 1.0 - _11003.x;\n        }\n        if (_11099 > 0.5)\n        {\n            _11122 = _11003.y;\n        }\n        else\n        {\n            _11122 = 1.0 - _11003.y;\n        }\n        if (_11103 > 0.5)\n        {\n            _11136 = _11003.z;\n        }\n        else\n        {\n            _11136 = 1.0 - _11003.z;\n        }\n        float _11146 = (_11109 * _11122) * _11136;\n        if (!(_11146 > 0.0))\n        {\n            continue;\n        }\n        float3 _11159 = fast::min(_10999 + float3(_11095, _11099, _11103), _10990);\n        int _11179 = int(((_10923.x + _11159.x) + (_10918.x * (_11159.y + (_10918.y * _11159.z)))) + 0.5);\n        float2 _11193 = float2(float(_11179 % _11019) * 10.0, 1024.0 + (float(_11179 / _11019) * 11.0));\n        float2 param_4 = _11193 + float2(9.5, 10.5);\n        float4 _11201 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _11204 = _11201.y < 0.5;\n        bool _11213;\n        if (!_11204)\n        {\n            _11213 = _11201.x > _10928.y;\n        }\n        else\n        {\n            _11213 = _11204;\n        }\n        if (_11213)\n        {\n            continue;\n        }\n        float3 _11225 = _11014 - (_10953 + (_11159 * _10946));\n        float _11228 = length(_11225);\n        float3 _11234 = _11225 / float3(fast::max(_11228, 9.9999997473787516355514526367188e-05));\n        float _11244 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_11234, n) + 1.0) * 0.5);\n        float w = _11146 * (_11244 * _11244);\n        float3 param_5 = _11234;\n        float2 param_6 = (_11193 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _11263 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _11270 = _11228 / fast::max(_10923.z, 9.9999997473787516355514526367188e-05);\n        float _11273 = _11263.x;\n        if (_11270 > _11273)\n        {\n            float _11286 = fast::max(_11263.y - (_11273 * _11273), 0.0);\n            float _11291 = _11270 - _11273;\n            float _11300 = _11286 / fast::max(_11286 + (_11291 * _11291), 9.9999999600419720025001879548654e-13);\n            w *= ((_11300 * _11300) * _11300);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _11193 + float2(0.5, 10.5);\n        float2 param_8 = _11193 + float2(1.5, 10.5);\n        float2 param_9 = _11193 + float2(2.5, 10.5);\n        float2 param_10 = _11193 + float2(3.5, 10.5);\n        float2 param_11 = _11193 + float2(4.5, 10.5);\n        float2 param_12 = _11193 + float2(5.5, 10.5);\n        float2 param_13 = _11193 + float2(6.5, 10.5);\n        float2 param_14 = _11193 + float2(7.5, 10.5);\n        float2 param_15 = _11193 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _11024)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _11028)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _11032)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _11039)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _11046)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _11055)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _11062)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _11075)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_10975 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11424;\n    if (_851.fa_gi.z > 0.5)\n    {\n        _11424 = _10928.x;\n    }\n    else\n    {\n        _11424 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_10923.w * _11424);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _11445 = _851.fa_stereo_px.x > 0.0;\n    bool _11453;\n    if (_11445)\n    {\n        _11453 = gl_FragCoord.x >= _851.fa_stereo_px.x;\n    }\n    else\n    {\n        _11453 = _11445;\n    }\n    float4 _11454;\n    if (_11453)\n    {\n        _11454 = _851.fa_camera_pos_r;\n    }\n    else\n    {\n        _11454 = _851.fa_camera_pos;\n    }\n    float3 _11466 = fast::normalize(_11454.xyz - fa_world_pos);\n    int _11471 = int(_851.fa_gi.x + 0.5);\n    int _11476 = int(_851.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11476) && (k < 8); k++)\n    {\n        int param = _11471 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11466;\n        float3 _11501 = fa_gi_grid(param, param_1, param_2, param_3, _851, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _11506 = param_3 * left;\n        acc += (_11501 * _11506);\n        left -= _11506;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_851.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _11535 = fa_gi_light(param, param_1, _851, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _11535;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _851, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_851.fa_gi_px.x > 0.5)\n    {\n        float4 _11576 = float4(fa_world_pos, 1.0);\n        float2 _11595 = float2(dot(_851.fa_ct_vpx, _11576), dot(_851.fa_ct_vpy, _11576)) / float2(fast::max(dot(_851.fa_ct_vpw, _11576), 9.9999997473787516355514526367188e-05));\n        float _11604;\n        if (_851.fa_ct_a.y > 0.5)\n        {\n            _11604 = (_11595.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11604 = 0.5 - (_11595.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_11595.x * 0.5) + 0.5, _11604) * _851.fa_ct_a.zw), int2(0), int2(_851.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_851.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _851.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _851, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_851.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _851, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_851.fa_cl_info.x) + int(_851.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _851, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _851)\n{\n    return li * ((_851.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_reaches(thread const int& li, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    if (_851.fa_gi_px.y < 0.5)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _851) + 3;\n    return (int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).y + 0.5) & (int(_851.fa_gi_px.y + 0.5) - 1)) != 0;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _851) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    int param = li;\n    if (!fa_light_reaches(param, _851, fa_light_tex, fa_shadow_smp))\n    {\n        return 0.0;\n    }\n    float _8472;\n    if (fa_lm.z > 0.5)\n    {\n        _8472 = 0.0;\n    }\n    else\n    {\n        _8472 = 1.0 - fast::clamp(_851.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _8482 = _8472 < 1.0;\n    bool _8488;\n    if (_8482)\n    {\n        int param_1 = li;\n        _8488 = fa_light_baked(param_1, _851, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _8488 = _8482;\n    }\n    return _8488 ? _8472 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _851) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_leaf_shadow_normal(thread const int& li, thread const float3& world_pos, thread const float3& gn, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _851);\n    float3 _8743 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n    int param_2 = li;\n    float3 _8749;\n    if (fa_light_type(param_2, _851, fa_light_tex, fa_shadow_smp) < 0.5)\n    {\n        _8749 = fast::normalize(_8743);\n    }\n    else\n    {\n        _8749 = fast::normalize(_8743 - world_pos);\n    }\n    float3 _8764;\n    if (dot(gn, _8749) < 0.0)\n    {\n        _8764 = -gn;\n    }\n    else\n    {\n        _8764 = gn;\n    }\n    return _8764;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1064 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1077 = (c - (ru * hx)) - p;\n        float3 _1083 = ru * (2.0 * hx);\n        float _1089 = fast::max(dot(_1083, _1083), 9.9999999392252902907785028219223e-09);\n        float _1093 = dot(_1077, _1083);\n        float t = fast::clamp((-_1093) / _1089, 0.0, 1.0);\n        if (_1064)\n        {\n            float _1108 = dot(r, _1083);\n            float _1114 = _1089 - (_1108 * _1108);\n            if (abs(_1114) > (9.9999997473787516355514526367188e-06 * _1089))\n            {\n                t = fast::clamp(((dot(r, _1077) * _1108) - _1093) / _1114, 0.0, 1.0);\n            }\n        }\n        return (p + _1077) + (_1083 * t);\n    }\n    float3 q = p;\n    float _1146 = dot(r, axis);\n    bool _1154;\n    if (_1064)\n    {\n        _1154 = abs(_1146) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1154 = _1064;\n    }\n    if (_1154)\n    {\n        float _1164 = dot(c - p, axis) / _1146;\n        if (_1164 > 0.0)\n        {\n            q = p + (r * _1164);\n        }\n    }\n    float3 _1177 = q - c;\n    float2 xy = float2(dot(_1177, ru), dot(_1177, uu));\n    if (shape > 0.5)\n    {\n        float _1192 = length(xy);\n        if (_1192 > hx)\n        {\n            xy *= (hx / _1192);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _725 = abs(d);\n    float _727 = _725.x;\n    float _729 = _725.y;\n    bool _730 = _727 >= _729;\n    bool _738;\n    if (_730)\n    {\n        _738 = _727 >= _725.z;\n    }\n    else\n    {\n        _738 = _730;\n    }\n    int _739;\n    if (_738)\n    {\n        _739 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _753;\n        if (_729 >= _725.z)\n        {\n            _753 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _753 = (d.z > 0.0) ? 4 : 5;\n        }\n        _739 = _753;\n    }\n    return _739;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _984 = dot(d, right);\n    float _988 = dot(d, up);\n    float _999;\n    if (((_984 * _984) + (_988 * _988)) > 1.0000000133514319600180897396058e-10)\n    {\n        _999 = precise::atan2(_988, _984) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _999 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_999 - floor(_999)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1230 = fa_light_base(param, _851);\n    bool _1234 = _851.fa_ambient.w > 4.5;\n    int param_1 = _1230;\n    float4 _1238 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1230 + 1;\n    float4 _1243 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1246 = _1243.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1258 = _1234 && (_1246 > 2.5);\n    fa_light_is_area = _1258;\n    bool _1260 = _1246 < 0.5;\n    float3 l;\n    if (_1260)\n    {\n        l = fast::normalize(_1238.xyz);\n        if (_1234)\n        {\n            int param_3 = _1230 + 6;\n            float4 _1274 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1274.z > 0.5)\n            {\n                int param_4 = _1230 + 4;\n                float4 _1284 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1230 + 5;\n                float4 _1289 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1274.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1284.xyz) * _1284.w, (-dot(world_pos, _1289.xyz)) * _1289.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1319 = _1238.xyz;\n        float3 _1321 = _1319 - world_pos;\n        float3 to_light = _1321;\n        float _1324 = length(_1321);\n        float reach = _1324;\n        bool front = true;\n        if (_1258)\n        {\n            int param_8 = _1230 + 7;\n            reach = fast::max(_1324 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1230 + 4;\n            float4 _1347 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1230 + 5;\n            float4 _1352 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1230 + 6;\n            float4 _1357 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1358 = _1357.w;\n            int param_12 = _1230 + 2;\n            float3 _1365 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1367 = _1358 > 1.5;\n            bool _1375;\n            if (!_1367)\n            {\n                _1375 = dot(_1365, to_light) < 0.0;\n            }\n            else\n            {\n                _1375 = _1367;\n            }\n            front = _1375;\n            float3 r = float3(0.0);\n            bool _1382 = _851.fa_stereo_px.x > 0.0;\n            bool _1393;\n            if (_1382)\n            {\n                _1393 = gl_FragCoord.x >= _851.fa_stereo_px.x;\n            }\n            else\n            {\n                _1393 = _1382;\n            }\n            float4 _1394;\n            if (_1393)\n            {\n                _1394 = _851.fa_camera_pos_r;\n            }\n            else\n            {\n                _1394 = _851.fa_camera_pos;\n            }\n            float3 _1407 = _1394.xyz - world_pos;\n            bool _1411 = dot(n, n) > 0.5;\n            bool _1419;\n            if (_1411)\n            {\n                _1419 = dot(_1407, _1407) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1419 = _1411;\n            }\n            if (_1419)\n            {\n                r = reflect(-fast::normalize(_1407), fast::normalize(n));\n            }\n            float3 param_13 = _1319;\n            float3 param_14 = _1365;\n            float3 param_15 = _1347.xyz;\n            float3 param_16 = _1352.xyz;\n            float param_17 = _1347.w;\n            float param_18 = _1352.w;\n            float param_19 = _1358;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1455 = length(to_light);\n        dist = _1455;\n        l = to_light / float3(fast::max(_1455, 9.9999997473787516355514526367188e-05));\n        float _1469 = reach / fast::max(_1238.w, 0.001000000047497451305389404296875);\n        float _1475 = fast::clamp(1.0 - (_1469 * _1469), 0.0, 1.0);\n        float _1477;\n        if (front)\n        {\n            _1477 = _1475 * _1475;\n        }\n        else\n        {\n            _1477 = 0.0;\n        }\n        atten = _1477;\n        bool _1488 = _1246 < 2.5;\n        if ((_1246 > 1.5) && _1488)\n        {\n            int param_22 = _1230 + 2;\n            float4 _1496 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1506 = _1496.w;\n            int param_23 = _1230 + 3;\n            float4 _1511 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1512 = _1511.x;\n            float cos_inner = _1512;\n            if (_1512 > 1.5)\n            {\n                cos_inner = mix(_1506, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1506, cos_inner, dot(-l, fast::normalize(_1496.xyz)));\n        }\n        if (_1234 && (_1246 < 1.5))\n        {\n            int param_24 = _1230 + 6;\n            float4 _1536 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1536.z > 0.5)\n            {\n                float3 _1544 = -to_light;\n                int param_25 = _1230 + 4;\n                int param_26 = _1230 + 5;\n                float3 _1558 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1562 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1571 = float3(dot(_1544, _1558), dot(_1544, _1562), dot(_1544, cross(_1558, _1562)));\n                float3 param_27 = _1571;\n                int _1575 = fa_cube_face(param_27);\n                int param_28 = _1575;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1602 = float2(dot(_1571, cross(param_29, param_30)), dot(_1571, param_30)) / float2(fast::max(dot(_1571, param_29), 9.9999997473787516355514526367188e-05));\n                int _1606 = _1575 / 3;\n                float2 param_31 = _1536.xy + (float2(float(_1575 - (_1606 * 3)), float(_1606)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1602.x), 0.5 - (0.5 * _1602.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1230 + 7;\n            float4 _1636 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1636.z > 0.5)\n            {\n                int param_34 = _1230 + 2;\n                int param_35 = _1230 + 4;\n                int param_36 = _1230 + 5;\n                float2 param_37 = _1636.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1234 && _1488)\n            {\n                int param_42 = _1230 + 6;\n                float4 _1683 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1230 + 7;\n                float4 _1688 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1691 = _1683.z > 0.5;\n                bool _1698;\n                if (!_1691)\n                {\n                    _1698 = _1688.z > 0.5;\n                }\n                else\n                {\n                    _1698 = _1691;\n                }\n                if (_1698)\n                {\n                    int param_44 = _1230 + 2;\n                    float4 _1705 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1709 = fast::normalize(_1705.xyz);\n                    int param_45 = _1230 + 4;\n                    float4 _1714 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1230 + 5;\n                    float4 _1719 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1691)\n                    {\n                        float3 _1727 = -to_light;\n                        float _1734 = _1705.w;\n                        float _1750 = 0.5 / fast::max(dot(_1727, _1709) * (sqrt(fast::max(1.0 - (_1734 * _1734), 0.0)) / fast::max(_1734, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1683.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1727, _1714.xyz) * _1750), 0.5 - (dot(_1727, _1719.xyz) * _1750));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1688.z > 0.5)\n                    {\n                        float2 param_49 = _1688.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1709;\n                        float3 param_52 = _1714.xyz;\n                        float3 param_53 = _1719.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13003 = _1243.xyz * atten;\n    if (_1234)\n    {\n        _13003 *= fa_light_tint;\n    }\n    int _1819;\n    if (_1260)\n    {\n        _1819 = 0;\n    }\n    else\n    {\n        _1819 = ((_1246 > 1.5) && (_1246 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _13003, atten, 1.0, dist, _1819 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2575)\n{\n    float _2563;\n    if (i == 0)\n    {\n        _2563 = _2575.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2581;\n        if (i == 1)\n        {\n            _2581 = _2575.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2589;\n            if (i == 2)\n            {\n                _2589 = _2575.fa_shadow_split.z;\n            }\n            else\n            {\n                _2589 = _2575.fa_shadow_split.w;\n            }\n            _2581 = _2589;\n        }\n        _2563 = _2581;\n    }\n    return _2563;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2575)\n{\n    int param = (int(_2575.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2575)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3032 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2575);\n    int _3035 = entry & 3;\n    float _3038;\n    if (_3035 == 0)\n    {\n        _3038 = _3032.x;\n    }\n    else\n    {\n        float _3046;\n        if (_3035 == 1)\n        {\n            _3046 = _3032.y;\n        }\n        else\n        {\n            float _3054;\n            if (_3035 == 2)\n            {\n                _3054 = _3032.z;\n            }\n            else\n            {\n                _3054 = _3032.w;\n            }\n            _3046 = _3054;\n        }\n        _3038 = _3046;\n    }\n    return _3038;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2575)\n{\n    float _3081 = 0.125 * exp2(float(level0));\n    float _3087 = exp2(float(got - level0));\n    float _3110 = _3081 * _3087;\n    return float4(_2575.fa_vsm_win[got].xy + (floor((page + floor(((_2575.fa_vsm_win[level0].xy - _2575.fa_vsm_win[got].xy) / float2(_3081)) + float2(0.5))) / float2(_3087)) * _3110), _3110, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2575)\n{\n    float _3129 = 0.125 * exp2(float(level0));\n    float2 _3138 = floor((at - _2575.fa_vsm_win[level0].xy) / float2(_3129));\n    float _3140 = _3138.x;\n    bool _3141 = _3140 < 0.0;\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3138.y < 0.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3140 >= 64.0;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    bool _3162;\n    if (!_3155)\n    {\n        _3162 = _3138.y >= 64.0;\n    }\n    else\n    {\n        _3162 = _3155;\n    }\n    if (_3162)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3178 = (int2(_2575.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3138)) & int2(63);\n    int param = level0;\n    int param_1 = (_3178.y * 64) + _3178.x;\n    float _3190 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2575);\n    if (_3190 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3202 = (int(_3190 + 0.5) >> 14) & 15;\n    if (_3202 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3202;\n        float2 param_4 = _3138;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2575).xyz, _3190);\n    }\n    return float4(_2575.fa_vsm_win[level0].xy + (_3138 * _3129), _3129, _3190);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2575)\n{\n    int _3239 = int(found.w + 0.5);\n    int _3247 = (_3239 & 16383) - 1;\n    int _3253 = int(_2575.fa_vsm_az.w + 0.5);\n    float _3257 = found.z * 0.0078125;\n    float _3262;\n    if (_2575.fa_shadow_bias.y > 0.0)\n    {\n        _3262 = _2575.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3262 = found.z * 0.01171875;\n    }\n    float _3275 = _3262 * b.z;\n    int _3301 = _3247 / _3253;\n    float2 _3312 = float2(float(_3247 - (_3301 * _3253)), float(_3301)) * 136.0;\n    uv = ((_3312 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3275)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2575.fa_vsm_atlas.xy;\n    rect = float4((_3312 + float2(0.5)) / _2575.fa_vsm_atlas.xy, (_3312 + float2(135.5)) / _2575.fa_vsm_atlas.xy);\n    float _3346 = fast::max(_2575.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3351;\n    if (_2575.fa_shadow_bias.x > 0.0)\n    {\n        _3351 = _2575.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3351 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3275)) - _2575.fa_vsm_ax.w) * _2575.fa_vsm_ay.w, 0.0, 1.0) - ((_3351 * (1.0 + (0.5 * b.w))) / _3346), _3257, _3346, ((_3257 * fast::min(b.w, 3.0)) * 0.5) / _3346);\n    fa_vsm_fresh = float(_3239 >> 18);\n    return (_3239 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2575)\n{\n    float _2879 = fast::max(_2575.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2884 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2890 = sqrt(1.0 - (_2884 * _2884));\n    float _2898 = fast::min(_2890 / fast::max(_2884, 0.20000000298023223876953125), 4.0);\n    float _2903;\n    if (_2575.fa_shadow_bias.y > 0.0)\n    {\n        _2903 = _2575.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2903 = 1.5 * _2575.fa_shadow_info[ci].x;\n    }\n    float4 _2928 = _2575.fa_shadow_mat[ci] * float4(world + (n * (_2903 * _2890)), 1.0);\n    rect = _2575.fa_shadow_rect[ci];\n    uv = _2928.xy;\n    z = float4(0.0);\n    float _2936 = _2928.x;\n    bool _2939 = _2936 < rect.x;\n    bool _2948;\n    if (!_2939)\n    {\n        _2948 = _2936 > rect.z;\n    }\n    else\n    {\n        _2948 = _2939;\n    }\n    bool _2957;\n    if (!_2948)\n    {\n        _2957 = _2928.y < rect.y;\n    }\n    else\n    {\n        _2957 = _2948;\n    }\n    bool _2966;\n    if (!_2957)\n    {\n        _2966 = _2928.y > rect.w;\n    }\n    else\n    {\n        _2966 = _2957;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2928.z > 1.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    if (_2973)\n    {\n        return false;\n    }\n    float _2982;\n    if (_2575.fa_shadow_bias.x > 0.0)\n    {\n        _2982 = _2575.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2982 = 1.5 * _2575.fa_shadow_info[ci].x;\n    }\n    z = float4(_2928.z - ((_2982 * (1.0 + (0.5 * _2898))) / _2879), _2575.fa_shadow_info[ci].x, _2879, ((_2575.fa_shadow_info[ci].x * fast::min(_2898, 3.0)) * 0.5) / _2879);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2622 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2626;\n    if (conv.x < 0.5)\n    {\n        _2626 = _2622;\n    }\n    else\n    {\n        _2626 = (conv.y * conv.z) / (conv.z - (_2622 * (conv.z - conv.y)));\n    }\n    return _2626;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _851, thread float4& gl_FragCoord)\n{\n    float _2524;\n    if (gl_FragCoord.x >= _851.fa_stereo_px.x)\n    {\n        _2524 = _851.fa_stereo_px.x;\n    }\n    else\n    {\n        _2524 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2524, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _851, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2575, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2672 = fa_shadow_noise(_851, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2678 = float2(cos(_2672), sin(_2672));\n    float2 dir = _2678;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2687;\n        if (k < 0.0)\n        {\n            _2687 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2687 = k;\n        }\n        float _2710 = fast::clamp((_2687 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2728 = sqrt((float(i) + 0.5) * 0.0625) * _2710;\n            float2 param_3 = uv + (dir * (_2575.fa_shadow_bias.zw * _2728));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2742 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2742 < (zr - (_2728 * plane)))\n            {\n                sum += _2742;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2770 = sum / cnt;\n        float _2780;\n        if (k < 0.0)\n        {\n            _2780 = (-k) / fast::max(_2770, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2780 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2770, 0.0) * unit) * _2780) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2678;\n    }\n    float lit = 0.0;\n    int _2814 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2814; i_1++)\n    {\n        float _2833 = sqrt((float(i_1) + 0.5) / float(_2814)) * radius;\n        float2 param_7 = uv + (dir * (_2575.fa_shadow_bias.zw * _2833));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2833 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2814);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2575, texture2d<float> fa_shadow_tex)\n{\n    if (_851.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4335 = int(_2575.fa_shadow_cfg.x + 0.5);\n    if (_4335 < 1)\n    {\n        return 1.0;\n    }\n    bool _4344 = _2575.fa_shadow_lcfg.y > 0.5;\n    float _4354 = dot(world - _2575.fa_shadow_eye.xyz, _2575.fa_shadow_fwd.xyz);\n    float _4357;\n    if (_4344)\n    {\n        _4357 = _2575.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4335 - 1;\n        _4357 = fa_shadow_split_at(param, _2575);\n    }\n    if (_4354 > _4357)\n    {\n        return 1.0;\n    }\n    int _4379 = int(_2575.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4344)\n    {\n        int _4396 = int(_2575.fa_vsm_sel.w + 0.5);\n        float _4411 = log2(fast::max(((_2575.fa_vsm_sel.x * _4354) + _2575.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2575.fa_vsm_sel.z;\n        int _4416 = clamp(int(floor(_4411)), 0, _4396);\n        own = _4416;\n        if (((_2575.fa_shadow_cfg.y > 0.0) && (_4411 > 0.0)) && (_4416 < _4396))\n        {\n            t = fast::clamp((fract(_4411) - (1.0 - _2575.fa_shadow_cfg.y)) / _2575.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4441 = (_4379 == 2) && (own < _4396);\n        wide = _4441;\n        int _4443;\n        if (_4441)\n        {\n            _4443 = min((own + 2), _4396);\n        }\n        else\n        {\n            _4443 = own;\n        }\n        m = _4443;\n        end = _4396 + 1;\n        tries = _4396 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4459 = _4335 > 1;\n        bool _4466;\n        if (_4459)\n        {\n            _4466 = _4354 > _2575.fa_shadow_split.x;\n        }\n        else\n        {\n            _4466 = _4459;\n        }\n        if (_4466)\n        {\n            m = 1;\n        }\n        bool _4470 = _4335 > 2;\n        bool _4477;\n        if (_4470)\n        {\n            _4477 = _4354 > _2575.fa_shadow_split.y;\n        }\n        else\n        {\n            _4477 = _4470;\n        }\n        if (_4477)\n        {\n            m = 2;\n        }\n        bool _4481 = _4335 > 3;\n        bool _4488;\n        if (_4481)\n        {\n            _4488 = _4354 > _2575.fa_shadow_split.z;\n        }\n        else\n        {\n            _4488 = _4481;\n        }\n        if (_4488)\n        {\n            m = 3;\n        }\n        int _4492 = min(_4335, 4);\n        end = _4492;\n        tries = _4492;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4344)\n    {\n        pa = float4(dot(world, _2575.fa_vsm_ax.xyz), dot(world, _2575.fa_vsm_ay.xyz), dot(n, _2575.fa_vsm_ax.xyz), dot(n, _2575.fa_vsm_ay.xyz));\n        float _4528 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4534 = sqrt(1.0 - (_4528 * _4528));\n        pb = float4(dot(world, _2575.fa_vsm_az.xyz), dot(n, _2575.fa_vsm_az.xyz), _4534, fast::min(_4534 / fast::max(_4528, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4627;\n    int _4698;\n    float _4726;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4344)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4581 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2575);\n            float _4583 = _4581.w;\n            bool _4584 = _4583 >= 0.0;\n            has = _4584;\n            none = (_4583 > (-1.5)) && (!_4584);\n            if (_4584)\n            {\n                float4 param_3 = _4581;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4604 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2575);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4604;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4620 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2575);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4620;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4627 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4627 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4379;\n            float param_25 = _2575.fa_shadow_cfg.w;\n            float param_26 = _4627;\n            float _4669 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _851, fa_shadow_smp, gl_FragCoord, _2575, fa_shadow_tex);\n            v = _4669;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4698 = end;\n            }\n            else\n            {\n                _4698 = m + 1;\n            }\n            m = _4698;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4344)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2575.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4726 = fa_shadow_split_at(param_27, _2575);\n                }\n                else\n                {\n                    _4726 = _2575.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4745 = _2575.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2575) - _4726, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4354 - (fa_shadow_split_at(param_29, _2575) - _4745)) / _4745, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4344)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4344)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4794 = fast::max(_2575.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2575.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4354 - (_2575.fa_shadow_split.x - _4794)) / _4794, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4815;\n        if ((found + 1) < _4335)\n        {\n            _4815 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4815 = 1.0;\n        }\n        s = mix(s, _4815, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2575, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4987 = _851.fa_ct_b.y > 0.5;\n    bool _4993;\n    if (_4987)\n    {\n        _4993 = _851.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4993 = _4987;\n    }\n    if (_4993)\n    {\n        float _5007 = dot(_851.fa_ct_fwd.xyz, fa_world_pos) + _851.fa_ct_fwd.w;\n        float4 _5015 = float4(fa_world_pos, 1.0);\n        float _5021 = dot(_851.fa_ct_vpw, _5015);\n        if (_5021 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5040 = float2(dot(_851.fa_ct_vpx, _5015), dot(_851.fa_ct_vpy, _5015)) / float2(_5021);\n            float _5045 = (_5040.x * 0.5) + 0.5;\n            float _5049;\n            if (_851.fa_ct_a.y > 0.5)\n            {\n                _5049 = (_5040.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5049 = 0.5 - (_5040.y * 0.5);\n            }\n            bool _5065 = _5045 >= 0.0;\n            bool _5071;\n            if (_5065)\n            {\n                _5071 = _5045 < 1.0;\n            }\n            else\n            {\n                _5071 = _5065;\n            }\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5049 >= 0.0;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5049 < 1.0;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            if (_5083)\n            {\n                float4 _5108 = fa_screen_tex.read(uint2(clamp(int2(float2(_5045, _5049) * _851.fa_ct_a.zw), int2(0), int2(_851.fa_ct_a.zw) - int2(1))), 0);\n                bool _5111 = _5108.w > 0.5;\n                bool _5127;\n                if (_5111)\n                {\n                    _5127 = abs(_5007 - _5108.x) <= (((0.00200000009499490261077880859375 * _5007) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5127 = _5111;\n                }\n                if (_5127)\n                {\n                    rt_hit = true;\n                    rt_vis = _5108.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5134 = !rt_hit;\n    bool _5141;\n    if (!_5134)\n    {\n        _5141 = _851.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5141 = _5134;\n    }\n    if (_5141)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5150 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _851, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2575, fa_shadow_tex);\n        sun = _5150;\n    }\n    if (rt_hit)\n    {\n        float _5157;\n        if (_851.fa_ct_b.z > 0.5)\n        {\n            _5157 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5157 = rt_vis;\n        }\n        return _5157;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _5180 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _5183 = _5180.w > 0.5;\n    bool _5193;\n    if (_5183)\n    {\n        _5193 = abs(d - _5180.x) <= tol;\n    }\n    else\n    {\n        _5193 = _5183;\n    }\n    if (_5193)\n    {\n        best = fast::min(best, mod(floor(_5180.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2575)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3410 = int(face.y + 0.5);\n    int _3421 = 32 >> _3410;\n    int _3424 = 32 >> ((want < _3410) ? _3410 : want);\n    int n = _3424;\n    float2 _3436 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3448 = int2(fast::clamp(floor(_3436 * float(_3424)), float2(0.0), float2(float(_3424 - 1))));\n    int2 page = _3448;\n    int _3466 = (((((_3421 * _3421) - (_3424 * _3424)) * 4) / 3) + (_3448.y * _3424)) + _3448.x;\n    int param = int(face.x + 0.5) + (_3466 >> 2);\n    float4 _3476 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3479 = _3466 & 3;\n    float _3483;\n    if (_3479 == 0)\n    {\n        _3483 = _3476.x;\n    }\n    else\n    {\n        float _3491;\n        if (_3479 == 1)\n        {\n            _3491 = _3476.y;\n        }\n        else\n        {\n            float _3499;\n            if (_3479 == 2)\n            {\n                _3499 = _3476.z;\n            }\n            else\n            {\n                _3499 = _3476.w;\n            }\n            _3491 = _3499;\n        }\n        _3483 = _3491;\n    }\n    if (_3483 < 0.5)\n    {\n        return -1;\n    }\n    int _3518 = int(_3483 + 0.5);\n    int _3522 = (_3518 >> 14) & 15;\n    int _3524 = 32 >> _3522;\n    n = _3524;\n    float _3527 = float(_3524);\n    page = int2(fast::clamp(floor(_3436 * _3527), float2(0.0), float2(float(_3524 - 1))));\n    int _3539 = (_3518 & 16383) - 1;\n    int _3544 = int(_2575.fa_vsm_az.w + 0.5);\n    float _3555 = ((2.0 * face.z) * q.z) / (_3527 * 128.0);\n    float _3560;\n    if (biases.y > 0.0)\n    {\n        _3560 = biases.y;\n    }\n    else\n    {\n        _3560 = 1.5 * _3555;\n    }\n    float3 _3574 = q + (dq * _3560);\n    float _3582 = _3574.z;\n    int _3602 = _3539 / _3544;\n    float2 _3612 = float2(float(_3539 - (_3602 * _3544)), float(_3602)) * 136.0;\n    uv = ((_3612 + float2(4.0)) + fast::clamp(((((_3574.xy / float2((2.0 * face.z) * fast::max(_3582, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2575.fa_vsm_atlas.xy;\n    rect = float4((_3612 + float2(0.5)) / _2575.fa_vsm_atlas.xy, (_3612 + float2(135.5)) / _2575.fa_vsm_atlas.xy);\n    float _3642;\n    if (biases.x > 0.0)\n    {\n        _3642 = biases.x;\n    }\n    else\n    {\n        _3642 = 1.5 * _3555;\n    }\n    z = float4(_3582 - (_3642 * (1.0 + (0.5 * biases.z))), _3555, (_3555 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3518 >> 18);\n    return _3522;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2575, texture2d<float> fa_shadow_tex)\n{\n    bool _3676 = _851.fa_pbr.z < 0.5;\n    bool _3683;\n    if (!_3676)\n    {\n        _3683 = _2575.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3683 = _3676;\n    }\n    if (_3683)\n    {\n        return 1.0;\n    }\n    int param = (int(_2575.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3696 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3697 = _3696.x;\n    if (_3697 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3706 = int(_3697 + 0.5);\n    int param_1 = _3706;\n    float4 _3710 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3706 + 1;\n    float4 _3715 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3718 = _3710.y;\n    if (_3718 > 0.0)\n    {\n        float _3735 = 1.0 - smoothstep(0.75 * _3718, _3718, length(world - _2575.fa_shadow_eye.xyz));\n        fade = _3735;\n        if (_3735 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3743 = _3710.x;\n    bool _3744 = _3743 > 2.5;\n    int face = 0;\n    bool _3748 = _3743 > 3.5;\n    bool _3760;\n    if (!_3748)\n    {\n        bool _3753 = !_3744;\n        bool _3759;\n        if (_3753)\n        {\n            _3759 = _3743 > 1.5;\n        }\n        else\n        {\n            _3759 = _3753;\n        }\n        _3760 = _3759;\n    }\n    else\n    {\n        _3760 = _3748;\n    }\n    if (_3760)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3774 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3780 = sqrt(1.0 - (_3774 * _3774));\n    int _3785 = int(_3710.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3744)\n    {\n        int param_4 = _3706 + 2;\n        float4 _3804 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3706 + 3) + face;\n        float4 _3811 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3811.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3822 = world - lpos;\n        float3 axis;\n        if (_3748)\n        {\n            int param_6 = face;\n            float3 param_7 = _3822;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3780;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3706 + 4;\n            float3 _3852 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3706 + 5;\n            float3 _3858 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3706 + 6;\n            float3 _3864 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3822, _3852), dot(_3822, _3858), dot(_3822, _3864));\n            float3 _3884 = float3(dot(n, _3852), dot(n, _3858), dot(n, _3864));\n            axis = _3884;\n            dq = _3884 * _3780;\n        }\n        planes = _3804.xy;\n        bool _3894 = q.z < _3804.x;\n        bool _3903;\n        if (!_3894)\n        {\n            _3903 = q.z > planes.y;\n        }\n        else\n        {\n            _3903 = _3894;\n        }\n        bool _3916;\n        if (!_3903)\n        {\n            _3916 = abs(q.x) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3916 = _3903;\n        }\n        bool _3929;\n        if (!_3916)\n        {\n            _3929 = abs(q.y) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3929 = _3916;\n        }\n        if (_3929)\n        {\n            return 1.0;\n        }\n        float _3936 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3715.xy, fast::min(sqrt(1.0 - (_3936 * _3936)) / fast::max(abs(dot(n, _3822)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3811.xy, _3804.w, 0.0);\n        int _4009 = clamp(int(floor(log2(fast::max(fast::max((_2575.fa_vsm_sel.x * dot(world - _2575.fa_shadow_eye.xyz, _2575.fa_shadow_fwd.xyz)) + _2575.fa_vsm_sel.y, 0.0) / fast::max(_3804.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3715.z)), int(_3811.z + 0.5), 5);\n        own = _4009;\n        bool _4014 = (_3785 == 2) && (_4009 < 5);\n        wide = _4014;\n        tries = _4014 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4023 = (_3706 + 2) + (face * 6);\n        int param_15 = _4023;\n        int param_16 = _4023 + 1;\n        int param_17 = _4023 + 3;\n        float4 _4037 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _4023 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _4023 + 5;\n        float4 _4046 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _4058 = _4046.x * fast::max(dot(_4037, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4075 = fast::clamp(dot(n, _4037.xyz), -1.0, 1.0);\n        float _4094 = fast::min(sqrt(1.0 - (_4075 * _4075)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4037, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4097 = _3715.y;\n        float _4099;\n        if (_4097 > 0.0)\n        {\n            _4099 = _4097;\n        }\n        else\n        {\n            _4099 = 1.5 * _4058;\n        }\n        float4 _4119 = float4(world + (n * (_4099 * _3780)), 1.0);\n        float _4123 = dot(_4037, _4119);\n        if (_4123 < _4046.y)\n        {\n            return 1.0;\n        }\n        float2 _4140 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _4119), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _4119)) / float2(_4123);\n        uv = _4140;\n        bool _4145 = _4140.x < rect.x;\n        bool _4154;\n        if (!_4145)\n        {\n            _4154 = uv.x > rect.z;\n        }\n        else\n        {\n            _4154 = _4145;\n        }\n        bool _4163;\n        if (!_4154)\n        {\n            _4163 = uv.y < rect.y;\n        }\n        else\n        {\n            _4163 = _4154;\n        }\n        bool _4172;\n        if (!_4163)\n        {\n            _4172 = uv.y > rect.w;\n        }\n        else\n        {\n            _4172 = _4163;\n        }\n        if (_4172)\n        {\n            return 1.0;\n        }\n        float _4178 = _3715.x;\n        float _4180;\n        if (_4178 > 0.0)\n        {\n            _4180 = _4178;\n        }\n        else\n        {\n            _4180 = 1.5 * _4058;\n        }\n        z = float4(_4123 - (_4180 * (1.0 + (0.5 * _4094))), _4058, (_4058 * fast::min(_4094, 3.0)) * 0.5, 0.0);\n        planes = _4046.yz;\n    }\n    float s = -1.0;\n    int _4220;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4252;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3744)\n        {\n            if (wide)\n            {\n                _4220 = min((own + 2), 5);\n            }\n            else\n            {\n                _4220 = own;\n            }\n            int param_20 = _4220;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4241 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2575);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4241;\n            if (_4241 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4252 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4252 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3785;\n        float param_37 = _3710.w;\n        float param_38 = _4252;\n        float _4295 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _851, fa_shadow_smp, gl_FragCoord, _2575, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4295 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4295;\n        if (_3744)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4315;\n    if (s < 0.0)\n    {\n        _4315 = 1.0;\n    }\n    else\n    {\n        _4315 = mix(1.0, s, fade);\n    }\n    return _4315;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2575, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5213 = _851.fa_ct_b.w > 0.5;\n    bool _5219;\n    if (_5213)\n    {\n        _5219 = _851.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5219 = _5213;\n    }\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = _2575.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    if (_5225)\n    {\n        int param = (int(_2575.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5237 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5238 = _5237.z;\n        if (_5238 > 0.5)\n        {\n            traced = true;\n            float _5251 = dot(_851.fa_ct_fwd.xyz, world) + _851.fa_ct_fwd.w;\n            float _5257 = ((0.00200000009499490261077880859375 * _5251) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5263 = float4(world, 1.0);\n            float _5268 = dot(_851.fa_ct_vpw, _5263);\n            if (_5268 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5285 = float2(dot(_851.fa_ct_vpx, _5263), dot(_851.fa_ct_vpy, _5263)) / float2(_5268);\n                float _5290 = (_5285.x * 0.5) + 0.5;\n                float _5294;\n                if (_851.fa_ct_a.y > 0.5)\n                {\n                    _5294 = (_5285.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5294 = 0.5 - (_5285.y * 0.5);\n                }\n                bool _5310 = _5290 >= 0.0;\n                bool _5316;\n                if (_5310)\n                {\n                    _5316 = _5290 < 1.0;\n                }\n                else\n                {\n                    _5316 = _5310;\n                }\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5294 >= 0.0;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5294 < 1.0;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                if (_5328)\n                {\n                    int2 _5335 = int2(_851.fa_ct_a.zw);\n                    int2 _5346 = clamp(int2(float2(_5290, _5294) * _851.fa_ct_a.zw), int2(0), _5335 - int2(1));\n                    float _5350;\n                    if (_5238 < 1.5)\n                    {\n                        _5350 = 1.0;\n                    }\n                    else\n                    {\n                        _5350 = (_5238 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5365 = fa_screen_tex.read(uint2(_5346), 0);\n                    bool _5368 = _5365.w > 0.5;\n                    bool _5378;\n                    if (_5368)\n                    {\n                        _5378 = abs(_5251 - _5365.x) <= _5257;\n                    }\n                    else\n                    {\n                        _5378 = _5368;\n                    }\n                    if (_5378)\n                    {\n                        best = mod(floor(_5365.z / _5350), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5346 + int2(-1);\n                        int2 param_2 = _5335;\n                        float param_3 = _5251;\n                        float param_4 = _5257;\n                        float param_5 = _5350;\n                        float param_6 = best;\n                        float _5403 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5403;\n                        int2 param_7 = _5346 + int2(0, -1);\n                        int2 param_8 = _5335;\n                        float param_9 = _5251;\n                        float param_10 = _5257;\n                        float param_11 = _5350;\n                        float param_12 = _5403;\n                        float _5418 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5418;\n                        int2 param_13 = _5346 + int2(1, -1);\n                        int2 param_14 = _5335;\n                        float param_15 = _5251;\n                        float param_16 = _5257;\n                        float param_17 = _5350;\n                        float param_18 = _5418;\n                        float _5433 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5433;\n                        int2 param_19 = _5346 + int2(-1, 0);\n                        int2 param_20 = _5335;\n                        float param_21 = _5251;\n                        float param_22 = _5257;\n                        float param_23 = _5350;\n                        float param_24 = _5433;\n                        float _5448 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5448;\n                        int2 param_25 = _5346 + int2(1, 0);\n                        int2 param_26 = _5335;\n                        float param_27 = _5251;\n                        float param_28 = _5257;\n                        float param_29 = _5350;\n                        float param_30 = _5448;\n                        float _5463 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5463;\n                        int2 param_31 = _5346 + int2(-1, 1);\n                        int2 param_32 = _5335;\n                        float param_33 = _5251;\n                        float param_34 = _5257;\n                        float param_35 = _5350;\n                        float param_36 = _5463;\n                        float _5478 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5478;\n                        int2 param_37 = _5346 + int2(0, 1);\n                        int2 param_38 = _5335;\n                        float param_39 = _5251;\n                        float param_40 = _5257;\n                        float param_41 = _5350;\n                        float param_42 = _5478;\n                        float _5493 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5493;\n                        int2 param_43 = _5346 + int2(1);\n                        int2 param_44 = _5335;\n                        float param_45 = _5251;\n                        float param_46 = _5257;\n                        float param_47 = _5350;\n                        float param_48 = _5493;\n                        float _5508 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5508;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5511 = !traced;\n    bool _5518;\n    if (!_5511)\n    {\n        _5518 = _851.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5518 = _5511;\n    }\n    if (_5518)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5531 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _851, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2575, fa_shadow_tex);\n        m = _5531;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2575, texture2d<float> fa_screen_tex)\n{\n    bool _7663 = _851.fa_ct_a.x < 0.5;\n    bool _7670;\n    if (!_7663)\n    {\n        _7670 = _2575.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _7670 = _7663;\n    }\n    if (_7670)\n    {\n        return 1.0;\n    }\n    int param = (int(_2575.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _7683 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _7684 = _7683.y;\n    float len = _7684;\n    if (_7684 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7694 = _851.fa_stereo_px.x > 0.0;\n    bool _7702;\n    if (_7694)\n    {\n        _7702 = gl_FragCoord.x >= _851.fa_stereo_px.x;\n    }\n    else\n    {\n        _7702 = _7694;\n    }\n    float4 _7703;\n    if (_7702)\n    {\n        _7703 = _851.fa_camera_pos_r;\n    }\n    else\n    {\n        _7703 = _851.fa_camera_pos;\n    }\n    float _7714 = length(world - _7703.xyz);\n    float _7723 = 1.0 - smoothstep(0.5 * _851.fa_ct_b.x, _851.fa_ct_b.x, _7714);\n    if (_7723 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7729 = len;\n    float _7732 = fast::min(_7729, 0.89999997615814208984375 * dist);\n    len = _7732;\n    float _7737 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7714);\n    float _7742 = _7737 + (0.5 * _7732);\n    float3 _7748 = world + (gn * _7737);\n    float _7750 = fa_shadow_noise(_851, gl_FragCoord);\n    float occ = 0.0;\n    float _7811;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7765 = (float(k) + _7750) * 0.083333335816860198974609375;\n        float3 _7773 = _7748 + (l * (_7765 * len));\n        float4 _7779 = float4(_7773, 1.0);\n        float _7784 = dot(_851.fa_ct_vpw, _7779);\n        if (_7784 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _7802 = float2(dot(_851.fa_ct_vpx, _7779), dot(_851.fa_ct_vpy, _7779)) / float2(_7784);\n        float _7806 = _7802.x * 0.5;\n        float _7807 = _7806 + 0.5;\n        if (_851.fa_ct_a.y > 0.5)\n        {\n            _7811 = (_7802.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7811 = 0.5 - (_7802.y * 0.5);\n        }\n        bool _7827 = _7807 < 0.0;\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7807 >= 1.0;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7811 < 0.0;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        bool _7848;\n        if (!_7841)\n        {\n            _7848 = _7811 >= 1.0;\n        }\n        else\n        {\n            _7848 = _7841;\n        }\n        if (_7848)\n        {\n            break;\n        }\n        float4 _7872 = fa_screen_tex.read(uint2(clamp(int2(float2(_7807, _7811) * _851.fa_ct_a.zw), int2(0), int2(_851.fa_ct_a.zw) - int2(1))), 0);\n        if (_7872.w < 0.5)\n        {\n            continue;\n        }\n        float _7890 = (dot(_851.fa_ct_fwd.xyz, _7773) + _851.fa_ct_fwd.w) - _7872.x;\n        if ((_7890 > _7737) && (_7890 < _7742))\n        {\n            occ = fast::max(occ, (1.0 - (_7765 * _7765)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_7807, 0.5 - _7806), fast::min(_7811, 1.0 - _7811))));\n        }\n    }\n    return 1.0 - (occ * _7723);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2575, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _8555 = fa_baked_keep(param, _851, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_8555 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _851, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8581 = fa_light_sample_n(param_2, param_3, param_4, _851, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _13086 = _8581.color;\n    float _13087 = _8581.attenuation;\n    float _13088 = _8581.shadow;\n    bool _8585 = shadow_always || fa_light_is_area;\n    bool _8592;\n    if (!_8585)\n    {\n        _8592 = _2575.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _8592 = _8585;\n    }\n    bool _8601;\n    if (!_8592)\n    {\n        _8601 = dot(seen, _8581.direction) > 0.0;\n    }\n    else\n    {\n        _8601 = _8592;\n    }\n    bool _8610;\n    if (!_8601)\n    {\n        _8610 = dot(coat, _8581.direction) > 0.0;\n    }\n    else\n    {\n        _8610 = _8601;\n    }\n    bool _8617;\n    if (_8610)\n    {\n        _8617 = _8581.type == 0;\n    }\n    else\n    {\n        _8617 = _8610;\n    }\n    if (_8617 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8581.direction;\n        float _8628 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _851, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2575, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _13088 = _8628;\n        _13086 *= _8628;\n    }\n    else\n    {\n        bool _8643;\n        if (_8610)\n        {\n            _8643 = _8581.type != 0;\n        }\n        else\n        {\n            _8643 = _8610;\n        }\n        bool _8649;\n        if (_8643)\n        {\n            _8649 = _13087 > 0.0;\n        }\n        else\n        {\n            _8649 = _8643;\n        }\n        if (_8649)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _851);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8581.direction;\n            float _8668 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _851, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2575, fa_shadow_tex, fa_screen_tex);\n            _13088 = _8668;\n            _13086 *= _8668;\n        }\n    }\n    bool _8682;\n    if (_8610)\n    {\n        _8682 = _851.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _8682 = _8610;\n    }\n    bool _8688;\n    if (_8682)\n    {\n        _8688 = _13087 > 0.0;\n    }\n    else\n    {\n        _8688 = _8682;\n    }\n    if (_8688)\n    {\n        float _8695;\n        if (_8581.type == 0)\n        {\n            _8695 = 1000000000.0;\n        }\n        else\n        {\n            _8695 = _8581._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8581.direction;\n        float param_18 = _8695;\n        float _8713 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _851, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2575, fa_screen_tex);\n        _13088 *= _8713;\n        _13086 *= _8713;\n    }\n    float _8726 = _13087;\n    float _8727 = _8726 * _8555;\n    _13087 = _8727;\n    float3 _8731 = _13086;\n    float3 _8732 = _8731 * _8555;\n    _13086 = _8732;\n    return LightSample{ _8581.direction, _8732, _8727, _13088, _8581._distance, _8581.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_tangent(thread const float3& n, thread const float3& v)\n{\n    float3 _8803 = v - (n * dot(v, n));\n    float3 t = _8803;\n    float _8807 = dot(_8803, _8803);\n    float l2 = _8807;\n    if (_8807 < 1.0000000133514319600180897396058e-10)\n    {\n        float3 _8817;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8817 = cross(n, float3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8817 = cross(n, float3(1.0, 0.0, 0.0));\n        }\n        t = _8817;\n        l2 = dot(_8817, _8817);\n    }\n    return t * rsqrt(l2);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_local(thread const float3& t1, thread const float3& n, thread const float3& p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ltc_uv(thread const float& roughness, thread const float& ndv)\n{\n    return ((float2(fast::clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(fast::clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + float2(0.5)) * float2(0.015625);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_oct_vertex(thread const int& j, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    float _9204;\n    if ((j == 0) || (j == 7))\n    {\n        _9204 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9214;\n        if ((j == 3) || (j == 4))\n        {\n            _9214 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9214 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9204 = _9214;\n    }\n    float _9235;\n    if ((j == 1) || (j == 2))\n    {\n        _9235 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9244;\n        if ((j == 5) || (j == 6))\n        {\n            _9244 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9244 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9235 = _9244;\n    }\n    return (pc + (ex * _9204)) + (ey * _9235);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ltc_edge_vector(thread const float3& a, thread const float3& b)\n{\n    float _8852 = dot(a, a);\n    float _8856 = dot(b, b);\n    if ((_8852 < 1.0000000195414813782625560981111e-24) || (_8856 < 1.0000000195414813782625560981111e-24))\n    {\n        return float3(0.0);\n    }\n    float3 _8870 = a * rsqrt(_8852);\n    float3 _8875 = b * rsqrt(_8856);\n    float _8879 = dot(_8870, _8875);\n    float _8882 = abs(_8879);\n    float g = (((((((((((0.0416471660137176513671875 * _8882) - 0.1924748718738555908203125) * _8882) + 0.4179156124591827392578125) * _8882) - 0.616057217121124267578125) * _8882) + 0.777722418308258056640625) * _8882) - 0.999542415142059326171875) * _8882) + 1.570791721343994140625;\n    if (_8879 < 0.0)\n    {\n        g = (3.1415927410125732421875 * rsqrt(fast::max(1.0 - (_8879 * _8879), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8870, _8875) * g;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ltc_clip_edge(thread const float3& a, thread const float3& b, thread float3& sum, thread float3& leave, thread float3& enter, thread float2& seen)\n{\n    bool _8939 = a.z > 0.0;\n    bool _8943 = b.z > 0.0;\n    if (_8939 && _8943)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8939 != _8943)\n        {\n            float3 _8978 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8978.z = 0.0;\n            if (_8939)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8978;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8978;\n                seen.x = 1.0;\n            }\n            else\n            {\n                float3 param_4 = _8978;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8978;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ltc_quad(thread const float4& abcd, thread const float3& p0, thread const float3& p1, thread const float3& p2, thread const float3& p3)\n{\n    float3 _9027 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9053 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9079 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9105 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = float3(0.0);\n    float3 leave = float3(0.0);\n    float3 enter = float3(0.0);\n    float3 param = _9027;\n    float3 param_1 = _9053;\n    float3 param_2 = float3(0.0);\n    float3 param_3 = float3(0.0);\n    float3 param_4 = float3(0.0);\n    float2 param_5 = float2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9053;\n    float3 param_7 = _9079;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9079;\n    float3 param_13 = _9105;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9105;\n    float3 param_19 = _9027;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_area_forms(thread const float4& m, thread const float& shape, thread const float3& pc, thread const float3& ex, thread const float3& ey)\n{\n    int _9273 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    float2 sum = float2(0.0);\n    int _9291;\n    for (int k = 0; k < (2 * _9273); k++)\n    {\n        bool _9288 = k >= _9273;\n        if (_9288)\n        {\n            _9291 = k - _9273;\n        }\n        else\n        {\n            _9291 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9273 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9337 = 2 * _9291;\n            int param_4 = _9337 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9337 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9337 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        float4 param_16 = select(float4(1.0, 0.0, 0.0, 1.0), m, bool4(_9288));\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9385 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9288)\n        {\n            float2 _13410 = sum;\n            _13410.y = _13410.y + _9385;\n            sum = _13410;\n        }\n        else\n        {\n            float2 _13413 = sum;\n            _13413.x = _13413.x + _9385;\n            sum = _13413;\n        }\n    }\n    return abs(sum);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_shade(thread const int& li, thread const float3& world_pos, thread const float3& n, thread const float3& v, thread const float3& diffuse_color, thread const float3& f0, thread const float& f90, thread const float& roughness, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    int param = li;\n    int _9409 = fa_light_base(param, _851);\n    int param_1 = _9409;\n    int param_2 = _9409 + 1;\n    int param_3 = _9409 + 2;\n    int param_4 = _9409 + 4;\n    float4 _9431 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _9409 + 5;\n    float4 _9436 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    int param_6 = _9409 + 6;\n    float4 _9441 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n    float _9442 = _9441.w;\n    float3 _9447 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz - world_pos;\n    bool _9449 = _9442 < 1.5;\n    bool _9456;\n    if (_9449)\n    {\n        _9456 = dot(fast::normalize(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp).xyz), _9447) >= 0.0;\n    }\n    else\n    {\n        _9456 = _9449;\n    }\n    if (_9456)\n    {\n        return float3(0.0);\n    }\n    bool _9465 = (_9442 > 0.5) && _9449;\n    float _9469 = _9465 ? 1.0539000034332275390625 : 1.0;\n    float3 _9472 = _9431.xyz;\n    float _9474 = _9431.w;\n    float3 _9480 = _9436.xyz;\n    float _9482 = _9436.w;\n    float3 up = _9480 * (_9482 * _9469);\n    float _9488;\n    if (_9465)\n    {\n        _9488 = (3.1415927410125732421875 * _9474) * _9474;\n    }\n    else\n    {\n        _9488 = (4.0 * _9474) * _9482;\n    }\n    if (_9442 > 1.5)\n    {\n        float3 _9514 = cross(_9472, -_9447);\n        float3 perp = _9514;\n        float _9518 = dot(_9514, _9514);\n        float3 _9521;\n        if (_9518 > 1.0000000133514319600180897396058e-10)\n        {\n            _9521 = perp * rsqrt(_9518);\n        }\n        else\n        {\n            _9521 = _9480;\n        }\n        perp = _9521;\n        up = _9521 * _9482;\n    }\n    float _9542 = fast::max(_9488, 9.9999999747524270787835121154785e-07);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9552 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9552;\n    float3 param_10 = n;\n    float3 param_11 = _9447;\n    float3 param_12 = _9552;\n    float3 param_13 = n;\n    float3 param_14 = _9472 * (_9474 * _9469);\n    float3 param_15 = _9552;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9583 = fa_ltc_uv(param_18, param_19) * 64.0;\n    float2 param_20 = _9583;\n    float2 param_21 = _9583 + float2(64.0, 0.0);\n    float4 _9593 = fa_atlas_fetch(param_21, fa_light_atlas, fa_env_smp);\n    float4 param_22 = fa_atlas_fetch(param_20, fa_light_atlas, fa_env_smp);\n    float param_23 = _9442;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9605 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9605.x) + (((f0 * _9593.x) + ((float3(f90) - f0) * _9593.y)) * _9605.y)) * fa_light_texel(param_2, fa_light_tex, fa_shadow_smp).xyz) * ((((3.1415927410125732421875 * dot(_9447, _9447)) + _9542) / _9542) * window);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_light_rgb(thread const int& li, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _851) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_charlie(thread const float& alpha, thread const float& ndh)\n{\n    float _7274 = 1.0 / alpha;\n    return ((2.0 + _7274) * powr(sqrt(fast::max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7274)) * 0.15915493667125701904296875;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ashikhmin(thread const float& ndl, thread const float& ndv)\n{\n    return fast::clamp(0.25 / fast::max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_layers_coat(thread const FaLayers& L, thread const float3& l, thread const float3& h, thread const float& vdh)\n{\n    float _7309 = fast::max(dot(L.nc, l), 0.0);\n    float _7315 = fast::max(dot(L.nc, h), 0.0);\n    float _7324 = ((_7315 * _7315) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7324) * _7324)) * (0.5 / fast::max(mix((2.0 * _7309) * L.coat_ndv, _7309 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7309)) * _7309;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_layers(thread const FaLayers& L, thread const float3& base, thread const int& li, thread const float3& n, thread const float3& v, thread const float3& l, thread const float& ndv, thread const float& window, constant fa_mesh_fs_params& _851, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9642;\n    if (bool(L.sheen_on))\n    {\n        _9642 = L.sheen_scale;\n    }\n    else\n    {\n        _9642 = 1.0;\n    }\n    float3 result = base * (L.keep * _9642);\n    float3 _9655 = fast::normalize(l + v);\n    int param = li;\n    float3 _9666 = fa_light_rgb(param, _851, fa_light_tex, fa_shadow_smp) * window;\n    if (bool(L.sheen_on))\n    {\n        float _9675 = fast::max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = fast::max(dot(n, _9655), 0.0);\n        float param_3 = _9675;\n        float param_4 = ndv;\n        result += ((L.sheen * _9666) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9675)) * _9675) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9655;\n        float param_8 = fast::max(dot(v, _9655), 0.0);\n        result += (_9666 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_d_ggx_aniso(thread const float& ndh, thread const float& tdh, thread const float& bdh, thread const float& at, thread const float& ab)\n{\n    float _7177 = tdh / at;\n    float _7181 = bdh / ab;\n    float _7193 = ((_7177 * _7177) + (_7181 * _7181)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7193) * _7193);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_lambda_ggx_aniso(thread const float& n, thread const float& t, thread const float& b, thread const float& at, thread const float& ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / fast::max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_v_ggx_aniso(thread const float& ndl, thread const float& ndv, thread const float& tdv, thread const float& bdv, thread const float& tdl, thread const float& bdl, thread const float& at, thread const float& ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return fast::clamp(1.0 / ((4.0 * fast::max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_hair_spec(thread const FaLayers& L, thread const float3& n, thread const float3& h, thread const float3& fres, thread const float& a2)\n{\n    float _7377 = fast::clamp((2.0 / fast::max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7381 = fast::max(_7377 * 0.25, 1.0);\n    float _7403 = dot(fast::normalize(L.ht + (n * L.hair_shift)), h);\n    float _7407 = dot(fast::normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7403) * powr(sqrt(fast::max(1.0 - (_7403 * _7403), 0.0)), _7377)) * (_7377 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7407) * powr(sqrt(fast::max(1.0 - (_7407 * _7407), 0.0)), _7381)) * (_7381 + 2.0)) * 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_light(thread const FaLayers& L, thread const float3& diffuse_color, thread const float3& f0, thread const float3& n, thread const float3& v, thread const float3& l, thread const float3& h, thread const float& ndl, thread const float& ndv, thread const float& ndh, thread const float& vdh, thread const float& alpha, thread const float& a2)\n{\n    float _7454 = step(9.9999997473787516355514526367188e-05, ndl);\n    float3 _7467 = f0 + ((float3(L.f90) - f0) * powr(fast::clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7533 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7533) * _7533);\n        vis = 0.5 / fast::max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    float3 base = diffuse_color + ((_7467 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7454);\n    float lit_n = ndl;\n    if (bool(L.hair_on))\n    {\n        lit_n = fast::clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7467;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7467 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7454, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), float3(L.hair));\n    }\n    if (bool(L.sheen_on))\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7454));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += float3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_env_brdf(thread const float& rough, thread const float& ndv)\n{\n    float4 _6441 = (float4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + float4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6444 = _6441.x;\n    return (float2(-1.03999996185302734375, 1.03999996185302734375) * ((fast::min(_6444 * _6444, exp2((-9.27999973297119140625) * ndv)) * _6444) + _6441.y)) + _6441.zw;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_box_dir(thread const float3& d, thread const float4& posw, thread const float4& bx, thread const float4& by, thread const float4& bz, thread float3& fa_world_pos)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5876 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5883 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5890 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5896 = dot(bx.xyz, d);\n    float _5900 = dot(by.xyz, d);\n    float _5904 = dot(bz.xyz, d);\n    float _5910;\n    if (_5896 > 9.9999999747524270787835121154785e-07)\n    {\n        _5910 = (1.0 - _5876) / _5896;\n    }\n    else\n    {\n        float _5924;\n        if (_5896 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5924 = ((-1.0) - _5876) / _5896;\n        }\n        else\n        {\n            _5924 = 1000000015047466219876688855040.0;\n        }\n        _5910 = _5924;\n    }\n    float tx = _5910;\n    float _5941;\n    if (_5900 > 9.9999999747524270787835121154785e-07)\n    {\n        _5941 = (1.0 - _5883) / _5900;\n    }\n    else\n    {\n        float _5954;\n        if (_5900 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5954 = ((-1.0) - _5883) / _5900;\n        }\n        else\n        {\n            _5954 = 1000000015047466219876688855040.0;\n        }\n        _5941 = _5954;\n    }\n    float ty = _5941;\n    float _5970;\n    if (_5904 > 9.9999999747524270787835121154785e-07)\n    {\n        _5970 = (1.0 - _5890) / _5904;\n    }\n    else\n    {\n        float _5983;\n        if (_5904 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5983 = ((-1.0) - _5890) / _5904;\n        }\n        else\n        {\n            _5983 = 1000000015047466219876688855040.0;\n        }\n        _5970 = _5983;\n    }\n    float _5995 = tx;\n    float _5998 = (_5995 > 0.0) ? _5995 : 1000000015047466219876688855040.0;\n    tx = _5998;\n    float _5999 = ty;\n    float _6002 = (_5999 > 0.0) ? _5999 : 1000000015047466219876688855040.0;\n    ty = _6002;\n    float _6012 = fast::min(_5998, fast::min(_6002, (_5970 > 0.0) ? _5970 : 1000000015047466219876688855040.0));\n    if (_6012 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    float3 _6028 = (fa_world_pos + (d * _6012)) - posw.xyz;\n    float3 _6033;\n    if (dot(_6028, _6028) > 1.0000000133514319600180897396058e-10)\n    {\n        _6033 = fast::normalize(_6028);\n    }\n    else\n    {\n        _6033 = d;\n    }\n    return _6033;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_level(thread const float2& origin, thread const float& res, thread const int& lv, thread const float2& e, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5709;\n    if (lv == 0)\n    {\n        _5709 = 0.0;\n    }\n    else\n    {\n        _5709 = res + 2.0;\n    }\n    float _5719;\n    if (lv == 0)\n    {\n        _5719 = 0.0;\n    }\n    else\n    {\n        _5719 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return fa_probe_atlas.sample(fa_env_smp, ((((origin + float2(_5709, _5719)) + float2(1.0)) + (((e * 0.5) + float2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_radiance(thread const float2& origin, thread const float& res, thread const float3& d, thread const float& rough, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5765;\n    if (res > 64.5)\n    {\n        _5765 = 5.0;\n    }\n    else\n    {\n        _5765 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5780 = fast::clamp(rough, 0.0, 1.0) * (_5765 - 1.0);\n    int _5787 = int(fast::min(floor(_5780), _5765 - 2.0));\n    float _5792 = _5780 - float(_5787);\n    float3 param = d;\n    float2 _5796 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5787;\n    float2 param_4 = _5796;\n    float3 _5806 = fa_probe_level(param_1, param_2, param_3, param_4, fa_env_smp, fa_probe_atlas);\n    if (_5792 < 0.00200000009499490261077880859375)\n    {\n        return _5806;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5787 + 1;\n    float2 param_8 = _5796;\n    return mix(_5806, fa_probe_level(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas), float3(_5792));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_environment(thread const float3& d, thread const float& rough, constant fa_mesh_fs_params& _851, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float _6059 = (1.0 - _851.fa_rpa_tile.w) - _851.fa_rpb_tile.w;\n    float3 outc = float3(0.0);\n    bool _6063 = _6059 > 0.0005000000237487256526947021484375;\n    bool _6069;\n    if (_6063)\n    {\n        _6069 = _851.fa_env_sky.w < 0.5;\n    }\n    else\n    {\n        _6069 = _6063;\n    }\n    if (_6069)\n    {\n        float _6075 = rough * rough;\n        float _6104 = 0.60000002384185791015625 * _6075;\n        outc = mix(mix(_851.fa_env_horizon.xyz * 0.550000011920928955078125, mix(_851.fa_env_horizon.xyz, _851.fa_env_sky.xyz, float3(powr(fast::clamp(d.y * (1.0 - (0.699999988079071044921875 * _6075)), 0.0, 1.0), 0.550000011920928955078125))), float3(smoothstep((-0.0500000007450580596923828125) - _6104, 0.0500000007450580596923828125 + _6104, d.y))), ((_851.fa_env_sky.xyz + _851.fa_env_horizon.xyz) * 0.5) * 0.800000011920928955078125, float3(_6075 * 0.60000002384185791015625)) * _6059;\n    }\n    float4 _6168;\n    float4 _6189;\n    float4 _6203;\n    float4 _6217;\n    float4 _6231;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _851.fa_atlas.zw;\n        float res = 128.0;\n        float wgt = _6059;\n        bool _6158;\n        if (_6063)\n        {\n            _6158 = _851.fa_env_sky.w > 0.5;\n        }\n        else\n        {\n            _6158 = _6063;\n        }\n        bool run = _6158;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6168 = _851.fa_rpa_tile;\n            }\n            else\n            {\n                _6168 = _851.fa_rpb_tile;\n            }\n            origin = _6168.xy;\n            res = _6168.z;\n            wgt = _6168.w;\n            run = _6168.w > 0.0;\n            if (t == 1)\n            {\n                _6189 = _851.fa_rpa_pos;\n            }\n            else\n            {\n                _6189 = _851.fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6203 = _851.fa_rpa_bx;\n            }\n            else\n            {\n                _6203 = _851.fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6217 = _851.fa_rpa_by;\n            }\n            else\n            {\n                _6217 = _851.fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6231 = _851.fa_rpa_bz;\n            }\n            else\n            {\n                _6231 = _851.fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6189;\n                float4 param_2 = _6203;\n                float4 param_3 = _6217;\n                float4 param_4 = _6231;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4, fa_world_pos);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8, fa_env_smp, fa_probe_atlas) * wgt);\n        }\n    }\n    return outc * fa_flash_gain(_851);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_layers_ibl(thread const FaLayers& L, thread const float3& n, thread const float3& v, thread const float3& f0, thread const float& roughness, thread const float& occlusion, constant fa_mesh_fs_params& _851, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 rn = n;\n    if (bool(L.hair_on))\n    {\n        float3 _6997 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6997, _6997) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = fast::normalize(mix(n, fast::normalize(_6997), float3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            float3 _7025;\n            if (L.aniso >= 0.0)\n            {\n                _7025 = L.b;\n            }\n            else\n            {\n                _7025 = L.t;\n            }\n            rn = fast::normalize(mix(n, cross(cross(_7025, v), _7025), float3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _7056 = fa_env_brdf(param, param_1);\n    float3 base = float3(0.0);\n    float3 coat = float3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7056.x) + (float3(L.f90) * _7056.y);\n        if (k == 1)\n        {\n            run = bool(L.sheen_on);\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7126 = fa_env_brdf(param_2, param_3);\n                w = float3(L.coat * ((0.039999999105930328369140625 * _7126.x) + _7126.y));\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5, _851, fa_env_smp, fa_world_pos, fa_probe_atlas) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_size(thread const int& k, constant fa_mesh_fs_params& _851)\n{\n    return fast::max(floor(_851.fa_ct_a.zw / float2(float(1 << k))), float2(1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_xm_origin(thread const int& k, constant fa_mesh_fs_params& _851)\n{\n    if (k == 0)\n    {\n        return float2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param, _851).y;\n    }\n    return float2(_851.fa_ct_a.z, y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_texel(thread const float2& size, thread const float2& origin, thread const float2& p, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    return fa_screen_tex.read(uint2(int2(origin + fast::clamp(p, float2(0.0), size - float2(1.0)))), 0).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_level(thread const int& k, thread const float2& uv, constant fa_mesh_fs_params& _851, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int param = k;\n    float2 _7993 = fa_xm_size(param, _851);\n    int param_1 = k;\n    float2 _7997 = fa_xm_origin(param_1, _851);\n    float2 _8003 = (uv * _7993) - float2(0.5);\n    float2 _8006 = fract(_8003);\n    float2 _8009 = floor(_8003);\n    float2 param_2 = _7993;\n    float2 param_3 = _7997;\n    float2 param_4 = _8009;\n    float2 param_5 = _7993;\n    float2 param_6 = _7997;\n    float2 param_7 = _8009 + float2(1.0, 0.0);\n    float2 param_8 = _7993;\n    float2 param_9 = _7997;\n    float2 param_10 = _8009 + float2(0.0, 1.0);\n    float2 param_11 = _7993;\n    float2 param_12 = _7997;\n    float2 param_13 = _8009 + float2(1.0);\n    float3 _8051 = float3(_8006.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_5, param_6, param_7, fa_shadow_smp, fa_screen_tex), _8051), mix(fa_xm_texel(param_8, param_9, param_10, fa_shadow_smp, fa_screen_tex), fa_xm_texel(param_11, param_12, param_13, fa_shadow_smp, fa_screen_tex), _8051), float3(_8006.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_xm_sample(thread const float2& uv, thread const float& lod, constant fa_mesh_fs_params& _851, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float _8070 = fast::max(_851.fa_tr_b.w - 1.0, 0.0);\n    float _8074 = fast::clamp(lod, 0.0, _8070);\n    int _8078 = int(floor(_8074));\n    int param = _8078;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1, _851, fa_shadow_smp, fa_screen_tex);\n    float _8088 = float(_8078);\n    float _8089 = _8074 - _8088;\n    bool _8091 = _8089 > 0.001000000047497451305389404296875;\n    bool _8098;\n    if (_8091)\n    {\n        _8098 = _8088 < _8070;\n    }\n    else\n    {\n        _8098 = _8091;\n    }\n    if (_8098)\n    {\n        int param_2 = _8078 + 1;\n        float2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3, _851, fa_shadow_smp, fa_screen_tex), float3(_8089));\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_transmitted(thread const Surface& s, thread const float3& n, thread const float3& v, thread const float& roughness, thread const float3& f0, thread const float& f90, thread const float& keep, thread const float& tr, thread float& blend, constant fa_mesh_fs_params& _851, sampler fa_shadow_smp, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    float param = roughness;\n    float param_1 = fast::max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    float2 _8124 = fa_env_brdf(param, param_1);\n    float3 _8148 = ((float3(1.0) - fast::clamp((f0 * _8124.x) + (float3(f90) * _8124.y), float3(0.0), float3(1.0))) * s.albedo) * (tr * keep);\n    float3 through = _8148;\n    float _8154 = fast::max(s.thickness, 0.0);\n    bool _8159 = _8154 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8159)\n    {\n        through *= exp((-((-log(fast::clamp(s.attenuation_color, float3(9.9999997473787516355514526367188e-05), float3(1.0)))) / float3(s.attenuation_distance))) * _8154);\n    }\n    bool _8184 = _851.fa_tr_a.w > 1.5;\n    bool _8190;\n    if (_8184)\n    {\n        _8190 = _851.fa_tr_a.w < 2.5;\n    }\n    else\n    {\n        _8190 = _8184;\n    }\n    bool _8197;\n    if (!_8190)\n    {\n        _8197 = _851.fa_tr_a.w < 0.5;\n    }\n    else\n    {\n        _8197 = _8190;\n    }\n    if (_8197)\n    {\n        blend = fast::clamp(dot(through, float3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return float3(0.0);\n    }\n    float4 _8212 = float4(fa_world_pos, 1.0);\n    float _8217 = dot(_851.fa_ct_vpw, _8212);\n    float2 uv0 = float2(0.5);\n    if (_8217 > 9.9999997473787516355514526367188e-05)\n    {\n        float2 _8235 = float2(dot(_851.fa_ct_vpx, _8212), dot(_851.fa_ct_vpy, _8212)) / float2(_8217);\n        float _8243;\n        if (_851.fa_ct_a.y > 0.5)\n        {\n            _8243 = (_8235.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8243 = 0.5 - (_8235.y * 0.5);\n        }\n        uv0 = float2((_8235.x * 0.5) + 0.5, _8243);\n    }\n    if (_851.fa_tr_a.w > 2.5)\n    {\n        int param_2 = 0;\n        float2 _8264 = fa_xm_size(param_2, _851);\n        float2 _8272 = floor(fast::clamp(uv0, float2(0.0), float2(0.99989998340606689453125)) * _8264);\n        if (fa_screen_tex.read(uint2(int2(_8272)), 0).w > 0.5)\n        {\n            int _8292 = int(floor((fast::clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            float3 acc = float3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8315 = abs(dx) > _8292;\n                    bool _8323;\n                    if (!_8315)\n                    {\n                        _8323 = abs(dy) > _8292;\n                    }\n                    else\n                    {\n                        _8323 = _8315;\n                    }\n                    if (_8323)\n                    {\n                        continue;\n                    }\n                    float4 _8344 = fa_screen_tex.read(uint2(int2(fast::clamp(_8272 + float2(float(dx), float(dy)), float2(0.0), _8264 - float2(1.0)))), 0);\n                    if (_8344.w > 0.5)\n                    {\n                        acc += _8344.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8148 * (acc / float3(fast::max(cnt, 1.0)));\n        }\n    }\n    float2 uv = uv0;\n    if (_8159)\n    {\n        float4 _8392 = float4(fa_world_pos + (refract(-v, n, 1.0 / fast::max(s.ior, 1.0)) * _8154), 1.0);\n        float _8397 = dot(_851.fa_ct_vpw, _8392);\n        uv = float2(0.5);\n        if (_8397 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _8414 = float2(dot(_851.fa_ct_vpx, _8392), dot(_851.fa_ct_vpy, _8392)) / float2(_8397);\n            float _8422;\n            if (_851.fa_ct_a.y > 0.5)\n            {\n                _8422 = (_8414.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8422 = 0.5 - (_8414.y * 0.5);\n            }\n            uv = float2((_8414.x * 0.5) + 0.5, _8422);\n        }\n    }\n    float2 param_3 = fast::clamp(uv, float2(0.0), float2(1.0));\n    float param_4 = (fast::clamp(roughness, 0.0, 1.0) * fast::clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * fast::max(_851.fa_tr_b.w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4, _851, fa_shadow_smp, fa_screen_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2575)\n{\n    if (_2575.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2575.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4859 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4862;\n            if (_4859 == 0)\n            {\n                _4862 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4870;\n                if (_4859 == 1)\n                {\n                    _4870 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4878;\n                    if (_4859 == 2)\n                    {\n                        _4878 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4886;\n                        if (_4859 == 3)\n                        {\n                            _4886 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4886 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4859 == 4));\n                        }\n                        _4878 = _4886;\n                    }\n                    _4870 = _4878;\n                }\n                _4862 = _4870;\n            }\n            paint = mix(_4862, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4918 = int(_2575.fa_shadow_cfg.x + 0.5);\n    float _4928 = dot(world - _2575.fa_shadow_eye.xyz, _2575.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4931 = _4918 > 0;\n    bool _4940;\n    if (_4931)\n    {\n        int param = _4918 - 1;\n        _4940 = _4928 <= fa_shadow_split_at(param, _2575);\n    }\n    else\n    {\n        _4940 = _4931;\n    }\n    if (_4940)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4944 = _4918 > 1;\n        bool _4951;\n        if (_4944)\n        {\n            _4951 = _4928 > _2575.fa_shadow_split.x;\n        }\n        else\n        {\n            _4951 = _4944;\n        }\n        if (_4951)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4955 = _4918 > 2;\n        bool _4962;\n        if (_4955)\n        {\n            _4962 = _4928 > _2575.fa_shadow_split.y;\n        }\n        else\n        {\n            _4962 = _4955;\n        }\n        if (_4962)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4966 = _4918 > 3;\n        bool _4973;\n        if (_4966)\n        {\n            _4973 = _4928 > _2575.fa_shadow_split.z;\n        }\n        else\n        {\n            _4973 = _4966;\n        }\n        if (_4973)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _9798 = int2(frag) & int2(3);\n    int _9801 = _9798.x;\n    int _9804 = _9798.y;\n    int _9805 = _9804 & 1;\n    int _9818 = _9804 >> 1;\n    return (float((4 * ((2 * ((_9801 & 1) ^ _9805)) + _9805)) + ((2 * ((_9801 >> 1) ^ _9818)) + _9818)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _851, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _9841 = _851.fa_retro.z > 0.5;\n    if (_9841)\n    {\n        float3 param = c;\n        float3 _9846 = fa_linear_to_srgb(param);\n        c = _9846;\n    }\n    float _9851 = exp2(_851.fa_retro.x) - 1.0;\n    float _9856;\n    if (_851.fa_retro.y > 0.5)\n    {\n        float _9866;\n        if (gl_FragCoord.x >= _851.fa_stereo_px.x)\n        {\n            _9866 = _851.fa_stereo_px.x;\n        }\n        else\n        {\n            _9866 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9866, 0.0);\n        _9856 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9856 = 0.5;\n    }\n    c = floor((c * _9851) + float3(_9856)) / float3(_9851);\n    if (_9841)\n    {\n        float3 param_2 = c;\n        float3 _9896 = fa_srgb_to_linear(param_2);\n        c = _9896;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _851 [[buffer(1)]], constant fa_shadows& _2575 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _12607 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _12607 = -_12607;\n    }\n    float2 param = in.fa_uv;\n    float2 _11710 = fa_retro_uv(param, _851, gl_FragCoord);\n    bool _11717 = _851.fa_stereo_px.x > 0.0;\n    bool _11725;\n    if (_11717)\n    {\n        _11725 = gl_FragCoord.x >= _851.fa_stereo_px.x;\n    }\n    else\n    {\n        _11725 = _11717;\n    }\n    float4 _11726;\n    if (_11725)\n    {\n        _11726 = _851.fa_camera_pos_r;\n    }\n    else\n    {\n        _11726 = _851.fa_camera_pos;\n    }\n    float3 _11738 = fast::normalize(_11726.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _851, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _12607, in.fa_world_tangent, _11710, in.fa_vertex_color, _11738, short(gl_FrontFacing) };\n    Surface _11746 = fa_standard_surface(param_2, _851, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _12638 = _11746.albedo;\n    float _12639 = _11746.alpha;\n    float3 _12640 = _11746.normal;\n    float _12641 = _11746.metallic;\n    float _12642 = _11746.roughness;\n    float _12643 = _11746.occlusion;\n    float3 _12644 = _11746.emission;\n    float _12645 = _11746.clearcoat;\n    float _12646 = _11746.clearcoat_roughness;\n    float3 _12647 = _11746.sheen_color;\n    float _12648 = _11746.sheen_roughness;\n    float _12649 = _11746.anisotropy;\n    float _12650 = _11746.anisotropy_rotation;\n    float _12651 = _11746.specular;\n    float _12652 = _11746.ior;\n    float3 _12653 = _11746.specular_color;\n    float _12654 = _11746.transmission;\n    float _12655 = _11746.thickness;\n    float3 _12656 = _11746.attenuation_color;\n    float _12657 = _11746.attenuation_distance;\n    float _12658 = _11746.hair;\n    float _12659 = _11746.hair_shift;\n    float _12660 = _11746.hair_secondary_shift;\n    float3 _12661 = _11746.hair_secondary_color;\n    float _12662 = _11746.hair_wrap;\n    float2 _12663 = _11746.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _12607, in.fa_world_tangent, _11710, in.fa_vertex_color, _11738, short(gl_FrontFacing) };\n    Surface param_4 = _11746;\n    surface(param_3, param_4);\n    _12638 = param_4.albedo;\n    _12639 = param_4.alpha;\n    _12640 = param_4.normal;\n    _12641 = param_4.metallic;\n    _12642 = param_4.roughness;\n    _12643 = param_4.occlusion;\n    _12644 = param_4.emission;\n    _12645 = param_4.clearcoat;\n    _12646 = param_4.clearcoat_roughness;\n    _12647 = param_4.sheen_color;\n    _12648 = param_4.sheen_roughness;\n    _12649 = param_4.anisotropy;\n    _12650 = param_4.anisotropy_rotation;\n    _12651 = param_4.specular;\n    _12652 = param_4.ior;\n    _12653 = param_4.specular_color;\n    _12654 = param_4.transmission;\n    _12655 = param_4.thickness;\n    _12656 = param_4.attenuation_color;\n    _12657 = param_4.attenuation_distance;\n    _12658 = param_4.hair;\n    _12659 = param_4.hair_shift;\n    _12660 = param_4.hair_secondary_shift;\n    _12661 = param_4.hair_secondary_color;\n    _12662 = param_4.hair_wrap;\n    _12663 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _12607;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _851, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _12638 = param_7;\n    _12640 = param_8;\n    if (_851.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663 };\n        float3 param_10 = _12607;\n        fa_apply_weather(param_9, param_10, fa_footprint, _851, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _12638 = param_9.albedo;\n        _12639 = param_9.alpha;\n        _12640 = param_9.normal;\n        _12641 = param_9.metallic;\n        _12642 = param_9.roughness;\n        _12643 = param_9.occlusion;\n        _12644 = param_9.emission;\n        _12645 = param_9.clearcoat;\n        _12646 = param_9.clearcoat_roughness;\n        _12647 = param_9.sheen_color;\n        _12648 = param_9.sheen_roughness;\n        _12649 = param_9.anisotropy;\n        _12650 = param_9.anisotropy_rotation;\n        _12651 = param_9.specular;\n        _12652 = param_9.ior;\n        _12653 = param_9.specular_color;\n        _12654 = param_9.transmission;\n        _12655 = param_9.thickness;\n        _12656 = param_9.attenuation_color;\n        _12657 = param_9.attenuation_distance;\n        _12658 = param_9.hair;\n        _12659 = param_9.hair_shift;\n        _12660 = param_9.hair_secondary_shift;\n        _12661 = param_9.hair_secondary_color;\n        _12662 = param_9.hair_wrap;\n        _12663 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_851.fa_emissive.w > 0.5)\n    {\n        result = _12638;\n    }\n    else\n    {\n        float3 _11798 = fast::normalize(_12640);\n        float _11805 = fast::clamp(_12641, 0.0, 1.0);\n        float _11809 = fast::clamp(_12642, 0.0500000007450580596923828125, 1.0);\n        float _11813 = _11809 * _11809;\n        float _11817 = _11813 * _11813;\n        float _11822 = fast::max(dot(_11798, _11738), 9.9999997473787516355514526367188e-05);\n        float _11828 = 1.0 - _11805;\n        float _11829 = fast::clamp(_12654, 0.0, 1.0) * _11828;\n        float3 _11838 = (_12638 * _11828) * (1.0 - _11829);\n        float3 _11845 = mix(float3(0.039999999105930328369140625), _12638, float3(_11805));\n        float3 f0 = _11845;\n        SurfaceInput param_11 = SurfaceInput{ in.fa_world_pos, _12607, in.fa_world_tangent, _11710, in.fa_vertex_color, _11738, short(gl_FrontFacing) };\n        Surface param_12 = Surface{ _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663 };\n        float3 param_13 = _11798;\n        float3 param_14 = _11738;\n        float param_15 = _11805;\n        float param_16 = _11809;\n        float3 param_17 = _11845;\n        FaLayers _11861 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _11798;\n        float3 lit = (fa_indirect_diffuse(param_18, _851, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _11838) * _12643;\n        if (_11861.on)\n        {\n            lit *= _11861.base_scale;\n        }\n        int _11883 = fa_cl_ndir + fa_cl_local;\n        float3 _11936;\n        float _12007;\n        for (int ln = 0; ln < _11883; ln++)\n        {\n            int param_19 = ln;\n            int _11896 = fa_cl_light(param_19, _851, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_20 = _11896;\n            if (fa_baked_keep(param_20, _851, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            float3 sgn = _12607;\n            bool _11909 = _851.fa_leaf_a.x > 0.0;\n            bool _11916;\n            if (_11909)\n            {\n                int param_21 = _11896;\n                _11916 = fa_light_type(param_21, _851, fa_light_tex, fa_shadow_smp) < 2.5;\n            }\n            else\n            {\n                _11916 = _11909;\n            }\n            if (_11916)\n            {\n                int param_22 = _11896;\n                float3 param_23 = in.fa_world_pos;\n                float3 param_24 = _12607;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24, _851, fa_light_tex, fa_shadow_smp);\n            }\n            bool _11935;\n            if (_11861.on)\n            {\n                _11935 = _11861.coat > 0.0;\n            }\n            else\n            {\n                _11935 = _11861.on;\n            }\n            if (_11935)\n            {\n                _11936 = _11861.nc;\n            }\n            else\n            {\n                _11936 = _11798;\n            }\n            bool _11956;\n            if (!_11909)\n            {\n                _11956 = _11861.on && _11861.hair_on;\n            }\n            else\n            {\n                _11956 = _11909;\n            }\n            int param_25 = _11896;\n            float3 param_26 = in.fa_world_pos;\n            float3 param_27 = sgn;\n            float3 param_28 = _11798;\n            float3 param_29 = _11936;\n            bool param_30 = _11956;\n            LightSample _11971 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _851, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2575, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            float _11978 = dot(_11798, _11971.direction);\n            float _11979 = fast::max(_11978, 0.0);\n            float _11985 = _11971.attenuation * _11971.shadow;\n            float3 _11990 = fast::normalize(_11971.direction + _11738);\n            float _11995 = fast::max(dot(_11798, _11990), 0.0);\n            float _12000 = fast::max(dot(_11738, _11990), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11861.on)\n                {\n                    _12007 = _11861.f90;\n                }\n                else\n                {\n                    _12007 = 1.0;\n                }\n                int param_31 = _11896;\n                float3 param_32 = in.fa_world_pos;\n                float3 param_33 = _11798;\n                float3 param_34 = _11738;\n                float3 param_35 = _11838;\n                float3 param_36 = f0;\n                float param_37 = _12007;\n                float param_38 = _11809;\n                float param_39 = _11822;\n                float param_40 = _11985;\n                float3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, _851, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp);\n                if (_11861.on)\n                {\n                    FaLayers param_41 = _11861;\n                    float3 param_42 = area;\n                    int param_43 = _11896;\n                    float3 param_44 = _11798;\n                    float3 param_45 = _11738;\n                    float3 param_46 = _11971.direction;\n                    float param_47 = _11822;\n                    float param_48 = _11985;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, _851, fa_light_tex, fa_shadow_smp);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11861.on)\n                {\n                    FaLayers param_49 = _11861;\n                    float3 param_50 = _11838;\n                    float3 param_51 = f0;\n                    float3 param_52 = _11798;\n                    float3 param_53 = _11738;\n                    float3 param_54 = _11971.direction;\n                    float3 param_55 = _11990;\n                    float param_56 = _11979;\n                    float param_57 = _11822;\n                    float param_58 = _11995;\n                    float param_59 = _12000;\n                    float param_60 = _11813;\n                    float param_61 = _11817;\n                    int param_62 = _11896;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62, _851, fa_light_tex, fa_shadow_smp) * fa_light_tint) * _11985));\n                }\n                else\n                {\n                    float _12109 = ((_11995 * _11995) * (_11817 - 1.0)) + 1.0;\n                    int param_63 = _11896;\n                    lit += (((_11838 + (((f0 + ((float3(1.0) - f0) * powr(1.0 - _12000, 5.0))) * (((_11817 / ((3.1415927410125732421875 * _12109) * _12109)) * (0.5 / fast::max(mix((2.0 * _11979) * _11822, _11979 + _11822, _11813), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11979))) * (fa_light_rgb(param_63, _851, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (_11979 * _11985));\n                }\n            }\n            if (_11909 && (!fa_light_is_area))\n            {\n                float _12177 = fast::clamp(-_11978, 0.0, 1.0);\n                if (_12177 > 0.0)\n                {\n                    int param_64 = _11896;\n                    lit += (((_11838 * _851.fa_leaf_b.xyz) * (fa_light_rgb(param_64, _851, fa_light_tex, fa_shadow_smp) * fa_light_tint)) * (((_11985 * _12177) * powr(fast::clamp(dot(_11738, -_11971.direction), 9.9999997473787516355514526367188e-05, 1.0), _851.fa_leaf_a.y)) * _851.fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_65 = _11861;\n        float3 param_66 = _11798;\n        float3 param_67 = _11738;\n        float3 param_68 = f0;\n        float param_69 = _11809;\n        float param_70 = _12643;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70, _851, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        if (_11829 > 0.0)\n        {\n            float _12238;\n            if (_11861.on)\n            {\n                _12238 = _11861.f90;\n            }\n            else\n            {\n                _12238 = 1.0;\n            }\n            float _12246;\n            if (_11861.on)\n            {\n                _12246 = _11861.base_scale;\n            }\n            else\n            {\n                _12246 = 1.0;\n            }\n            Surface param_71 = Surface{ _12638, _12639, _12640, _12641, _12642, _12643, _12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663 };\n            float3 param_72 = _11798;\n            float3 param_73 = _11738;\n            float param_74 = _11809;\n            float3 param_75 = f0;\n            float param_76 = _12238;\n            float param_77 = _12246;\n            float param_78 = _11829;\n            float param_79 = fa_tr_blend;\n            float3 _12270 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, _851, fa_shadow_smp, in.fa_world_pos, fa_screen_tex);\n            fa_tr_blend = param_79;\n            lit += _12270;\n        }\n        result = lit;\n    }\n    float3 _12277 = result;\n    float3 _12278 = _12277 + _12644;\n    result = _12278;\n    float3 param_80 = _12278;\n    float3 param_81 = in.fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81, fa_vsm_level, fa_vsm_fresh, _2575);\n    bool _12287 = _851.fa_fog.w > 0.0;\n    bool _12294;\n    if (!_12287)\n    {\n        _12294 = _851.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _12294 = _12287;\n    }\n    if (_12294)\n    {\n        bool _12310;\n        if (_11717)\n        {\n            _12310 = gl_FragCoord.x >= _851.fa_stereo_px.x;\n        }\n        else\n        {\n            _12310 = _11717;\n        }\n        float4 _12311;\n        if (_12310)\n        {\n            _12311 = _851.fa_camera_pos_r;\n        }\n        else\n        {\n            _12311 = _851.fa_camera_pos;\n        }\n        float3 _12321 = in.fa_world_pos - _12311.xyz;\n        float _12327 = dot(_12321, _851.fa_fog_c.xyz);\n        bool _12331 = _851.fa_fog_c.w > 0.5;\n        float _12332;\n        if (_12331)\n        {\n            _12332 = _12327;\n        }\n        else\n        {\n            _12332 = length(_12321);\n        }\n        float _12344 = _12332 - _851.fa_fog_b.x;\n        if (_12344 > 0.0)\n        {\n            float _12353 = _851.fa_fog.w * _12344;\n            float tau = _12353 * _12353;\n            if (_851.fa_fog_b.y > 0.0)\n            {\n                float _12369;\n                if (_12331)\n                {\n                    _12369 = in.fa_world_pos.y - (_851.fa_fog_c.y * _12327);\n                }\n                else\n                {\n                    bool _12389;\n                    if (_11717)\n                    {\n                        _12389 = gl_FragCoord.x >= _851.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12389 = _11717;\n                    }\n                    float4 _12390;\n                    if (_12389)\n                    {\n                        _12390 = _851.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12390 = _851.fa_camera_pos;\n                    }\n                    _12369 = _12390.y;\n                }\n                float _12409 = mix(_12369, in.fa_world_pos.y, fast::clamp(_851.fa_fog_b.x / _12332, 0.0, 1.0));\n                float _12413 = in.fa_world_pos.y - _12409;\n                float _12418 = _12409 - _851.fa_fog_b.z;\n                float _12423 = in.fa_world_pos.y - _851.fa_fog_b.z;\n                bool _12426 = _12418 <= 0.0;\n                bool _12427 = !_12426;\n                bool _12433;\n                if (_12427)\n                {\n                    _12433 = _851.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12433 = _12426;\n                }\n                float _12434;\n                if (_12433)\n                {\n                    _12434 = _851.fa_fog_b.y;\n                }\n                else\n                {\n                    _12434 = _851.fa_fog_b.y * exp(-fast::min(_851.fa_fog_b.w * _12418, 80.0));\n                }\n                bool _12461;\n                if (_12427)\n                {\n                    _12461 = _851.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12461 = _12426;\n                }\n                float _12462;\n                if (_12461)\n                {\n                    _12462 = _851.fa_fog_b.y * _12418;\n                }\n                else\n                {\n                    _12462 = (_851.fa_fog_b.y * (1.0 - exp(-fast::min(_851.fa_fog_b.w * _12418, 80.0)))) / _851.fa_fog_b.w;\n                }\n                bool _12487 = _12423 <= 0.0;\n                bool _12494;\n                if (!_12487)\n                {\n                    _12494 = _851.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12494 = _12487;\n                }\n                float _12495;\n                if (_12494)\n                {\n                    _12495 = _851.fa_fog_b.y * _12423;\n                }\n                else\n                {\n                    _12495 = (_851.fa_fog_b.y * (1.0 - exp(-fast::min(_851.fa_fog_b.w * _12423, 80.0)))) / _851.fa_fog_b.w;\n                }\n                float _12522;\n                if (abs(_12413) < 0.001000000047497451305389404296875)\n                {\n                    _12522 = _12434;\n                }\n                else\n                {\n                    _12522 = (_12495 - _12462) / _12413;\n                }\n                tau += (_12344 * fast::max(_12522, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_851.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_12332 - _851.fa_retro_b.x) / fast::max(_851.fa_retro_b.y - _851.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _851.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12575 = 1.0 - fa_tr_blend;\n        result /= float3(_12575);\n        _12639 *= _12575;\n    }\n    if (_851.fa_retro.x > 0.0)\n    {\n        float3 param_82 = result;\n        float3 _12592 = fa_retro_depth(param_82, _851, gl_FragCoord);\n        result = _12592;\n    }\n    out.fa_frag_color = float4(result, _12639);\n    return out;\n}\n\n",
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
            "inst_name": "_170",
            "msl_buffer_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_851",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _380)\n{\n    int _383 = int(_380.fa_skin_info.y);\n    return (_383 == (-2)) ? fa_anim_header : _383;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _380, thread uint& gl_VertexIndex)\n{\n    int _393 = fa_morph_header(fa_anim_header, _380);\n    if (_393 < 0)\n    {\n        return;\n    }\n    int param = _393;\n    float4 _402 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _408 = min(int(_402.x), 64);\n    int _412 = int(_402.y);\n    int _417 = max(int(_402.z), 1);\n    int _421 = int(_402.w);\n    int _424 = _421 & 1;\n    int _425 = 1 + _424;\n    int _429 = _425 + ((_421 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _412)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _468;\n    for (int i = 0; i < _408; i++)\n    {\n        int param_1 = (_393 + 1) + (i >> 1);\n        float4 _463 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _468 = _463.xy;\n        }\n        else\n        {\n            _468 = _463.zw;\n        }\n        int _486 = ((int(_468.x) * _412) + int(gl_VertexIndex)) * _429;\n        int param_2 = _486;\n        int param_3 = _417;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _468.y);\n        if (shading)\n        {\n            if (_424 != 0)\n            {\n                int param_4 = _486 + 1;\n                int param_5 = _417;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _468.y);\n            }\n            if ((_421 & 2) != 0)\n            {\n                int param_6 = _486 + _425;\n                int param_7 = _417;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _468.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _545 = tangent;\n    float3 _547 = _545.xyz + dt;\n    tangent.x = _547.x;\n    tangent.y = _547.y;\n    tangent.z = _547.z;\n    bool _561;\n    if (shading)\n    {\n        _561 = int(_380.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _561 = shading;\n    }\n    if (_561)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_421 & 2) != 0)\n        {\n            float4 _577 = tangent;\n            float4 _579 = tangent;\n            float4 _584 = tangent;\n            float3 _586 = _584.xyz * rsqrt(fast::max(dot(_577.xyz, _579.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _586.x;\n            tangent.y = _586.y;\n            tangent.z = _586.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _380, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _380, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98)\n{\n    float3 _266 = cross(model[1].xyz, model[2].xyz);\n    float _270 = (dot(model[0].xyz, _266) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_266 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _270, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _270), texcoord0 * _98.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _98, constant fa_material_vs& _231)\n{\n    v.world_pos.x += (_98.fa_time.x * _231.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex)\n{\n    bool _106 = _98.fa_stereo.x > 0.5;\n    bool _116;\n    if (_106)\n    {\n        _116 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98.fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98.fa_view_proj;\n    }\n    return _118;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _98)\n{\n    bool _135 = _98.fa_retro.x > 0.0;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98.fa_retro.x * _98.fa_retro.y, _98.fa_retro.x) * 0.5;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / float2(_159)) * _155) + float2(0.5)) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _98)\n{\n    float2 _183;\n    if (_98.fa_retro.z > 0.5)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _98, thread uint& gl_InstanceIndex, constant fa_material_vs& _231, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _618 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _98);\n    float2 _807 = _618.uv;\n    VertexData param_6 = _618;\n    vertex0(param_6, _98, _231);\n    _807 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _647 = fa_view_proj_eye(_98, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _647;\n    float4 param_7 = _647;\n    float4 _650 = fa_retro_snap(param_7, _98);\n    clip = _650;\n    float2 param_8 = _807;\n    float4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _98);\n    float inside = 1.0;\n    if (_98.fa_stereo.x > 0.5)\n    {\n        float _669 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _837 = clip;\n        inside = _837.w + (_669 * _837.x);\n        _837.x = (0.5 * _837.x) + ((0.5 * _669) * _837.w);\n        clip = _837;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _98 [[buffer(0)]], constant fa_skin& _380 [[buffer(3)]], constant fa_material_vs& _231 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _380, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _98, gl_InstanceIndex, _231, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_200",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_351",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_851",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _358 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _358) & 65535u);\n    return float((weights[i >> 1] >> _358) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _392)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_392.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _405 = int(_392.fa_skin_layout.x);\n    if (_405 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _422 = as_type<float>(weights[i]);\n            int _435 = base + ((int(joints[i]) + ((_422 < 0.0) ? 256 : 0)) * 3);\n            float _438 = abs(_422);\n            int param = _435;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _438);\n            int param_1 = _435 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _438);\n            int param_2 = _435 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _438);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _405)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _489 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_489 == 0.0)\n            {\n                break;\n            }\n            int _500 = base + (param_6 * 3);\n            total += _489;\n            int param_7 = _500;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _489);\n            int param_8 = _500 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _489);\n            int param_9 = _500 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _489);\n        }\n        if ((_405 < 8) && (total > 0.0))\n        {\n            float4 _538 = float4(total);\n            r0 /= _538;\n            r1 /= _538;\n            r2 /= _538;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89)\n{\n    float3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * _89.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _89, constant fa_material_vs& _221)\n{\n    v.world_pos.x += (_89.fa_time.x * _221.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex)\n{\n    bool _96 = _89.fa_stereo.x > 0.5;\n    bool _106;\n    if (_96)\n    {\n        _106 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89.fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89.fa_view_proj;\n    }\n    return _108;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _89)\n{\n    bool _125 = _89.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89.fa_retro.x * _89.fa_retro.y, _89.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _89)\n{\n    float2 _173;\n    if (_89.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _89, thread uint& gl_InstanceIndex, constant fa_material_vs& _221, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _612 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _89);\n    float2 _796 = _612.uv;\n    VertexData param_6 = _612;\n    vertex0(param_6, _89, _221);\n    _796 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _641 = fa_view_proj_eye(_89, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _641;\n    float4 param_7 = _641;\n    float4 _644 = fa_retro_snap(param_7, _89);\n    clip = _644;\n    float2 param_8 = _796;\n    float4 param_9 = _644;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _89);\n    float inside = 1.0;\n    if (_89.fa_stereo.x > 0.5)\n    {\n        float _663 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _830 = clip;\n        inside = _830.w + (_663 * _830.x);\n        _830.x = (0.5 * _830.x) + ((0.5 * _663) * _830.w);\n        clip = _830;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _89 [[buffer(0)]], constant fa_skin& _392 [[buffer(3)]], constant fa_material_vs& _221 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _757 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _392);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _757;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _89, gl_InstanceIndex, _221, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_189",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_362",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_851",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _417)\n{\n    int _642 = int(_417.fa_skin_info.y);\n    return (_642 == (-2)) ? fa_anim_header : _642;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _417, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _652 = fa_morph_header(fa_anim_header, _417);\n    if (_652 < 0)\n    {\n        return;\n    }\n    int param = _652;\n    float4 _661 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _667 = min(int(_661.x), 64);\n    int _671 = int(_661.y);\n    int _676 = max(int(_661.z), 1);\n    int _680 = int(_661.w);\n    int _683 = _680 & 1;\n    int _684 = 1 + _683;\n    int _688 = _684 + ((_680 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _671)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _727;\n    for (int i = 0; i < _667; i++)\n    {\n        int param_1 = (_652 + 1) + (i >> 1);\n        float4 _722 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _727 = _722.xy;\n        }\n        else\n        {\n            _727 = _722.zw;\n        }\n        int _745 = ((int(_727.x) * _671) + int(gl_VertexIndex)) * _688;\n        int param_2 = _745;\n        int param_3 = _676;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _727.y);\n        if (shading)\n        {\n            if (_683 != 0)\n            {\n                int param_4 = _745 + 1;\n                int param_5 = _676;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _727.y);\n            }\n            if ((_680 & 2) != 0)\n            {\n                int param_6 = _745 + _684;\n                int param_7 = _676;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _727.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _804 = tangent;\n    float3 _806 = _804.xyz + dt;\n    tangent.x = _806.x;\n    tangent.y = _806.y;\n    tangent.z = _806.z;\n    bool _820;\n    if (shading)\n    {\n        _820 = int(_417.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _820 = shading;\n    }\n    if (_820)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_680 & 2) != 0)\n        {\n            float4 _836 = tangent;\n            float4 _838 = tangent;\n            float4 _843 = tangent;\n            float3 _845 = _843.xyz * rsqrt(fast::max(dot(_836.xyz, _838.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _845.x;\n            tangent.y = _845.y;\n            tangent.z = _845.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _417, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _417, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _383 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _383) & 65535u);\n    return float((weights[i >> 1] >> _383) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _417)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_417.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _430 = int(_417.fa_skin_layout.x);\n    if (_430 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _447 = as_type<float>(weights[i]);\n            int _460 = base + ((int(joints[i]) + ((_447 < 0.0) ? 256 : 0)) * 3);\n            float _463 = abs(_447);\n            int param = _460;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _463);\n            int param_1 = _460 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _463);\n            int param_2 = _460 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _463);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _430)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _514 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_514 == 0.0)\n            {\n                break;\n            }\n            int _525 = base + (param_6 * 3);\n            total += _514;\n            int param_7 = _525;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _514);\n            int param_8 = _525 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _514);\n            int param_9 = _525 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _514);\n        }\n        if ((_430 < 8) && (total > 0.0))\n        {\n            float4 _563 = float4(total);\n            r0 /= _563;\n            r1 /= _563;\n            r2 /= _563;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114)\n{\n    float3 _281 = cross(model[1].xyz, model[2].xyz);\n    float _285 = (dot(model[0].xyz, _281) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_281 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _285, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _285), texcoord0 * _114.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _114, constant fa_material_vs& _246)\n{\n    v.world_pos.x += (_114.fa_time.x * _246.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex)\n{\n    bool _121 = _114.fa_stereo.x > 0.5;\n    bool _131;\n    if (_121)\n    {\n        _131 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114.fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114.fa_view_proj;\n    }\n    return _133;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _114)\n{\n    bool _150 = _114.fa_retro.x > 0.0;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114.fa_retro.x * _114.fa_retro.y, _114.fa_retro.x) * 0.5;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / float2(_174)) * _170) + float2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _114)\n{\n    float2 _198;\n    if (_114.fa_retro.z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _114, thread uint& gl_InstanceIndex, constant fa_material_vs& _246, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _877 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _114);\n    float2 _1076 = _877.uv;\n    VertexData param_6 = _877;\n    vertex0(param_6, _114, _246);\n    _1076 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _906 = fa_view_proj_eye(_114, gl_InstanceIndex) * float4(param_6.world_pos, 1.0);\n    float4 clip = _906;\n    float4 param_7 = _906;\n    float4 _909 = fa_retro_snap(param_7, _114);\n    clip = _909;\n    float2 param_8 = _1076;\n    float4 param_9 = _909;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _114);\n    float inside = 1.0;\n    if (_114.fa_stereo.x > 0.5)\n    {\n        float _928 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1118 = clip;\n        inside = _1118.w + (_928 * _1118.x);\n        _1118.x = (0.5 * _1118.x) + ((0.5 * _928) * _1118.w);\n        clip = _1118;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _114 [[buffer(0)]], constant fa_skin& _417 [[buffer(3)]], constant fa_material_vs& _246 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _417, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1042 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _417);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1042;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _114, gl_InstanceIndex, _246, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_215",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_388",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_851",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2575",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _83)\n{\n    return _83.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _83)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _83.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _223)\n{\n    v.world_pos.x += (fa_vtime.x * _223.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex)\n{\n    bool _92 = _83.fa_stereo.x > 0.5;\n    bool _102;\n    if (_92)\n    {\n        _102 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83.fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83.fa_view_proj;\n    }\n    return _104;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _83)\n{\n    bool _120 = _83.fa_retro.x > 0.0;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83.fa_retro.x * _83.fa_retro.y, _83.fa_retro.x) * 0.5;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / float2(_144)) * _140) + float2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _83)\n{\n    float2 _168;\n    if (_83.fa_retro.z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _83, thread uint& gl_InstanceIndex, constant fa_material_vs& _223, constant fa_vel_params& _389, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _393;\n    if (has_prev)\n    {\n        _393 = _389.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _393 = has_prev;\n    }\n    fa_vtime = fa_time_now(_83);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _408 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _83);\n    float3 _659 = _408.world_pos;\n    float2 _662 = _408.uv;\n    VertexData param_6 = _408;\n    vertex0(param_6, fa_vtime, _223);\n    _659 = param_6.world_pos;\n    _662 = param_6.uv;\n    float4 _422 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _440 = fa_view_proj_eye(_83, gl_InstanceIndex) * _422;\n    float4 clip = _440;\n    float4 param_7 = _440;\n    float4 _446 = fa_retro_snap(param_7, _83);\n    clip = _446;\n    float2 param_8 = _662;\n    float4 param_9 = _446;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _83);\n    fa_pre_depth = -(_83.fa_light_vp * float4(_659, 1.0)).z;\n    fa_pre_r0 = float3(_83.fa_light_vp[0].x, _83.fa_light_vp[1].x, _83.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83.fa_light_vp[0].y, _83.fa_light_vp[1].y, _83.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83.fa_light_vp[0].z, _83.fa_light_vp[1].z, _83.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_393)\n    {\n        fa_vtime.x = _389.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _83);\n        vertex0(param_16, fa_vtime, _223);\n        fa_vel_cur = float3((_389.fa_vel_vp * _422).xyw);\n        fa_vel_prev = float3((_389.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _83 [[buffer(0)]], constant fa_vel_params& _389 [[buffer(2)]], constant fa_material_vs& _223 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _83, gl_InstanceIndex, _223, _389, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _973 = base_t;\n    _973.x = _258.x;\n    _973.y = _258.y;\n    _973.z = _258.z;\n    base_t = _973;\n    float4 _274 = (_973 * _199.fa_base_color) * i.vertex_color;\n    float3 _916 = i.world_normal;\n    float2 _939 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _939 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _981 = _337;\n            _981.x = _339.x;\n            _981.y = _339.y;\n            m = _981;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _981;\n            _916 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _984 = mrt;\n    _984.x = _370.x;\n    _984.y = _370.y;\n    _984.z = _370.z;\n    mrt = _984;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _921 = _199.fa_layers_a.x;\n    float _922 = _199.fa_layers_a.y;\n    float _925 = _199.fa_layers_a.z;\n    float _924 = _199.fa_layers_b.w;\n    float _927 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _921 *= _414.y;\n            _922 *= _414.z;\n            _924 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _925 *= mrt.x;\n            _927 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _916, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _921, _922, _199.fa_layers_b.xyz, _924, _925, _199.fa_layers_a.w, _927, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _939 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _787 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _787 = -_787;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    bool _624 = _199.fa_stereo_px.x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199.fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199.fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199.fa_camera_pos;\n    }\n    float3 _646 = fast::normalize(_633.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _787, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _787, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _661 = fast::normalize(param_3.normal);\n    float3 _676 = fast::normalize(float3(dot(in.fa_pre_r0, _661), dot(in.fa_pre_r1, _661), dot(in.fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / float2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _731 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_193",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_360",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _406)\n{\n    int _409 = int(_406.fa_skin_info.y);\n    return (_409 == (-2)) ? fa_anim_header : _409;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex)\n{\n    int _419 = fa_morph_header(fa_anim_header, _406);\n    if (_419 < 0)\n    {\n        return;\n    }\n    int param = _419;\n    float4 _428 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _434 = min(int(_428.x), 64);\n    int _438 = int(_428.y);\n    int _443 = max(int(_428.z), 1);\n    int _447 = int(_428.w);\n    int _450 = _447 & 1;\n    int _451 = 1 + _450;\n    int _455 = _451 + ((_447 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _438)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _494;\n    for (int i = 0; i < _434; i++)\n    {\n        int param_1 = (_419 + 1) + (i >> 1);\n        float4 _489 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _494 = _489.xy;\n        }\n        else\n        {\n            _494 = _489.zw;\n        }\n        int _512 = ((int(_494.x) * _438) + int(gl_VertexIndex)) * _455;\n        int param_2 = _512;\n        int param_3 = _443;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _494.y);\n        if (shading)\n        {\n            if (_450 != 0)\n            {\n                int param_4 = _512 + 1;\n                int param_5 = _443;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _494.y);\n            }\n            if ((_447 & 2) != 0)\n            {\n                int param_6 = _512 + _451;\n                int param_7 = _443;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _494.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _571 = tangent;\n    float3 _573 = _571.xyz + dt;\n    tangent.x = _573.x;\n    tangent.y = _573.y;\n    tangent.z = _573.z;\n    bool _587;\n    if (shading)\n    {\n        _587 = int(_406.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _587 = shading;\n    }\n    if (_587)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_447 & 2) != 0)\n        {\n            float4 _603 = tangent;\n            float4 _605 = tangent;\n            float4 _610 = tangent;\n            float3 _612 = _610.xyz * rsqrt(fast::max(dot(_603.xyz, _605.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _612.x;\n            tangent.y = _612.y;\n            tangent.z = _612.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _120)\n{\n    return _120.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _120)\n{\n    float3 _293 = cross(model[1].xyz, model[2].xyz);\n    float _297 = (dot(model[0].xyz, _293) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_293 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _297, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _297), texcoord0 * _120.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _258)\n{\n    v.world_pos.x += (fa_vtime.x * _258.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex)\n{\n    bool _128 = _120.fa_stereo.x > 0.5;\n    bool _138;\n    if (_128)\n    {\n        _138 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120.fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120.fa_view_proj;\n    }\n    return _140;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _120)\n{\n    bool _156 = _120.fa_retro.x > 0.0;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120.fa_retro.x * _120.fa_retro.y, _120.fa_retro.x) * 0.5;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / float2(_180)) * _176) + float2(0.5)) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _120)\n{\n    float2 _204;\n    if (_120.fa_retro.z > 0.5)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _639 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _644 = min(int(_639.x), 64);\n    int _648 = int(_639.y);\n    int _653 = max(int(_639.z), 1);\n    int _657 = int(_639.w);\n    int _665 = (1 + (_657 & 1)) + ((_657 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _648)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _696;\n    for (int i = 0; i < _644; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _691 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _696 = _691.xy;\n        }\n        else\n        {\n            _696 = _691.zw;\n        }\n        int param_2 = ((int(_696.x) * _648) + int(gl_VertexIndex)) * _665;\n        int param_3 = _653;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _696.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex)\n{\n    int _732 = int(_406.fa_skin_info.z);\n    int hp = _732;\n    if (_732 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _406);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _120, thread uint& gl_InstanceIndex, constant fa_material_vs& _258, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _406, thread uint& gl_VertexIndex, constant fa_vel_params& _841, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _845;\n    if (has_prev)\n    {\n        _845 = _841.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _845 = has_prev;\n    }\n    fa_vtime = fa_time_now(_120);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _860 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _120);\n    float3 _1133 = _860.world_pos;\n    float2 _1136 = _860.uv;\n    VertexData param_6 = _860;\n    vertex0(param_6, fa_vtime, _258);\n    _1133 = param_6.world_pos;\n    _1136 = param_6.uv;\n    float4 _874 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _892 = fa_view_proj_eye(_120, gl_InstanceIndex) * _874;\n    float4 clip = _892;\n    float4 param_7 = _892;\n    float4 _898 = fa_retro_snap(param_7, _120);\n    clip = _898;\n    float2 param_8 = _1136;\n    float4 param_9 = _898;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _120);\n    fa_pre_depth = -(_120.fa_light_vp * float4(_1133, 1.0)).z;\n    fa_pre_r0 = float3(_120.fa_light_vp[0].x, _120.fa_light_vp[1].x, _120.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120.fa_light_vp[0].y, _120.fa_light_vp[1].y, _120.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120.fa_light_vp[0].z, _120.fa_light_vp[1].z, _120.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_845)\n    {\n        fa_vtime.x = _841.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _120);\n        vertex0(param_16, fa_vtime, _258);\n        fa_vel_cur = float3((_841.fa_vel_vp * _874).xyw);\n        fa_vel_prev = float3((_841.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _120 [[buffer(0)]], constant fa_vel_params& _841 [[buffer(2)]], constant fa_skin& _406 [[buffer(3)]], constant fa_material_vs& _258 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _120, gl_InstanceIndex, _258, fa_pal_tex, fa_pal_smp, fa_morph_tex, _406, gl_VertexIndex, _841, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_228",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_378",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_814",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _386 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _386) & 65535u);\n    return float((weights[i >> 1] >> _386) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _420)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_420.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _432 = int(_420.fa_skin_layout.x);\n    if (_432 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _449 = as_type<float>(weights[i]);\n            int _462 = base + ((int(joints[i]) + ((_449 < 0.0) ? 256 : 0)) * 3);\n            float _465 = abs(_449);\n            int param = _462;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _465);\n            int param_1 = _462 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _465);\n            int param_2 = _462 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _465);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _432)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _516 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_516 == 0.0)\n            {\n                break;\n            }\n            int _527 = base + (param_6 * 3);\n            total += _516;\n            int param_7 = _527;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _516);\n            int param_8 = _527 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _516);\n            int param_9 = _527 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _516);\n        }\n        if ((_432 < 8) && (total > 0.0))\n        {\n            float4 _565 = float4(total);\n            r0 /= _565;\n            r1 /= _565;\n            r2 /= _565;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _113)\n{\n    return _113.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _113)\n{\n    float3 _285 = cross(model[1].xyz, model[2].xyz);\n    float _289 = (dot(model[0].xyz, _285) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_285 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _289, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _289), texcoord0 * _113.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _250)\n{\n    v.world_pos.x += (fa_vtime.x * _250.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex)\n{\n    bool _120 = _113.fa_stereo.x > 0.5;\n    bool _130;\n    if (_120)\n    {\n        _130 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113.fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113.fa_view_proj;\n    }\n    return _132;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _113)\n{\n    bool _148 = _113.fa_retro.x > 0.0;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113.fa_retro.x * _113.fa_retro.y, _113.fa_retro.x) * 0.5;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / float2(_172)) * _168) + float2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _113)\n{\n    float2 _196;\n    if (_113.fa_retro.z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _420, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_420.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _650 = int(_420.fa_skin_layout.x);\n    if (_650 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _667 = as_type<float>(weights[i]);\n            int _679 = base + ((int(joints[i]) + ((_667 < 0.0) ? 256 : 0)) * 3);\n            float _682 = abs(_667);\n            int param = _679;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _682);\n            int param_1 = _679 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _682);\n            int param_2 = _679 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _682);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _650)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _733 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_733 == 0.0)\n            {\n                break;\n            }\n            int _744 = base + (param_6 * 3);\n            total += _733;\n            int param_7 = _744;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _733);\n            int param_8 = _744 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _733);\n            int param_9 = _744 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _733);\n        }\n        if ((_650 < 8) && (total > 0.0))\n        {\n            float4 _782 = float4(total);\n            r0 /= _782;\n            r1 /= _782;\n            r2 /= _782;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _420, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1097 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _420, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1097;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _113, thread uint& gl_InstanceIndex, constant fa_material_vs& _250, sampler fa_pal_smp, constant fa_skin& _420, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _900, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _904;\n    if (has_prev)\n    {\n        _904 = _900.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _904 = has_prev;\n    }\n    fa_vtime = fa_time_now(_113);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _919 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _113);\n    float3 _1196 = _919.world_pos;\n    float2 _1199 = _919.uv;\n    VertexData param_6 = _919;\n    vertex0(param_6, fa_vtime, _250);\n    _1196 = param_6.world_pos;\n    _1199 = param_6.uv;\n    float4 _933 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _951 = fa_view_proj_eye(_113, gl_InstanceIndex) * _933;\n    float4 clip = _951;\n    float4 param_7 = _951;\n    float4 _957 = fa_retro_snap(param_7, _113);\n    clip = _957;\n    float2 param_8 = _1199;\n    float4 param_9 = _957;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _113);\n    fa_pre_depth = -(_113.fa_light_vp * float4(_1196, 1.0)).z;\n    fa_pre_r0 = float3(_113.fa_light_vp[0].x, _113.fa_light_vp[1].x, _113.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113.fa_light_vp[0].y, _113.fa_light_vp[1].y, _113.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113.fa_light_vp[0].z, _113.fa_light_vp[1].z, _113.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_904)\n    {\n        fa_vtime.x = _900.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_pal_smp, _420, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _113);\n        vertex0(param_16, fa_vtime, _250);\n        fa_vel_cur = float3((_900.fa_vel_vp * _933).xyw);\n        fa_vel_prev = float3((_900.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _113 [[buffer(0)]], constant fa_vel_params& _900 [[buffer(2)]], constant fa_skin& _420 [[buffer(3)]], constant fa_material_vs& _250 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1157 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _420);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1157;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _113, gl_InstanceIndex, _250, fa_pal_smp, _420, fa_prev_pal_tex, _900, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_220",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_392",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_872",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _451)\n{\n    int _892 = int(_451.fa_skin_info.y);\n    return (_892 == (-2)) ? fa_anim_header : _892;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _902 = fa_morph_header(fa_anim_header, _451);\n    if (_902 < 0)\n    {\n        return;\n    }\n    int param = _902;\n    float4 _911 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _917 = min(int(_911.x), 64);\n    int _921 = int(_911.y);\n    int _926 = max(int(_911.z), 1);\n    int _930 = int(_911.w);\n    int _933 = _930 & 1;\n    int _934 = 1 + _933;\n    int _938 = _934 + ((_930 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _921)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _977;\n    for (int i = 0; i < _917; i++)\n    {\n        int param_1 = (_902 + 1) + (i >> 1);\n        float4 _972 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _977 = _972.xy;\n        }\n        else\n        {\n            _977 = _972.zw;\n        }\n        int _995 = ((int(_977.x) * _921) + int(gl_VertexIndex)) * _938;\n        int param_2 = _995;\n        int param_3 = _926;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _977.y);\n        if (shading)\n        {\n            if (_933 != 0)\n            {\n                int param_4 = _995 + 1;\n                int param_5 = _926;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _977.y);\n            }\n            if ((_930 & 2) != 0)\n            {\n                int param_6 = _995 + _934;\n                int param_7 = _926;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _977.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1054 = tangent;\n    float3 _1056 = _1054.xyz + dt;\n    tangent.x = _1056.x;\n    tangent.y = _1056.y;\n    tangent.z = _1056.z;\n    bool _1070;\n    if (shading)\n    {\n        _1070 = int(_451.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1070 = shading;\n    }\n    if (_1070)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_930 & 2) != 0)\n        {\n            float4 _1086 = tangent;\n            float4 _1088 = tangent;\n            float4 _1093 = tangent;\n            float3 _1095 = _1093.xyz * rsqrt(fast::max(dot(_1086.xyz, _1088.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1095.x;\n            tangent.y = _1095.y;\n            tangent.z = _1095.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _451, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _417 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _417) & 65535u);\n    return float((weights[i >> 1] >> _417) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_451.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _463 = int(_451.fa_skin_layout.x);\n    if (_463 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _480 = as_type<float>(weights[i]);\n            int _493 = base + ((int(joints[i]) + ((_480 < 0.0) ? 256 : 0)) * 3);\n            float _496 = abs(_480);\n            int param = _493;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _496);\n            int param_1 = _493 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _496);\n            int param_2 = _493 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _496);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _463)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _547 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_547 == 0.0)\n            {\n                break;\n            }\n            int _558 = base + (param_6 * 3);\n            total += _547;\n            int param_7 = _558;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _547);\n            int param_8 = _558 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _547);\n            int param_9 = _558 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _547);\n        }\n        if ((_463 < 8) && (total > 0.0))\n        {\n            float4 _596 = float4(total);\n            r0 /= _596;\n            r1 /= _596;\n            r2 /= _596;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _144)\n{\n    return _144.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _144)\n{\n    float3 _316 = cross(model[1].xyz, model[2].xyz);\n    float _320 = (dot(model[0].xyz, _316) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_316 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _320, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _320), texcoord0 * _144.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, thread float4& fa_vtime, constant fa_material_vs& _281)\n{\n    v.world_pos.x += (fa_vtime.x * _281.speed);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex)\n{\n    bool _151 = _144.fa_stereo.x > 0.5;\n    bool _161;\n    if (_151)\n    {\n        _161 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144.fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144.fa_view_proj;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _144)\n{\n    bool _179 = _144.fa_retro.x > 0.0;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144.fa_retro.x * _144.fa_retro.y, _144.fa_retro.x) * 0.5;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / float2(_203)) * _199) + float2(0.5)) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _144)\n{\n    float2 _227;\n    if (_144.fa_retro.z > 0.5)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_451.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _681 = int(_451.fa_skin_layout.x);\n    if (_681 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _698 = as_type<float>(weights[i]);\n            int _710 = base + ((int(joints[i]) + ((_698 < 0.0) ? 256 : 0)) * 3);\n            float _713 = abs(_698);\n            int param = _710;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _713);\n            int param_1 = _710 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _713);\n            int param_2 = _710 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _713);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _681)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _764 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_764 == 0.0)\n            {\n                break;\n            }\n            int _775 = base + (param_6 * 3);\n            total += _764;\n            int param_7 = _775;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _764);\n            int param_8 = _775 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _764);\n            int param_9 = _775 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _764);\n        }\n        if ((_681 < 8) && (total > 0.0))\n        {\n            float4 _813 = float4(total);\n            r0 /= _813;\n            r1 /= _813;\n            r2 /= _813;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1122 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1127 = min(int(_1122.x), 64);\n    int _1131 = int(_1122.y);\n    int _1136 = max(int(_1122.z), 1);\n    int _1140 = int(_1122.w);\n    int _1148 = (1 + (_1140 & 1)) + ((_1140 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1131)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1179;\n    for (int i = 0; i < _1127; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1174 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1179 = _1174.xy;\n        }\n        else\n        {\n            _1179 = _1174.zw;\n        }\n        int param_2 = ((int(_1179.x) * _1131) + int(gl_VertexIndex)) * _1148;\n        int param_3 = _1136;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1179.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1215 = int(_451.fa_skin_info.z);\n    int hp = _1215;\n    if (_1215 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _451);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1515 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _451, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1515) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _451, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _144, thread uint& gl_InstanceIndex, constant fa_material_vs& _281, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _451, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1319, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1323;\n    if (has_prev)\n    {\n        _1323 = _1319.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1323 = has_prev;\n    }\n    fa_vtime = fa_time_now(_144);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1338 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _144);\n    float3 _1632 = _1338.world_pos;\n    float2 _1635 = _1338.uv;\n    VertexData param_6 = _1338;\n    vertex0(param_6, fa_vtime, _281);\n    _1632 = param_6.world_pos;\n    _1635 = param_6.uv;\n    float4 _1352 = float4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1370 = fa_view_proj_eye(_144, gl_InstanceIndex) * _1352;\n    float4 clip = _1370;\n    float4 param_7 = _1370;\n    float4 _1376 = fa_retro_snap(param_7, _144);\n    clip = _1376;\n    float2 param_8 = _1635;\n    float4 param_9 = _1376;\n    fa_uv = fa_retro_uv_out(param_8, param_9, _144);\n    fa_pre_depth = -(_144.fa_light_vp * float4(_1632, 1.0)).z;\n    fa_pre_r0 = float3(_144.fa_light_vp[0].x, _144.fa_light_vp[1].x, _144.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144.fa_light_vp[0].y, _144.fa_light_vp[1].y, _144.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144.fa_light_vp[0].z, _144.fa_light_vp[1].z, _144.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1323)\n    {\n        fa_vtime.x = _1319.fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _451, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1);\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15, fa_inst_tint, _144);\n        vertex0(param_16, fa_vtime, _281);\n        fa_vel_cur = float3((_1319.fa_vel_vp * _1352).xyw);\n        fa_vel_prev = float3((_1319.fa_vel_prev_vp * float4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _144 [[buffer(0)]], constant fa_vel_params& _1319 [[buffer(2)]], constant fa_skin& _451 [[buffer(3)]], constant fa_material_vs& _281 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _451, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1597 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _451);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1597;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _144, gl_InstanceIndex, _281, fa_pal_tex, fa_pal_smp, _451, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1319, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_251",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_423",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1292",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_199",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _79)\n{\n    float3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * _79.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _79, constant fa_material_vs& _88)\n{\n    v.world_pos.x += (_79.fa_time.x * _88.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _79 [[buffer(0)]], constant fa_material_vs& _88 [[buffer(4)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _79);\n    vertex0(param_6, _79, _88);\n    out.gl_Position = _79.fa_light_vp * float4(param_6.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_88",
            "msl_buffer_n": 4
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    float3 fa_normal [[attribute(5)]];\n    float2 fa_texcoord0 [[attribute(6)]];\n    float4 fa_tangent [[attribute(7)]];\n    float4 fa_color [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _274)\n{\n    int _277 = int(_274.fa_skin_info.y);\n    return (_277 == (-2)) ? fa_anim_header : _277;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _274, thread uint& gl_VertexIndex)\n{\n    int _287 = fa_morph_header(fa_anim_header, _274);\n    if (_287 < 0)\n    {\n        return;\n    }\n    int param = _287;\n    float4 _296 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _302 = min(int(_296.x), 64);\n    int _306 = int(_296.y);\n    int _311 = max(int(_296.z), 1);\n    int _315 = int(_296.w);\n    int _318 = _315 & 1;\n    int _319 = 1 + _318;\n    int _323 = _319 + ((_315 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _306)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _363;\n    for (int i = 0; i < _302; i++)\n    {\n        int param_1 = (_287 + 1) + (i >> 1);\n        float4 _358 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _363 = _358.xy;\n        }\n        else\n        {\n            _363 = _358.zw;\n        }\n        int _381 = ((int(_363.x) * _306) + int(gl_VertexIndex)) * _323;\n        int param_2 = _381;\n        int param_3 = _311;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _363.y);\n        if (shading)\n        {\n            if (_318 != 0)\n            {\n                int param_4 = _381 + 1;\n                int param_5 = _311;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _363.y);\n            }\n            if ((_315 & 2) != 0)\n            {\n                int param_6 = _381 + _319;\n                int param_7 = _311;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _363.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _440 = tangent;\n    float3 _442 = _440.xyz + dt;\n    tangent.x = _442.x;\n    tangent.y = _442.y;\n    tangent.z = _442.z;\n    bool _456;\n    if (shading)\n    {\n        _456 = int(_274.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _456 = shading;\n    }\n    if (_456)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_315 & 2) != 0)\n        {\n            float4 _472 = tangent;\n            float4 _474 = tangent;\n            float4 _479 = tangent;\n            float3 _481 = _479.xyz * rsqrt(fast::max(dot(_472.xyz, _474.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _481.x;\n            tangent.y = _481.y;\n            tangent.z = _481.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _274, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _274, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _109)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _159 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _159, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _159), texcoord0 * _109.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _109, constant fa_material_vs& _118)\n{\n    v.world_pos.x += (_109.fa_time.x * _118.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _109 [[buffer(0)]], constant fa_skin& _274 [[buffer(3)]], constant fa_material_vs& _118 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = p;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _274, gl_VertexIndex);\n    p = param;\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _109);\n    vertex0(param_9, _109, _118);\n    out.gl_Position = _109.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_109",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_118",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_274",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _251 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _251) & 65535u);\n    return float((weights[i >> 1] >> _251) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _285)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_285.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _298 = int(_285.fa_skin_layout.x);\n    if (_298 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _315 = as_type<float>(weights[i]);\n            int _328 = base + ((int(joints[i]) + ((_315 < 0.0) ? 256 : 0)) * 3);\n            float _331 = abs(_315);\n            int param = _328;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _331);\n            int param_1 = _328 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _331);\n            int param_2 = _328 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _331);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _298)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _382 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_382 == 0.0)\n            {\n                break;\n            }\n            int _393 = base + (param_6 * 3);\n            total += _382;\n            int param_7 = _393;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _382);\n            int param_8 = _393 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _382);\n            int param_9 = _393 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _382);\n        }\n        if ((_298 < 8) && (total > 0.0))\n        {\n            float4 _431 = float4(total);\n            r0 /= _431;\n            r1 /= _431;\n            r2 /= _431;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _99)\n{\n    float3 _143 = cross(model[1].xyz, model[2].xyz);\n    float _148 = (dot(model[0].xyz, _143) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_143 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _148, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _148), texcoord0 * _99.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _99, constant fa_material_vs& _107)\n{\n    v.world_pos.x += (_99.fa_time.x * _107.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _99 [[buffer(0)]], constant fa_skin& _285 [[buffer(3)]], constant fa_material_vs& _107 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _559 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _285);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _559;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _99);\n    vertex0(param_9, _99, _107);\n    out.gl_Position = _99.fa_light_vp * float4(param_9.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_99",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_107",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_285",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float speed;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float4 fa_inst_m0 [[attribute(1)]];\n    float4 fa_inst_m1 [[attribute(2)]];\n    float4 fa_inst_m2 [[attribute(3)]];\n    float4 fa_inst_m3 [[attribute(4)]];\n    uint4 fa_joints [[attribute(5)]];\n    uint4 fa_weights [[attribute(6)]];\n    float3 fa_normal [[attribute(7)]];\n    float2 fa_texcoord0 [[attribute(8)]];\n    float4 fa_tangent [[attribute(9)]];\n    float4 fa_color [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _277 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _277) & 65535u);\n    return float((weights[i >> 1] >> _277) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _311)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_311.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _324 = int(_311.fa_skin_layout.x);\n    if (_324 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _341 = as_type<float>(weights[i]);\n            int _354 = base + ((int(joints[i]) + ((_341 < 0.0) ? 256 : 0)) * 3);\n            float _357 = abs(_341);\n            int param = _354;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _357);\n            int param_1 = _354 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _357);\n            int param_2 = _354 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _357);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _324)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _408 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_408 == 0.0)\n            {\n                break;\n            }\n            int _419 = base + (param_6 * 3);\n            total += _408;\n            int param_7 = _419;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _408);\n            int param_8 = _419 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _408);\n            int param_9 = _419 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _408);\n        }\n        if ((_324 < 8) && (total > 0.0))\n        {\n            float4 _457 = float4(total);\n            r0 /= _457;\n            r1 /= _457;\n            r2 /= _457;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _311)\n{\n    int _536 = int(_311.fa_skin_info.y);\n    return (_536 == (-2)) ? fa_anim_header : _536;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _311, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _546 = fa_morph_header(fa_anim_header, _311);\n    if (_546 < 0)\n    {\n        return;\n    }\n    int param = _546;\n    float4 _555 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _561 = min(int(_555.x), 64);\n    int _565 = int(_555.y);\n    int _570 = max(int(_555.z), 1);\n    int _574 = int(_555.w);\n    int _577 = _574 & 1;\n    int _578 = 1 + _577;\n    int _582 = _578 + ((_574 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _565)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _622;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (_546 + 1) + (i >> 1);\n        float4 _617 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _622 = _617.xy;\n        }\n        else\n        {\n            _622 = _617.zw;\n        }\n        int _640 = ((int(_622.x) * _565) + int(gl_VertexIndex)) * _582;\n        int param_2 = _640;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _622.y);\n        if (shading)\n        {\n            if (_577 != 0)\n            {\n                int param_4 = _640 + 1;\n                int param_5 = _570;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _622.y);\n            }\n            if ((_574 & 2) != 0)\n            {\n                int param_6 = _640 + _578;\n                int param_7 = _570;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _622.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _699 = tangent;\n    float3 _701 = _699.xyz + dt;\n    tangent.x = _701.x;\n    tangent.y = _701.y;\n    tangent.z = _701.z;\n    bool _715;\n    if (shading)\n    {\n        _715 = int(_311.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _715 = shading;\n    }\n    if (_715)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_574 & 2) != 0)\n        {\n            float4 _731 = tangent;\n            float4 _733 = tangent;\n            float4 _738 = tangent;\n            float3 _740 = _738.xyz * rsqrt(fast::max(dot(_731.xyz, _733.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _740.x;\n            tangent.y = _740.y;\n            tangent.z = _740.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _311, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _311, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _125)\n{\n    float3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _174 = (dot(model[0].xyz, _169) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _174, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _174), texcoord0 * _125.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nvoid vertex0(thread VertexData& v, constant fa_mesh_vs_params& _125, constant fa_material_vs& _133)\n{\n    v.world_pos.x += (_125.fa_time.x * _133.speed);\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _125 [[buffer(0)]], constant fa_skin& _311 [[buffer(3)]], constant fa_material_vs& _133 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _826 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _311);\n    float3 p = in.fa_position;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param_3 = p;\n    float3 param_4 = in.fa_normal;\n    float4 param_5 = in.fa_tangent;\n    fa_morph(param_3, param_4, param_5, fa_anim_header, fa_pal_tex, fa_pal_smp, _311, fa_morph_tex, gl_VertexIndex);\n    p = param_3;\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _826;\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _125);\n    vertex0(param_12, _125, _133);\n    out.gl_Position = _125.fa_light_vp * float4(param_12.world_pos, 1.0);\n    return out;\n}\n\n",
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
            "inst_name": "_125",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_133",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_311",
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
