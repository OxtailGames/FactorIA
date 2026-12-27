{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "metal_macos",
  "params": [
    "ambientFlat",
    "matcapColor",
    "outlineColor",
    "outlineWidth",
    "rimColor",
    "rimLift",
    "rimLighting",
    "rimPower",
    "shadeColor",
    "shadeFromBase",
    "shadingShift",
    "shadingToony"
  ],
  "textures": [
    "matcapTex",
    "rimTex",
    "shadeTex"
  ],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _181 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_181 >> 16) & 255), float((_181 >> 8) & 255), float(_181 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _72)\n{\n    float3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * _72.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex)\n{\n    bool _81 = _72.fa_stereo.x > 0.5;\n    bool _91;\n    if (_81)\n    {\n        _91 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _91 = _81;\n    }\n    float4x4 _93;\n    if (_91)\n    {\n        _93 = _72.fa_view_proj_r;\n    }\n    else\n    {\n        _93 = _72.fa_view_proj;\n    }\n    return _93;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, constant fa_material_vs& _308)\n{\n    float _312 = fast::max(_308.outlineWidth, 0.0);\n    float _316 = length(v.world_normal);\n    if ((_312 <= 0.0) || (_316 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_316)) * _312);\n    return fa_view_proj_eye(_72, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _72)\n{\n    bool _110 = _72.fa_retro.x > 0.0;\n    bool _117;\n    if (_110)\n    {\n        _117 = p.w > 0.0;\n    }\n    else\n    {\n        _117 = _110;\n    }\n    if (_117)\n    {\n        float2 _130 = float2(_72.fa_retro.x * _72.fa_retro.y, _72.fa_retro.x) * 0.5;\n        float4 _131 = p;\n        float _134 = p.w;\n        float _145 = p.w;\n        float2 _146 = (floor(((_131.xy / float2(_134)) * _130) + float2(0.5)) / _130) * _145;\n        p.x = _146.x;\n        p.y = _146.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _72)\n{\n    float2 _158;\n    if (_72.fa_retro.z > 0.5)\n    {\n        _158 = uv * p.w;\n    }\n    else\n    {\n        _158 = uv;\n    }\n    return _158;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _72, thread uint& gl_InstanceIndex, constant fa_material_vs& _308, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _361 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _72);\n    float3 _565 = _361.world_pos;\n    fa_world_pos = _565;\n    fa_world_normal = _361.world_normal;\n    fa_world_tangent = _361.world_tangent;\n    fa_vertex_color = _361.color;\n    float4 clip = fa_view_proj_eye(_72, gl_InstanceIndex) * float4(_565, 1.0);\n    if (_72.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _361;\n        float4 param_7 = clip;\n        float3 param_8 = _565;\n        float4 _402 = fa_outline_hull(param_6, param_7, param_8, _72, gl_InstanceIndex, _308);\n        clip = _402;\n        fa_vertex_color = float4(_308.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _413 = fa_retro_snap(param_9, _72);\n    clip = _413;\n    float2 param_10 = _361.uv;\n    float4 param_11 = _413;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _72);\n    float inside = 1.0;\n    if (_72.fa_stereo.x > 0.5)\n    {\n        float _432 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _578 = clip;\n        inside = _578.w + (_432 * _578.x);\n        _578.x = (0.5 * _578.x) + ((0.5 * _432) * _578.w);\n        clip = _578;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _72 [[buffer(0)]], constant fa_material_vs& _308 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _72, gl_InstanceIndex, _308, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _558, thread float4& gl_FragCoord)\n{\n    float2 _6629;\n    if (_558.fa_retro_b.z > 0.5)\n    {\n        _6629 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6629 = uv;\n    }\n    return _6629;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1622 = _558.fa_cl_info.x < 0.0;\n    bool _1629;\n    if (!_1622)\n    {\n        _1629 = _558.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1629 = _1622;\n    }\n    bool _1637;\n    if (!_1629)\n    {\n        _1637 = _558.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1637 = _1629;\n    }\n    bool _1644;\n    if (!_1637)\n    {\n        _1644 = _558.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1644 = _1637;\n    }\n    bool _1651;\n    if (!_1644)\n    {\n        _1651 = _558.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1651 = _1644;\n    }\n    if (_1651)\n    {\n        return float4(0.0);\n    }\n    float4 _1661 = float4(world_pos, 1.0);\n    float _1667 = dot(_558.fa_cl_vpw, _1661);\n    if (!(_1667 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1689 = float2(dot(_558.fa_cl_vpx, _1661), dot(_558.fa_cl_vpy, _1661)) / float2(_1667);\n    int _1693 = int(_558.fa_cl_grid.x);\n    int _1697 = int(_558.fa_cl_grid.y);\n    int param = (int(_558.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_558.fa_cl_fwd.xyz, world_pos) + _558.fa_cl_fwd.w, _558.fa_cl_grid.w) / _558.fa_cl_grid.w) * _558.fa_cl_grid.z)), 0, int(_558.fa_cl_info.y) - 1) * _1697) + clamp(int(floor(((_1689.y * 0.5) + 0.5) * _558.fa_cl_grid.y)), 0, _1697 - 1)) * _1693)) + clamp(int(floor(((_1689.x * 0.5) + 0.5) * _558.fa_cl_grid.x)), 0, _1693 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1773 = fa_cluster_texel(param, _558, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1773.x), int(_1773.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6111 = dot(_558.fa_ct_fwd.xyz, world_pos) + _558.fa_ct_fwd.w;\n    float _6114 = fwidth(_6111);\n    bool _6117 = _558.fa_ct_b.y > 0.5;\n    bool _6124;\n    if (!_6117)\n    {\n        _6124 = _558.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6124 = _6117;\n    }\n    if (_6124)\n    {\n        fa_rt_slope = fast::min(1.5 * _6114, 0.100000001490116119384765625 * _6111);\n    }\n    fa_cl_ndir = int(_558.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6139 = fa_cluster_lookup(param, _558, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6139.x;\n    fa_cl_local = _6139.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6613 = fa_linear_to_srgb(param);\n        c = _6613;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6621 = fa_srgb_to_linear(param_1);\n            c = _6621;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _468;\n    if (bool(i.front_facing))\n    {\n        _468 = i.world_normal;\n    }\n    else\n    {\n        _468 = -i.world_normal;\n    }\n    float3 _492 = fast::normalize(i.world_tangent.xyz - (_468 * dot(_468, i.world_tangent.xyz)));\n    float3 _519 = fast::normalize(((_492 * m.x) + ((cross(_468, _492) * i.world_tangent.w) * m.y)) + (_468 * m.z));\n    float3 _522;\n    if (bool(i.front_facing))\n    {\n        _522 = _519;\n    }\n    else\n    {\n        _522 = -_519;\n    }\n    return _522;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _558, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_558.fa_env_horizon.w));\n    float param = _558.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6774 = fa_tex_fix(param_2, param_3);\n    float4 _10130 = base_t;\n    _10130.x = _6774.x;\n    _10130.y = _6774.y;\n    _10130.z = _6774.z;\n    base_t = _10130;\n    float4 _6788 = (_10130 * _558.fa_base_color) * i.vertex_color;\n    float3 _9864 = i.world_normal;\n    float2 _9887 = float2(0.0);\n    if (_558.fa_maps.z > 0.5)\n    {\n        float param_4 = _558.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_558.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6823 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6823 * 2.0) - float3(1.0);\n        bool _6830 = _558.fa_layers_f.w > 0.5;\n        bool _6837;\n        if (_6830)\n        {\n            _6837 = _558.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6837 = _6830;\n        }\n        if (_6837)\n        {\n            _9887 = m.xy;\n        }\n        else\n        {\n            float3 _6846 = m;\n            float2 _6848 = _6846.xy * _558.fa_maps.x;\n            float3 _10138 = _6846;\n            _10138.x = _6848.x;\n            _10138.y = _6848.y;\n            m = _10138;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10138;\n            _9864 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_558.fa_env_horizon.w));\n    float param_10 = _558.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6878 = fa_tex_fix(param_12, param_13);\n    float4 _10141 = mrt;\n    _10141.x = _6878.x;\n    _10141.y = _6878.y;\n    _10141.z = _6878.z;\n    mrt = _10141;\n    float4 _6908 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_558.fa_env_horizon.w));\n    float param_14 = _558.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6908.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6919 = fa_tex_fix(param_16, param_17);\n    float param_18 = _558.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_558.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6951 = fa_tex_fix(param_20, param_21);\n    float _9869 = _558.fa_layers_a.x;\n    float _9870 = _558.fa_layers_a.y;\n    float _9873 = _558.fa_layers_a.z;\n    float _9872 = _558.fa_layers_b.w;\n    float _9875 = _558.fa_layers_c.x;\n    if (_558.fa_layers_c.z > 0.5)\n    {\n        if (mod(_558.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _9869 *= _6919.y;\n            _9870 *= _6919.z;\n            _9872 *= _6908.w;\n        }\n        if (_558.fa_layers_c.z > 1.5)\n        {\n            _9873 *= mrt.x;\n            _9875 *= mrt.w;\n        }\n    }\n    return Surface{ _6788.xyz, _6788.w, _9864, fast::clamp(_558.fa_pbr.x * _6878.z, 0.0, 1.0), fast::clamp(_558.fa_pbr.y * _6878.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_558.fa_maps.y * (_6919.x - 1.0)), _558.fa_emissive.xyz + (_558.fa_model_emissive.xyz * _6951), _9869, _9870, _558.fa_layers_b.xyz, _9872, _9873, _558.fa_layers_a.w, _9875, _558.fa_layers_c.y, _558.fa_layers_d.xyz, _558.fa_tr_a.x, _558.fa_tr_a.y, _558.fa_tr_b.xyz, _558.fa_tr_a.z, _558.fa_layers_e.x, _558.fa_layers_e.y, _558.fa_layers_e.z, _558.fa_layers_f.xyz, _558.fa_layers_e.w, _9887 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _558, texture2d<float> shadeTex, sampler shadeTex_smp, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _6338 = fast::normalize(s.normal);\n    float3 _6351 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_558.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_6351, _6338), -dot(cross(i.view_dir, _6351), _6338)) * 0.49500000476837158203125) + float2(0.5)), bias(_558.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_558.fa_env_horizon.w)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1846 = rect.zw - rect.xy;\n    float2 _1850 = _1846 * atlas;\n    float2 _1854 = ddx * _1850;\n    float2 _1858 = ddy * _1850;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1846)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1854, _1854), dot(_1858, _1858)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1891 = _558.fa_counts.y < 0.5;\n    bool _1898;\n    if (!_1891)\n    {\n        _1898 = _558.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1898 = _1891;\n    }\n    if (_1898)\n    {\n        return;\n    }\n    float3 _1904 = dfdx(world_pos);\n    float3 _1907 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1911 = fa_cluster_texel(param, _558, fa_light_tex, fa_shadow_smp);\n    int _1915 = int(_1911.w);\n    if (_1915 < 1)\n    {\n        return;\n    }\n    int _1925 = int(_558.fa_counts.y + 0.5);\n    int param_1 = _1925;\n    float4 _1929 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1932 = _1929.yz;\n    int _1936 = int(_1929.w);\n    int param_2 = _1925 + 1;\n    float4 _1941 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1942 = _1941.x;\n    int _1948 = int(_558.fa_counts.w + 0.5) - 1;\n    int _1952 = int(_1911.z);\n    float3 _2217;\n    for (int k = 0; k < _1915; k++)\n    {\n        int _1965 = _1952 + k;\n        int param_3 = _1936 + (_1965 >> 2);\n        int _1982 = (_1925 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1965 & 3]) * 7);\n        int param_4 = _1982 + 6;\n        float4 _1987 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1987.w + 0.5) >> _1948) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1982;\n        float4 _2002 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1982 + 1;\n        float4 _2007 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1982 + 2;\n        float4 _2012 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2015 = _2002.xyz;\n        float _2020 = dot(_2015, world_pos) + _2002.w;\n        float3 _2022 = _2007.xyz;\n        float _2027 = dot(_2022, world_pos) + _2007.w;\n        float3 _2029 = _2012.xyz;\n        float _2034 = dot(_2029, world_pos) + _2012.w;\n        bool _2039 = abs(_2020) > 0.5;\n        bool _2047;\n        if (!_2039)\n        {\n            _2047 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2047 = _2039;\n        }\n        bool _2055;\n        if (!_2047)\n        {\n            _2055 = abs(_2034) > 0.5;\n        }\n        else\n        {\n            _2055 = _2047;\n        }\n        if (_2055)\n        {\n            continue;\n        }\n        float _2070 = fast::clamp(dot(geo_normal, fast::normalize(_2029)) * _1987.z, 0.0, 1.0);\n        if (_2070 <= 0.0)\n        {\n            continue;\n        }\n        float _2090 = (fast::clamp((0.5 - abs(_2034)) * 10.0, 0.0, 1.0) * _2070) * _1987.x;\n        float2 _2098 = float2(_2020 + 0.5, 0.5 - _2027);\n        float2 _2108 = float2(dot(_2015, _1904), dot(_2022, _1904));\n        float2 _2118 = float2(dot(_2015, _1907), dot(_2022, _1907));\n        int param_8 = _1982 + 5;\n        float4 _2123 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1982 + 3;\n        float4 _2128 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1982 + 4;\n        float4 _2133 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2123.xyz;\n        bool _2143 = _2128.z > _2128.x;\n        if (_2143)\n        {\n            float4 param_11 = _2128;\n            float2 param_12 = _2098;\n            float2 param_13 = _1932;\n            float2 param_14 = _2108;\n            float2 param_15 = _2118;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1942 > 0.5) && (_1942 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2169 = fa_dc_to_linear(param_16);\n                float4 _9965 = tx;\n                _9965.x = _2169.x;\n                _9965.y = _2169.y;\n                _9965.z = _2169.z;\n                tx = _9965;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2090 * tex_a) * _2123.w, 0.0, 1.0)));\n        if (_2133.z > _2133.x)\n        {\n            float4 param_17 = _2133;\n            float2 param_18 = _2098;\n            float2 param_19 = _1932;\n            float2 param_20 = _2108;\n            float2 param_21 = _2118;\n            float4 _2213 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1942 > 1.5)\n            {\n                float3 param_22 = _2213.xyz;\n                float3 _2223 = fa_dc_to_srgb(param_22);\n                _2217 = _2223;\n            }\n            else\n            {\n                _2217 = _2213.xyz;\n            }\n            float3 _2232 = (_2217 * 2.0) - float3(1.0);\n            float2 _2237 = _2232.xy * _1987.y;\n            float3 _2259 = (fast::normalize(_2015) * _2237.x) + (fast::normalize(_2022) * _2237.y);\n            float3 _2262 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2262, fast::normalize((_2262 * fast::max(_2232.z, 0.0500000007450580596923828125)) + (_2259 - (_2262 * dot(_2262, _2259)))), float3(fast::clamp(_2090 * (_2143 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _7285 = ix < org.x;\n    bool _7294;\n    if (!_7285)\n    {\n        _7294 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7294 = _7285;\n    }\n    bool _7302;\n    if (!_7294)\n    {\n        _7302 = iz < org.y;\n    }\n    else\n    {\n        _7302 = _7294;\n    }\n    bool _7311;\n    if (!_7302)\n    {\n        _7311 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7311 = _7302;\n    }\n    if (_7311)\n    {\n        return 0.0;\n    }\n    int _7321 = ((ix & 31) * 32) + (iz & 31);\n    int _7326 = base + (_7321 >> 2);\n    float4 _7337 = fa_light_tex.read(uint2(int2(_7326 & 1023, _7326 >> 10)), 0);\n    int _7340 = _7321 & 3;\n    float _7344;\n    if (_7340 == 0)\n    {\n        _7344 = _7337.x;\n    }\n    else\n    {\n        float _7352;\n        if (_7340 == 1)\n        {\n            _7352 = _7337.y;\n        }\n        else\n        {\n            float _7360;\n            if (_7340 == 2)\n            {\n                _7360 = _7337.z;\n            }\n            else\n            {\n                _7360 = _7337.w;\n            }\n            _7352 = _7360;\n        }\n        _7344 = _7352;\n    }\n    return float(y < (_7344 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_558.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _7390 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _7395 = _7390.xz - float2(0.5);\n    float2 _7398 = floor(_7395);\n    float2 _7402 = _7395 - _7398;\n    int _7406 = int(_7398.x);\n    int _7410 = int(_7398.y);\n    int _7414 = int(_558.fa_weather3.x);\n    int2 _7422 = int2(int(_558.fa_weather3.y), int(_558.fa_weather3.z));\n    int param = _7406;\n    int param_1 = _7410;\n    float _7430 = _7390.y;\n    float param_2 = _7430;\n    int param_3 = _7414;\n    int2 param_4 = _7422;\n    int _7438 = _7406 + 1;\n    int param_5 = _7438;\n    int param_6 = _7410;\n    float param_7 = _7430;\n    int param_8 = _7414;\n    int2 param_9 = _7422;\n    int _7452 = _7410 + 1;\n    int param_10 = _7406;\n    int param_11 = _7452;\n    float param_12 = _7430;\n    int param_13 = _7414;\n    int2 param_14 = _7422;\n    int param_15 = _7438;\n    int param_16 = _7452;\n    float param_17 = _7430;\n    int param_18 = _7414;\n    int2 param_19 = _7422;\n    float _7482 = _7402.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _7482), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _7482), _7402.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _558)\n{\n    return _558.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _7072 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _7082 = _7072 + float3(dot(_7072, _7072.yzx + float3(33.3300018310546875)));\n    return fract((_7082.x + _7082.y) * _7082.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _7096 = floor(p);\n    float2 _7099 = fract(p);\n    float2 _7107 = (_7099 * _7099) * (float2(3.0) - (_7099 * 2.0));\n    float2 _7112 = mod(_7096, float2(period));\n    float2 _7119 = mod(_7096 + float2(1.0), float2(period));\n    float2 param = _7112;\n    float2 param_1 = float2(_7119.x, _7112.y);\n    float _7131 = _7107.x;\n    float2 param_2 = float2(_7112.x, _7119.y);\n    float2 param_3 = _7119;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7131), mix(fa_hash21(param_2), fa_hash21(param_3), _7131), _7107.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _558)\n{\n    float _7174 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7174 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _7182 = xz * 3.0;\n    float2 _7188 = mod(floor(_7182), float2(3840.0));\n    float2 param = _7188 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _7206 = fract(_7182) - float2(0.5);\n    float2 param_1 = _7188 + float2(3.0);\n    float2 param_2 = _7188 + float2(29.0);\n    float2 _7224 = _7206 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _7188 + float2(17.0);\n    float _7236 = fract((_558.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _7239 = length(_7224);\n    float _7244 = _7239 - (_7236 * 0.3499999940395355224609375);\n    return (_7224 / float2(fast::max(_7239, 9.9999997473787516355514526367188e-05))) * ((sin(_7244 * 70.0) * (((1.0 - _7236) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7244)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_7206.x), abs(_7206.y))))) * _7174);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _7498 = fast::clamp(_558.fa_weather.x, 0.0, 1.0);\n    float wet = _7498;\n    float _7502 = fast::clamp(_558.fa_weather.y, 0.0, 1.0);\n    float snow = _7502;\n    float _7506 = fast::clamp(_558.fa_weather.w, 0.0, 1.0);\n    float pud = _7506;\n    if (((_7498 <= 0.0) && (_7502 <= 0.0)) && (_7506 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7524 = 1.0 - fa_shelter(param, _558, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _7526 = wet;\n    float _7527 = _7526 * _7524;\n    wet = _7527;\n    float _7529 = snow;\n    float _7530 = _7529 * _7524;\n    snow = _7530;\n    float _7532 = pud;\n    float _7533 = _7532 * _7524;\n    pud = _7533;\n    if (((_7527 <= 0.0) && (_7530 <= 0.0)) && (_7533 <= 0.0))\n    {\n        return;\n    }\n    float3 _7548 = s.normal;\n    float _7552 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_7548).y);\n    float _7555 = s.metallic;\n    float _7557 = 1.0 - fast::clamp(_7555, 0.0, 1.0);\n    float _7561 = 1.0 - _7552;\n    float _7562 = wet * _7561;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7562) * _7557));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _7562);\n    float _7585 = (0.300000011920928955078125 * _7562) * _7557;\n    if (_7585 > s.clearcoat)\n    {\n        s.clearcoat = _7585;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7598;\n    if (pud > 0.0)\n    {\n        _7598 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7598 = 0.0;\n    }\n    if (_7598 > 0.0)\n    {\n        float2 _7616 = fa_world_pos.xz + fa_weather_origin(_558);\n        float2 param_1 = _7616 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_7616 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7650 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7598) * _7561;\n        if (_7650 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_7650));\n            float _7665 = fast::clamp(_558.fa_weather2.x, 0.0, 1.0);\n            if (_7665 > 0.0)\n            {\n                float2 param_5 = _7616;\n                float param_6 = _7665;\n                float param_7 = fa_footprint;\n                float2 _7677 = fa_ripples(param_5, param_6, param_7, _558);\n                n += (float3(_7677.x, 0.0, _7677.y) * _7650);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7650));\n            s.metallic *= (1.0 - _7650);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7650);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7650);\n            s.clearcoat = fast::max(s.clearcoat, _7650);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_558.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_7552 * 0.949999988079071044921875));\n    s.metallic *= _7561;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7552);\n    s.clearcoat *= _7561;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _7766 = float(3 << rootLevel);\n    float span = _7766;\n    float3 _7772 = floor(rel / float3(_7766));\n    bool _7775 = any(_7772 < float3(0.0));\n    bool _7783;\n    if (!_7775)\n    {\n        _7783 = any(_7772 >= dims);\n    }\n    else\n    {\n        _7783 = _7775;\n    }\n    if (_7783)\n    {\n        return 0;\n    }\n    int _7803 = int((_7772.x + (dims.x * (_7772.y + (dims.y * _7772.z)))) + 0.5);\n    int param = base + (_7803 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_7803 & 3]);\n    float3 org = _7772 * span;\n    int _7821 = rootLevel + 2;\n    for (int k = 0; (k < _7821) && (code > 0); k++)\n    {\n        float _7834 = span;\n        float _7835 = _7834 * 0.5;\n        span = _7835;\n        float3 _7837 = org;\n        float3 _7842 = step(_7837 + float3(_7835), rel);\n        org = _7837 + (_7842 * _7835);\n        int _7860 = int(((_7842.x + (2.0 * _7842.y)) + (4.0 * _7842.z)) + 0.5);\n        int param_1 = (base + code) + (_7860 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_7860 & 3]);\n    }\n    int _7877;\n    if (code < 0)\n    {\n        _7877 = -code;\n    }\n    else\n    {\n        _7877 = 0;\n    }\n    return _7877;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5521 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5524 = _5521.x;\n    float _5526 = _5521.z;\n    float2 e = float2(_5524, _5526);\n    if (_5521.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5526)) * ((_5524 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5524)) * ((_5526 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _7892 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _7900 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _7908 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _7912 = fast::max(_7892.w, 9.9999997473787516355514526367188e-05);\n    float3 _7920 = (fa_world_pos - _7892.xyz) / float3(_7912);\n    int _7927 = region + int(_7908.x + 0.5);\n    int param_3 = _7927;\n    float3 param_4 = _7920;\n    float3 param_5 = _7900.xyz;\n    int param_6 = int(_7900.w + 0.5);\n    int _7941 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_7941 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _7956 = _7920 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _7960 = _7927 + _7941;\n    int param_7 = _7960;\n    float4 _7962 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _7966 = _7962.x < 0.0;\n    int _7969;\n    if (_7966)\n    {\n        _7969 = min(int(_7962.y + 0.5), 8);\n    }\n    else\n    {\n        _7969 = 1;\n    }\n    float _7983 = 0.3257350027561187744140625 * n.y;\n    float _7987 = 0.3257350027561187744140625 * n.z;\n    float _7991 = 0.3257350027561187744140625 * n.x;\n    float _7998 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8005 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8014 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8021 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8034 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _8044 = 8 + int(_7908.w);\n    int _8056;\n    float _8213;\n    float _8226;\n    float _8240;\n    for (int i = 0; i < _7969; i++)\n    {\n        if (_7966)\n        {\n            int param_8 = (_7960 + 1) + (i / 4);\n            _8056 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _8056 = _7941;\n        }\n        float4 brick = _7962;\n        if (_7966)\n        {\n            int param_9 = _7927 + _8056;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _8089 = int(brick.x + 0.5);\n        int _8092 = _8089 & 15;\n        float _8096 = float(1 << _8092);\n        bool _8099 = !_7966;\n        bool _8105;\n        if (_8099)\n        {\n            _8105 = (_8089 & 16) != 0;\n        }\n        else\n        {\n            _8105 = _8099;\n        }\n        bool _8109 = (_8089 & 32) != 0;\n        float3 spot = _7920;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_7966)\n        {\n            float3 _8118 = spot;\n            float3 _8127 = fast::clamp(_8118, brick.yzw, brick.yzw + float3(3.0 * _8096));\n            float _8134 = 1.0 - (length(_8118 - _8127) / _8096);\n            within = _8134;\n            spot = _8127;\n            if (!(_8134 > 0.0))\n            {\n                continue;\n            }\n            float _8144 = 1.0 - within;\n            pull = within / fast::max(_8144 * _8144, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _7912 * _8096;\n            info.x = float(_8092);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _8171 = (spot - brick.yzw) / float3(_8096);\n        float3 _8174 = floor(_8171);\n        float3 _8176 = fast::clamp(_8174, float3(0.0), float3(2.0));\n        float3 _8181 = fast::clamp(_8171 - _8176, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _8044; k++)\n        {\n            float _8199 = float(k & 1);\n            float _8203 = float((k >> 1) & 1);\n            float _8207 = float((k >> 2) & 1);\n            if (_8199 > 0.5)\n            {\n                _8213 = _8181.x;\n            }\n            else\n            {\n                _8213 = 1.0 - _8181.x;\n            }\n            if (_8203 > 0.5)\n            {\n                _8226 = _8181.y;\n            }\n            else\n            {\n                _8226 = 1.0 - _8181.y;\n            }\n            if (_8207 > 0.5)\n            {\n                _8240 = _8181.z;\n            }\n            else\n            {\n                _8240 = 1.0 - _8181.z;\n            }\n            float w = (_8213 * _8226) * _8240;\n            float3 _8254 = _8176 + float3(_8199, _8203, _8207);\n            int _8267 = int(((_8254.x + (4.0 * _8254.y)) + (16.0 * _8254.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_7927 + _8056) + 1) + (_8267 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _8287 = int(blocks[_8267 & 3]);\n            if (_8287 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_8287 < 0))\n            {\n                continue;\n            }\n            float2 _8315 = float2(float(_8287 % 102) * 10.0, 1024.0 + (float(_8287 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_8109)\n            {\n                float2 param_11 = _8315 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _8341 = ((_7956 - (brick.yzw + (_8254 * _8096))) * _7912) - moved;\n            float _8344 = length(_8341);\n            if (_8344 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _8353 = _8341 / float3(_8344);\n                float _8360 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_8353, n)) * 0.5);\n                w *= (_8360 * _8360);\n                if (!_8105)\n                {\n                    float3 param_12 = _8353;\n                    float2 param_13 = (_8315 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _8382 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _8389 = fast::min(_8344 / _7908.y, 1.0);\n                    float _8392 = _8382.x;\n                    if (_8389 > _8392)\n                    {\n                        float _8405 = fast::max(_8382.y - (_8392 * _8392), 0.0);\n                        float _8410 = _8389 - _8392;\n                        float _8419 = _8405 / fast::max(_8405 + (_8410 * _8410), 9.9999999600419720025001879548654e-13);\n                        w *= ((_8419 * _8419) * _8419);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _8315 + float2(0.5, 10.5);\n            float4 _8440 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _8315 + float2(1.5, 10.5);\n            float4 _8446 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _8315 + float2(2.5, 10.5);\n            float4 _8452 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _8315 + float2(3.5, 10.5);\n            float4 _8458 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _8315 + float2(4.5, 10.5);\n            float4 _8464 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _8315 + float2(5.5, 10.5);\n            float4 _8471 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _8315 + float2(6.5, 10.5);\n            here += ((((((((((_8440.xyz * 0.2820948064327239990234375) + (float3(_8440.w, _8446.xy) * _7983)) + (float3(_8446.zw, _8452.x) * _7987)) + (_8452.yzw * _7991)) + (_8458.xyz * _7998)) + (float3(_8458.w, _8464.xy) * _8005)) + (float3(_8464.zw, _8471.x) * _8014)) + (_8471.yzw * _8021)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _8034)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _8564 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_8564 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_8564 / total));\n        weights += _8564;\n        if (_8099 || (_8564 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8174, float3(1.0)), 2.0);\n        }\n        if (_7966 && (_8564 > strongest))\n        {\n            strongest = _8564;\n            spacing = _7912 * _8096;\n            info.x = float(_8092);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _7908.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _8638 = !moving;\n    bool _8645;\n    if (_8638)\n    {\n        _8645 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _8645 = _8638;\n    }\n    if (_8645)\n    {\n        return;\n    }\n    float4 _8650 = slot;\n    float _8652 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _8650;\n    spacing = _8652;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _8661 = left * layer.w;\n    bool _8664 = !(left > 0.001000000047497451305389404296875);\n    bool _8671;\n    if (!_8664)\n    {\n        _8671 = !(_8661 > 0.0);\n    }\n    else\n    {\n        _8671 = _8664;\n    }\n    if (_8671)\n    {\n        return;\n    }\n    acc += (layer.xyz * _8661);\n    left -= _8661;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _8689 = int(_558.fa_pv.x + 0.5);\n    int _8694 = int(_558.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _8694) && (i < 8); i++)\n    {\n        int param = _8689;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _8737 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _8737;\n        if (!(_8737.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_8694 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_param_color(thread const float3& c, constant fa_mesh_fs_params& _558)\n{\n    float3 _534 = fast::max(c, float3(0.0));\n    return select(c, mix(powr((_534 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _534 * float3(0.077399380505084991455078125), step(_534, float3(0.040449999272823333740234375))), bool3(_558.fa_retro.z > 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_558.fa_cl_info.x) + int(_558.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _558, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _558)\n{\n    return li * ((_558.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6041;\n    if (fa_lm.z > 0.5)\n    {\n        _6041 = 0.0;\n    }\n    else\n    {\n        _6041 = (1.0 - fast::clamp(_558.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6057 = _558.fa_gi_px.y > 0.5;\n    if ((_6041 >= 1.0) && (!_6057))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _558) + 3;\n    float4 _6072 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _6087;\n    if (_6057)\n    {\n        _6087 = (int(_6072.y + 0.5) & (int(_558.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6087 = _6057;\n    }\n    if (_6087)\n    {\n        return 0.0;\n    }\n    bool _6092 = _6041 < 1.0;\n    bool _6098;\n    if (_6092)\n    {\n        _6098 = _6072.w > 0.5;\n    }\n    else\n    {\n        _6098 = _6092;\n    }\n    return _6098 ? _6041 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _851 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _864 = (c - (ru * hx)) - p;\n        float3 _870 = ru * (2.0 * hx);\n        float _876 = fast::max(dot(_870, _870), 9.9999999392252902907785028219223e-09);\n        float _880 = dot(_864, _870);\n        float t = fast::clamp((-_880) / _876, 0.0, 1.0);\n        if (_851)\n        {\n            float _895 = dot(r, _870);\n            float _901 = _876 - (_895 * _895);\n            if (abs(_901) > (9.9999997473787516355514526367188e-06 * _876))\n            {\n                t = fast::clamp(((dot(r, _864) * _895) - _880) / _901, 0.0, 1.0);\n            }\n        }\n        return (p + _864) + (_870 * t);\n    }\n    float3 q = p;\n    float _933 = dot(r, axis);\n    bool _941;\n    if (_851)\n    {\n        _941 = abs(_933) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _941 = _851;\n    }\n    if (_941)\n    {\n        float _951 = dot(c - p, axis) / _933;\n        if (_951 > 0.0)\n        {\n            q = p + (r * _951);\n        }\n    }\n    float3 _964 = q - c;\n    float2 xy = float2(dot(_964, ru), dot(_964, uu));\n    if (shape > 0.5)\n    {\n        float _979 = length(xy);\n        if (_979 > hx)\n        {\n            xy *= (hx / _979);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _771 = dot(d, right);\n    float _775 = dot(d, up);\n    float _786;\n    if (((_771 * _771) + (_775 * _775)) > 1.0000000133514319600180897396058e-10)\n    {\n        _786 = precise::atan2(_775, _771) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _786 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_786 - floor(_786)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _574 = abs(d);\n    float _576 = _574.x;\n    float _578 = _574.y;\n    bool _579 = _576 >= _578;\n    bool _587;\n    if (_579)\n    {\n        _587 = _576 >= _574.z;\n    }\n    else\n    {\n        _587 = _579;\n    }\n    int _588;\n    if (_587)\n    {\n        _588 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _601;\n        if (_578 >= _574.z)\n        {\n            _601 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _601 = (d.z > 0.0) ? 4 : 5;\n        }\n        _588 = _601;\n    }\n    return _588;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1017 = fa_light_base(param, _558);\n    bool _1021 = _558.fa_ambient.w > 4.5;\n    int param_1 = _1017;\n    float4 _1025 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1017 + 1;\n    float4 _1030 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1033 = _1030.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1043 = _1021 && (_1033 > 2.5);\n    fa_light_is_area = _1043;\n    bool _1045 = _1033 < 0.5;\n    float3 l;\n    if (_1045)\n    {\n        l = fast::normalize(_1025.xyz);\n        if (_1021)\n        {\n            int param_3 = _1017 + 6;\n            float4 _1059 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1059.z > 0.5)\n            {\n                int param_4 = _1017 + 4;\n                float4 _1069 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1017 + 5;\n                float4 _1074 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1059.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1069.xyz) * _1069.w, (-dot(world_pos, _1074.xyz)) * _1074.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1104 = _1025.xyz;\n        float3 _1106 = _1104 - world_pos;\n        float3 to_light = _1106;\n        float _1109 = length(_1106);\n        float reach = _1109;\n        bool front = true;\n        if (_1043)\n        {\n            int param_8 = _1017 + 7;\n            reach = fast::max(_1109 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1017 + 4;\n            float4 _1133 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1017 + 5;\n            float4 _1138 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1017 + 6;\n            float4 _1143 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1144 = _1143.w;\n            int param_12 = _1017 + 2;\n            float3 _1151 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1153 = _1144 > 1.5;\n            bool _1161;\n            if (!_1153)\n            {\n                _1161 = dot(_1151, to_light) < 0.0;\n            }\n            else\n            {\n                _1161 = _1153;\n            }\n            front = _1161;\n            float3 r = float3(0.0);\n            bool _1167 = _558.fa_stereo_px.x > 0.0;\n            bool _1178;\n            if (_1167)\n            {\n                _1178 = gl_FragCoord.x >= _558.fa_stereo_px.x;\n            }\n            else\n            {\n                _1178 = _1167;\n            }\n            float4 _1179;\n            if (_1178)\n            {\n                _1179 = _558.fa_camera_pos_r;\n            }\n            else\n            {\n                _1179 = _558.fa_camera_pos;\n            }\n            float3 _1192 = _1179.xyz - world_pos;\n            bool _1196 = dot(n, n) > 0.5;\n            bool _1204;\n            if (_1196)\n            {\n                _1204 = dot(_1192, _1192) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1204 = _1196;\n            }\n            if (_1204)\n            {\n                r = reflect(-fast::normalize(_1192), fast::normalize(n));\n            }\n            float3 param_13 = _1104;\n            float3 param_14 = _1151;\n            float3 param_15 = _1133.xyz;\n            float3 param_16 = _1138.xyz;\n            float param_17 = _1133.w;\n            float param_18 = _1138.w;\n            float param_19 = _1144;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1240 = length(to_light);\n        dist = _1240;\n        l = to_light / float3(fast::max(_1240, 9.9999997473787516355514526367188e-05));\n        float _1254 = reach / fast::max(_1025.w, 0.001000000047497451305389404296875);\n        float _1260 = fast::clamp(1.0 - (_1254 * _1254), 0.0, 1.0);\n        float _1262;\n        if (front)\n        {\n            _1262 = _1260 * _1260;\n        }\n        else\n        {\n            _1262 = 0.0;\n        }\n        atten = _1262;\n        bool _1273 = _1033 < 2.5;\n        if ((_1033 > 1.5) && _1273)\n        {\n            int param_22 = _1017 + 2;\n            float4 _1281 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1291 = _1281.w;\n            int param_23 = _1017 + 3;\n            float4 _1296 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1297 = _1296.x;\n            float cos_inner = _1297;\n            if (_1297 > 1.5)\n            {\n                cos_inner = mix(_1291, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1291, cos_inner, dot(-l, fast::normalize(_1281.xyz)));\n        }\n        if (_1021 && (_1033 < 1.5))\n        {\n            int param_24 = _1017 + 6;\n            float4 _1321 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1321.z > 0.5)\n            {\n                float3 _1329 = -to_light;\n                int param_25 = _1017 + 4;\n                int param_26 = _1017 + 5;\n                float3 _1343 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1347 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1356 = float3(dot(_1329, _1343), dot(_1329, _1347), dot(_1329, cross(_1343, _1347)));\n                float3 param_27 = _1356;\n                int _1360 = fa_cube_face(param_27);\n                int param_28 = _1360;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1387 = float2(dot(_1356, cross(param_29, param_30)), dot(_1356, param_30)) / float2(fast::max(dot(_1356, param_29), 9.9999997473787516355514526367188e-05));\n                int _1391 = _1360 / 3;\n                float2 param_31 = _1321.xy + (float2(float(_1360 - (_1391 * 3)), float(_1391)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1387.x), 0.5 - (0.5 * _1387.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1017 + 7;\n            float4 _1421 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1421.z > 0.5)\n            {\n                int param_34 = _1017 + 2;\n                int param_35 = _1017 + 4;\n                int param_36 = _1017 + 5;\n                float2 param_37 = _1421.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1021 && _1273)\n            {\n                int param_42 = _1017 + 6;\n                float4 _1468 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1017 + 7;\n                float4 _1473 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1476 = _1468.z > 0.5;\n                bool _1483;\n                if (!_1476)\n                {\n                    _1483 = _1473.z > 0.5;\n                }\n                else\n                {\n                    _1483 = _1476;\n                }\n                if (_1483)\n                {\n                    int param_44 = _1017 + 2;\n                    float4 _1490 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1494 = fast::normalize(_1490.xyz);\n                    int param_45 = _1017 + 4;\n                    float4 _1499 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1017 + 5;\n                    float4 _1504 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1476)\n                    {\n                        float3 _1512 = -to_light;\n                        float _1519 = _1490.w;\n                        float _1535 = 0.5 / fast::max(dot(_1512, _1494) * (sqrt(fast::max(1.0 - (_1519 * _1519), 0.0)) / fast::max(_1519, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1468.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1512, _1499.xyz) * _1535), 0.5 - (dot(_1512, _1504.xyz) * _1535));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1473.z > 0.5)\n                    {\n                        float2 param_49 = _1473.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1494;\n                        float3 param_52 = _1499.xyz;\n                        float3 param_53 = _1504.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9811 = _1030.xyz * atten;\n    if (_1021)\n    {\n        _9811 *= fa_light_tint;\n    }\n    int _1604;\n    if (_1045)\n    {\n        _1604 = 0;\n    }\n    else\n    {\n        _1604 = ((_1033 > 1.5) && (_1033 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _9811, atten, 1.0, dist, _1604 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, thread float& fa_pv_cover, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6168 = n < 0;\n    bool _6175;\n    if (!_6168)\n    {\n        _6175 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6175 = _6168;\n    }\n    if (_6175)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6183 = fa_cl_light(param, _558, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _6183;\n    float _6187 = fa_baked_keep(param_1, fa_pv_cover, _558, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6187 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6183;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _6203 = fa_light_sample_n(param_2, param_3, param_4, _558, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _6203.direction, _6203.color * _6187, _6203.attenuation * _6187, _6203.shadow, _6203._distance, _6203.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _4991 = clamp(p, int2(0), size - int2(1));\n    float4 _4998 = fa_screen_tex.read(uint2(_4991), 0);\n    bool _5001 = _4998.w > 0.5;\n    bool _5011;\n    if (_5001)\n    {\n        _5011 = abs(d - _4998.x) <= tol;\n    }\n    else\n    {\n        _5011 = _5001;\n    }\n    if (_5011)\n    {\n        best = fast::min(best, mod(floor(_4998.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _4991;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2353)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3188 = int(face.y + 0.5);\n    int _3199 = 32 >> _3188;\n    int _3202 = 32 >> ((want < _3188) ? _3188 : want);\n    int n = _3202;\n    float2 _3214 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3226 = int2(fast::clamp(floor(_3214 * float(_3202)), float2(0.0), float2(float(_3202 - 1))));\n    int2 page = _3226;\n    int _3244 = (((((_3199 * _3199) - (_3202 * _3202)) * 4) / 3) + (_3226.y * _3202)) + _3226.x;\n    int param = int(face.x + 0.5) + (_3244 >> 2);\n    float4 _3254 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3257 = _3244 & 3;\n    float _3261;\n    if (_3257 == 0)\n    {\n        _3261 = _3254.x;\n    }\n    else\n    {\n        float _3269;\n        if (_3257 == 1)\n        {\n            _3269 = _3254.y;\n        }\n        else\n        {\n            float _3277;\n            if (_3257 == 2)\n            {\n                _3277 = _3254.z;\n            }\n            else\n            {\n                _3277 = _3254.w;\n            }\n            _3269 = _3277;\n        }\n        _3261 = _3269;\n    }\n    if (_3261 < 0.5)\n    {\n        return -1;\n    }\n    int _3296 = int(_3261 + 0.5);\n    int _3300 = (_3296 >> 14) & 15;\n    int _3302 = 32 >> _3300;\n    n = _3302;\n    float _3305 = float(_3302);\n    page = int2(fast::clamp(floor(_3214 * _3305), float2(0.0), float2(float(_3302 - 1))));\n    int _3317 = (_3296 & 16383) - 1;\n    int _3322 = int(_2353.fa_vsm_az.w + 0.5);\n    float _3333 = ((2.0 * face.z) * q.z) / (_3305 * 128.0);\n    float _3338;\n    if (biases.y > 0.0)\n    {\n        _3338 = biases.y;\n    }\n    else\n    {\n        _3338 = 1.5 * _3333;\n    }\n    float3 _3352 = q + (dq * _3338);\n    float _3360 = _3352.z;\n    int _3380 = _3317 / _3322;\n    float2 _3390 = float2(float(_3317 - (_3380 * _3322)), float(_3380)) * 136.0;\n    uv = ((_3390 + float2(4.0)) + fast::clamp(((((_3352.xy / float2((2.0 * face.z) * fast::max(_3360, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2353.fa_vsm_atlas.xy;\n    rect = float4((_3390 + float2(0.5)) / _2353.fa_vsm_atlas.xy, (_3390 + float2(135.5)) / _2353.fa_vsm_atlas.xy);\n    float _3420;\n    if (biases.x > 0.0)\n    {\n        _3420 = biases.x;\n    }\n    else\n    {\n        _3420 = 1.5 * _3333;\n    }\n    z = float4(_3360 - (_3420 * (1.0 + (0.5 * biases.z))), _3333, (_3333 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3296 >> 18);\n    return _3300;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2400 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2404;\n    if (conv.x < 0.5)\n    {\n        _2404 = _2400;\n    }\n    else\n    {\n        _2404 = (conv.y * conv.z) / (conv.z - (_2400 * (conv.z - conv.y)));\n    }\n    return _2404;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _558, thread float4& gl_FragCoord)\n{\n    float _2302;\n    if (gl_FragCoord.x >= _558.fa_stereo_px.x)\n    {\n        _2302 = _558.fa_stereo_px.x;\n    }\n    else\n    {\n        _2302 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2302, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _558, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2450 = fa_shadow_noise(_558, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2456 = float2(cos(_2450), sin(_2450));\n    float2 dir = _2456;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2465;\n        if (k < 0.0)\n        {\n            _2465 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2465 = k;\n        }\n        float _2488 = fast::clamp((_2465 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2506 = sqrt((float(i) + 0.5) * 0.0625) * _2488;\n            float2 param_3 = uv + (dir * (_2353.fa_shadow_bias.zw * _2506));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2520 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2520 < (zr - (_2506 * plane)))\n            {\n                sum += _2520;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2548 = sum / cnt;\n        float _2558;\n        if (k < 0.0)\n        {\n            _2558 = (-k) / fast::max(_2548, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2558 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2548, 0.0) * unit) * _2558) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2456;\n    }\n    float lit = 0.0;\n    int _2592 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2592; i_1++)\n    {\n        float _2611 = sqrt((float(i_1) + 0.5) / float(_2592)) * radius;\n        float2 param_7 = uv + (dir * (_2353.fa_shadow_bias.zw * _2611));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2611 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2592);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_shadow_tex)\n{\n    bool _3454 = _558.fa_pbr.z < 0.5;\n    bool _3461;\n    if (!_3454)\n    {\n        _3461 = _2353.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3461 = _3454;\n    }\n    if (_3461)\n    {\n        return 1.0;\n    }\n    int param = (int(_2353.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3474 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3475 = _3474.x;\n    if (_3475 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3484 = int(_3475 + 0.5);\n    int param_1 = _3484;\n    float4 _3488 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3484 + 1;\n    float4 _3493 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3496 = _3488.y;\n    if (_3496 > 0.0)\n    {\n        float _3513 = 1.0 - smoothstep(0.75 * _3496, _3496, length(world - _2353.fa_shadow_eye.xyz));\n        fade = _3513;\n        if (_3513 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3521 = _3488.x;\n    bool _3522 = _3521 > 2.5;\n    int face = 0;\n    bool _3526 = _3521 > 3.5;\n    bool _3538;\n    if (!_3526)\n    {\n        bool _3531 = !_3522;\n        bool _3537;\n        if (_3531)\n        {\n            _3537 = _3521 > 1.5;\n        }\n        else\n        {\n            _3537 = _3531;\n        }\n        _3538 = _3537;\n    }\n    else\n    {\n        _3538 = _3526;\n    }\n    if (_3538)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3552 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3558 = sqrt(1.0 - (_3552 * _3552));\n    int _3563 = int(_3488.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3522)\n    {\n        int param_4 = _3484 + 2;\n        float4 _3582 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3484 + 3) + face;\n        float4 _3589 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3589.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3600 = world - lpos;\n        float3 axis;\n        if (_3526)\n        {\n            int param_6 = face;\n            float3 param_7 = _3600;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3558;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3484 + 4;\n            float3 _3630 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3484 + 5;\n            float3 _3636 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3484 + 6;\n            float3 _3642 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3600, _3630), dot(_3600, _3636), dot(_3600, _3642));\n            float3 _3662 = float3(dot(n, _3630), dot(n, _3636), dot(n, _3642));\n            axis = _3662;\n            dq = _3662 * _3558;\n        }\n        planes = _3582.xy;\n        bool _3672 = q.z < _3582.x;\n        bool _3681;\n        if (!_3672)\n        {\n            _3681 = q.z > planes.y;\n        }\n        else\n        {\n            _3681 = _3672;\n        }\n        bool _3694;\n        if (!_3681)\n        {\n            _3694 = abs(q.x) > (_3582.w * q.z);\n        }\n        else\n        {\n            _3694 = _3681;\n        }\n        bool _3707;\n        if (!_3694)\n        {\n            _3707 = abs(q.y) > (_3582.w * q.z);\n        }\n        else\n        {\n            _3707 = _3694;\n        }\n        if (_3707)\n        {\n            return 1.0;\n        }\n        float _3714 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3493.xy, fast::min(sqrt(1.0 - (_3714 * _3714)) / fast::max(abs(dot(n, _3600)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3589.xy, _3582.w, 0.0);\n        int _3787 = clamp(int(floor(log2(fast::max(fast::max((_2353.fa_vsm_sel.x * dot(world - _2353.fa_shadow_eye.xyz, _2353.fa_shadow_fwd.xyz)) + _2353.fa_vsm_sel.y, 0.0) / fast::max(_3582.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3493.z)), int(_3589.z + 0.5), 5);\n        own = _3787;\n        bool _3792 = (_3563 == 2) && (_3787 < 5);\n        wide = _3792;\n        tries = _3792 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3801 = (_3484 + 2) + (face * 6);\n        int param_15 = _3801;\n        int param_16 = _3801 + 1;\n        int param_17 = _3801 + 3;\n        float4 _3815 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3801 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3801 + 5;\n        float4 _3824 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3836 = _3824.x * fast::max(dot(_3815, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3853 = fast::clamp(dot(n, _3815.xyz), -1.0, 1.0);\n        float _3872 = fast::min(sqrt(1.0 - (_3853 * _3853)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3815, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3875 = _3493.y;\n        float _3877;\n        if (_3875 > 0.0)\n        {\n            _3877 = _3875;\n        }\n        else\n        {\n            _3877 = 1.5 * _3836;\n        }\n        float4 _3897 = float4(world + (n * (_3877 * _3558)), 1.0);\n        float _3901 = dot(_3815, _3897);\n        if (_3901 < _3824.y)\n        {\n            return 1.0;\n        }\n        float2 _3918 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3897), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3897)) / float2(_3901);\n        uv = _3918;\n        bool _3923 = _3918.x < rect.x;\n        bool _3932;\n        if (!_3923)\n        {\n            _3932 = uv.x > rect.z;\n        }\n        else\n        {\n            _3932 = _3923;\n        }\n        bool _3941;\n        if (!_3932)\n        {\n            _3941 = uv.y < rect.y;\n        }\n        else\n        {\n            _3941 = _3932;\n        }\n        bool _3950;\n        if (!_3941)\n        {\n            _3950 = uv.y > rect.w;\n        }\n        else\n        {\n            _3950 = _3941;\n        }\n        if (_3950)\n        {\n            return 1.0;\n        }\n        float _3956 = _3493.x;\n        float _3958;\n        if (_3956 > 0.0)\n        {\n            _3958 = _3956;\n        }\n        else\n        {\n            _3958 = 1.5 * _3836;\n        }\n        z = float4(_3901 - (_3958 * (1.0 + (0.5 * _3872))), _3836, (_3836 * fast::min(_3872, 3.0)) * 0.5, 0.0);\n        planes = _3824.yz;\n    }\n    float s = -1.0;\n    int _3998;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4030;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3522)\n        {\n            if (wide)\n            {\n                _3998 = min((own + 2), 5);\n            }\n            else\n            {\n                _3998 = own;\n            }\n            int param_20 = _3998;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4019 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2353);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4019;\n            if (_4019 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4030 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4030 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3563;\n        float param_37 = _3488.w;\n        float param_38 = _4030;\n        float _4073 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _558, fa_shadow_smp, gl_FragCoord, _2353, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4073 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4073;\n        if (_3522)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4093;\n    if (s < 0.0)\n    {\n        _4093 = 1.0;\n    }\n    else\n    {\n        _4093 = mix(1.0, s, fade);\n    }\n    return _4093;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5031 = _558.fa_ct_b.w > 0.5;\n    bool _5037;\n    if (_5031)\n    {\n        _5037 = _558.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5037 = _5031;\n    }\n    bool _5043;\n    if (_5037)\n    {\n        _5043 = _2353.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5043 = _5037;\n    }\n    if (_5043)\n    {\n        int param = (int(_2353.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5055 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5056 = _5055.z;\n        if (_5056 > 0.5)\n        {\n            traced = true;\n            float _5069 = dot(_558.fa_ct_fwd.xyz, world) + _558.fa_ct_fwd.w;\n            float _5075 = ((0.00200000009499490261077880859375 * _5069) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5081 = float4(world, 1.0);\n            float _5086 = dot(_558.fa_ct_vpw, _5081);\n            if (_5086 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5103 = float2(dot(_558.fa_ct_vpx, _5081), dot(_558.fa_ct_vpy, _5081)) / float2(_5086);\n                float _5108 = (_5103.x * 0.5) + 0.5;\n                float _5112;\n                if (_558.fa_ct_a.y > 0.5)\n                {\n                    _5112 = (_5103.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5112 = 0.5 - (_5103.y * 0.5);\n                }\n                bool _5128 = _5108 >= 0.0;\n                bool _5134;\n                if (_5128)\n                {\n                    _5134 = _5108 < 1.0;\n                }\n                else\n                {\n                    _5134 = _5128;\n                }\n                bool _5140;\n                if (_5134)\n                {\n                    _5140 = _5112 >= 0.0;\n                }\n                else\n                {\n                    _5140 = _5134;\n                }\n                bool _5146;\n                if (_5140)\n                {\n                    _5146 = _5112 < 1.0;\n                }\n                else\n                {\n                    _5146 = _5140;\n                }\n                if (_5146)\n                {\n                    int2 _5153 = int2(_558.fa_ct_a.zw);\n                    int2 _5164 = clamp(int2(float2(_5108, _5112) * _558.fa_ct_a.zw), int2(0), _5153 - int2(1));\n                    bool _5167 = _5056 < 1.5;\n                    float _5168;\n                    if (_5167)\n                    {\n                        _5168 = 1.0;\n                    }\n                    else\n                    {\n                        _5168 = (_5056 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5182 = fa_screen_tex.read(uint2(_5164), 0);\n                    bool _5185 = _5182.w > 0.5;\n                    bool _5195;\n                    if (_5185)\n                    {\n                        _5195 = abs(_5069 - _5182.x) <= _5075;\n                    }\n                    else\n                    {\n                        _5195 = _5185;\n                    }\n                    if (_5195)\n                    {\n                        best = mod(floor(_5182.z / _5168), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5164;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5164 + int2(-1);\n                        int2 param_2 = _5153;\n                        float param_3 = _5069;\n                        float param_4 = _5075;\n                        float param_5 = _5168;\n                        float param_6 = best;\n                        float _5220 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5220;\n                        int2 param_7 = _5164 + int2(0, -1);\n                        int2 param_8 = _5153;\n                        float param_9 = _5069;\n                        float param_10 = _5075;\n                        float param_11 = _5168;\n                        float param_12 = _5220;\n                        float _5235 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5235;\n                        int2 param_13 = _5164 + int2(1, -1);\n                        int2 param_14 = _5153;\n                        float param_15 = _5069;\n                        float param_16 = _5075;\n                        float param_17 = _5168;\n                        float param_18 = _5235;\n                        float _5250 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5250;\n                        int2 param_19 = _5164 + int2(-1, 0);\n                        int2 param_20 = _5153;\n                        float param_21 = _5069;\n                        float param_22 = _5075;\n                        float param_23 = _5168;\n                        float param_24 = _5250;\n                        float _5265 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5265;\n                        int2 param_25 = _5164 + int2(1, 0);\n                        int2 param_26 = _5153;\n                        float param_27 = _5069;\n                        float param_28 = _5075;\n                        float param_29 = _5168;\n                        float param_30 = _5265;\n                        float _5280 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5280;\n                        int2 param_31 = _5164 + int2(-1, 1);\n                        int2 param_32 = _5153;\n                        float param_33 = _5069;\n                        float param_34 = _5075;\n                        float param_35 = _5168;\n                        float param_36 = _5280;\n                        float _5295 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5295;\n                        int2 param_37 = _5164 + int2(0, 1);\n                        int2 param_38 = _5153;\n                        float param_39 = _5069;\n                        float param_40 = _5075;\n                        float param_41 = _5168;\n                        float param_42 = _5295;\n                        float _5310 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5310;\n                        int2 param_43 = _5164 + int2(1);\n                        int2 param_44 = _5153;\n                        float param_45 = _5069;\n                        float param_46 = _5075;\n                        float param_47 = _5168;\n                        float param_48 = _5310;\n                        float _5325 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5325;\n                    }\n                    if ((_558.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5344 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5153.x, 0))), 0);\n                        float _5348;\n                        if (_5167)\n                        {\n                            _5348 = _5344.y;\n                        }\n                        else\n                        {\n                            float _5356;\n                            if (_5056 < 2.5)\n                            {\n                                _5356 = _5344.z;\n                            }\n                            else\n                            {\n                                _5356 = _5344.w;\n                            }\n                            _5348 = _5356;\n                        }\n                        if (_5348 < 16777214.0)\n                        {\n                            float param_49 = _5348;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5375 = !traced;\n    bool _5382;\n    if (!_5375)\n    {\n        _5382 = _558.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5382 = _5375;\n    }\n    if (_5382)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5395 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _558, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2353, fa_shadow_tex);\n        m = _5395;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2353)\n{\n    float _2341;\n    if (i == 0)\n    {\n        _2341 = _2353.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2359;\n        if (i == 1)\n        {\n            _2359 = _2353.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2367;\n            if (i == 2)\n            {\n                _2367 = _2353.fa_shadow_split.z;\n            }\n            else\n            {\n                _2367 = _2353.fa_shadow_split.w;\n            }\n            _2359 = _2367;\n        }\n        _2341 = _2359;\n    }\n    return _2341;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2353)\n{\n    float _2657 = fast::max(_2353.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2662 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2668 = sqrt(1.0 - (_2662 * _2662));\n    float _2676 = fast::min(_2668 / fast::max(_2662, 0.20000000298023223876953125), 4.0);\n    float _2681;\n    if (_2353.fa_shadow_bias.y > 0.0)\n    {\n        _2681 = _2353.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2681 = 1.5 * _2353.fa_shadow_info[ci].x;\n    }\n    float4 _2706 = _2353.fa_shadow_mat[ci] * float4(world + (n * (_2681 * _2668)), 1.0);\n    rect = _2353.fa_shadow_rect[ci];\n    uv = _2706.xy;\n    z = float4(0.0);\n    float _2714 = _2706.x;\n    bool _2717 = _2714 < rect.x;\n    bool _2726;\n    if (!_2717)\n    {\n        _2726 = _2714 > rect.z;\n    }\n    else\n    {\n        _2726 = _2717;\n    }\n    bool _2735;\n    if (!_2726)\n    {\n        _2735 = _2706.y < rect.y;\n    }\n    else\n    {\n        _2735 = _2726;\n    }\n    bool _2744;\n    if (!_2735)\n    {\n        _2744 = _2706.y > rect.w;\n    }\n    else\n    {\n        _2744 = _2735;\n    }\n    bool _2751;\n    if (!_2744)\n    {\n        _2751 = _2706.z > 1.0;\n    }\n    else\n    {\n        _2751 = _2744;\n    }\n    if (_2751)\n    {\n        return false;\n    }\n    float _2760;\n    if (_2353.fa_shadow_bias.x > 0.0)\n    {\n        _2760 = _2353.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2760 = 1.5 * _2353.fa_shadow_info[ci].x;\n    }\n    z = float4(_2706.z - ((_2760 * (1.0 + (0.5 * _2676))) / _2657), _2353.fa_shadow_info[ci].x, _2657, ((_2353.fa_shadow_info[ci].x * fast::min(_2676, 3.0)) * 0.5) / _2657);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2353)\n{\n    int param = (int(_2353.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2353)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2810 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2353);\n    int _2813 = entry & 3;\n    float _2816;\n    if (_2813 == 0)\n    {\n        _2816 = _2810.x;\n    }\n    else\n    {\n        float _2824;\n        if (_2813 == 1)\n        {\n            _2824 = _2810.y;\n        }\n        else\n        {\n            float _2832;\n            if (_2813 == 2)\n            {\n                _2832 = _2810.z;\n            }\n            else\n            {\n                _2832 = _2810.w;\n            }\n            _2824 = _2832;\n        }\n        _2816 = _2824;\n    }\n    return _2816;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2353)\n{\n    float _2859 = 0.125 * exp2(float(level0));\n    float _2865 = exp2(float(got - level0));\n    float _2888 = _2859 * _2865;\n    return float4(_2353.fa_vsm_win[got].xy + (floor((page + floor(((_2353.fa_vsm_win[level0].xy - _2353.fa_vsm_win[got].xy) / float2(_2859)) + float2(0.5))) / float2(_2865)) * _2888), _2888, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2353)\n{\n    float _2907 = 0.125 * exp2(float(level0));\n    float2 _2916 = floor((at - _2353.fa_vsm_win[level0].xy) / float2(_2907));\n    float _2918 = _2916.x;\n    bool _2919 = _2918 < 0.0;\n    bool _2926;\n    if (!_2919)\n    {\n        _2926 = _2916.y < 0.0;\n    }\n    else\n    {\n        _2926 = _2919;\n    }\n    bool _2933;\n    if (!_2926)\n    {\n        _2933 = _2918 >= 64.0;\n    }\n    else\n    {\n        _2933 = _2926;\n    }\n    bool _2940;\n    if (!_2933)\n    {\n        _2940 = _2916.y >= 64.0;\n    }\n    else\n    {\n        _2940 = _2933;\n    }\n    if (_2940)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _2956 = (int2(_2353.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2916)) & int2(63);\n    int param = level0;\n    int param_1 = (_2956.y * 64) + _2956.x;\n    float _2968 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2353);\n    if (_2968 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2980 = (int(_2968 + 0.5) >> 14) & 15;\n    if (_2980 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _2980;\n        float2 param_4 = _2916;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2353).xyz, _2968);\n    }\n    return float4(_2353.fa_vsm_win[level0].xy + (_2916 * _2907), _2907, _2968);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2353)\n{\n    int _3017 = int(found.w + 0.5);\n    int _3025 = (_3017 & 16383) - 1;\n    int _3031 = int(_2353.fa_vsm_az.w + 0.5);\n    float _3035 = found.z * 0.0078125;\n    float _3040;\n    if (_2353.fa_shadow_bias.y > 0.0)\n    {\n        _3040 = _2353.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3040 = found.z * 0.01171875;\n    }\n    float _3053 = _3040 * b.z;\n    int _3079 = _3025 / _3031;\n    float2 _3090 = float2(float(_3025 - (_3079 * _3031)), float(_3079)) * 136.0;\n    uv = ((_3090 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3053)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2353.fa_vsm_atlas.xy;\n    rect = float4((_3090 + float2(0.5)) / _2353.fa_vsm_atlas.xy, (_3090 + float2(135.5)) / _2353.fa_vsm_atlas.xy);\n    float _3124 = fast::max(_2353.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3129;\n    if (_2353.fa_shadow_bias.x > 0.0)\n    {\n        _3129 = _2353.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3129 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3053)) - _2353.fa_vsm_ax.w) * _2353.fa_vsm_ay.w, 0.0, 1.0) - ((_3129 * (1.0 + (0.5 * b.w))) / _3124), _3035, _3124, ((_3035 * fast::min(b.w, 3.0)) * 0.5) / _3124);\n    fa_vsm_fresh = float(_3017 >> 18);\n    return (_3017 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_shadow_tex)\n{\n    if (_558.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4113 = int(_2353.fa_shadow_cfg.x + 0.5);\n    if (_4113 < 1)\n    {\n        return 1.0;\n    }\n    bool _4122 = _2353.fa_shadow_lcfg.y > 0.5;\n    float _4132 = dot(world - _2353.fa_shadow_eye.xyz, _2353.fa_shadow_fwd.xyz);\n    float _4135;\n    if (_4122)\n    {\n        _4135 = _2353.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4113 - 1;\n        _4135 = fa_shadow_split_at(param, _2353);\n    }\n    if (_4132 > _4135)\n    {\n        return 1.0;\n    }\n    int _4157 = int(_2353.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4122)\n    {\n        int _4174 = int(_2353.fa_vsm_sel.w + 0.5);\n        float _4189 = log2(fast::max(((_2353.fa_vsm_sel.x * _4132) + _2353.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2353.fa_vsm_sel.z;\n        int _4194 = clamp(int(floor(_4189)), 0, _4174);\n        own = _4194;\n        if (((_2353.fa_shadow_cfg.y > 0.0) && (_4189 > 0.0)) && (_4194 < _4174))\n        {\n            t = fast::clamp((fract(_4189) - (1.0 - _2353.fa_shadow_cfg.y)) / _2353.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4219 = (_4157 == 2) && (own < _4174);\n        wide = _4219;\n        int _4221;\n        if (_4219)\n        {\n            _4221 = min((own + 2), _4174);\n        }\n        else\n        {\n            _4221 = own;\n        }\n        m = _4221;\n        end = _4174 + 1;\n        tries = _4174 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4237 = _4113 > 1;\n        bool _4244;\n        if (_4237)\n        {\n            _4244 = _4132 > _2353.fa_shadow_split.x;\n        }\n        else\n        {\n            _4244 = _4237;\n        }\n        if (_4244)\n        {\n            m = 1;\n        }\n        bool _4248 = _4113 > 2;\n        bool _4255;\n        if (_4248)\n        {\n            _4255 = _4132 > _2353.fa_shadow_split.y;\n        }\n        else\n        {\n            _4255 = _4248;\n        }\n        if (_4255)\n        {\n            m = 2;\n        }\n        bool _4259 = _4113 > 3;\n        bool _4266;\n        if (_4259)\n        {\n            _4266 = _4132 > _2353.fa_shadow_split.z;\n        }\n        else\n        {\n            _4266 = _4259;\n        }\n        if (_4266)\n        {\n            m = 3;\n        }\n        int _4270 = min(_4113, 4);\n        end = _4270;\n        tries = _4270;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4122)\n    {\n        pa = float4(dot(world, _2353.fa_vsm_ax.xyz), dot(world, _2353.fa_vsm_ay.xyz), dot(n, _2353.fa_vsm_ax.xyz), dot(n, _2353.fa_vsm_ay.xyz));\n        float _4306 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4312 = sqrt(1.0 - (_4306 * _4306));\n        pb = float4(dot(world, _2353.fa_vsm_az.xyz), dot(n, _2353.fa_vsm_az.xyz), _4312, fast::min(_4312 / fast::max(_4306, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4405;\n    int _4476;\n    float _4504;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4122)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4359 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2353);\n            float _4361 = _4359.w;\n            bool _4362 = _4361 >= 0.0;\n            has = _4362;\n            none = (_4361 > (-1.5)) && (!_4362);\n            if (_4362)\n            {\n                float4 param_3 = _4359;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4382 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2353);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4382;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4398 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2353);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4398;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4405 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4405 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4157;\n            float param_25 = _2353.fa_shadow_cfg.w;\n            float param_26 = _4405;\n            float _4447 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _558, fa_shadow_smp, gl_FragCoord, _2353, fa_shadow_tex);\n            v = _4447;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4476 = end;\n            }\n            else\n            {\n                _4476 = m + 1;\n            }\n            m = _4476;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4122)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2353.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4504 = fa_shadow_split_at(param_27, _2353);\n                }\n                else\n                {\n                    _4504 = _2353.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4523 = _2353.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2353) - _4504, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4132 - (fa_shadow_split_at(param_29, _2353) - _4523)) / _4523, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4122)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4122)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4572 = fast::max(_2353.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2353.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4132 - (_2353.fa_shadow_split.x - _4572)) / _4572, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4593;\n        if ((found + 1) < _4113)\n        {\n            _4593 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4593 = 1.0;\n        }\n        s = mix(s, _4593, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _4782 = _558.fa_ct_b.y > 0.5;\n    bool _4788;\n    if (_4782)\n    {\n        _4788 = _558.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4788 = _4782;\n    }\n    if (_4788)\n    {\n        float _4802 = dot(_558.fa_ct_fwd.xyz, fa_world_pos) + _558.fa_ct_fwd.w;\n        float4 _4810 = float4(fa_world_pos, 1.0);\n        float _4816 = dot(_558.fa_ct_vpw, _4810);\n        if (_4816 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4835 = float2(dot(_558.fa_ct_vpx, _4810), dot(_558.fa_ct_vpy, _4810)) / float2(_4816);\n            float _4840 = (_4835.x * 0.5) + 0.5;\n            float _4844;\n            if (_558.fa_ct_a.y > 0.5)\n            {\n                _4844 = (_4835.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4844 = 0.5 - (_4835.y * 0.5);\n            }\n            bool _4860 = _4840 >= 0.0;\n            bool _4866;\n            if (_4860)\n            {\n                _4866 = _4840 < 1.0;\n            }\n            else\n            {\n                _4866 = _4860;\n            }\n            bool _4872;\n            if (_4866)\n            {\n                _4872 = _4844 >= 0.0;\n            }\n            else\n            {\n                _4872 = _4866;\n            }\n            bool _4878;\n            if (_4872)\n            {\n                _4878 = _4844 < 1.0;\n            }\n            else\n            {\n                _4878 = _4872;\n            }\n            if (_4878)\n            {\n                int2 _4894 = clamp(int2(float2(_4840, _4844) * _558.fa_ct_a.zw), int2(0), int2(_558.fa_ct_a.zw) - int2(1));\n                float4 _4902 = fa_screen_tex.read(uint2(_4894), 0);\n                bool _4905 = _4902.w > 0.5;\n                bool _4921;\n                if (_4905)\n                {\n                    _4921 = abs(_4802 - _4902.x) <= (((0.00200000009499490261077880859375 * _4802) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4921 = _4905;\n                }\n                if (_4921)\n                {\n                    rt_hit = true;\n                    rt_vis = _4902.y;\n                    if (_558.fa_ct_b.y > 1.5)\n                    {\n                        float4 _4941 = fa_screen_tex.read(uint2((_4894 + int2(int(_558.fa_ct_a.z), 0))), 0);\n                        float _4942 = _4941.x;\n                        if (_4942 < 16777214.0)\n                        {\n                            float param = _4942;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4955 = _558.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _4955)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _4968 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _558, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2353, fa_shadow_tex);\n        sun = _4968;\n    }\n    if (rt_hit)\n    {\n        float _4973;\n        if (_4955)\n        {\n            _4973 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _4973 = rt_vis;\n        }\n        return _4973;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_screen_tex)\n{\n    bool _5767 = _558.fa_ct_a.x < 0.5;\n    bool _5774;\n    if (!_5767)\n    {\n        _5774 = _2353.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5774 = _5767;\n    }\n    if (_5774)\n    {\n        return 1.0;\n    }\n    int param = (int(_2353.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5787 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5788 = _5787.y;\n    float len = _5788;\n    if (_5788 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5798 = _558.fa_stereo_px.x > 0.0;\n    bool _5806;\n    if (_5798)\n    {\n        _5806 = gl_FragCoord.x >= _558.fa_stereo_px.x;\n    }\n    else\n    {\n        _5806 = _5798;\n    }\n    float4 _5807;\n    if (_5806)\n    {\n        _5807 = _558.fa_camera_pos_r;\n    }\n    else\n    {\n        _5807 = _558.fa_camera_pos;\n    }\n    float _5818 = length(world - _5807.xyz);\n    float _5827 = 1.0 - smoothstep(0.5 * _558.fa_ct_b.x, _558.fa_ct_b.x, _5818);\n    if (_5827 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5833 = len;\n    float _5836 = fast::min(_5833, 0.89999997615814208984375 * dist);\n    len = _5836;\n    float _5842 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5818);\n    float _5847 = _5842 + (0.5 * _5836);\n    float3 _5853 = world + (gn * _5842);\n    float _5855 = fa_shadow_noise(_558, gl_FragCoord);\n    float occ = 0.0;\n    float _5916;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5870 = (float(k) + _5855) * 0.083333335816860198974609375;\n        float3 _5878 = _5853 + (l * (_5870 * len));\n        float4 _5884 = float4(_5878, 1.0);\n        float _5889 = dot(_558.fa_ct_vpw, _5884);\n        if (_5889 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5907 = float2(dot(_558.fa_ct_vpx, _5884), dot(_558.fa_ct_vpy, _5884)) / float2(_5889);\n        float _5911 = _5907.x * 0.5;\n        float _5912 = _5911 + 0.5;\n        if (_558.fa_ct_a.y > 0.5)\n        {\n            _5916 = (_5907.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5916 = 0.5 - (_5907.y * 0.5);\n        }\n        bool _5932 = _5912 < 0.0;\n        bool _5939;\n        if (!_5932)\n        {\n            _5939 = _5912 >= 1.0;\n        }\n        else\n        {\n            _5939 = _5932;\n        }\n        bool _5946;\n        if (!_5939)\n        {\n            _5946 = _5916 < 0.0;\n        }\n        else\n        {\n            _5946 = _5939;\n        }\n        bool _5953;\n        if (!_5946)\n        {\n            _5953 = _5916 >= 1.0;\n        }\n        else\n        {\n            _5953 = _5946;\n        }\n        if (_5953)\n        {\n            break;\n        }\n        float4 _5977 = fa_screen_tex.read(uint2(clamp(int2(float2(_5912, _5916) * _558.fa_ct_a.zw), int2(0), int2(_558.fa_ct_a.zw) - int2(1))), 0);\n        if (_5977.w < 0.5)\n        {\n            continue;\n        }\n        float _5995 = (dot(_558.fa_ct_fwd.xyz, _5878) + _558.fa_ct_fwd.w) - _5977.x;\n        if ((_5995 > _5842) && (_5995 < _5847))\n        {\n            occ = fast::max(occ, (1.0 - (_5870 * _5870)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5912, 0.5 - _5911), fast::min(_5916, 1.0 - _5916))));\n        }\n    }\n    return 1.0 - (occ * _5827);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_shadow(thread const int& n, thread const SurfaceInput& i, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6218 = n < 0;\n    bool _6225;\n    if (!_6218)\n    {\n        _6225 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6225 = _6218;\n    }\n    if (_6225)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6232 = fa_cl_light(param, _558, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _6247 = fast::normalize(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).xyz);\n        l = _6247;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _6247;\n        float _6253 = fa_shadow_factor(param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _558, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2353, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        sh = _6253 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6232 < fa_cl_ndir)\n        {\n            int param_4 = _6232;\n            int param_5 = fa_light_base(param_4, _558);\n            l = fast::normalize(fa_light_texel(param_5, fa_light_tex, fa_shadow_smp).xyz);\n        }\n        else\n        {\n            int param_6 = _6232;\n            int param_7 = fa_light_base(param_6, _558);\n            float3 _6282 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp).xyz;\n            float3 _6287 = _6282 - i.world_pos;\n            float _6289 = length(_6287);\n            dist = _6289;\n            float3 _6294 = _6287 / float3(fast::max(_6289, 9.9999997473787516355514526367188e-05));\n            l = _6294;\n            int param_8 = _6232;\n            float3 param_9 = _6282;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _6294;\n            float _6307 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _558, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2353, fa_shadow_tex, fa_screen_tex);\n            sh = _6307 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (_558.fa_ct_a.x > 0.5)\n    {\n        int param_13 = _6232;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17, _558, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2353, fa_screen_tex);\n    }\n    return sh;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _558, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_558.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5501 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5501;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _558)\n{\n    return 1.0 + (3.0 * fast::clamp(_558.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _558, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5617 = (1.0 - _558.fa_rpa_tile.w) - _558.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5622 = _558.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5617 > 0.0005000000237487256526947021484375)\n    {\n        if (_5622)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _558.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _558, fa_env_smp, fa_probe_atlas) * _5617;\n            }\n        }\n        else\n        {\n            amb = _558.fa_ambient.xyz * _5617;\n        }\n    }\n    bool _5673 = _558.fa_rpa_tile.w > 0.0;\n    if (_5673)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _558.fa_rpa_tile.xy;\n            float param_4 = _558.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _558, fa_env_smp, fa_probe_atlas) * _558.fa_rpa_tile.w);\n        }\n    }\n    bool _5704 = _558.fa_rpb_tile.w > 0.0;\n    if (_5704)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _558.fa_rpb_tile.xy;\n            float param_7 = _558.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _558, fa_env_smp, fa_probe_atlas) * _558.fa_rpb_tile.w);\n        }\n    }\n    if ((_5622 || _5673) || _5704)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_558);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _558, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2353, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _6411)\n{\n    float3 _6404 = fast::normalize(s.normal);\n    float3 param = _6411.shadeColor.xyz;\n    float3 _6425 = (fa_param_color(param, _558) * toonShade) * mix(float3(1.0), s.albedo, float3(_6411.shadeFromBase));\n    float _6430 = fast::clamp(_6411.shadingToony, 0.0, 0.999000012874603271484375);\n    float3 lit = float3(0.0);\n    float3 direct = float3(0.0);\n    int _6434 = fa_light_count(fa_cl_ndir, fa_cl_local);\n    float3 _6486;\n    for (int k = 0; k < _6434; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6449 = fa_light_unshadowed(param_1, param_2, fa_pv_cover, _558, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _6465 = fast::clamp((((dot(_6404, _6449.direction) + _6411.shadingShift) + 1.0) - _6430) / (2.0 - (2.0 * _6430)), 0.0, 1.0);\n        float band = _6465;\n        if (_6465 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6474 = fa_light_shadow(param_3, param_4, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _558, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2353, fa_shadow_tex, fa_world_pos, fa_screen_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n            band *= _6474;\n        }\n        direct += (_6449.color * band);\n        if (_6449.type == 0)\n        {\n            _6486 = mix(_6425, s.albedo, float3(band));\n        }\n        else\n        {\n            _6486 = s.albedo * band;\n        }\n        lit += (_6486 * _6449.color);\n    }\n    float3 param_5 = _6404;\n    float3 param_6 = float3(0.0, 1.0, 0.0);\n    float3 param_7 = float3(0.0, -1.0, 0.0);\n    float3 _6526 = mix(fa_ambient_light(param_5, _558, fa_env_smp, fa_probe_atlas), (fa_ambient_light(param_6, _558, fa_env_smp, fa_probe_atlas) + fa_ambient_light(param_7, _558, fa_env_smp, fa_probe_atlas)) * 0.5, float3(_6411.ambientFlat)) * s.occlusion;\n    float3 param_8 = _6411.matcapColor.xyz;\n    float3 param_9 = _6411.rimColor.xyz;\n    return (lit + (_6526 * s.albedo)) + (((fa_param_color(param_8, _558) * toonMatcap) + (fa_param_color(param_9, _558) * powr(fast::clamp((1.0 - dot(_6404, i.view_dir)) + _6411.rimLift, 0.0, 1.0), fast::max(_6411.rimPower, 0.001000000047497451305389404296875)))) * (toonRim * mix(float3(1.0), direct + _6526, float3(_6411.rimLighting))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2353)\n{\n    if (_2353.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2353.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4637 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4640;\n            if (_4637 == 0)\n            {\n                _4640 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4648;\n                if (_4637 == 1)\n                {\n                    _4648 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4656;\n                    if (_4637 == 2)\n                    {\n                        _4656 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4664;\n                        if (_4637 == 3)\n                        {\n                            _4664 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4664 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4637 == 4));\n                        }\n                        _4656 = _4664;\n                    }\n                    _4648 = _4656;\n                }\n                _4640 = _4648;\n            }\n            paint = mix(_4640, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4695 = int(_2353.fa_shadow_cfg.x + 0.5);\n    float _4705 = dot(world - _2353.fa_shadow_eye.xyz, _2353.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4708 = _4695 > 0;\n    bool _4717;\n    if (_4708)\n    {\n        int param = _4695 - 1;\n        _4717 = _4705 <= fa_shadow_split_at(param, _2353);\n    }\n    else\n    {\n        _4717 = _4708;\n    }\n    if (_4717)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4721 = _4695 > 1;\n        bool _4728;\n        if (_4721)\n        {\n            _4728 = _4705 > _2353.fa_shadow_split.x;\n        }\n        else\n        {\n            _4728 = _4721;\n        }\n        if (_4728)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4732 = _4695 > 2;\n        bool _4739;\n        if (_4732)\n        {\n            _4739 = _4705 > _2353.fa_shadow_split.y;\n        }\n        else\n        {\n            _4739 = _4732;\n        }\n        if (_4739)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4743 = _4695 > 3;\n        bool _4750;\n        if (_4743)\n        {\n            _4750 = _4705 > _2353.fa_shadow_split.z;\n        }\n        else\n        {\n            _4750 = _4743;\n        }\n        if (_4750)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _558)\n{\n    if (_558.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _8986 = int(fa_pv_info.x + 0.5);\n    float3 _8990;\n    if (_8986 == 0)\n    {\n        _8990 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _8997;\n        if (_8986 == 1)\n        {\n            _8997 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _8997 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_8986 == 2));\n        }\n        _8990 = _8997;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _8990 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6645 = int2(frag) & int2(3);\n    int _6648 = _6645.x;\n    int _6651 = _6645.y;\n    int _6652 = _6651 & 1;\n    int _6665 = _6651 >> 1;\n    return (float((4 * ((2 * ((_6648 & 1) ^ _6652)) + _6652)) + ((2 * ((_6648 >> 1) ^ _6665)) + _6665)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _558, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6687 = _558.fa_retro.z > 0.5;\n    if (_6687)\n    {\n        float3 param = c;\n        float3 _6692 = fa_linear_to_srgb(param);\n        c = _6692;\n    }\n    float _6697 = exp2(_558.fa_retro.x) - 1.0;\n    float _6702;\n    if (_558.fa_retro.y > 0.5)\n    {\n        float _6712;\n        if (gl_FragCoord.x >= _558.fa_stereo_px.x)\n        {\n            _6712 = _558.fa_stereo_px.x;\n        }\n        else\n        {\n            _6712 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6712, 0.0);\n        _6702 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6702 = 0.5;\n    }\n    c = floor((c * _6697) + float3(_6702)) / float3(_6697);\n    if (_6687)\n    {\n        float3 param_2 = c;\n        float3 _6742 = fa_srgb_to_linear(param_2);\n        c = _6742;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _558 [[buffer(1)]], constant fa_material& _6411 [[buffer(5)]], constant fa_shadows& _2353 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> matcapTex [[texture(6)]], texture2d<float> rimTex [[texture(7)]], texture2d<float> shadeTex [[texture(8)]], texture2d<float> fa_probe_atlas [[texture(9)]], texture2d<float> fa_light_tex [[texture(10)]], texture2d<float> fa_light_atlas [[texture(11)]], texture2d<float> fa_decal_tex [[texture(12)]], texture2d<float> fa_screen_tex [[texture(13)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _9594 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _9594 = -_9594;\n    }\n    float2 param = in.fa_uv;\n    float2 _9063 = fa_retro_uv(param, _558, gl_FragCoord);\n    float4 _9597 = in.fa_vertex_color;\n    bool _9071 = in.fa_vertex_color.w < (-0.5);\n    if (_9071)\n    {\n        _9597 = float4(1.0);\n    }\n    bool _9079 = _558.fa_stereo_px.x > 0.0;\n    bool _9087;\n    if (_9079)\n    {\n        _9087 = gl_FragCoord.x >= _558.fa_stereo_px.x;\n    }\n    else\n    {\n        _9087 = _9079;\n    }\n    float4 _9088;\n    if (_9087)\n    {\n        _9088 = _558.fa_camera_pos_r;\n    }\n    else\n    {\n        _9088 = _558.fa_camera_pos;\n    }\n    float3 _9100 = fast::normalize(_9088.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _558, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _9594, in.fa_world_tangent, _9063, _9597, _9100, short(gl_FrontFacing) };\n    Surface _9108 = fa_standard_surface(param_2, _558, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _9625 = _9108.albedo;\n    float _9626 = _9108.alpha;\n    float3 _9627 = _9108.normal;\n    float _9628 = _9108.metallic;\n    float _9629 = _9108.roughness;\n    float _9630 = _9108.occlusion;\n    float3 _9631 = _9108.emission;\n    float _9632 = _9108.clearcoat;\n    float _9633 = _9108.clearcoat_roughness;\n    float3 _9634 = _9108.sheen_color;\n    float _9635 = _9108.sheen_roughness;\n    float _9636 = _9108.anisotropy;\n    float _9637 = _9108.anisotropy_rotation;\n    float _9638 = _9108.specular;\n    float _9639 = _9108.ior;\n    float3 _9640 = _9108.specular_color;\n    float _9641 = _9108.transmission;\n    float _9642 = _9108.thickness;\n    float3 _9643 = _9108.attenuation_color;\n    float _9644 = _9108.attenuation_distance;\n    float _9645 = _9108.hair;\n    float _9646 = _9108.hair_shift;\n    float _9647 = _9108.hair_secondary_shift;\n    float3 _9648 = _9108.hair_secondary_color;\n    float _9649 = _9108.hair_wrap;\n    float2 _9650 = _9108.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _9594, in.fa_world_tangent, _9063, _9597, _9100, short(gl_FrontFacing) };\n    Surface param_4 = _9108;\n    surface(param_3, param_4, toonShade, toonMatcap, toonRim, _558, shadeTex, shadeTex_smp, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    _9625 = param_4.albedo;\n    _9626 = param_4.alpha;\n    _9627 = param_4.normal;\n    _9628 = param_4.metallic;\n    _9629 = param_4.roughness;\n    _9630 = param_4.occlusion;\n    _9631 = param_4.emission;\n    _9632 = param_4.clearcoat;\n    _9633 = param_4.clearcoat_roughness;\n    _9634 = param_4.sheen_color;\n    _9635 = param_4.sheen_roughness;\n    _9636 = param_4.anisotropy;\n    _9637 = param_4.anisotropy_rotation;\n    _9638 = param_4.specular;\n    _9639 = param_4.ior;\n    _9640 = param_4.specular_color;\n    _9641 = param_4.transmission;\n    _9642 = param_4.thickness;\n    _9643 = param_4.attenuation_color;\n    _9644 = param_4.attenuation_distance;\n    _9645 = param_4.hair;\n    _9646 = param_4.hair_shift;\n    _9647 = param_4.hair_secondary_shift;\n    _9648 = param_4.hair_secondary_color;\n    _9649 = param_4.hair_wrap;\n    _9650 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _9594;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _558, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _9625 = param_7;\n    _9627 = param_8;\n    if (_558.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _9625, _9626, _9627, _9628, _9629, _9630, _9631, _9632, _9633, _9634, _9635, _9636, _9637, _9638, _9639, _9640, _9641, _9642, _9643, _9644, _9645, _9646, _9647, _9648, _9649, _9650 };\n        float3 param_10 = _9594;\n        fa_apply_weather(param_9, param_10, fa_footprint, _558, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _9625 = param_9.albedo;\n        _9626 = param_9.alpha;\n        _9627 = param_9.normal;\n        _9628 = param_9.metallic;\n        _9629 = param_9.roughness;\n        _9630 = param_9.occlusion;\n        _9631 = param_9.emission;\n        _9632 = param_9.clearcoat;\n        _9633 = param_9.clearcoat_roughness;\n        _9634 = param_9.sheen_color;\n        _9635 = param_9.sheen_roughness;\n        _9636 = param_9.anisotropy;\n        _9637 = param_9.anisotropy_rotation;\n        _9638 = param_9.specular;\n        _9639 = param_9.ior;\n        _9640 = param_9.specular_color;\n        _9641 = param_9.transmission;\n        _9642 = param_9.thickness;\n        _9643 = param_9.attenuation_color;\n        _9644 = param_9.attenuation_distance;\n        _9645 = param_9.hair;\n        _9646 = param_9.hair_shift;\n        _9647 = param_9.hair_secondary_shift;\n        _9648 = param_9.hair_secondary_color;\n        _9649 = param_9.hair_wrap;\n        _9650 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_9071)\n    {\n        float3 _9152;\n        if (_558.fa_retro.z > 0.5)\n        {\n            float3 param_11 = in.fa_vertex_color.xyz;\n            float3 _9158 = fa_srgb_to_linear(param_11);\n            _9152 = _9158;\n        }\n        else\n        {\n            _9152 = in.fa_vertex_color.xyz;\n        }\n        result = _9152;\n    }\n    else\n    {\n        if (_558.fa_emissive.w > 0.5)\n        {\n            result = _9625;\n        }\n        else\n        {\n            float3 _9177 = _9627;\n            float3 _9178 = fast::normalize(_9177);\n            bool _9184 = _558.fa_pv.y > 0.5;\n            bool _9190;\n            if (_9184)\n            {\n                _9190 = in.fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _9190 = _9184;\n            }\n            if (_9190)\n            {\n                float3 param_12 = _9178;\n                float3 param_13 = _9100;\n                fa_pv_apply(param_12, param_13, fa_pv_light, fa_pv_cover, fa_pv_info, _558, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            }\n            _9627 = _9178;\n            SurfaceInput param_14 = SurfaceInput{ in.fa_world_pos, _9594, in.fa_world_tangent, _9063, _9597, _9100, short(gl_FrontFacing) };\n            Surface param_15 = Surface{ _9625, _9626, _9178, _9628, _9629, _9630, _9631, _9632, _9633, _9634, _9635, _9636, _9637, _9638, _9639, _9640, _9641, _9642, _9643, _9644, _9645, _9646, _9647, _9648, _9649, _9650 };\n            float3 _9205 = lighting(param_14, param_15, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, toonShade, toonMatcap, toonRim, _558, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2353, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _6411);\n            result = _9205;\n        }\n    }\n    if (!_9071)\n    {\n        result += _9631;\n    }\n    float3 param_16 = result;\n    float3 param_17 = in.fa_world_pos;\n    float3 _9220 = fa_shadow_debug(param_16, param_17, fa_vsm_level, fa_vsm_fresh, _2353);\n    result = _9220;\n    float3 param_18 = _9220;\n    result = fa_pv_debug(param_18, fa_pv_cover, fa_pv_info, _558);\n    bool _9226 = _558.fa_fog.w > 0.0;\n    bool _9233;\n    if (!_9226)\n    {\n        _9233 = _558.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _9233 = _9226;\n    }\n    if (_9233)\n    {\n        bool _9249;\n        if (_9079)\n        {\n            _9249 = gl_FragCoord.x >= _558.fa_stereo_px.x;\n        }\n        else\n        {\n            _9249 = _9079;\n        }\n        float4 _9250;\n        if (_9249)\n        {\n            _9250 = _558.fa_camera_pos_r;\n        }\n        else\n        {\n            _9250 = _558.fa_camera_pos;\n        }\n        float3 _9260 = in.fa_world_pos - _9250.xyz;\n        float _9266 = dot(_9260, _558.fa_fog_c.xyz);\n        bool _9270 = _558.fa_fog_c.w > 0.5;\n        float _9271;\n        if (_9270)\n        {\n            _9271 = _9266;\n        }\n        else\n        {\n            _9271 = length(_9260);\n        }\n        float _9283 = _9271 - _558.fa_fog_b.x;\n        if (_9283 > 0.0)\n        {\n            float _9292 = _558.fa_fog.w * _9283;\n            float tau = _9292 * _9292;\n            if (_558.fa_fog_b.y > 0.0)\n            {\n                float _9308;\n                if (_9270)\n                {\n                    _9308 = in.fa_world_pos.y - (_558.fa_fog_c.y * _9266);\n                }\n                else\n                {\n                    bool _9328;\n                    if (_9079)\n                    {\n                        _9328 = gl_FragCoord.x >= _558.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9328 = _9079;\n                    }\n                    float4 _9329;\n                    if (_9328)\n                    {\n                        _9329 = _558.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9329 = _558.fa_camera_pos;\n                    }\n                    _9308 = _9329.y;\n                }\n                float _9348 = mix(_9308, in.fa_world_pos.y, fast::clamp(_558.fa_fog_b.x / _9271, 0.0, 1.0));\n                float _9352 = in.fa_world_pos.y - _9348;\n                float _9357 = _9348 - _558.fa_fog_b.z;\n                float _9362 = in.fa_world_pos.y - _558.fa_fog_b.z;\n                bool _9365 = _9357 <= 0.0;\n                bool _9366 = !_9365;\n                bool _9372;\n                if (_9366)\n                {\n                    _9372 = _558.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9372 = _9365;\n                }\n                float _9373;\n                if (_9372)\n                {\n                    _9373 = _558.fa_fog_b.y;\n                }\n                else\n                {\n                    _9373 = _558.fa_fog_b.y * exp(-fast::min(_558.fa_fog_b.w * _9357, 80.0));\n                }\n                bool _9400;\n                if (_9366)\n                {\n                    _9400 = _558.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9400 = _9365;\n                }\n                float _9401;\n                if (_9400)\n                {\n                    _9401 = _558.fa_fog_b.y * _9357;\n                }\n                else\n                {\n                    _9401 = (_558.fa_fog_b.y * (1.0 - exp(-fast::min(_558.fa_fog_b.w * _9357, 80.0)))) / _558.fa_fog_b.w;\n                }\n                bool _9426 = _9362 <= 0.0;\n                bool _9433;\n                if (!_9426)\n                {\n                    _9433 = _558.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9433 = _9426;\n                }\n                float _9434;\n                if (_9433)\n                {\n                    _9434 = _558.fa_fog_b.y * _9362;\n                }\n                else\n                {\n                    _9434 = (_558.fa_fog_b.y * (1.0 - exp(-fast::min(_558.fa_fog_b.w * _9362, 80.0)))) / _558.fa_fog_b.w;\n                }\n                float _9461;\n                if (abs(_9352) < 0.001000000047497451305389404296875)\n                {\n                    _9461 = _9373;\n                }\n                else\n                {\n                    _9461 = (_9434 - _9401) / _9352;\n                }\n                tau += (_9283 * fast::max(_9461, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_558.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_9271 - _558.fa_retro_b.x) / fast::max(_558.fa_retro_b.y - _558.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _558.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_558.fa_retro.x > 0.0)\n    {\n        float3 param_19 = result;\n        float3 _9531 = fa_retro_depth(param_19, _558, gl_FragCoord);\n        result = _9531;\n    }\n    out.fa_frag_color = float4(result, _9626);\n    return out;\n}\n\n",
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
            "inst_name": "_67",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_277",
            "msl_buffer_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_558",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2353",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6411",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
              "msl_texture_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _210 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_210 >> 16) & 255), float((_210 >> 8) & 255), float(_210 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _416)\n{\n    int _419 = int(_416.fa_skin_info.y);\n    return (_419 == (-2)) ? fa_anim_header : _419;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _416, thread uint& gl_VertexIndex)\n{\n    int _429 = fa_morph_header(fa_anim_header, _416);\n    if (_429 < 0)\n    {\n        return;\n    }\n    int param = _429;\n    float4 _438 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _444 = min(int(_438.x), 64);\n    int _448 = int(_438.y);\n    int _453 = max(int(_438.z), 1);\n    int _457 = int(_438.w);\n    int _460 = _457 & 1;\n    int _461 = 1 + _460;\n    int _465 = _461 + ((_457 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _448)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _504;\n    for (int i = 0; i < _444; i++)\n    {\n        int param_1 = (_429 + 1) + (i >> 1);\n        float4 _499 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _504 = _499.xy;\n        }\n        else\n        {\n            _504 = _499.zw;\n        }\n        int _522 = ((int(_504.x) * _448) + int(gl_VertexIndex)) * _465;\n        int param_2 = _522;\n        int param_3 = _453;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _504.y);\n        if (shading)\n        {\n            if (_460 != 0)\n            {\n                int param_4 = _522 + 1;\n                int param_5 = _453;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _504.y);\n            }\n            if ((_457 & 2) != 0)\n            {\n                int param_6 = _522 + _461;\n                int param_7 = _453;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _504.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _581 = tangent;\n    float3 _583 = _581.xyz + dt;\n    tangent.x = _583.x;\n    tangent.y = _583.y;\n    tangent.z = _583.z;\n    bool _597;\n    if (shading)\n    {\n        _597 = int(_416.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _597 = shading;\n    }\n    if (_597)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_457 & 2) != 0)\n        {\n            float4 _613 = tangent;\n            float4 _615 = tangent;\n            float4 _620 = tangent;\n            float3 _622 = _620.xyz * rsqrt(fast::max(dot(_613.xyz, _615.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _622.x;\n            tangent.y = _622.y;\n            tangent.z = _622.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _416, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _416, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _103)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _103.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex)\n{\n    bool _111 = _103.fa_stereo.x > 0.5;\n    bool _121;\n    if (_111)\n    {\n        _121 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _121 = _111;\n    }\n    float4x4 _123;\n    if (_121)\n    {\n        _123 = _103.fa_view_proj_r;\n    }\n    else\n    {\n        _123 = _103.fa_view_proj;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, constant fa_material_vs& _337)\n{\n    float _341 = fast::max(_337.outlineWidth, 0.0);\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0) || (_345 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_345)) * _341);\n    return fa_view_proj_eye(_103, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _103)\n{\n    bool _140 = _103.fa_retro.x > 0.0;\n    bool _147;\n    if (_140)\n    {\n        _147 = p.w > 0.0;\n    }\n    else\n    {\n        _147 = _140;\n    }\n    if (_147)\n    {\n        float2 _160 = float2(_103.fa_retro.x * _103.fa_retro.y, _103.fa_retro.x) * 0.5;\n        float4 _161 = p;\n        float _164 = p.w;\n        float _175 = p.w;\n        float2 _176 = (floor(((_161.xy / float2(_164)) * _160) + float2(0.5)) / _160) * _175;\n        p.x = _176.x;\n        p.y = _176.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _103)\n{\n    float2 _188;\n    if (_103.fa_retro.z > 0.5)\n    {\n        _188 = uv * p.w;\n    }\n    else\n    {\n        _188 = uv;\n    }\n    return _188;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _103, thread uint& gl_InstanceIndex, constant fa_material_vs& _337, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _654 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _103);\n    float3 _872 = _654.world_pos;\n    fa_world_pos = _872;\n    fa_world_normal = _654.world_normal;\n    fa_world_tangent = _654.world_tangent;\n    fa_vertex_color = _654.color;\n    float4 clip = fa_view_proj_eye(_103, gl_InstanceIndex) * float4(_872, 1.0);\n    if (_103.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _654;\n        float4 param_7 = clip;\n        float3 param_8 = _872;\n        float4 _695 = fa_outline_hull(param_6, param_7, param_8, _103, gl_InstanceIndex, _337);\n        clip = _695;\n        fa_vertex_color = float4(_337.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _706 = fa_retro_snap(param_9, _103);\n    clip = _706;\n    float2 param_10 = _654.uv;\n    float4 param_11 = _706;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _103);\n    float inside = 1.0;\n    if (_103.fa_stereo.x > 0.5)\n    {\n        float _725 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _893 = clip;\n        inside = _893.w + (_725 * _893.x);\n        _893.x = (0.5 * _893.x) + ((0.5 * _725) * _893.w);\n        clip = _893;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _103 [[buffer(0)]], constant fa_skin& _416 [[buffer(3)]], constant fa_material_vs& _337 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _416, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _103, gl_InstanceIndex, _337, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_99",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_307",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_389",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_558",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2353",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6411",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
              "msl_texture_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _394 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _394) & 65535u);\n    return float((weights[i >> 1] >> _394) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _428)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_428.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _441 = int(_428.fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = as_type<float>(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            float4 _574 = float4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94)\n{\n    float3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * _94.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex)\n{\n    bool _101 = _94.fa_stereo.x > 0.5;\n    bool _111;\n    if (_101)\n    {\n        _111 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _94.fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _94.fa_view_proj;\n    }\n    return _113;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, constant fa_material_vs& _327)\n{\n    float _331 = fast::max(_327.outlineWidth, 0.0);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0) || (_335 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_335)) * _331);\n    return fa_view_proj_eye(_94, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _94)\n{\n    bool _130 = _94.fa_retro.x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_94.fa_retro.x * _94.fa_retro.y, _94.fa_retro.x) * 0.5;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / float2(_154)) * _150) + float2(0.5)) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _94)\n{\n    float2 _178;\n    if (_94.fa_retro.z > 0.5)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _94, thread uint& gl_InstanceIndex, constant fa_material_vs& _327, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _648 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _94);\n    float3 _861 = _648.world_pos;\n    fa_world_pos = _861;\n    fa_world_normal = _648.world_normal;\n    fa_world_tangent = _648.world_tangent;\n    fa_vertex_color = _648.color;\n    float4 clip = fa_view_proj_eye(_94, gl_InstanceIndex) * float4(_861, 1.0);\n    if (_94.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _648;\n        float4 param_7 = clip;\n        float3 param_8 = _861;\n        float4 _689 = fa_outline_hull(param_6, param_7, param_8, _94, gl_InstanceIndex, _327);\n        clip = _689;\n        fa_vertex_color = float4(_327.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _700 = fa_retro_snap(param_9, _94);\n    clip = _700;\n    float2 param_10 = _648.uv;\n    float4 param_11 = _700;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _94);\n    float inside = 1.0;\n    if (_94.fa_stereo.x > 0.5)\n    {\n        float _719 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _886 = clip;\n        inside = _886.w + (_719 * _886.x);\n        _886.x = (0.5 * _886.x) + ((0.5 * _719) * _886.w);\n        clip = _886;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _94 [[buffer(0)]], constant fa_skin& _428 [[buffer(3)]], constant fa_material_vs& _327 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _813 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _428);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _813;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _94, gl_InstanceIndex, _327, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_89",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_296",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_400",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_558",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2353",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6411",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
              "msl_texture_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _453)\n{\n    int _678 = int(_453.fa_skin_info.y);\n    return (_678 == (-2)) ? fa_anim_header : _678;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _453, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _688 = fa_morph_header(fa_anim_header, _453);\n    if (_688 < 0)\n    {\n        return;\n    }\n    int param = _688;\n    float4 _697 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _703 = min(int(_697.x), 64);\n    int _707 = int(_697.y);\n    int _712 = max(int(_697.z), 1);\n    int _716 = int(_697.w);\n    int _719 = _716 & 1;\n    int _720 = 1 + _719;\n    int _724 = _720 + ((_716 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _707)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _763;\n    for (int i = 0; i < _703; i++)\n    {\n        int param_1 = (_688 + 1) + (i >> 1);\n        float4 _758 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _763 = _758.xy;\n        }\n        else\n        {\n            _763 = _758.zw;\n        }\n        int _781 = ((int(_763.x) * _707) + int(gl_VertexIndex)) * _724;\n        int param_2 = _781;\n        int param_3 = _712;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _763.y);\n        if (shading)\n        {\n            if (_719 != 0)\n            {\n                int param_4 = _781 + 1;\n                int param_5 = _712;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _763.y);\n            }\n            if ((_716 & 2) != 0)\n            {\n                int param_6 = _781 + _720;\n                int param_7 = _712;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _763.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _840 = tangent;\n    float3 _842 = _840.xyz + dt;\n    tangent.x = _842.x;\n    tangent.y = _842.y;\n    tangent.z = _842.z;\n    bool _856;\n    if (shading)\n    {\n        _856 = int(_453.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _856 = shading;\n    }\n    if (_856)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_716 & 2) != 0)\n        {\n            float4 _872 = tangent;\n            float4 _874 = tangent;\n            float4 _879 = tangent;\n            float3 _881 = _879.xyz * rsqrt(fast::max(dot(_872.xyz, _874.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _881.x;\n            tangent.y = _881.y;\n            tangent.z = _881.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _453, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _453, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _419 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _419) & 65535u);\n    return float((weights[i >> 1] >> _419) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _453)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_453.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _466 = int(_453.fa_skin_layout.x);\n    if (_466 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _483 = as_type<float>(weights[i]);\n            int _496 = base + ((int(joints[i]) + ((_483 < 0.0) ? 256 : 0)) * 3);\n            float _499 = abs(_483);\n            int param = _496;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _499);\n            int param_1 = _496 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _499);\n            int param_2 = _496 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _499);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _466)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _550 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_550 == 0.0)\n            {\n                break;\n            }\n            int _561 = base + (param_6 * 3);\n            total += _550;\n            int param_7 = _561;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _550);\n            int param_8 = _561 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _550);\n            int param_9 = _561 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _550);\n        }\n        if ((_466 < 8) && (total > 0.0))\n        {\n            float4 _599 = float4(total);\n            r0 /= _599;\n            r1 /= _599;\n            r2 /= _599;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119)\n{\n    float3 _273 = cross(model[1].xyz, model[2].xyz);\n    float _277 = (dot(model[0].xyz, _273) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_273 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _277, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _277), texcoord0 * _119.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex)\n{\n    bool _126 = _119.fa_stereo.x > 0.5;\n    bool _136;\n    if (_126)\n    {\n        _136 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _136 = _126;\n    }\n    float4x4 _138;\n    if (_136)\n    {\n        _138 = _119.fa_view_proj_r;\n    }\n    else\n    {\n        _138 = _119.fa_view_proj;\n    }\n    return _138;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, constant fa_material_vs& _352)\n{\n    float _356 = fast::max(_352.outlineWidth, 0.0);\n    float _360 = length(v.world_normal);\n    if ((_356 <= 0.0) || (_360 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_360)) * _356);\n    return fa_view_proj_eye(_119, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _119)\n{\n    bool _155 = _119.fa_retro.x > 0.0;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119.fa_retro.x * _119.fa_retro.y, _119.fa_retro.x) * 0.5;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / float2(_179)) * _175) + float2(0.5)) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _119)\n{\n    float2 _203;\n    if (_119.fa_retro.z > 0.5)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _119, thread uint& gl_InstanceIndex, constant fa_material_vs& _352, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _913 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _119);\n    float3 _1141 = _913.world_pos;\n    fa_world_pos = _1141;\n    fa_world_normal = _913.world_normal;\n    fa_world_tangent = _913.world_tangent;\n    fa_vertex_color = _913.color;\n    float4 clip = fa_view_proj_eye(_119, gl_InstanceIndex) * float4(_1141, 1.0);\n    if (_119.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _913;\n        float4 param_7 = clip;\n        float3 param_8 = _1141;\n        float4 _954 = fa_outline_hull(param_6, param_7, param_8, _119, gl_InstanceIndex, _352);\n        clip = _954;\n        fa_vertex_color = float4(_352.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _965 = fa_retro_snap(param_9, _119);\n    clip = _965;\n    float2 param_10 = _913.uv;\n    float4 param_11 = _965;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _119);\n    float inside = 1.0;\n    if (_119.fa_stereo.x > 0.5)\n    {\n        float _984 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1174 = clip;\n        inside = _1174.w + (_984 * _1174.x);\n        _1174.x = (0.5 * _1174.x) + ((0.5 * _984) * _1174.w);\n        clip = _1174;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _119 [[buffer(0)]], constant fa_skin& _453 [[buffer(3)]], constant fa_material_vs& _352 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _453, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1098 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _453);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1098;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _119, gl_InstanceIndex, _352, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_115",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_426",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_558",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2353",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6411",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 8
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
              "msl_texture_n": 9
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
              "msl_texture_n": 10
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
              "msl_texture_n": 11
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
              "msl_texture_n": 12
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
              "msl_texture_n": 13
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _88)\n{\n    return _88.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _88)\n{\n    float3 _250 = cross(model[1].xyz, model[2].xyz);\n    float _254 = (dot(model[0].xyz, _250) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_250 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _254, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _254), texcoord0 * _88.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex)\n{\n    bool _97 = _88.fa_stereo.x > 0.5;\n    bool _107;\n    if (_97)\n    {\n        _107 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _107 = _97;\n    }\n    float4x4 _109;\n    if (_107)\n    {\n        _109 = _88.fa_view_proj_r;\n    }\n    else\n    {\n        _109 = _88.fa_view_proj;\n    }\n    return _109;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex, constant fa_material_vs& _327)\n{\n    float _331 = fast::max(_327.outlineWidth, 0.0);\n    float _335 = length(v.world_normal);\n    if ((_331 <= 0.0) || (_335 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_335)) * _331);\n    return fa_view_proj_eye(_88, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _88)\n{\n    bool _125 = _88.fa_retro.x > 0.0;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_88.fa_retro.x * _88.fa_retro.y, _88.fa_retro.x) * 0.5;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / float2(_149)) * _145) + float2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _88)\n{\n    float2 _173;\n    if (_88.fa_retro.z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _88, thread uint& gl_InstanceIndex, constant fa_material_vs& _327, constant fa_vel_params& _424, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _428;\n    if (has_prev)\n    {\n        _428 = _424.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _428 = has_prev;\n    }\n    fa_vtime = fa_time_now(_88);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _443 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _88);\n    float3 _716 = _443.world_pos;\n    float4 _453 = float4(_716, 1.0);\n    fa_world_pos = _716;\n    fa_world_normal = _443.world_normal;\n    fa_world_tangent = _443.world_tangent;\n    fa_vertex_color = _443.color;\n    float4 clip = fa_view_proj_eye(_88, gl_InstanceIndex) * _453;\n    float3 seen = _716;\n    if (_88.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _443;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _487 = fa_outline_hull(param_6, param_7, param_8, _88, gl_InstanceIndex, _327);\n        seen = param_8;\n        clip = _487;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _492 = fa_retro_snap(param_9, _88);\n    clip = _492;\n    float2 param_10 = _443.uv;\n    float4 param_11 = _492;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _88);\n    fa_pre_depth = -(_88.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_88.fa_light_vp[0].x, _88.fa_light_vp[1].x, _88.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_88.fa_light_vp[0].y, _88.fa_light_vp[1].y, _88.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_88.fa_light_vp[0].z, _88.fa_light_vp[1].z, _88.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_428)\n    {\n        float4 _556 = float4(position, 1.0);\n        fa_vel_cur = float3((_424.fa_vel_vp * _453).xyw);\n        fa_vel_prev = float3((_424.fa_vel_prev_vp * float4((_716 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _556).xyz) - (model * _556).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _88 [[buffer(0)]], constant fa_vel_params& _424 [[buffer(2)]], constant fa_material_vs& _327 [[buffer(4)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _88, gl_InstanceIndex, _327, _424, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _197, thread float4& gl_FragCoord)\n{\n    float2 _289;\n    if (_197.fa_retro_b.z > 0.5)\n    {\n        _289 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _289 = uv;\n    }\n    return _289;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _273 = fa_linear_to_srgb(param);\n        c = _273;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _281 = fa_srgb_to_linear(param_1);\n            c = _281;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _77;\n    if (bool(i.front_facing))\n    {\n        _77 = i.world_normal;\n    }\n    else\n    {\n        _77 = -i.world_normal;\n    }\n    float3 _102 = fast::normalize(i.world_tangent.xyz - (_77 * dot(_77, i.world_tangent.xyz)));\n    float3 _130 = fast::normalize(((_102 * m.x) + ((cross(_77, _102) * i.world_tangent.w) * m.y)) + (_77 * m.z));\n    float3 _133;\n    if (bool(i.front_facing))\n    {\n        _133 = _130;\n    }\n    else\n    {\n        _133 = -_130;\n    }\n    return _133;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _197, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_197.fa_env_horizon.w));\n    float param = _197.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _334 = fa_tex_fix(param_2, param_3);\n    float4 _1099 = base_t;\n    _1099.x = _334.x;\n    _1099.y = _334.y;\n    _1099.z = _334.z;\n    base_t = _1099;\n    float4 _350 = (_1099 * _197.fa_base_color) * i.vertex_color;\n    float3 _1040 = i.world_normal;\n    float2 _1063 = float2(0.0);\n    if (_197.fa_maps.z > 0.5)\n    {\n        float param_4 = _197.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_197.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _389 = fa_tex_fix(param_6, param_7);\n        float3 m = (_389 * 2.0) - float3(1.0);\n        bool _397 = _197.fa_layers_f.w > 0.5;\n        bool _404;\n        if (_397)\n        {\n            _404 = _197.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _404 = _397;\n        }\n        if (_404)\n        {\n            _1063 = m.xy;\n        }\n        else\n        {\n            float3 _413 = m;\n            float2 _415 = _413.xy * _197.fa_maps.x;\n            float3 _1107 = _413;\n            _1107.x = _415.x;\n            _1107.y = _415.y;\n            m = _1107;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1107;\n            _1040 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_197.fa_env_horizon.w));\n    float param_10 = _197.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _446 = fa_tex_fix(param_12, param_13);\n    float4 _1110 = mrt;\n    _1110.x = _446.x;\n    _1110.y = _446.y;\n    _1110.z = _446.z;\n    mrt = _1110;\n    float4 _477 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_197.fa_env_horizon.w));\n    float param_14 = _197.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _477.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _489 = fa_tex_fix(param_16, param_17);\n    float param_18 = _197.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_197.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _521 = fa_tex_fix(param_20, param_21);\n    float _1045 = _197.fa_layers_a.x;\n    float _1046 = _197.fa_layers_a.y;\n    float _1049 = _197.fa_layers_a.z;\n    float _1048 = _197.fa_layers_b.w;\n    float _1051 = _197.fa_layers_c.x;\n    if (_197.fa_layers_c.z > 0.5)\n    {\n        if (mod(_197.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1045 *= _489.y;\n            _1046 *= _489.z;\n            _1048 *= _477.w;\n        }\n        if (_197.fa_layers_c.z > 1.5)\n        {\n            _1049 *= mrt.x;\n            _1051 *= mrt.w;\n        }\n    }\n    return Surface{ _350.xyz, _350.w, _1040, fast::clamp(_197.fa_pbr.x * _446.z, 0.0, 1.0), fast::clamp(_197.fa_pbr.y * _446.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_197.fa_maps.y * (_489.x - 1.0)), _197.fa_emissive.xyz + (_197.fa_model_emissive.xyz * _521), _1045, _1046, _197.fa_layers_b.xyz, _1048, _1049, _197.fa_layers_a.w, _1051, _197.fa_layers_c.y, _197.fa_layers_d.xyz, _197.fa_tr_a.x, _197.fa_tr_a.y, _197.fa_tr_b.xyz, _197.fa_tr_a.z, _197.fa_layers_e.x, _197.fa_layers_e.y, _197.fa_layers_e.z, _197.fa_layers_f.xyz, _197.fa_layers_e.w, _1063 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, texture2d<float> shadeTex, sampler shadeTex_smp, constant fa_mesh_fs_params& _197, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _146 = fast::normalize(s.normal);\n    float3 _161 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_197.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_161, _146), -dot(cross(i.view_dir, _161), _146)) * 0.49500000476837158203125) + float2(0.5)), bias(_197.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_197.fa_env_horizon.w)).xyz;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _197 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> matcapTex [[texture(5)]], texture2d<float> rimTex [[texture(6)]], texture2d<float> shadeTex [[texture(7)]], sampler fa_smp [[sampler(0)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _911 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _911 = -_911;\n    }\n    float2 param = in.fa_uv;\n    float2 _691 = fa_retro_uv(param, _197, gl_FragCoord);\n    bool _699 = _197.fa_stereo_px.x > 0.0;\n    bool _707;\n    if (_699)\n    {\n        _707 = gl_FragCoord.x >= _197.fa_stereo_px.x;\n    }\n    else\n    {\n        _707 = _699;\n    }\n    float4 _708;\n    if (_707)\n    {\n        _708 = _197.fa_camera_pos_r;\n    }\n    else\n    {\n        _708 = _197.fa_camera_pos;\n    }\n    float3 _721 = fast::normalize(_708.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _911, in.fa_world_tangent, _691, in.fa_vertex_color, _721, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _911, in.fa_world_tangent, _691, in.fa_vertex_color, _721, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _197, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, toonShade, toonMatcap, toonRim, shadeTex, shadeTex_smp, _197, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    float3 _736 = fast::normalize(param_3.normal);\n    float3 _751 = fast::normalize(float3(dot(in.fa_pre_r0, _736), dot(in.fa_pre_r1, _736), dot(in.fa_pre_r2, _736)));\n    float _763 = _751.z;\n    float2 e = _751.xy / float2((abs(_751.x) + abs(_751.y)) + abs(_763));\n    if (_763 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _805 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _812;\n    if (_805)\n    {\n        _812 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _812 = _805;\n    }\n    if (_812)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "inst_name": "_85",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_298",
            "msl_buffer_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_397",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_197",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
            }
          }
        ],
        "samplers": [
          {
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _231 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_231 >> 16) & 255), float((_231 >> 8) & 255), float(_231 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _441)\n{\n    int _444 = int(_441.fa_skin_info.y);\n    return (_444 == (-2)) ? fa_anim_header : _444;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    int _454 = fa_morph_header(fa_anim_header, _441);\n    if (_454 < 0)\n    {\n        return;\n    }\n    int param = _454;\n    float4 _463 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _469 = min(int(_463.x), 64);\n    int _473 = int(_463.y);\n    int _478 = max(int(_463.z), 1);\n    int _482 = int(_463.w);\n    int _485 = _482 & 1;\n    int _486 = 1 + _485;\n    int _490 = _486 + ((_482 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _473)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _529;\n    for (int i = 0; i < _469; i++)\n    {\n        int param_1 = (_454 + 1) + (i >> 1);\n        float4 _524 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _529 = _524.xy;\n        }\n        else\n        {\n            _529 = _524.zw;\n        }\n        int _547 = ((int(_529.x) * _473) + int(gl_VertexIndex)) * _490;\n        int param_2 = _547;\n        int param_3 = _478;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _529.y);\n        if (shading)\n        {\n            if (_485 != 0)\n            {\n                int param_4 = _547 + 1;\n                int param_5 = _478;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _529.y);\n            }\n            if ((_482 & 2) != 0)\n            {\n                int param_6 = _547 + _486;\n                int param_7 = _478;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _529.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _606 = tangent;\n    float3 _608 = _606.xyz + dt;\n    tangent.x = _608.x;\n    tangent.y = _608.y;\n    tangent.z = _608.z;\n    bool _622;\n    if (shading)\n    {\n        _622 = int(_441.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _622 = shading;\n    }\n    if (_622)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_482 & 2) != 0)\n        {\n            float4 _638 = tangent;\n            float4 _640 = tangent;\n            float4 _645 = tangent;\n            float3 _647 = _645.xyz * rsqrt(fast::max(dot(_638.xyz, _640.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _647.x;\n            tangent.y = _647.y;\n            tangent.z = _647.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _125)\n{\n    return _125.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _125)\n{\n    float3 _285 = cross(model[1].xyz, model[2].xyz);\n    float _289 = (dot(model[0].xyz, _285) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_285 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _289, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _289), texcoord0 * _125.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _125, thread uint& gl_InstanceIndex)\n{\n    bool _133 = _125.fa_stereo.x > 0.5;\n    bool _143;\n    if (_133)\n    {\n        _143 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _143 = _133;\n    }\n    float4x4 _145;\n    if (_143)\n    {\n        _145 = _125.fa_view_proj_r;\n    }\n    else\n    {\n        _145 = _125.fa_view_proj;\n    }\n    return _145;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _125, thread uint& gl_InstanceIndex, constant fa_material_vs& _362)\n{\n    float _366 = fast::max(_362.outlineWidth, 0.0);\n    float _370 = length(v.world_normal);\n    if ((_366 <= 0.0) || (_370 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_370)) * _366);\n    return fa_view_proj_eye(_125, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _125)\n{\n    bool _161 = _125.fa_retro.x > 0.0;\n    bool _168;\n    if (_161)\n    {\n        _168 = p.w > 0.0;\n    }\n    else\n    {\n        _168 = _161;\n    }\n    if (_168)\n    {\n        float2 _181 = float2(_125.fa_retro.x * _125.fa_retro.y, _125.fa_retro.x) * 0.5;\n        float4 _182 = p;\n        float _185 = p.w;\n        float _196 = p.w;\n        float2 _197 = (floor(((_182.xy / float2(_185)) * _181) + float2(0.5)) / _181) * _196;\n        p.x = _197.x;\n        p.y = _197.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _125)\n{\n    float2 _209;\n    if (_125.fa_retro.z > 0.5)\n    {\n        _209 = uv * p.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _674 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _679 = min(int(_674.x), 64);\n    int _683 = int(_674.y);\n    int _688 = max(int(_674.z), 1);\n    int _692 = int(_674.w);\n    int _700 = (1 + (_692 & 1)) + ((_692 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _683)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _731;\n    for (int i = 0; i < _679; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _726 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _731 = _726.xy;\n        }\n        else\n        {\n            _731 = _726.zw;\n        }\n        int param_2 = ((int(_731.x) * _683) + int(gl_VertexIndex)) * _700;\n        int param_3 = _688;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _731.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    int _767 = int(_441.fa_skin_info.z);\n    int hp = _767;\n    if (_767 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _441);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _125, thread uint& gl_InstanceIndex, constant fa_material_vs& _362, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex, constant fa_vel_params& _876, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _880;\n    if (has_prev)\n    {\n        _880 = _876.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _880 = has_prev;\n    }\n    fa_vtime = fa_time_now(_125);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _895 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _125);\n    float3 _1186 = _895.world_pos;\n    float4 _905 = float4(_1186, 1.0);\n    fa_world_pos = _1186;\n    fa_world_normal = _895.world_normal;\n    fa_world_tangent = _895.world_tangent;\n    fa_vertex_color = _895.color;\n    float4 clip = fa_view_proj_eye(_125, gl_InstanceIndex) * _905;\n    float3 seen = _1186;\n    if (_125.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _895;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _939 = fa_outline_hull(param_6, param_7, param_8, _125, gl_InstanceIndex, _362);\n        seen = param_8;\n        clip = _939;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _944 = fa_retro_snap(param_9, _125);\n    clip = _944;\n    float2 param_10 = _895.uv;\n    float4 param_11 = _944;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _125);\n    fa_pre_depth = -(_125.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_125.fa_light_vp[0].x, _125.fa_light_vp[1].x, _125.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_125.fa_light_vp[0].y, _125.fa_light_vp[1].y, _125.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_125.fa_light_vp[0].z, _125.fa_light_vp[1].z, _125.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_880)\n    {\n        float4 _1007 = float4(position, 1.0);\n        fa_vel_cur = float3((_876.fa_vel_vp * _905).xyw);\n        fa_vel_prev = float3((_876.fa_vel_prev_vp * float4((_1186 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1007).xyz) - (model * _1007).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _125 [[buffer(0)]], constant fa_vel_params& _876 [[buffer(2)]], constant fa_skin& _441 [[buffer(3)]], constant fa_material_vs& _362 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _125, gl_InstanceIndex, _362, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex, _876, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_122",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_333",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_415",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_851",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_197",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _223 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_223 >> 16) & 255), float((_223 >> 8) & 255), float(_223 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _421 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _421) & 65535u);\n    return float((weights[i >> 1] >> _421) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _455)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _467 = int(_455.fa_skin_layout.x);\n    if (_467 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _484 = as_type<float>(weights[i]);\n            int _497 = base + ((int(joints[i]) + ((_484 < 0.0) ? 256 : 0)) * 3);\n            float _500 = abs(_484);\n            int param = _497;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _500);\n            int param_1 = _497 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _500);\n            int param_2 = _497 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _500);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _467)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _551);\n        }\n        if ((_467 < 8) && (total > 0.0))\n        {\n            float4 _600 = float4(total);\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _118)\n{\n    return _118.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _118)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _281 = (dot(model[0].xyz, _277) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _281, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _281), texcoord0 * _118.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex)\n{\n    bool _125 = _118.fa_stereo.x > 0.5;\n    bool _135;\n    if (_125)\n    {\n        _135 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _135 = _125;\n    }\n    float4x4 _137;\n    if (_135)\n    {\n        _137 = _118.fa_view_proj_r;\n    }\n    else\n    {\n        _137 = _118.fa_view_proj;\n    }\n    return _137;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex, constant fa_material_vs& _354)\n{\n    float _358 = fast::max(_354.outlineWidth, 0.0);\n    float _362 = length(v.world_normal);\n    if ((_358 <= 0.0) || (_362 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_362)) * _358);\n    return fa_view_proj_eye(_118, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _118)\n{\n    bool _153 = _118.fa_retro.x > 0.0;\n    bool _160;\n    if (_153)\n    {\n        _160 = p.w > 0.0;\n    }\n    else\n    {\n        _160 = _153;\n    }\n    if (_160)\n    {\n        float2 _173 = float2(_118.fa_retro.x * _118.fa_retro.y, _118.fa_retro.x) * 0.5;\n        float4 _174 = p;\n        float _177 = p.w;\n        float _188 = p.w;\n        float2 _189 = (floor(((_174.xy / float2(_177)) * _173) + float2(0.5)) / _173) * _188;\n        p.x = _189.x;\n        p.y = _189.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _118)\n{\n    float2 _201;\n    if (_118.fa_retro.z > 0.5)\n    {\n        _201 = uv * p.w;\n    }\n    else\n    {\n        _201 = uv;\n    }\n    return _201;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_455.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _685 = int(_455.fa_skin_layout.x);\n    if (_685 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _702 = as_type<float>(weights[i]);\n            int _714 = base + ((int(joints[i]) + ((_702 < 0.0) ? 256 : 0)) * 3);\n            float _717 = abs(_702);\n            int param = _714;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_1 = _714 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _717);\n            int param_2 = _714 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _717);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _685)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _768 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_768 == 0.0)\n            {\n                break;\n            }\n            int _779 = base + (param_6 * 3);\n            total += _768;\n            int param_7 = _779;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_8 = _779 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _768);\n            int param_9 = _779 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _768);\n        }\n        if ((_685 < 8) && (total > 0.0))\n        {\n            float4 _817 = float4(total);\n            r0 /= _817;\n            r1 /= _817;\n            r2 /= _817;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1138 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _455, fa_prev_pal_tex);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1138;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _118, thread uint& gl_InstanceIndex, constant fa_material_vs& _354, sampler fa_pal_smp, constant fa_skin& _455, texture2d<float> fa_prev_pal_tex, constant fa_vel_params& _935, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _939;\n    if (has_prev)\n    {\n        _939 = _935.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _939 = has_prev;\n    }\n    fa_vtime = fa_time_now(_118);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _954 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _118);\n    float3 _1249 = _954.world_pos;\n    float4 _964 = float4(_1249, 1.0);\n    fa_world_pos = _1249;\n    fa_world_normal = _954.world_normal;\n    fa_world_tangent = _954.world_tangent;\n    fa_vertex_color = _954.color;\n    float4 clip = fa_view_proj_eye(_118, gl_InstanceIndex) * _964;\n    float3 seen = _1249;\n    if (_118.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _954;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _998 = fa_outline_hull(param_6, param_7, param_8, _118, gl_InstanceIndex, _354);\n        seen = param_8;\n        clip = _998;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1003 = fa_retro_snap(param_9, _118);\n    clip = _1003;\n    float2 param_10 = _954.uv;\n    float4 param_11 = _1003;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _118);\n    fa_pre_depth = -(_118.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_118.fa_light_vp[0].x, _118.fa_light_vp[1].x, _118.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_118.fa_light_vp[0].y, _118.fa_light_vp[1].y, _118.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_118.fa_light_vp[0].z, _118.fa_light_vp[1].z, _118.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_939)\n    {\n        float4 _1067 = float4(position, 1.0);\n        fa_vel_cur = float3((_935.fa_vel_vp * _964).xyw);\n        fa_vel_prev = float3((_935.fa_vel_prev_vp * float4((_1249 + (fa_prev_model(fa_pal_smp, _455, fa_prev_pal_tex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1067).xyz) - (model * _1067).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _118 [[buffer(0)]], constant fa_vel_params& _935 [[buffer(2)]], constant fa_skin& _455 [[buffer(3)]], constant fa_material_vs& _354 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    uint4 param = in.fa_joints;\n    uint4 param_1 = in.fa_weights;\n    int param_2 = int(in.fa_inst_m0.w);\n    float4x4 _1198 = fa_skin_matrix(param, param_1, param_2, fa_pal_tex, fa_pal_smp, _455);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1198;\n    float3 param_4 = in.fa_position;\n    float3 param_5 = in.fa_normal;\n    float4 param_6 = in.fa_tangent;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, _118, gl_InstanceIndex, _354, fa_pal_smp, _455, fa_prev_pal_tex, _935, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_115",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_325",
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
            "inst_name": "_909",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_197",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _254 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_254 >> 16) & 255), float((_254 >> 8) & 255), float(_254 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _486)\n{\n    int _927 = int(_486.fa_skin_info.y);\n    return (_927 == (-2)) ? fa_anim_header : _927;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _937 = fa_morph_header(fa_anim_header, _486);\n    if (_937 < 0)\n    {\n        return;\n    }\n    int param = _937;\n    float4 _946 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _952 = min(int(_946.x), 64);\n    int _956 = int(_946.y);\n    int _961 = max(int(_946.z), 1);\n    int _965 = int(_946.w);\n    int _968 = _965 & 1;\n    int _969 = 1 + _968;\n    int _973 = _969 + ((_965 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _956)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1012;\n    for (int i = 0; i < _952; i++)\n    {\n        int param_1 = (_937 + 1) + (i >> 1);\n        float4 _1007 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1012 = _1007.xy;\n        }\n        else\n        {\n            _1012 = _1007.zw;\n        }\n        int _1030 = ((int(_1012.x) * _956) + int(gl_VertexIndex)) * _973;\n        int param_2 = _1030;\n        int param_3 = _961;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1012.y);\n        if (shading)\n        {\n            if (_968 != 0)\n            {\n                int param_4 = _1030 + 1;\n                int param_5 = _961;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1012.y);\n            }\n            if ((_965 & 2) != 0)\n            {\n                int param_6 = _1030 + _969;\n                int param_7 = _961;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1012.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1089 = tangent;\n    float3 _1091 = _1089.xyz + dt;\n    tangent.x = _1091.x;\n    tangent.y = _1091.y;\n    tangent.z = _1091.z;\n    bool _1105;\n    if (shading)\n    {\n        _1105 = int(_486.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1105 = shading;\n    }\n    if (_1105)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_965 & 2) != 0)\n        {\n            float4 _1121 = tangent;\n            float4 _1123 = tangent;\n            float4 _1128 = tangent;\n            float3 _1130 = _1128.xyz * rsqrt(fast::max(dot(_1121.xyz, _1123.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1130.x;\n            tangent.y = _1130.y;\n            tangent.z = _1130.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _486, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _452 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _452) & 65535u);\n    return float((weights[i >> 1] >> _452) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_486.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _498 = int(_486.fa_skin_layout.x);\n    if (_498 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _515 = as_type<float>(weights[i]);\n            int _528 = base + ((int(joints[i]) + ((_515 < 0.0) ? 256 : 0)) * 3);\n            float _531 = abs(_515);\n            int param = _528;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _531);\n            int param_1 = _528 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _531);\n            int param_2 = _528 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _531);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _498)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _582 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_582 == 0.0)\n            {\n                break;\n            }\n            int _593 = base + (param_6 * 3);\n            total += _582;\n            int param_7 = _593;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _582);\n            int param_8 = _593 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _582);\n            int param_9 = _593 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _582);\n        }\n        if ((_498 < 8) && (total > 0.0))\n        {\n            float4 _631 = float4(total);\n            r0 /= _631;\n            r1 /= _631;\n            r2 /= _631;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _149)\n{\n    return _149.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _149)\n{\n    float3 _308 = cross(model[1].xyz, model[2].xyz);\n    float _312 = (dot(model[0].xyz, _308) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_308 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _312, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _312), texcoord0 * _149.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _149, thread uint& gl_InstanceIndex)\n{\n    bool _156 = _149.fa_stereo.x > 0.5;\n    bool _166;\n    if (_156)\n    {\n        _166 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _166 = _156;\n    }\n    float4x4 _168;\n    if (_166)\n    {\n        _168 = _149.fa_view_proj_r;\n    }\n    else\n    {\n        _168 = _149.fa_view_proj;\n    }\n    return _168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _149, thread uint& gl_InstanceIndex, constant fa_material_vs& _385)\n{\n    float _389 = fast::max(_385.outlineWidth, 0.0);\n    float _393 = length(v.world_normal);\n    if ((_389 <= 0.0) || (_393 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_393)) * _389);\n    return fa_view_proj_eye(_149, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _149)\n{\n    bool _184 = _149.fa_retro.x > 0.0;\n    bool _191;\n    if (_184)\n    {\n        _191 = p.w > 0.0;\n    }\n    else\n    {\n        _191 = _184;\n    }\n    if (_191)\n    {\n        float2 _204 = float2(_149.fa_retro.x * _149.fa_retro.y, _149.fa_retro.x) * 0.5;\n        float4 _205 = p;\n        float _208 = p.w;\n        float _219 = p.w;\n        float2 _220 = (floor(((_205.xy / float2(_208)) * _204) + float2(0.5)) / _204) * _219;\n        p.x = _220.x;\n        p.y = _220.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _149)\n{\n    float2 _232;\n    if (_149.fa_retro.z > 0.5)\n    {\n        _232 = uv * p.w;\n    }\n    else\n    {\n        _232 = uv;\n    }\n    return _232;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_486.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _716 = int(_486.fa_skin_layout.x);\n    if (_716 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _733 = as_type<float>(weights[i]);\n            int _745 = base + ((int(joints[i]) + ((_733 < 0.0) ? 256 : 0)) * 3);\n            float _748 = abs(_733);\n            int param = _745;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _748);\n            int param_1 = _745 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _748);\n            int param_2 = _745 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _748);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _716)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _799 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_799 == 0.0)\n            {\n                break;\n            }\n            int _810 = base + (param_6 * 3);\n            total += _799;\n            int param_7 = _810;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _799);\n            int param_8 = _810 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _799);\n            int param_9 = _810 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _799);\n        }\n        if ((_716 < 8) && (total > 0.0))\n        {\n            float4 _848 = float4(total);\n            r0 /= _848;\n            r1 /= _848;\n            r2 /= _848;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1157 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1162 = min(int(_1157.x), 64);\n    int _1166 = int(_1157.y);\n    int _1171 = max(int(_1157.z), 1);\n    int _1175 = int(_1157.w);\n    int _1183 = (1 + (_1175 & 1)) + ((_1175 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1166)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1214;\n    for (int i = 0; i < _1162; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1209 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1214 = _1209.xy;\n        }\n        else\n        {\n            _1214 = _1209.zw;\n        }\n        int param_2 = ((int(_1214.x) * _1166) + int(gl_VertexIndex)) * _1183;\n        int param_3 = _1171;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1214.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1250 = int(_486.fa_skin_info.z);\n    int hp = _1250;\n    if (_1250 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header(fa_anim_header, _486);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1556 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _486, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1556) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _486, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _149, thread uint& gl_InstanceIndex, constant fa_material_vs& _385, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _486, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1354, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1358;\n    if (has_prev)\n    {\n        _1358 = _1354.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1358 = has_prev;\n    }\n    fa_vtime = fa_time_now(_149);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _149);\n    float3 _1685 = _1373.world_pos;\n    float4 _1383 = float4(_1685, 1.0);\n    fa_world_pos = _1685;\n    fa_world_normal = _1373.world_normal;\n    fa_world_tangent = _1373.world_tangent;\n    fa_vertex_color = _1373.color;\n    float4 clip = fa_view_proj_eye(_149, gl_InstanceIndex) * _1383;\n    float3 seen = _1685;\n    if (_149.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1373;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1417 = fa_outline_hull(param_6, param_7, param_8, _149, gl_InstanceIndex, _385);\n        seen = param_8;\n        clip = _1417;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1422 = fa_retro_snap(param_9, _149);\n    clip = _1422;\n    float2 param_10 = _1373.uv;\n    float4 param_11 = _1422;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _149);\n    fa_pre_depth = -(_149.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_149.fa_light_vp[0].x, _149.fa_light_vp[1].x, _149.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_149.fa_light_vp[0].y, _149.fa_light_vp[1].y, _149.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_149.fa_light_vp[0].z, _149.fa_light_vp[1].z, _149.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1358)\n    {\n        float4 _1485 = float4(position, 1.0);\n        fa_vel_cur = float3((_1354.fa_vel_vp * _1383).xyw);\n        fa_vel_prev = float3((_1354.fa_vel_prev_vp * float4((_1685 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _486, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1485).xyz) - (model * _1485).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _149 [[buffer(0)]], constant fa_vel_params& _1354 [[buffer(2)]], constant fa_skin& _486 [[buffer(3)]], constant fa_material_vs& _385 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _486, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = int(in.fa_inst_m0.w);\n    float4x4 _1638 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _486);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1638;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _149, gl_InstanceIndex, _385, fa_pal_tex, fa_pal_smp, _486, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1354, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_146",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_356",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_460",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1329",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_197",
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
              "name": "matcapTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 5
            }
          },
          {
            "texture": {
              "slot": 7,
              "stage": "fragment",
              "name": "rimTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 6
            }
          },
          {
            "texture": {
              "slot": 8,
              "stage": "fragment",
              "name": "shadeTex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "msl_texture_n": 7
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
            "slot": 4,
            "stage": "fragment",
            "name": "shadeTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 4
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "matcapTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 2
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "rimTex_smp",
            "sampler_type": "filtering",
            "msl_sampler_n": 3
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
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "rimTex_rimTex_smp",
            "view_name": "rimTex",
            "sampler_name": "rimTex_smp",
            "view_slot": 7,
            "sampler_slot": 3
          }
        ]
      },
      "fsFrom": "prepass"
    }
  },
  "outline": true
}
