{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ced0b3934f660b261f23c4c8a6bd15a0e58f9f94832ed49a9e60d18c6d0d304e",
  "slang": "metal_macos",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float dark;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _611, thread float4& gl_FragCoord)\n{\n    float2 _6265;\n    if (_611.fa_retro_b.z > 0.5)\n    {\n        _6265 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6265 = uv;\n    }\n    return _6265;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1552 = _611.fa_cl_info.x < 0.0;\n    bool _1559;\n    if (!_1552)\n    {\n        _1559 = _611.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1559 = _1552;\n    }\n    bool _1567;\n    if (!_1559)\n    {\n        _1567 = _611.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1567 = _1559;\n    }\n    bool _1574;\n    if (!_1567)\n    {\n        _1574 = _611.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1574 = _1567;\n    }\n    bool _1581;\n    if (!_1574)\n    {\n        _1581 = _611.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1581 = _1574;\n    }\n    if (_1581)\n    {\n        return float4(0.0);\n    }\n    float4 _1591 = float4(world_pos, 1.0);\n    float _1597 = dot(_611.fa_cl_vpw, _1591);\n    if (!(_1597 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1619 = float2(dot(_611.fa_cl_vpx, _1591), dot(_611.fa_cl_vpy, _1591)) / float2(_1597);\n    int _1623 = int(_611.fa_cl_grid.x);\n    int _1627 = int(_611.fa_cl_grid.y);\n    int param = (int(_611.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_611.fa_cl_fwd.xyz, world_pos) + _611.fa_cl_fwd.w, _611.fa_cl_grid.w) / _611.fa_cl_grid.w) * _611.fa_cl_grid.z)), 0, int(_611.fa_cl_info.y) - 1) * _1627) + clamp(int(floor(((_1619.y * 0.5) + 0.5) * _611.fa_cl_grid.y)), 0, _1627 - 1)) * _1623)) + clamp(int(floor(((_1619.x * 0.5) + 0.5) * _611.fa_cl_grid.x)), 0, _1623 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1703 = fa_cluster_texel(param, _611, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1703.x), int(_1703.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _5949 = dot(_611.fa_ct_fwd.xyz, world_pos) + _611.fa_ct_fwd.w;\n    float _5952 = fwidth(_5949);\n    bool _5955 = _611.fa_ct_b.y > 0.5;\n    bool _5962;\n    if (!_5955)\n    {\n        _5962 = _611.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _5962 = _5955;\n    }\n    if (_5962)\n    {\n        fa_rt_slope = fast::min(1.5 * _5952, 0.100000001490116119384765625 * _5949);\n    }\n    fa_cl_ndir = int(_611.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5977 = fa_cluster_lookup(param, _611, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _5977.x;\n    fa_cl_local = _5977.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6249 = fa_linear_to_srgb(param);\n        c = _6249;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6257 = fa_srgb_to_linear(param_1);\n            c = _6257;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _419;\n    if (bool(i.front_facing))\n    {\n        _419 = i.world_normal;\n    }\n    else\n    {\n        _419 = -i.world_normal;\n    }\n    float3 _443 = fast::normalize(i.world_tangent.xyz - (_419 * dot(_419, i.world_tangent.xyz)));\n    float3 _470 = fast::normalize(((_443 * m.x) + ((cross(_419, _443) * i.world_tangent.w) * m.y)) + (_419 * m.z));\n    float3 _473;\n    if (bool(i.front_facing))\n    {\n        _473 = _470;\n    }\n    else\n    {\n        _473 = -_470;\n    }\n    return _473;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _611, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_611.fa_env_horizon.w));\n    float param = _611.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6411 = fa_tex_fix(param_2, param_3);\n    float4 _9281 = base_t;\n    _9281.x = _6411.x;\n    _9281.y = _6411.y;\n    _9281.z = _6411.z;\n    base_t = _9281;\n    float4 _6425 = (_9281 * _611.fa_base_color) * i.vertex_color;\n    float3 _9021 = i.world_normal;\n    float2 _9044 = float2(0.0);\n    if (_611.fa_maps.z > 0.5)\n    {\n        float param_4 = _611.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_611.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6460 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6460 * 2.0) - float3(1.0);\n        bool _6467 = _611.fa_layers_f.w > 0.5;\n        bool _6474;\n        if (_6467)\n        {\n            _6474 = _611.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6474 = _6467;\n        }\n        if (_6474)\n        {\n            _9044 = m.xy;\n        }\n        else\n        {\n            float3 _6483 = m;\n            float2 _6485 = _6483.xy * _611.fa_maps.x;\n            float3 _9289 = _6483;\n            _9289.x = _6485.x;\n            _9289.y = _6485.y;\n            m = _9289;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9289;\n            _9021 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_611.fa_env_horizon.w));\n    float param_10 = _611.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6515 = fa_tex_fix(param_12, param_13);\n    float4 _9292 = mrt;\n    _9292.x = _6515.x;\n    _9292.y = _6515.y;\n    _9292.z = _6515.z;\n    mrt = _9292;\n    float4 _6545 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_611.fa_env_horizon.w));\n    float param_14 = _611.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6545.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6556 = fa_tex_fix(param_16, param_17);\n    float param_18 = _611.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_611.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6588 = fa_tex_fix(param_20, param_21);\n    float _9026 = _611.fa_layers_a.x;\n    float _9027 = _611.fa_layers_a.y;\n    float _9030 = _611.fa_layers_a.z;\n    float _9029 = _611.fa_layers_b.w;\n    float _9032 = _611.fa_layers_c.x;\n    if (_611.fa_layers_c.z > 0.5)\n    {\n        if (mod(_611.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _9026 *= _6556.y;\n            _9027 *= _6556.z;\n            _9029 *= _6545.w;\n        }\n        if (_611.fa_layers_c.z > 1.5)\n        {\n            _9030 *= mrt.x;\n            _9032 *= mrt.w;\n        }\n    }\n    return Surface{ _6425.xyz, _6425.w, _9021, fast::clamp(_611.fa_pbr.x * _6515.z, 0.0, 1.0), fast::clamp(_611.fa_pbr.y * _6515.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_611.fa_maps.y * (_6556.x - 1.0)), _611.fa_emissive.xyz + (_611.fa_model_emissive.xyz * _6588), _9026, _9027, _611.fa_layers_b.xyz, _9029, _9030, _611.fa_layers_a.w, _9032, _611.fa_layers_c.y, _611.fa_layers_d.xyz, _611.fa_tr_a.x, _611.fa_tr_a.y, _611.fa_tr_b.xyz, _611.fa_tr_a.z, _611.fa_layers_e.x, _611.fa_layers_e.y, _611.fa_layers_e.z, _611.fa_layers_f.xyz, _611.fa_layers_e.w, _9044 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1783 = rect.zw - rect.xy;\n    float2 _1787 = _1783 * atlas;\n    float2 _1791 = ddx * _1787;\n    float2 _1795 = ddy * _1787;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1783)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1791, _1791), dot(_1795, _1795)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1828 = _611.fa_counts.y < 0.5;\n    bool _1835;\n    if (!_1828)\n    {\n        _1835 = _611.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1835 = _1828;\n    }\n    if (_1835)\n    {\n        return;\n    }\n    float3 _1841 = dfdx(world_pos);\n    float3 _1844 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1848 = fa_cluster_texel(param, _611, fa_light_tex, fa_shadow_smp);\n    int _1852 = int(_1848.w);\n    if (_1852 < 1)\n    {\n        return;\n    }\n    int _1862 = int(_611.fa_counts.y + 0.5);\n    int param_1 = _1862;\n    float4 _1866 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1869 = _1866.yz;\n    int _1873 = int(_1866.w);\n    int param_2 = _1862 + 1;\n    float4 _1878 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1879 = _1878.x;\n    int _1885 = int(_611.fa_counts.w + 0.5) - 1;\n    int _1889 = int(_1848.z);\n    float3 _2154;\n    for (int k = 0; k < _1852; k++)\n    {\n        int _1902 = _1889 + k;\n        int param_3 = _1873 + (_1902 >> 2);\n        int _1919 = (_1862 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1902 & 3]) * 7);\n        int param_4 = _1919 + 6;\n        float4 _1924 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1924.w + 0.5) >> _1885) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1919;\n        float4 _1939 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1919 + 1;\n        float4 _1944 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1919 + 2;\n        float4 _1949 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1952 = _1939.xyz;\n        float _1957 = dot(_1952, world_pos) + _1939.w;\n        float3 _1959 = _1944.xyz;\n        float _1964 = dot(_1959, world_pos) + _1944.w;\n        float3 _1966 = _1949.xyz;\n        float _1971 = dot(_1966, world_pos) + _1949.w;\n        bool _1976 = abs(_1957) > 0.5;\n        bool _1984;\n        if (!_1976)\n        {\n            _1984 = abs(_1964) > 0.5;\n        }\n        else\n        {\n            _1984 = _1976;\n        }\n        bool _1992;\n        if (!_1984)\n        {\n            _1992 = abs(_1971) > 0.5;\n        }\n        else\n        {\n            _1992 = _1984;\n        }\n        if (_1992)\n        {\n            continue;\n        }\n        float _2007 = fast::clamp(dot(geo_normal, fast::normalize(_1966)) * _1924.z, 0.0, 1.0);\n        if (_2007 <= 0.0)\n        {\n            continue;\n        }\n        float _2027 = (fast::clamp((0.5 - abs(_1971)) * 10.0, 0.0, 1.0) * _2007) * _1924.x;\n        float2 _2035 = float2(_1957 + 0.5, 0.5 - _1964);\n        float2 _2045 = float2(dot(_1952, _1841), dot(_1959, _1841));\n        float2 _2055 = float2(dot(_1952, _1844), dot(_1959, _1844));\n        int param_8 = _1919 + 5;\n        float4 _2060 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1919 + 3;\n        float4 _2065 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1919 + 4;\n        float4 _2070 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2060.xyz;\n        bool _2080 = _2065.z > _2065.x;\n        if (_2080)\n        {\n            float4 param_11 = _2065;\n            float2 param_12 = _2035;\n            float2 param_13 = _1869;\n            float2 param_14 = _2045;\n            float2 param_15 = _2055;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1879 > 0.5) && (_1879 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2106 = fa_dc_to_linear(param_16);\n                float4 _9122 = tx;\n                _9122.x = _2106.x;\n                _9122.y = _2106.y;\n                _9122.z = _2106.z;\n                tx = _9122;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2027 * tex_a) * _2060.w, 0.0, 1.0)));\n        if (_2070.z > _2070.x)\n        {\n            float4 param_17 = _2070;\n            float2 param_18 = _2035;\n            float2 param_19 = _1869;\n            float2 param_20 = _2045;\n            float2 param_21 = _2055;\n            float4 _2150 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1879 > 1.5)\n            {\n                float3 param_22 = _2150.xyz;\n                float3 _2160 = fa_dc_to_srgb(param_22);\n                _2154 = _2160;\n            }\n            else\n            {\n                _2154 = _2150.xyz;\n            }\n            float3 _2169 = (_2154 * 2.0) - float3(1.0);\n            float2 _2174 = _2169.xy * _1924.y;\n            float3 _2196 = (fast::normalize(_1952) * _2174.x) + (fast::normalize(_1959) * _2174.y);\n            float3 _2199 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2199, fast::normalize((_2199 * fast::max(_2169.z, 0.0500000007450580596923828125)) + (_2196 - (_2199 * dot(_2199, _2196)))), float3(fast::clamp(_2027 * (_2080 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _6923 = ix < org.x;\n    bool _6932;\n    if (!_6923)\n    {\n        _6932 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6932 = _6923;\n    }\n    bool _6940;\n    if (!_6932)\n    {\n        _6940 = iz < org.y;\n    }\n    else\n    {\n        _6940 = _6932;\n    }\n    bool _6949;\n    if (!_6940)\n    {\n        _6949 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6949 = _6940;\n    }\n    if (_6949)\n    {\n        return 0.0;\n    }\n    int _6959 = ((ix & 31) * 32) + (iz & 31);\n    int _6964 = base + (_6959 >> 2);\n    float4 _6975 = fa_light_tex.read(uint2(int2(_6964 & 1023, _6964 >> 10)), 0);\n    int _6978 = _6959 & 3;\n    float _6982;\n    if (_6978 == 0)\n    {\n        _6982 = _6975.x;\n    }\n    else\n    {\n        float _6990;\n        if (_6978 == 1)\n        {\n            _6990 = _6975.y;\n        }\n        else\n        {\n            float _6998;\n            if (_6978 == 2)\n            {\n                _6998 = _6975.z;\n            }\n            else\n            {\n                _6998 = _6975.w;\n            }\n            _6990 = _6998;\n        }\n        _6982 = _6990;\n    }\n    return float(y < (_6982 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_611.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _7028 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _7033 = _7028.xz - float2(0.5);\n    float2 _7036 = floor(_7033);\n    float2 _7040 = _7033 - _7036;\n    int _7044 = int(_7036.x);\n    int _7048 = int(_7036.y);\n    int _7052 = int(_611.fa_weather3.x);\n    int2 _7060 = int2(int(_611.fa_weather3.y), int(_611.fa_weather3.z));\n    int param = _7044;\n    int param_1 = _7048;\n    float _7068 = _7028.y;\n    float param_2 = _7068;\n    int param_3 = _7052;\n    int2 param_4 = _7060;\n    int _7076 = _7044 + 1;\n    int param_5 = _7076;\n    int param_6 = _7048;\n    float param_7 = _7068;\n    int param_8 = _7052;\n    int2 param_9 = _7060;\n    int _7090 = _7048 + 1;\n    int param_10 = _7044;\n    int param_11 = _7090;\n    float param_12 = _7068;\n    int param_13 = _7052;\n    int2 param_14 = _7060;\n    int param_15 = _7076;\n    int param_16 = _7090;\n    float param_17 = _7068;\n    int param_18 = _7052;\n    int2 param_19 = _7060;\n    float _7120 = _7040.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _7120), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _7120), _7040.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _611)\n{\n    return _611.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _6710 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _6720 = _6710 + float3(dot(_6710, _6710.yzx + float3(33.3300018310546875)));\n    return fract((_6720.x + _6720.y) * _6720.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _6734 = floor(p);\n    float2 _6737 = fract(p);\n    float2 _6745 = (_6737 * _6737) * (float2(3.0) - (_6737 * 2.0));\n    float2 _6750 = mod(_6734, float2(period));\n    float2 _6757 = mod(_6734 + float2(1.0), float2(period));\n    float2 param = _6750;\n    float2 param_1 = float2(_6757.x, _6750.y);\n    float _6769 = _6745.x;\n    float2 param_2 = float2(_6750.x, _6757.y);\n    float2 param_3 = _6757;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6769), mix(fa_hash21(param_2), fa_hash21(param_3), _6769), _6745.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _611)\n{\n    float _6812 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6812 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _6820 = xz * 3.0;\n    float2 _6826 = mod(floor(_6820), float2(3840.0));\n    float2 param = _6826 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _6844 = fract(_6820) - float2(0.5);\n    float2 param_1 = _6826 + float2(3.0);\n    float2 param_2 = _6826 + float2(29.0);\n    float2 _6862 = _6844 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _6826 + float2(17.0);\n    float _6874 = fract((_611.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _6877 = length(_6862);\n    float _6882 = _6877 - (_6874 * 0.3499999940395355224609375);\n    return (_6862 / float2(fast::max(_6877, 9.9999997473787516355514526367188e-05))) * ((sin(_6882 * 70.0) * (((1.0 - _6874) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6882)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_6844.x), abs(_6844.y))))) * _6812);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _7136 = fast::clamp(_611.fa_weather.x, 0.0, 1.0);\n    float wet = _7136;\n    float _7140 = fast::clamp(_611.fa_weather.y, 0.0, 1.0);\n    float snow = _7140;\n    float _7144 = fast::clamp(_611.fa_weather.w, 0.0, 1.0);\n    float pud = _7144;\n    if (((_7136 <= 0.0) && (_7140 <= 0.0)) && (_7144 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7162 = 1.0 - fa_shelter(param, _611, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _7164 = wet;\n    float _7165 = _7164 * _7162;\n    wet = _7165;\n    float _7167 = snow;\n    float _7168 = _7167 * _7162;\n    snow = _7168;\n    float _7170 = pud;\n    float _7171 = _7170 * _7162;\n    pud = _7171;\n    if (((_7165 <= 0.0) && (_7168 <= 0.0)) && (_7171 <= 0.0))\n    {\n        return;\n    }\n    float3 _7186 = s.normal;\n    float _7190 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_7186).y);\n    float _7193 = s.metallic;\n    float _7195 = 1.0 - fast::clamp(_7193, 0.0, 1.0);\n    float _7199 = 1.0 - _7190;\n    float _7200 = wet * _7199;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7200) * _7195));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _7200);\n    float _7223 = (0.300000011920928955078125 * _7200) * _7195;\n    if (_7223 > s.clearcoat)\n    {\n        s.clearcoat = _7223;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7236;\n    if (pud > 0.0)\n    {\n        _7236 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7236 = 0.0;\n    }\n    if (_7236 > 0.0)\n    {\n        float2 _7254 = fa_world_pos.xz + fa_weather_origin(_611);\n        float2 param_1 = _7254 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_7254 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7288 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7236) * _7199;\n        if (_7288 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_7288));\n            float _7303 = fast::clamp(_611.fa_weather2.x, 0.0, 1.0);\n            if (_7303 > 0.0)\n            {\n                float2 param_5 = _7254;\n                float param_6 = _7303;\n                float param_7 = fa_footprint;\n                float2 _7315 = fa_ripples(param_5, param_6, param_7, _611);\n                n += (float3(_7315.x, 0.0, _7315.y) * _7288);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7288));\n            s.metallic *= (1.0 - _7288);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7288);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7288);\n            s.clearcoat = fast::max(s.clearcoat, _7288);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_611.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_7190 * 0.949999988079071044921875));\n    s.metallic *= _7199;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7190);\n    s.clearcoat *= _7199;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _611, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_611.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5352 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5352;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _611)\n{\n    return 1.0 + (3.0 * fast::clamp(_611.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _611, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5468 = (1.0 - _611.fa_rpa_tile.w) - _611.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5473 = _611.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5468 > 0.0005000000237487256526947021484375)\n    {\n        if (_5473)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _611.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _611, fa_env_smp, fa_probe_atlas) * _5468;\n            }\n        }\n        else\n        {\n            amb = _611.fa_ambient.xyz * _5468;\n        }\n    }\n    bool _5524 = _611.fa_rpa_tile.w > 0.0;\n    if (_5524)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _611.fa_rpa_tile.xy;\n            float param_4 = _611.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _611, fa_env_smp, fa_probe_atlas) * _611.fa_rpa_tile.w);\n        }\n    }\n    bool _5555 = _611.fa_rpb_tile.w > 0.0;\n    if (_5555)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _611.fa_rpb_tile.xy;\n            float param_7 = _611.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _611, fa_env_smp, fa_probe_atlas) * _611.fa_rpb_tile.w);\n        }\n    }\n    if ((_5473 || _5524) || _5555)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_611);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5372 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5375 = _5372.x;\n    float _5377 = _5372.z;\n    float2 e = float2(_5375, _5377);\n    if (_5372.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5377)) * ((_5375 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5375)) * ((_5377 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _7404 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _7409 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _7414 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _7419 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _7422 = _7419.z < 0.5;\n    bool _7430;\n    if (!_7422)\n    {\n        _7430 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _7430 = _7422;\n    }\n    if (_7430)\n    {\n        return float3(0.0);\n    }\n    float _7437 = fast::max(_7404.w, 9.9999997473787516355514526367188e-05);\n    float3 _7440 = _7409.xyz;\n    float3 _7444 = _7404.xyz;\n    float3 _7448 = (fa_world_pos - _7444) / float3(_7437);\n    float3 _7457 = fast::min(_7448 + float3(0.5), (_7440 - float3(0.5)) - _7448);\n    float _7466 = fast::min(_7457.x, fast::min(_7457.y, _7457.z));\n    if (!(_7466 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _7481 = _7440 - float3(1.0);\n    float3 _7482 = fast::clamp(_7448, float3(0.0), _7481);\n    float3 _7490 = fast::min(floor(_7482), fast::max(_7440 - float3(2.0), float3(0.0)));\n    float3 _7494 = _7482 - _7490;\n    float3 _7506 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7437));\n    int _7511 = int(_7414.y + 0.5);\n    float _7516 = 0.3257350027561187744140625 * n.y;\n    float _7520 = 0.3257350027561187744140625 * n.z;\n    float _7524 = 0.3257350027561187744140625 * n.x;\n    float _7531 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7538 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7547 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7554 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7567 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _7574 = 8 + int(_7419.w);\n    float _7601;\n    float _7614;\n    float _7628;\n    for (int k = 0; k < _7574; k++)\n    {\n        float _7587 = float(k & 1);\n        float _7591 = float((k >> 1) & 1);\n        float _7595 = float((k >> 2) & 1);\n        if (_7587 > 0.5)\n        {\n            _7601 = _7494.x;\n        }\n        else\n        {\n            _7601 = 1.0 - _7494.x;\n        }\n        if (_7591 > 0.5)\n        {\n            _7614 = _7494.y;\n        }\n        else\n        {\n            _7614 = 1.0 - _7494.y;\n        }\n        if (_7595 > 0.5)\n        {\n            _7628 = _7494.z;\n        }\n        else\n        {\n            _7628 = 1.0 - _7494.z;\n        }\n        float _7638 = (_7601 * _7614) * _7628;\n        if (!(_7638 > 0.0))\n        {\n            continue;\n        }\n        float3 _7651 = fast::min(_7490 + float3(_7587, _7591, _7595), _7481);\n        int _7671 = int(((_7414.x + _7651.x) + (_7409.x * (_7651.y + (_7409.y * _7651.z)))) + 0.5);\n        float2 _7685 = float2(float(_7671 % _7511) * 10.0, 1024.0 + (float(_7671 / _7511) * 11.0));\n        float2 param_4 = _7685 + float2(9.5, 10.5);\n        float4 _7693 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _7696 = _7693.y < 0.5;\n        bool _7705;\n        if (!_7696)\n        {\n            _7705 = _7693.x > _7419.y;\n        }\n        else\n        {\n            _7705 = _7696;\n        }\n        if (_7705)\n        {\n            continue;\n        }\n        float3 _7717 = _7506 - (_7444 + (_7651 * _7437));\n        float _7720 = length(_7717);\n        float3 _7726 = _7717 / float3(fast::max(_7720, 9.9999997473787516355514526367188e-05));\n        float _7736 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_7726, n) + 1.0) * 0.5);\n        float w = _7638 * (_7736 * _7736);\n        float3 param_5 = _7726;\n        float2 param_6 = (_7685 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _7756 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _7763 = _7720 / fast::max(_7414.z, 9.9999997473787516355514526367188e-05);\n        float _7766 = _7756.x;\n        if (_7763 > _7766)\n        {\n            float _7779 = fast::max(_7756.y - (_7766 * _7766), 0.0);\n            float _7784 = _7763 - _7766;\n            float _7793 = _7779 / fast::max(_7779 + (_7784 * _7784), 9.9999999600419720025001879548654e-13);\n            w *= ((_7793 * _7793) * _7793);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _7685 + float2(0.5, 10.5);\n        float2 param_8 = _7685 + float2(1.5, 10.5);\n        float2 param_9 = _7685 + float2(2.5, 10.5);\n        float2 param_10 = _7685 + float2(3.5, 10.5);\n        float2 param_11 = _7685 + float2(4.5, 10.5);\n        float2 param_12 = _7685 + float2(5.5, 10.5);\n        float2 param_13 = _7685 + float2(6.5, 10.5);\n        float2 param_14 = _7685 + float2(7.5, 10.5);\n        float2 param_15 = _7685 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _7516)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _7520)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _7524)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _7531)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _7538)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _7547)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _7554)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _7567)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_7466 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7920;\n    if (_611.fa_gi.z > 0.5)\n    {\n        _7920 = _7419.x;\n    }\n    else\n    {\n        _7920 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_7414.w * _7920);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _7941 = _611.fa_stereo_px.x > 0.0;\n    bool _7949;\n    if (_7941)\n    {\n        _7949 = gl_FragCoord.x >= _611.fa_stereo_px.x;\n    }\n    else\n    {\n        _7949 = _7941;\n    }\n    float4 _7950;\n    if (_7949)\n    {\n        _7950 = _611.fa_camera_pos_r;\n    }\n    else\n    {\n        _7950 = _611.fa_camera_pos;\n    }\n    float3 _7962 = fast::normalize(_7950.xyz - fa_world_pos);\n    int _7967 = int(_611.fa_gi.x + 0.5);\n    int _7972 = int(_611.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7972) && (k < 8); k++)\n    {\n        int param = _7967 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7962;\n        float3 _7997 = fa_gi_grid(param, param_1, param_2, param_3, _611, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _8002 = param_3 * left;\n        acc += (_7997 * _8002);\n        left -= _8002;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_611.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8031 = fa_gi_light(param, param_1, _611, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _8031;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _611, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_611.fa_gi_px.x > 0.5)\n    {\n        float4 _8072 = float4(fa_world_pos, 1.0);\n        float2 _8091 = float2(dot(_611.fa_ct_vpx, _8072), dot(_611.fa_ct_vpy, _8072)) / float2(fast::max(dot(_611.fa_ct_vpw, _8072), 9.9999997473787516355514526367188e-05));\n        float _8100;\n        if (_611.fa_ct_a.y > 0.5)\n        {\n            _8100 = (_8091.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8100 = 0.5 - (_8091.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_8091.x * 0.5) + 0.5, _8100) * _611.fa_ct_a.zw), int2(0), int2(_611.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_611.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _611.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _611, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_611.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _611, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_611.fa_cl_info.x) + int(_611.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _611, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _611)\n{\n    return li * ((_611.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _5882;\n    if (fa_lm.z > 0.5)\n    {\n        _5882 = 0.0;\n    }\n    else\n    {\n        _5882 = 1.0 - fast::clamp(_611.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _5895 = _611.fa_gi_px.y > 0.5;\n    if ((_5882 >= 1.0) && (!_5895))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _611) + 3;\n    float4 _5910 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _5925;\n    if (_5895)\n    {\n        _5925 = (int(_5910.y + 0.5) & (int(_611.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _5925 = _5895;\n    }\n    if (_5925)\n    {\n        return 0.0;\n    }\n    bool _5930 = _5882 < 1.0;\n    bool _5936;\n    if (_5930)\n    {\n        _5936 = _5910.w > 0.5;\n    }\n    else\n    {\n        _5936 = _5930;\n    }\n    return _5936 ? _5882 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _611) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _779 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _792 = (c - (ru * hx)) - p;\n        float3 _798 = ru * (2.0 * hx);\n        float _804 = fast::max(dot(_798, _798), 9.9999999392252902907785028219223e-09);\n        float _808 = dot(_792, _798);\n        float t = fast::clamp((-_808) / _804, 0.0, 1.0);\n        if (_779)\n        {\n            float _823 = dot(r, _798);\n            float _829 = _804 - (_823 * _823);\n            if (abs(_829) > (9.9999997473787516355514526367188e-06 * _804))\n            {\n                t = fast::clamp(((dot(r, _792) * _823) - _808) / _829, 0.0, 1.0);\n            }\n        }\n        return (p + _792) + (_798 * t);\n    }\n    float3 q = p;\n    float _861 = dot(r, axis);\n    bool _869;\n    if (_779)\n    {\n        _869 = abs(_861) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _869 = _779;\n    }\n    if (_869)\n    {\n        float _879 = dot(c - p, axis) / _861;\n        if (_879 > 0.0)\n        {\n            q = p + (r * _879);\n        }\n    }\n    float3 _892 = q - c;\n    float2 xy = float2(dot(_892, ru), dot(_892, uu));\n    if (shape > 0.5)\n    {\n        float _907 = length(xy);\n        if (_907 > hx)\n        {\n            xy *= (hx / _907);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _698 = dot(d, right);\n    float _702 = dot(d, up);\n    float _713;\n    if (((_698 * _698) + (_702 * _702)) > 1.0000000133514319600180897396058e-10)\n    {\n        _713 = precise::atan2(_702, _698) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _713 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_713 - floor(_713)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _485 = abs(d);\n    float _487 = _485.x;\n    float _489 = _485.y;\n    bool _490 = _487 >= _489;\n    bool _498;\n    if (_490)\n    {\n        _498 = _487 >= _485.z;\n    }\n    else\n    {\n        _498 = _490;\n    }\n    int _499;\n    if (_498)\n    {\n        _499 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _513;\n        if (_489 >= _485.z)\n        {\n            _513 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _513 = (d.z > 0.0) ? 4 : 5;\n        }\n        _499 = _513;\n    }\n    return _499;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _945 = fa_light_base(param, _611);\n    bool _949 = _611.fa_ambient.w > 4.5;\n    int param_1 = _945;\n    float4 _953 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _945 + 1;\n    float4 _958 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _961 = _958.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _973 = _949 && (_961 > 2.5);\n    fa_light_is_area = _973;\n    bool _975 = _961 < 0.5;\n    float3 l;\n    if (_975)\n    {\n        l = fast::normalize(_953.xyz);\n        if (_949)\n        {\n            int param_3 = _945 + 6;\n            float4 _989 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_989.z > 0.5)\n            {\n                int param_4 = _945 + 4;\n                float4 _999 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _945 + 5;\n                float4 _1004 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _989.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _999.xyz) * _999.w, (-dot(world_pos, _1004.xyz)) * _1004.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1034 = _953.xyz;\n        float3 _1036 = _1034 - world_pos;\n        float3 to_light = _1036;\n        float _1039 = length(_1036);\n        float reach = _1039;\n        bool front = true;\n        if (_973)\n        {\n            int param_8 = _945 + 7;\n            reach = fast::max(_1039 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _945 + 4;\n            float4 _1063 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _945 + 5;\n            float4 _1068 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _945 + 6;\n            float4 _1073 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1074 = _1073.w;\n            int param_12 = _945 + 2;\n            float3 _1081 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1083 = _1074 > 1.5;\n            bool _1091;\n            if (!_1083)\n            {\n                _1091 = dot(_1081, to_light) < 0.0;\n            }\n            else\n            {\n                _1091 = _1083;\n            }\n            front = _1091;\n            float3 r = float3(0.0);\n            bool _1098 = _611.fa_stereo_px.x > 0.0;\n            bool _1109;\n            if (_1098)\n            {\n                _1109 = gl_FragCoord.x >= _611.fa_stereo_px.x;\n            }\n            else\n            {\n                _1109 = _1098;\n            }\n            float4 _1110;\n            if (_1109)\n            {\n                _1110 = _611.fa_camera_pos_r;\n            }\n            else\n            {\n                _1110 = _611.fa_camera_pos;\n            }\n            float3 _1123 = _1110.xyz - world_pos;\n            bool _1127 = dot(n, n) > 0.5;\n            bool _1135;\n            if (_1127)\n            {\n                _1135 = dot(_1123, _1123) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1135 = _1127;\n            }\n            if (_1135)\n            {\n                r = reflect(-fast::normalize(_1123), fast::normalize(n));\n            }\n            float3 param_13 = _1034;\n            float3 param_14 = _1081;\n            float3 param_15 = _1063.xyz;\n            float3 param_16 = _1068.xyz;\n            float param_17 = _1063.w;\n            float param_18 = _1068.w;\n            float param_19 = _1074;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1171 = length(to_light);\n        dist = _1171;\n        l = to_light / float3(fast::max(_1171, 9.9999997473787516355514526367188e-05));\n        float _1185 = reach / fast::max(_953.w, 0.001000000047497451305389404296875);\n        float _1191 = fast::clamp(1.0 - (_1185 * _1185), 0.0, 1.0);\n        float _1193;\n        if (front)\n        {\n            _1193 = _1191 * _1191;\n        }\n        else\n        {\n            _1193 = 0.0;\n        }\n        atten = _1193;\n        bool _1204 = _961 < 2.5;\n        if ((_961 > 1.5) && _1204)\n        {\n            int param_22 = _945 + 2;\n            float4 _1212 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1222 = _1212.w;\n            int param_23 = _945 + 3;\n            float4 _1227 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1228 = _1227.x;\n            float cos_inner = _1228;\n            if (_1228 > 1.5)\n            {\n                cos_inner = mix(_1222, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1222, cos_inner, dot(-l, fast::normalize(_1212.xyz)));\n        }\n        if (_949 && (_961 < 1.5))\n        {\n            int param_24 = _945 + 6;\n            float4 _1252 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1252.z > 0.5)\n            {\n                float3 _1260 = -to_light;\n                int param_25 = _945 + 4;\n                int param_26 = _945 + 5;\n                float3 _1274 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1278 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1287 = float3(dot(_1260, _1274), dot(_1260, _1278), dot(_1260, cross(_1274, _1278)));\n                float3 param_27 = _1287;\n                int _1291 = fa_cube_face(param_27);\n                int param_28 = _1291;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1318 = float2(dot(_1287, cross(param_29, param_30)), dot(_1287, param_30)) / float2(fast::max(dot(_1287, param_29), 9.9999997473787516355514526367188e-05));\n                int _1322 = _1291 / 3;\n                float2 param_31 = _1252.xy + (float2(float(_1291 - (_1322 * 3)), float(_1322)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1318.x), 0.5 - (0.5 * _1318.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _945 + 7;\n            float4 _1352 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1352.z > 0.5)\n            {\n                int param_34 = _945 + 2;\n                int param_35 = _945 + 4;\n                int param_36 = _945 + 5;\n                float2 param_37 = _1352.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_949 && _1204)\n            {\n                int param_42 = _945 + 6;\n                float4 _1399 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _945 + 7;\n                float4 _1404 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1407 = _1399.z > 0.5;\n                bool _1414;\n                if (!_1407)\n                {\n                    _1414 = _1404.z > 0.5;\n                }\n                else\n                {\n                    _1414 = _1407;\n                }\n                if (_1414)\n                {\n                    int param_44 = _945 + 2;\n                    float4 _1421 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1425 = fast::normalize(_1421.xyz);\n                    int param_45 = _945 + 4;\n                    float4 _1430 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _945 + 5;\n                    float4 _1435 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1407)\n                    {\n                        float3 _1443 = -to_light;\n                        float _1450 = _1421.w;\n                        float _1466 = 0.5 / fast::max(dot(_1443, _1425) * (sqrt(fast::max(1.0 - (_1450 * _1450), 0.0)) / fast::max(_1450, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1399.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1443, _1430.xyz) * _1466), 0.5 - (dot(_1443, _1435.xyz) * _1466));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1404.z > 0.5)\n                    {\n                        float2 param_49 = _1404.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1425;\n                        float3 param_52 = _1430.xyz;\n                        float3 param_53 = _1435.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8975 = _958.xyz * atten;\n    if (_949)\n    {\n        _8975 *= fa_light_tint;\n    }\n    int _1534;\n    if (_975)\n    {\n        _1534 = 0;\n    }\n    else\n    {\n        _1534 = ((_961 > 1.5) && (_961 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _8975, atten, 1.0, dist, _1534 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _4895 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _4898 = _4895.w > 0.5;\n    bool _4908;\n    if (_4898)\n    {\n        _4908 = abs(d - _4895.x) <= tol;\n    }\n    else\n    {\n        _4908 = _4898;\n    }\n    if (_4908)\n    {\n        best = fast::min(best, mod(floor(_4895.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2290)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3125 = int(face.y + 0.5);\n    int _3136 = 32 >> _3125;\n    int _3139 = 32 >> ((want < _3125) ? _3125 : want);\n    int n = _3139;\n    float2 _3151 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3163 = int2(fast::clamp(floor(_3151 * float(_3139)), float2(0.0), float2(float(_3139 - 1))));\n    int2 page = _3163;\n    int _3181 = (((((_3136 * _3136) - (_3139 * _3139)) * 4) / 3) + (_3163.y * _3139)) + _3163.x;\n    int param = int(face.x + 0.5) + (_3181 >> 2);\n    float4 _3191 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3194 = _3181 & 3;\n    float _3198;\n    if (_3194 == 0)\n    {\n        _3198 = _3191.x;\n    }\n    else\n    {\n        float _3206;\n        if (_3194 == 1)\n        {\n            _3206 = _3191.y;\n        }\n        else\n        {\n            float _3214;\n            if (_3194 == 2)\n            {\n                _3214 = _3191.z;\n            }\n            else\n            {\n                _3214 = _3191.w;\n            }\n            _3206 = _3214;\n        }\n        _3198 = _3206;\n    }\n    if (_3198 < 0.5)\n    {\n        return -1;\n    }\n    int _3233 = int(_3198 + 0.5);\n    int _3237 = (_3233 >> 14) & 15;\n    int _3239 = 32 >> _3237;\n    n = _3239;\n    float _3242 = float(_3239);\n    page = int2(fast::clamp(floor(_3151 * _3242), float2(0.0), float2(float(_3239 - 1))));\n    int _3254 = (_3233 & 16383) - 1;\n    int _3259 = int(_2290.fa_vsm_az.w + 0.5);\n    float _3270 = ((2.0 * face.z) * q.z) / (_3242 * 128.0);\n    float _3275;\n    if (biases.y > 0.0)\n    {\n        _3275 = biases.y;\n    }\n    else\n    {\n        _3275 = 1.5 * _3270;\n    }\n    float3 _3289 = q + (dq * _3275);\n    float _3297 = _3289.z;\n    int _3317 = _3254 / _3259;\n    float2 _3327 = float2(float(_3254 - (_3317 * _3259)), float(_3317)) * 136.0;\n    uv = ((_3327 + float2(4.0)) + fast::clamp(((((_3289.xy / float2((2.0 * face.z) * fast::max(_3297, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2290.fa_vsm_atlas.xy;\n    rect = float4((_3327 + float2(0.5)) / _2290.fa_vsm_atlas.xy, (_3327 + float2(135.5)) / _2290.fa_vsm_atlas.xy);\n    float _3357;\n    if (biases.x > 0.0)\n    {\n        _3357 = biases.x;\n    }\n    else\n    {\n        _3357 = 1.5 * _3270;\n    }\n    z = float4(_3297 - (_3357 * (1.0 + (0.5 * biases.z))), _3270, (_3270 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3233 >> 18);\n    return _3237;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2337 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2341;\n    if (conv.x < 0.5)\n    {\n        _2341 = _2337;\n    }\n    else\n    {\n        _2341 = (conv.y * conv.z) / (conv.z - (_2337 * (conv.z - conv.y)));\n    }\n    return _2341;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _611, thread float4& gl_FragCoord)\n{\n    float _2239;\n    if (gl_FragCoord.x >= _611.fa_stereo_px.x)\n    {\n        _2239 = _611.fa_stereo_px.x;\n    }\n    else\n    {\n        _2239 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2239, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _611, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2290, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2387 = fa_shadow_noise(_611, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2393 = float2(cos(_2387), sin(_2387));\n    float2 dir = _2393;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2402;\n        if (k < 0.0)\n        {\n            _2402 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2402 = k;\n        }\n        float _2425 = fast::clamp((_2402 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2443 = sqrt((float(i) + 0.5) * 0.0625) * _2425;\n            float2 param_3 = uv + (dir * (_2290.fa_shadow_bias.zw * _2443));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2457 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2457 < (zr - (_2443 * plane)))\n            {\n                sum += _2457;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2485 = sum / cnt;\n        float _2495;\n        if (k < 0.0)\n        {\n            _2495 = (-k) / fast::max(_2485, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2495 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2485, 0.0) * unit) * _2495) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2393;\n    }\n    float lit = 0.0;\n    int _2529 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2529; i_1++)\n    {\n        float _2548 = sqrt((float(i_1) + 0.5) / float(_2529)) * radius;\n        float2 param_7 = uv + (dir * (_2290.fa_shadow_bias.zw * _2548));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2548 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2529);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2290, texture2d<float> fa_shadow_tex)\n{\n    bool _3391 = _611.fa_pbr.z < 0.5;\n    bool _3398;\n    if (!_3391)\n    {\n        _3398 = _2290.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3398 = _3391;\n    }\n    if (_3398)\n    {\n        return 1.0;\n    }\n    int param = (int(_2290.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3411 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3412 = _3411.x;\n    if (_3412 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3421 = int(_3412 + 0.5);\n    int param_1 = _3421;\n    float4 _3425 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3421 + 1;\n    float4 _3430 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3433 = _3425.y;\n    if (_3433 > 0.0)\n    {\n        float _3450 = 1.0 - smoothstep(0.75 * _3433, _3433, length(world - _2290.fa_shadow_eye.xyz));\n        fade = _3450;\n        if (_3450 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3458 = _3425.x;\n    bool _3459 = _3458 > 2.5;\n    int face = 0;\n    bool _3463 = _3458 > 3.5;\n    bool _3475;\n    if (!_3463)\n    {\n        bool _3468 = !_3459;\n        bool _3474;\n        if (_3468)\n        {\n            _3474 = _3458 > 1.5;\n        }\n        else\n        {\n            _3474 = _3468;\n        }\n        _3475 = _3474;\n    }\n    else\n    {\n        _3475 = _3463;\n    }\n    if (_3475)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3489 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3495 = sqrt(1.0 - (_3489 * _3489));\n    int _3500 = int(_3425.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3459)\n    {\n        int param_4 = _3421 + 2;\n        float4 _3519 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3421 + 3) + face;\n        float4 _3526 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3526.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3537 = world - lpos;\n        float3 axis;\n        if (_3463)\n        {\n            int param_6 = face;\n            float3 param_7 = _3537;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3495;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3421 + 4;\n            float3 _3567 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3421 + 5;\n            float3 _3573 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3421 + 6;\n            float3 _3579 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3537, _3567), dot(_3537, _3573), dot(_3537, _3579));\n            float3 _3599 = float3(dot(n, _3567), dot(n, _3573), dot(n, _3579));\n            axis = _3599;\n            dq = _3599 * _3495;\n        }\n        planes = _3519.xy;\n        bool _3609 = q.z < _3519.x;\n        bool _3618;\n        if (!_3609)\n        {\n            _3618 = q.z > planes.y;\n        }\n        else\n        {\n            _3618 = _3609;\n        }\n        bool _3631;\n        if (!_3618)\n        {\n            _3631 = abs(q.x) > (_3519.w * q.z);\n        }\n        else\n        {\n            _3631 = _3618;\n        }\n        bool _3644;\n        if (!_3631)\n        {\n            _3644 = abs(q.y) > (_3519.w * q.z);\n        }\n        else\n        {\n            _3644 = _3631;\n        }\n        if (_3644)\n        {\n            return 1.0;\n        }\n        float _3651 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3430.xy, fast::min(sqrt(1.0 - (_3651 * _3651)) / fast::max(abs(dot(n, _3537)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3526.xy, _3519.w, 0.0);\n        int _3724 = clamp(int(floor(log2(fast::max(fast::max((_2290.fa_vsm_sel.x * dot(world - _2290.fa_shadow_eye.xyz, _2290.fa_shadow_fwd.xyz)) + _2290.fa_vsm_sel.y, 0.0) / fast::max(_3519.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3430.z)), int(_3526.z + 0.5), 5);\n        own = _3724;\n        bool _3729 = (_3500 == 2) && (_3724 < 5);\n        wide = _3729;\n        tries = _3729 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3738 = (_3421 + 2) + (face * 6);\n        int param_15 = _3738;\n        int param_16 = _3738 + 1;\n        int param_17 = _3738 + 3;\n        float4 _3752 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3738 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3738 + 5;\n        float4 _3761 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3773 = _3761.x * fast::max(dot(_3752, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3790 = fast::clamp(dot(n, _3752.xyz), -1.0, 1.0);\n        float _3809 = fast::min(sqrt(1.0 - (_3790 * _3790)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3752, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3812 = _3430.y;\n        float _3814;\n        if (_3812 > 0.0)\n        {\n            _3814 = _3812;\n        }\n        else\n        {\n            _3814 = 1.5 * _3773;\n        }\n        float4 _3834 = float4(world + (n * (_3814 * _3495)), 1.0);\n        float _3838 = dot(_3752, _3834);\n        if (_3838 < _3761.y)\n        {\n            return 1.0;\n        }\n        float2 _3855 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3834), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3834)) / float2(_3838);\n        uv = _3855;\n        bool _3860 = _3855.x < rect.x;\n        bool _3869;\n        if (!_3860)\n        {\n            _3869 = uv.x > rect.z;\n        }\n        else\n        {\n            _3869 = _3860;\n        }\n        bool _3878;\n        if (!_3869)\n        {\n            _3878 = uv.y < rect.y;\n        }\n        else\n        {\n            _3878 = _3869;\n        }\n        bool _3887;\n        if (!_3878)\n        {\n            _3887 = uv.y > rect.w;\n        }\n        else\n        {\n            _3887 = _3878;\n        }\n        if (_3887)\n        {\n            return 1.0;\n        }\n        float _3893 = _3430.x;\n        float _3895;\n        if (_3893 > 0.0)\n        {\n            _3895 = _3893;\n        }\n        else\n        {\n            _3895 = 1.5 * _3773;\n        }\n        z = float4(_3838 - (_3895 * (1.0 + (0.5 * _3809))), _3773, (_3773 * fast::min(_3809, 3.0)) * 0.5, 0.0);\n        planes = _3761.yz;\n    }\n    float s = -1.0;\n    int _3935;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3967;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3459)\n        {\n            if (wide)\n            {\n                _3935 = min((own + 2), 5);\n            }\n            else\n            {\n                _3935 = own;\n            }\n            int param_20 = _3935;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3956 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2290);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3956;\n            if (_3956 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3967 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _3967 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3500;\n        float param_37 = _3425.w;\n        float param_38 = _3967;\n        float _4010 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _611, fa_shadow_smp, gl_FragCoord, _2290, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4010 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4010;\n        if (_3459)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4030;\n    if (s < 0.0)\n    {\n        _4030 = 1.0;\n    }\n    else\n    {\n        _4030 = mix(1.0, s, fade);\n    }\n    return _4030;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2290, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4928 = _611.fa_ct_b.w > 0.5;\n    bool _4934;\n    if (_4928)\n    {\n        _4934 = _611.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4934 = _4928;\n    }\n    bool _4940;\n    if (_4934)\n    {\n        _4940 = _2290.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _4940 = _4934;\n    }\n    if (_4940)\n    {\n        int param = (int(_2290.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _4952 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _4953 = _4952.z;\n        if (_4953 > 0.5)\n        {\n            traced = true;\n            float _4966 = dot(_611.fa_ct_fwd.xyz, world) + _611.fa_ct_fwd.w;\n            float _4972 = ((0.00200000009499490261077880859375 * _4966) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _4978 = float4(world, 1.0);\n            float _4983 = dot(_611.fa_ct_vpw, _4978);\n            if (_4983 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5000 = float2(dot(_611.fa_ct_vpx, _4978), dot(_611.fa_ct_vpy, _4978)) / float2(_4983);\n                float _5005 = (_5000.x * 0.5) + 0.5;\n                float _5009;\n                if (_611.fa_ct_a.y > 0.5)\n                {\n                    _5009 = (_5000.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5009 = 0.5 - (_5000.y * 0.5);\n                }\n                bool _5025 = _5005 >= 0.0;\n                bool _5031;\n                if (_5025)\n                {\n                    _5031 = _5005 < 1.0;\n                }\n                else\n                {\n                    _5031 = _5025;\n                }\n                bool _5037;\n                if (_5031)\n                {\n                    _5037 = _5009 >= 0.0;\n                }\n                else\n                {\n                    _5037 = _5031;\n                }\n                bool _5043;\n                if (_5037)\n                {\n                    _5043 = _5009 < 1.0;\n                }\n                else\n                {\n                    _5043 = _5037;\n                }\n                if (_5043)\n                {\n                    int2 _5050 = int2(_611.fa_ct_a.zw);\n                    int2 _5061 = clamp(int2(float2(_5005, _5009) * _611.fa_ct_a.zw), int2(0), _5050 - int2(1));\n                    float _5065;\n                    if (_4953 < 1.5)\n                    {\n                        _5065 = 1.0;\n                    }\n                    else\n                    {\n                        _5065 = (_4953 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5080 = fa_screen_tex.read(uint2(_5061), 0);\n                    bool _5083 = _5080.w > 0.5;\n                    bool _5093;\n                    if (_5083)\n                    {\n                        _5093 = abs(_4966 - _5080.x) <= _4972;\n                    }\n                    else\n                    {\n                        _5093 = _5083;\n                    }\n                    if (_5093)\n                    {\n                        best = mod(floor(_5080.z / _5065), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5061 + int2(-1);\n                        int2 param_2 = _5050;\n                        float param_3 = _4966;\n                        float param_4 = _4972;\n                        float param_5 = _5065;\n                        float param_6 = best;\n                        float _5118 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5118;\n                        int2 param_7 = _5061 + int2(0, -1);\n                        int2 param_8 = _5050;\n                        float param_9 = _4966;\n                        float param_10 = _4972;\n                        float param_11 = _5065;\n                        float param_12 = _5118;\n                        float _5133 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5133;\n                        int2 param_13 = _5061 + int2(1, -1);\n                        int2 param_14 = _5050;\n                        float param_15 = _4966;\n                        float param_16 = _4972;\n                        float param_17 = _5065;\n                        float param_18 = _5133;\n                        float _5148 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5148;\n                        int2 param_19 = _5061 + int2(-1, 0);\n                        int2 param_20 = _5050;\n                        float param_21 = _4966;\n                        float param_22 = _4972;\n                        float param_23 = _5065;\n                        float param_24 = _5148;\n                        float _5163 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5163;\n                        int2 param_25 = _5061 + int2(1, 0);\n                        int2 param_26 = _5050;\n                        float param_27 = _4966;\n                        float param_28 = _4972;\n                        float param_29 = _5065;\n                        float param_30 = _5163;\n                        float _5178 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5178;\n                        int2 param_31 = _5061 + int2(-1, 1);\n                        int2 param_32 = _5050;\n                        float param_33 = _4966;\n                        float param_34 = _4972;\n                        float param_35 = _5065;\n                        float param_36 = _5178;\n                        float _5193 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5193;\n                        int2 param_37 = _5061 + int2(0, 1);\n                        int2 param_38 = _5050;\n                        float param_39 = _4966;\n                        float param_40 = _4972;\n                        float param_41 = _5065;\n                        float param_42 = _5193;\n                        float _5208 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5208;\n                        int2 param_43 = _5061 + int2(1);\n                        int2 param_44 = _5050;\n                        float param_45 = _4966;\n                        float param_46 = _4972;\n                        float param_47 = _5065;\n                        float param_48 = _5208;\n                        float _5223 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5223;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5226 = !traced;\n    bool _5233;\n    if (!_5226)\n    {\n        _5233 = _611.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5233 = _5226;\n    }\n    if (_5233)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5246 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _611, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2290, fa_shadow_tex);\n        m = _5246;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2290)\n{\n    float _2278;\n    if (i == 0)\n    {\n        _2278 = _2290.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2296;\n        if (i == 1)\n        {\n            _2296 = _2290.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2304;\n            if (i == 2)\n            {\n                _2304 = _2290.fa_shadow_split.z;\n            }\n            else\n            {\n                _2304 = _2290.fa_shadow_split.w;\n            }\n            _2296 = _2304;\n        }\n        _2278 = _2296;\n    }\n    return _2278;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2290)\n{\n    float _2594 = fast::max(_2290.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2599 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2605 = sqrt(1.0 - (_2599 * _2599));\n    float _2613 = fast::min(_2605 / fast::max(_2599, 0.20000000298023223876953125), 4.0);\n    float _2618;\n    if (_2290.fa_shadow_bias.y > 0.0)\n    {\n        _2618 = _2290.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2618 = 1.5 * _2290.fa_shadow_info[ci].x;\n    }\n    float4 _2643 = _2290.fa_shadow_mat[ci] * float4(world + (n * (_2618 * _2605)), 1.0);\n    rect = _2290.fa_shadow_rect[ci];\n    uv = _2643.xy;\n    z = float4(0.0);\n    float _2651 = _2643.x;\n    bool _2654 = _2651 < rect.x;\n    bool _2663;\n    if (!_2654)\n    {\n        _2663 = _2651 > rect.z;\n    }\n    else\n    {\n        _2663 = _2654;\n    }\n    bool _2672;\n    if (!_2663)\n    {\n        _2672 = _2643.y < rect.y;\n    }\n    else\n    {\n        _2672 = _2663;\n    }\n    bool _2681;\n    if (!_2672)\n    {\n        _2681 = _2643.y > rect.w;\n    }\n    else\n    {\n        _2681 = _2672;\n    }\n    bool _2688;\n    if (!_2681)\n    {\n        _2688 = _2643.z > 1.0;\n    }\n    else\n    {\n        _2688 = _2681;\n    }\n    if (_2688)\n    {\n        return false;\n    }\n    float _2697;\n    if (_2290.fa_shadow_bias.x > 0.0)\n    {\n        _2697 = _2290.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2697 = 1.5 * _2290.fa_shadow_info[ci].x;\n    }\n    z = float4(_2643.z - ((_2697 * (1.0 + (0.5 * _2613))) / _2594), _2290.fa_shadow_info[ci].x, _2594, ((_2290.fa_shadow_info[ci].x * fast::min(_2613, 3.0)) * 0.5) / _2594);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2290)\n{\n    int param = (int(_2290.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2290)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2747 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2290);\n    int _2750 = entry & 3;\n    float _2753;\n    if (_2750 == 0)\n    {\n        _2753 = _2747.x;\n    }\n    else\n    {\n        float _2761;\n        if (_2750 == 1)\n        {\n            _2761 = _2747.y;\n        }\n        else\n        {\n            float _2769;\n            if (_2750 == 2)\n            {\n                _2769 = _2747.z;\n            }\n            else\n            {\n                _2769 = _2747.w;\n            }\n            _2761 = _2769;\n        }\n        _2753 = _2761;\n    }\n    return _2753;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2290)\n{\n    float _2796 = 0.125 * exp2(float(level0));\n    float _2802 = exp2(float(got - level0));\n    float _2825 = _2796 * _2802;\n    return float4(_2290.fa_vsm_win[got].xy + (floor((page + floor(((_2290.fa_vsm_win[level0].xy - _2290.fa_vsm_win[got].xy) / float2(_2796)) + float2(0.5))) / float2(_2802)) * _2825), _2825, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2290)\n{\n    float _2844 = 0.125 * exp2(float(level0));\n    float2 _2853 = floor((at - _2290.fa_vsm_win[level0].xy) / float2(_2844));\n    float _2855 = _2853.x;\n    bool _2856 = _2855 < 0.0;\n    bool _2863;\n    if (!_2856)\n    {\n        _2863 = _2853.y < 0.0;\n    }\n    else\n    {\n        _2863 = _2856;\n    }\n    bool _2870;\n    if (!_2863)\n    {\n        _2870 = _2855 >= 64.0;\n    }\n    else\n    {\n        _2870 = _2863;\n    }\n    bool _2877;\n    if (!_2870)\n    {\n        _2877 = _2853.y >= 64.0;\n    }\n    else\n    {\n        _2877 = _2870;\n    }\n    if (_2877)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _2893 = (int2(_2290.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2853)) & int2(63);\n    int param = level0;\n    int param_1 = (_2893.y * 64) + _2893.x;\n    float _2905 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2290);\n    if (_2905 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2917 = (int(_2905 + 0.5) >> 14) & 15;\n    if (_2917 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _2917;\n        float2 param_4 = _2853;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2290).xyz, _2905);\n    }\n    return float4(_2290.fa_vsm_win[level0].xy + (_2853 * _2844), _2844, _2905);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2290)\n{\n    int _2954 = int(found.w + 0.5);\n    int _2962 = (_2954 & 16383) - 1;\n    int _2968 = int(_2290.fa_vsm_az.w + 0.5);\n    float _2972 = found.z * 0.0078125;\n    float _2977;\n    if (_2290.fa_shadow_bias.y > 0.0)\n    {\n        _2977 = _2290.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2977 = found.z * 0.01171875;\n    }\n    float _2990 = _2977 * b.z;\n    int _3016 = _2962 / _2968;\n    float2 _3027 = float2(float(_2962 - (_3016 * _2968)), float(_3016)) * 136.0;\n    uv = ((_3027 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _2990)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2290.fa_vsm_atlas.xy;\n    rect = float4((_3027 + float2(0.5)) / _2290.fa_vsm_atlas.xy, (_3027 + float2(135.5)) / _2290.fa_vsm_atlas.xy);\n    float _3061 = fast::max(_2290.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3066;\n    if (_2290.fa_shadow_bias.x > 0.0)\n    {\n        _3066 = _2290.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3066 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _2990)) - _2290.fa_vsm_ax.w) * _2290.fa_vsm_ay.w, 0.0, 1.0) - ((_3066 * (1.0 + (0.5 * b.w))) / _3061), _2972, _3061, ((_2972 * fast::min(b.w, 3.0)) * 0.5) / _3061);\n    fa_vsm_fresh = float(_2954 >> 18);\n    return (_2954 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2290, texture2d<float> fa_shadow_tex)\n{\n    if (_611.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4050 = int(_2290.fa_shadow_cfg.x + 0.5);\n    if (_4050 < 1)\n    {\n        return 1.0;\n    }\n    bool _4059 = _2290.fa_shadow_lcfg.y > 0.5;\n    float _4069 = dot(world - _2290.fa_shadow_eye.xyz, _2290.fa_shadow_fwd.xyz);\n    float _4072;\n    if (_4059)\n    {\n        _4072 = _2290.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4050 - 1;\n        _4072 = fa_shadow_split_at(param, _2290);\n    }\n    if (_4069 > _4072)\n    {\n        return 1.0;\n    }\n    int _4094 = int(_2290.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4059)\n    {\n        int _4111 = int(_2290.fa_vsm_sel.w + 0.5);\n        float _4126 = log2(fast::max(((_2290.fa_vsm_sel.x * _4069) + _2290.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2290.fa_vsm_sel.z;\n        int _4131 = clamp(int(floor(_4126)), 0, _4111);\n        own = _4131;\n        if (((_2290.fa_shadow_cfg.y > 0.0) && (_4126 > 0.0)) && (_4131 < _4111))\n        {\n            t = fast::clamp((fract(_4126) - (1.0 - _2290.fa_shadow_cfg.y)) / _2290.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4156 = (_4094 == 2) && (own < _4111);\n        wide = _4156;\n        int _4158;\n        if (_4156)\n        {\n            _4158 = min((own + 2), _4111);\n        }\n        else\n        {\n            _4158 = own;\n        }\n        m = _4158;\n        end = _4111 + 1;\n        tries = _4111 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4174 = _4050 > 1;\n        bool _4181;\n        if (_4174)\n        {\n            _4181 = _4069 > _2290.fa_shadow_split.x;\n        }\n        else\n        {\n            _4181 = _4174;\n        }\n        if (_4181)\n        {\n            m = 1;\n        }\n        bool _4185 = _4050 > 2;\n        bool _4192;\n        if (_4185)\n        {\n            _4192 = _4069 > _2290.fa_shadow_split.y;\n        }\n        else\n        {\n            _4192 = _4185;\n        }\n        if (_4192)\n        {\n            m = 2;\n        }\n        bool _4196 = _4050 > 3;\n        bool _4203;\n        if (_4196)\n        {\n            _4203 = _4069 > _2290.fa_shadow_split.z;\n        }\n        else\n        {\n            _4203 = _4196;\n        }\n        if (_4203)\n        {\n            m = 3;\n        }\n        int _4207 = min(_4050, 4);\n        end = _4207;\n        tries = _4207;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4059)\n    {\n        pa = float4(dot(world, _2290.fa_vsm_ax.xyz), dot(world, _2290.fa_vsm_ay.xyz), dot(n, _2290.fa_vsm_ax.xyz), dot(n, _2290.fa_vsm_ay.xyz));\n        float _4243 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4249 = sqrt(1.0 - (_4243 * _4243));\n        pb = float4(dot(world, _2290.fa_vsm_az.xyz), dot(n, _2290.fa_vsm_az.xyz), _4249, fast::min(_4249 / fast::max(_4243, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4342;\n    int _4413;\n    float _4441;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4059)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4296 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2290);\n            float _4298 = _4296.w;\n            bool _4299 = _4298 >= 0.0;\n            has = _4299;\n            none = (_4298 > (-1.5)) && (!_4299);\n            if (_4299)\n            {\n                float4 param_3 = _4296;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4319 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2290);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4319;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4335 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2290);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4335;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4342 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4342 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4094;\n            float param_25 = _2290.fa_shadow_cfg.w;\n            float param_26 = _4342;\n            float _4384 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _611, fa_shadow_smp, gl_FragCoord, _2290, fa_shadow_tex);\n            v = _4384;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4413 = end;\n            }\n            else\n            {\n                _4413 = m + 1;\n            }\n            m = _4413;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4059)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2290.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4441 = fa_shadow_split_at(param_27, _2290);\n                }\n                else\n                {\n                    _4441 = _2290.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4460 = _2290.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2290) - _4441, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4069 - (fa_shadow_split_at(param_29, _2290) - _4460)) / _4460, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4059)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4059)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4509 = fast::max(_2290.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2290.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4069 - (_2290.fa_shadow_split.x - _4509)) / _4509, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4530;\n        if ((found + 1) < _4050)\n        {\n            _4530 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4530 = 1.0;\n        }\n        s = mix(s, _4530, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2290, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4702 = _611.fa_ct_b.y > 0.5;\n    bool _4708;\n    if (_4702)\n    {\n        _4708 = _611.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4708 = _4702;\n    }\n    if (_4708)\n    {\n        float _4722 = dot(_611.fa_ct_fwd.xyz, fa_world_pos) + _611.fa_ct_fwd.w;\n        float4 _4730 = float4(fa_world_pos, 1.0);\n        float _4736 = dot(_611.fa_ct_vpw, _4730);\n        if (_4736 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4755 = float2(dot(_611.fa_ct_vpx, _4730), dot(_611.fa_ct_vpy, _4730)) / float2(_4736);\n            float _4760 = (_4755.x * 0.5) + 0.5;\n            float _4764;\n            if (_611.fa_ct_a.y > 0.5)\n            {\n                _4764 = (_4755.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4764 = 0.5 - (_4755.y * 0.5);\n            }\n            bool _4780 = _4760 >= 0.0;\n            bool _4786;\n            if (_4780)\n            {\n                _4786 = _4760 < 1.0;\n            }\n            else\n            {\n                _4786 = _4780;\n            }\n            bool _4792;\n            if (_4786)\n            {\n                _4792 = _4764 >= 0.0;\n            }\n            else\n            {\n                _4792 = _4786;\n            }\n            bool _4798;\n            if (_4792)\n            {\n                _4798 = _4764 < 1.0;\n            }\n            else\n            {\n                _4798 = _4792;\n            }\n            if (_4798)\n            {\n                float4 _4823 = fa_screen_tex.read(uint2(clamp(int2(float2(_4760, _4764) * _611.fa_ct_a.zw), int2(0), int2(_611.fa_ct_a.zw) - int2(1))), 0);\n                bool _4826 = _4823.w > 0.5;\n                bool _4842;\n                if (_4826)\n                {\n                    _4842 = abs(_4722 - _4823.x) <= (((0.00200000009499490261077880859375 * _4722) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4842 = _4826;\n                }\n                if (_4842)\n                {\n                    rt_hit = true;\n                    rt_vis = _4823.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4849 = !rt_hit;\n    bool _4856;\n    if (!_4849)\n    {\n        _4856 = _611.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4856 = _4849;\n    }\n    if (_4856)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4865 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _611, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2290, fa_shadow_tex);\n        sun = _4865;\n    }\n    if (rt_hit)\n    {\n        float _4872;\n        if (_611.fa_ct_b.z > 0.5)\n        {\n            _4872 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _4872 = rt_vis;\n        }\n        return _4872;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2290, texture2d<float> fa_screen_tex)\n{\n    bool _5608 = _611.fa_ct_a.x < 0.5;\n    bool _5615;\n    if (!_5608)\n    {\n        _5615 = _2290.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5615 = _5608;\n    }\n    if (_5615)\n    {\n        return 1.0;\n    }\n    int param = (int(_2290.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5628 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5629 = _5628.y;\n    float len = _5629;\n    if (_5629 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5639 = _611.fa_stereo_px.x > 0.0;\n    bool _5647;\n    if (_5639)\n    {\n        _5647 = gl_FragCoord.x >= _611.fa_stereo_px.x;\n    }\n    else\n    {\n        _5647 = _5639;\n    }\n    float4 _5648;\n    if (_5647)\n    {\n        _5648 = _611.fa_camera_pos_r;\n    }\n    else\n    {\n        _5648 = _611.fa_camera_pos;\n    }\n    float _5659 = length(world - _5648.xyz);\n    float _5668 = 1.0 - smoothstep(0.5 * _611.fa_ct_b.x, _611.fa_ct_b.x, _5659);\n    if (_5668 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5674 = len;\n    float _5677 = fast::min(_5674, 0.89999997615814208984375 * dist);\n    len = _5677;\n    float _5683 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5659);\n    float _5688 = _5683 + (0.5 * _5677);\n    float3 _5694 = world + (gn * _5683);\n    float _5696 = fa_shadow_noise(_611, gl_FragCoord);\n    float occ = 0.0;\n    float _5757;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5711 = (float(k) + _5696) * 0.083333335816860198974609375;\n        float3 _5719 = _5694 + (l * (_5711 * len));\n        float4 _5725 = float4(_5719, 1.0);\n        float _5730 = dot(_611.fa_ct_vpw, _5725);\n        if (_5730 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5748 = float2(dot(_611.fa_ct_vpx, _5725), dot(_611.fa_ct_vpy, _5725)) / float2(_5730);\n        float _5752 = _5748.x * 0.5;\n        float _5753 = _5752 + 0.5;\n        if (_611.fa_ct_a.y > 0.5)\n        {\n            _5757 = (_5748.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5757 = 0.5 - (_5748.y * 0.5);\n        }\n        bool _5773 = _5753 < 0.0;\n        bool _5780;\n        if (!_5773)\n        {\n            _5780 = _5753 >= 1.0;\n        }\n        else\n        {\n            _5780 = _5773;\n        }\n        bool _5787;\n        if (!_5780)\n        {\n            _5787 = _5757 < 0.0;\n        }\n        else\n        {\n            _5787 = _5780;\n        }\n        bool _5794;\n        if (!_5787)\n        {\n            _5794 = _5757 >= 1.0;\n        }\n        else\n        {\n            _5794 = _5787;\n        }\n        if (_5794)\n        {\n            break;\n        }\n        float4 _5818 = fa_screen_tex.read(uint2(clamp(int2(float2(_5753, _5757) * _611.fa_ct_a.zw), int2(0), int2(_611.fa_ct_a.zw) - int2(1))), 0);\n        if (_5818.w < 0.5)\n        {\n            continue;\n        }\n        float _5836 = (dot(_611.fa_ct_fwd.xyz, _5719) + _611.fa_ct_fwd.w) - _5818.x;\n        if ((_5836 > _5683) && (_5836 < _5688))\n        {\n            occ = fast::max(occ, (1.0 - (_5711 * _5711)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5753, 0.5 - _5752), fast::min(_5757, 1.0 - _5757))));\n        }\n    }\n    return 1.0 - (occ * _5668);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _611, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2290, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6003 = fa_baked_keep(param, _611, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6003 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _611, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6029 = fa_light_sample_n(param_2, param_3, param_4, _611, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _9001 = _6029.color;\n    float _9002 = _6029.attenuation;\n    float _9003 = _6029.shadow;\n    bool _6033 = shadow_always || fa_light_is_area;\n    bool _6040;\n    if (!_6033)\n    {\n        _6040 = _2290.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _6040 = _6033;\n    }\n    bool _6049;\n    if (!_6040)\n    {\n        _6049 = dot(seen, _6029.direction) > 0.0;\n    }\n    else\n    {\n        _6049 = _6040;\n    }\n    bool _6058;\n    if (!_6049)\n    {\n        _6058 = dot(coat, _6029.direction) > 0.0;\n    }\n    else\n    {\n        _6058 = _6049;\n    }\n    bool _6065;\n    if (_6058)\n    {\n        _6065 = _6029.type == 0;\n    }\n    else\n    {\n        _6065 = _6058;\n    }\n    if (_6065 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6029.direction;\n        float _6076 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _611, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2290, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _9003 = _6076;\n        _9001 *= _6076;\n    }\n    else\n    {\n        bool _6091;\n        if (_6058)\n        {\n            _6091 = _6029.type != 0;\n        }\n        else\n        {\n            _6091 = _6058;\n        }\n        bool _6097;\n        if (_6091)\n        {\n            _6097 = _9002 > 0.0;\n        }\n        else\n        {\n            _6097 = _6091;\n        }\n        if (_6097)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _611);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6029.direction;\n            float _6116 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _611, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2290, fa_shadow_tex, fa_screen_tex);\n            _9003 = _6116;\n            _9001 *= _6116;\n        }\n    }\n    bool _6130;\n    if (_6058)\n    {\n        _6130 = _611.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _6130 = _6058;\n    }\n    bool _6136;\n    if (_6130)\n    {\n        _6136 = _9002 > 0.0;\n    }\n    else\n    {\n        _6136 = _6130;\n    }\n    if (_6136)\n    {\n        float _6143;\n        if (_6029.type == 0)\n        {\n            _6143 = 1000000000.0;\n        }\n        else\n        {\n            _6143 = _6029._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6029.direction;\n        float param_18 = _6143;\n        float _6161 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _611, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2290, fa_screen_tex);\n        _9003 *= _6161;\n        _9001 *= _6161;\n    }\n    float _6174 = _9002;\n    float _6175 = _6174 * _6003;\n    _9002 = _6175;\n    float3 _6179 = _9001;\n    float3 _6180 = _6179 * _6003;\n    _9001 = _6180;\n    return LightSample{ _6029.direction, _6180, _6175, _9003, _6029._distance, _6029.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l, constant fa_material& _6200)\n{\n    float _6194;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6194 = 1.0;\n    }\n    else\n    {\n        _6194 = _6200.dark;\n    }\n    return (s.albedo * l.color) * _6194;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2290)\n{\n    if (_2290.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2290.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4574 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4577;\n            if (_4574 == 0)\n            {\n                _4577 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4585;\n                if (_4574 == 1)\n                {\n                    _4585 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4593;\n                    if (_4574 == 2)\n                    {\n                        _4593 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4601;\n                        if (_4574 == 3)\n                        {\n                            _4601 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4601 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4574 == 4));\n                        }\n                        _4593 = _4601;\n                    }\n                    _4585 = _4593;\n                }\n                _4577 = _4585;\n            }\n            paint = mix(_4577, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4633 = int(_2290.fa_shadow_cfg.x + 0.5);\n    float _4643 = dot(world - _2290.fa_shadow_eye.xyz, _2290.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4646 = _4633 > 0;\n    bool _4655;\n    if (_4646)\n    {\n        int param = _4633 - 1;\n        _4655 = _4643 <= fa_shadow_split_at(param, _2290);\n    }\n    else\n    {\n        _4655 = _4646;\n    }\n    if (_4655)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4659 = _4633 > 1;\n        bool _4666;\n        if (_4659)\n        {\n            _4666 = _4643 > _2290.fa_shadow_split.x;\n        }\n        else\n        {\n            _4666 = _4659;\n        }\n        if (_4666)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4670 = _4633 > 2;\n        bool _4677;\n        if (_4670)\n        {\n            _4677 = _4643 > _2290.fa_shadow_split.y;\n        }\n        else\n        {\n            _4677 = _4670;\n        }\n        if (_4677)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4681 = _4633 > 3;\n        bool _4688;\n        if (_4681)\n        {\n            _4688 = _4643 > _2290.fa_shadow_split.z;\n        }\n        else\n        {\n            _4688 = _4681;\n        }\n        if (_4688)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6281 = int2(frag) & int2(3);\n    int _6284 = _6281.x;\n    int _6287 = _6281.y;\n    int _6288 = _6287 & 1;\n    int _6301 = _6287 >> 1;\n    return (float((4 * ((2 * ((_6284 & 1) ^ _6288)) + _6288)) + ((2 * ((_6284 >> 1) ^ _6301)) + _6301)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _611, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6324 = _611.fa_retro.z > 0.5;\n    if (_6324)\n    {\n        float3 param = c;\n        float3 _6329 = fa_linear_to_srgb(param);\n        c = _6329;\n    }\n    float _6334 = exp2(_611.fa_retro.x) - 1.0;\n    float _6339;\n    if (_611.fa_retro.y > 0.5)\n    {\n        float _6349;\n        if (gl_FragCoord.x >= _611.fa_stereo_px.x)\n        {\n            _6349 = _611.fa_stereo_px.x;\n        }\n        else\n        {\n            _6349 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6349, 0.0);\n        _6339 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6339 = 0.5;\n    }\n    c = floor((c * _6334) + float3(_6339)) / float3(_6334);\n    if (_6324)\n    {\n        float3 param_2 = c;\n        float3 _6379 = fa_srgb_to_linear(param_2);\n        c = _6379;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _611 [[buffer(1)]], constant fa_material& _6200 [[buffer(5)]], constant fa_shadows& _2290 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _8739 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _8739 = -_8739;\n    }\n    float2 param = in.fa_uv;\n    float2 _8206 = fa_retro_uv(param, _611, gl_FragCoord);\n    bool _8213 = _611.fa_stereo_px.x > 0.0;\n    bool _8221;\n    if (_8213)\n    {\n        _8221 = gl_FragCoord.x >= _611.fa_stereo_px.x;\n    }\n    else\n    {\n        _8221 = _8213;\n    }\n    float4 _8222;\n    if (_8221)\n    {\n        _8222 = _611.fa_camera_pos_r;\n    }\n    else\n    {\n        _8222 = _611.fa_camera_pos;\n    }\n    float3 _8234 = fast::normalize(_8222.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _611, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _8739, in.fa_world_tangent, _8206, in.fa_vertex_color, _8234, short(gl_FrontFacing) };\n    Surface _8242 = fa_standard_surface(param_2, _611, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _8770 = _8242.albedo;\n    float _8771 = _8242.alpha;\n    float3 _8772 = _8242.normal;\n    float _8773 = _8242.metallic;\n    float _8774 = _8242.roughness;\n    float _8775 = _8242.occlusion;\n    float3 _8776 = _8242.emission;\n    float _8777 = _8242.clearcoat;\n    float _8778 = _8242.clearcoat_roughness;\n    float3 _8779 = _8242.sheen_color;\n    float _8780 = _8242.sheen_roughness;\n    float _8781 = _8242.anisotropy;\n    float _8782 = _8242.anisotropy_rotation;\n    float _8783 = _8242.specular;\n    float _8784 = _8242.ior;\n    float3 _8785 = _8242.specular_color;\n    float _8786 = _8242.transmission;\n    float _8787 = _8242.thickness;\n    float3 _8788 = _8242.attenuation_color;\n    float _8789 = _8242.attenuation_distance;\n    float _8790 = _8242.hair;\n    float _8791 = _8242.hair_shift;\n    float _8792 = _8242.hair_secondary_shift;\n    float3 _8793 = _8242.hair_secondary_color;\n    float _8794 = _8242.hair_wrap;\n    float2 _8795 = _8242.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _8739, in.fa_world_tangent, _8206, in.fa_vertex_color, _8234, short(gl_FrontFacing) };\n    Surface param_4 = _8242;\n    surface(param_3, param_4);\n    _8770 = param_4.albedo;\n    _8771 = param_4.alpha;\n    _8772 = param_4.normal;\n    _8773 = param_4.metallic;\n    _8774 = param_4.roughness;\n    _8775 = param_4.occlusion;\n    _8776 = param_4.emission;\n    _8777 = param_4.clearcoat;\n    _8778 = param_4.clearcoat_roughness;\n    _8779 = param_4.sheen_color;\n    _8780 = param_4.sheen_roughness;\n    _8781 = param_4.anisotropy;\n    _8782 = param_4.anisotropy_rotation;\n    _8783 = param_4.specular;\n    _8784 = param_4.ior;\n    _8785 = param_4.specular_color;\n    _8786 = param_4.transmission;\n    _8787 = param_4.thickness;\n    _8788 = param_4.attenuation_color;\n    _8789 = param_4.attenuation_distance;\n    _8790 = param_4.hair;\n    _8791 = param_4.hair_shift;\n    _8792 = param_4.hair_secondary_shift;\n    _8793 = param_4.hair_secondary_color;\n    _8794 = param_4.hair_wrap;\n    _8795 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _8739;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _611, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _8770 = param_7;\n    _8772 = param_8;\n    if (_611.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _8770, _8771, _8772, _8773, _8774, _8775, _8776, _8777, _8778, _8779, _8780, _8781, _8782, _8783, _8784, _8785, _8786, _8787, _8788, _8789, _8790, _8791, _8792, _8793, _8794, _8795 };\n        float3 param_10 = _8739;\n        fa_apply_weather(param_9, param_10, fa_footprint, _611, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _8770 = param_9.albedo;\n        _8771 = param_9.alpha;\n        _8772 = param_9.normal;\n        _8773 = param_9.metallic;\n        _8774 = param_9.roughness;\n        _8775 = param_9.occlusion;\n        _8776 = param_9.emission;\n        _8777 = param_9.clearcoat;\n        _8778 = param_9.clearcoat_roughness;\n        _8779 = param_9.sheen_color;\n        _8780 = param_9.sheen_roughness;\n        _8781 = param_9.anisotropy;\n        _8782 = param_9.anisotropy_rotation;\n        _8783 = param_9.specular;\n        _8784 = param_9.ior;\n        _8785 = param_9.specular_color;\n        _8786 = param_9.transmission;\n        _8787 = param_9.thickness;\n        _8788 = param_9.attenuation_color;\n        _8789 = param_9.attenuation_distance;\n        _8790 = param_9.hair;\n        _8791 = param_9.hair_shift;\n        _8792 = param_9.hair_secondary_shift;\n        _8793 = param_9.hair_secondary_color;\n        _8794 = param_9.hair_wrap;\n        _8795 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_611.fa_emissive.w > 0.5)\n    {\n        result = _8770;\n    }\n    else\n    {\n        float3 _8293 = _8772;\n        float3 _8294 = fast::normalize(_8293);\n        _8772 = _8294;\n        float3 param_11 = _8294;\n        float3 lit = (fa_indirect_diffuse(param_11, _611, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _8770) * _8775;\n        int _8313 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8313; ln++)\n        {\n            int param_12 = ln;\n            int _8326 = fa_cl_light(param_12, _611, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_13 = _8326;\n            if (fa_baked_keep(param_13, _611, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_14 = _8326;\n            float3 param_15 = in.fa_world_pos;\n            float3 param_16 = _8739;\n            float3 param_17 = _8739;\n            float3 param_18 = _8739;\n            bool param_19 = true;\n            LightSample _8347 = fa_light_shadowed(param_14, param_15, param_16, param_17, param_18, param_19, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _611, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2290, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_20 = SurfaceInput{ in.fa_world_pos, _8739, in.fa_world_tangent, _8206, in.fa_vertex_color, _8234, short(gl_FrontFacing) };\n            Surface param_21 = Surface{ _8770, _8771, _8772, _8773, _8774, _8775, _8776, _8777, _8778, _8779, _8780, _8781, _8782, _8783, _8784, _8785, _8786, _8787, _8788, _8789, _8790, _8791, _8792, _8793, _8794, _8795 };\n            LightSample param_22 = _8347;\n            lit += light(param_20, param_21, param_22, _6200);\n        }\n        result = lit;\n    }\n    float3 _8362 = result;\n    float3 _8363 = _8362 + _8776;\n    result = _8363;\n    float3 param_23 = _8363;\n    float3 param_24 = in.fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24, fa_vsm_level, fa_vsm_fresh, _2290);\n    bool _8372 = _611.fa_fog.w > 0.0;\n    bool _8379;\n    if (!_8372)\n    {\n        _8379 = _611.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _8379 = _8372;\n    }\n    if (_8379)\n    {\n        bool _8395;\n        if (_8213)\n        {\n            _8395 = gl_FragCoord.x >= _611.fa_stereo_px.x;\n        }\n        else\n        {\n            _8395 = _8213;\n        }\n        float4 _8396;\n        if (_8395)\n        {\n            _8396 = _611.fa_camera_pos_r;\n        }\n        else\n        {\n            _8396 = _611.fa_camera_pos;\n        }\n        float3 _8406 = in.fa_world_pos - _8396.xyz;\n        float _8412 = dot(_8406, _611.fa_fog_c.xyz);\n        bool _8416 = _611.fa_fog_c.w > 0.5;\n        float _8417;\n        if (_8416)\n        {\n            _8417 = _8412;\n        }\n        else\n        {\n            _8417 = length(_8406);\n        }\n        float _8429 = _8417 - _611.fa_fog_b.x;\n        if (_8429 > 0.0)\n        {\n            float _8438 = _611.fa_fog.w * _8429;\n            float tau = _8438 * _8438;\n            if (_611.fa_fog_b.y > 0.0)\n            {\n                float _8454;\n                if (_8416)\n                {\n                    _8454 = in.fa_world_pos.y - (_611.fa_fog_c.y * _8412);\n                }\n                else\n                {\n                    bool _8474;\n                    if (_8213)\n                    {\n                        _8474 = gl_FragCoord.x >= _611.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8474 = _8213;\n                    }\n                    float4 _8475;\n                    if (_8474)\n                    {\n                        _8475 = _611.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8475 = _611.fa_camera_pos;\n                    }\n                    _8454 = _8475.y;\n                }\n                float _8494 = mix(_8454, in.fa_world_pos.y, fast::clamp(_611.fa_fog_b.x / _8417, 0.0, 1.0));\n                float _8498 = in.fa_world_pos.y - _8494;\n                float _8503 = _8494 - _611.fa_fog_b.z;\n                float _8508 = in.fa_world_pos.y - _611.fa_fog_b.z;\n                bool _8511 = _8503 <= 0.0;\n                bool _8512 = !_8511;\n                bool _8518;\n                if (_8512)\n                {\n                    _8518 = _611.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8518 = _8511;\n                }\n                float _8519;\n                if (_8518)\n                {\n                    _8519 = _611.fa_fog_b.y;\n                }\n                else\n                {\n                    _8519 = _611.fa_fog_b.y * exp(-fast::min(_611.fa_fog_b.w * _8503, 80.0));\n                }\n                bool _8546;\n                if (_8512)\n                {\n                    _8546 = _611.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8546 = _8511;\n                }\n                float _8547;\n                if (_8546)\n                {\n                    _8547 = _611.fa_fog_b.y * _8503;\n                }\n                else\n                {\n                    _8547 = (_611.fa_fog_b.y * (1.0 - exp(-fast::min(_611.fa_fog_b.w * _8503, 80.0)))) / _611.fa_fog_b.w;\n                }\n                bool _8572 = _8508 <= 0.0;\n                bool _8579;\n                if (!_8572)\n                {\n                    _8579 = _611.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8579 = _8572;\n                }\n                float _8580;\n                if (_8579)\n                {\n                    _8580 = _611.fa_fog_b.y * _8508;\n                }\n                else\n                {\n                    _8580 = (_611.fa_fog_b.y * (1.0 - exp(-fast::min(_611.fa_fog_b.w * _8508, 80.0)))) / _611.fa_fog_b.w;\n                }\n                float _8607;\n                if (abs(_8498) < 0.001000000047497451305389404296875)\n                {\n                    _8607 = _8519;\n                }\n                else\n                {\n                    _8607 = (_8580 - _8547) / _8498;\n                }\n                tau += (_8429 * fast::max(_8607, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_611.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_8417 - _611.fa_retro_b.x) / fast::max(_611.fa_retro_b.y - _611.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _611.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_611.fa_retro.x > 0.0)\n    {\n        float3 param_25 = result;\n        float3 _8677 = fa_retro_depth(param_25, _611, gl_FragCoord);\n        result = _8677;\n    }\n    out.fa_frag_color = float4(result, _8771);\n    return out;\n}\n\n",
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
            "inst_name": "_611",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2290",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6200",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_611",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2290",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6200",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_611",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2290",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6200",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_611",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2290",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6200",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1023 = base_t;\n    _1023.x = _258.x;\n    _1023.y = _258.y;\n    _1023.z = _258.z;\n    base_t = _1023;\n    float4 _274 = (_1023 * _199.fa_base_color) * i.vertex_color;\n    float3 _966 = i.world_normal;\n    float2 _989 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _989 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _1031 = _337;\n            _1031.x = _339.x;\n            _1031.y = _339.y;\n            m = _1031;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1031;\n            _966 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1034 = mrt;\n    _1034.x = _370.x;\n    _1034.y = _370.y;\n    _1034.z = _370.z;\n    mrt = _1034;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _971 = _199.fa_layers_a.x;\n    float _972 = _199.fa_layers_a.y;\n    float _975 = _199.fa_layers_a.z;\n    float _974 = _199.fa_layers_b.w;\n    float _977 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _971 *= _414.y;\n            _972 *= _414.z;\n            _974 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _975 *= mrt.x;\n            _977 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _966, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _971, _972, _199.fa_layers_b.xyz, _974, _975, _199.fa_layers_a.w, _977, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _989 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _837 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _837 = -_837;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    bool _624 = _199.fa_stereo_px.x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199.fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199.fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199.fa_camera_pos;\n    }\n    float3 _646 = fast::normalize(_633.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _837, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _837, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _661 = fast::normalize(param_3.normal);\n    float3 _676 = fast::normalize(float3(dot(in.fa_pre_r0, _661), dot(in.fa_pre_r1, _661), dot(in.fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / float2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _731 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
    }
  }
}
