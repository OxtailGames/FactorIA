{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "960053890b56f28079771aa7899e13dbaa378394e4a1287cc883eda2dca290db",
  "slang": "metal_macos",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_479, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5 * _484.x) + ((0.5 * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _616, thread float4& gl_FragCoord)\n{\n    float2 _6168;\n    if (_616.fa_retro_b.z > 0.5)\n    {\n        _6168 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6168 = uv;\n    }\n    return _6168;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1567 = _616.fa_cl_info.x < 0.0;\n    bool _1574;\n    if (!_1567)\n    {\n        _1574 = _616.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1574 = _1567;\n    }\n    bool _1582;\n    if (!_1574)\n    {\n        _1582 = _616.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1582 = _1574;\n    }\n    bool _1589;\n    if (!_1582)\n    {\n        _1589 = _616.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1589 = _1582;\n    }\n    bool _1596;\n    if (!_1589)\n    {\n        _1596 = _616.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1596 = _1589;\n    }\n    if (_1596)\n    {\n        return float4(0.0);\n    }\n    float4 _1606 = float4(world_pos, 1.0);\n    float _1612 = dot(_616.fa_cl_vpw, _1606);\n    if (!(_1612 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1634 = float2(dot(_616.fa_cl_vpx, _1606), dot(_616.fa_cl_vpy, _1606)) / float2(_1612);\n    int _1638 = int(_616.fa_cl_grid.x);\n    int _1642 = int(_616.fa_cl_grid.y);\n    int param = (int(_616.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_616.fa_cl_fwd.xyz, world_pos) + _616.fa_cl_fwd.w, _616.fa_cl_grid.w) / _616.fa_cl_grid.w) * _616.fa_cl_grid.z)), 0, int(_616.fa_cl_info.y) - 1) * _1642) + clamp(int(floor(((_1634.y * 0.5) + 0.5) * _616.fa_cl_grid.y)), 0, _1642 - 1)) * _1638)) + clamp(int(floor(((_1634.x * 0.5) + 0.5) * _616.fa_cl_grid.x)), 0, _1638 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1718 = fa_cluster_texel(param, _616, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1718.x), int(_1718.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _5914 = dot(_616.fa_ct_fwd.xyz, world_pos) + _616.fa_ct_fwd.w;\n    float _5917 = fwidth(_5914);\n    bool _5920 = _616.fa_ct_b.y > 0.5;\n    bool _5927;\n    if (!_5920)\n    {\n        _5927 = _616.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _5927 = _5920;\n    }\n    if (_5927)\n    {\n        fa_rt_slope = fast::min(1.5 * _5917, 0.100000001490116119384765625 * _5914);\n    }\n    fa_cl_ndir = int(_616.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5942 = fa_cluster_lookup(param, _616, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _5942.x;\n    fa_cl_local = _5942.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6152 = fa_linear_to_srgb(param);\n        c = _6152;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6160 = fa_srgb_to_linear(param_1);\n            c = _6160;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _424;\n    if (bool(i.front_facing))\n    {\n        _424 = i.world_normal;\n    }\n    else\n    {\n        _424 = -i.world_normal;\n    }\n    float3 _448 = fast::normalize(i.world_tangent.xyz - (_424 * dot(_424, i.world_tangent.xyz)));\n    float3 _475 = fast::normalize(((_448 * m.x) + ((cross(_424, _448) * i.world_tangent.w) * m.y)) + (_424 * m.z));\n    float3 _478;\n    if (bool(i.front_facing))\n    {\n        _478 = _475;\n    }\n    else\n    {\n        _478 = -_475;\n    }\n    return _478;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _616, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_616.fa_env_horizon.w));\n    float param = _616.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6314 = fa_tex_fix(param_2, param_3);\n    float4 _9213 = base_t;\n    _9213.x = _6314.x;\n    _9213.y = _6314.y;\n    _9213.z = _6314.z;\n    base_t = _9213;\n    float4 _6328 = (_9213 * _616.fa_base_color) * i.vertex_color;\n    float3 _8955 = i.world_normal;\n    float2 _8978 = float2(0.0);\n    if (_616.fa_maps.z > 0.5)\n    {\n        float param_4 = _616.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_616.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6363 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6363 * 2.0) - float3(1.0);\n        bool _6370 = _616.fa_layers_f.w > 0.5;\n        bool _6377;\n        if (_6370)\n        {\n            _6377 = _616.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _6377 = _6370;\n        }\n        if (_6377)\n        {\n            _8978 = m.xy;\n        }\n        else\n        {\n            float3 _6386 = m;\n            float2 _6388 = _6386.xy * _616.fa_maps.x;\n            float3 _9221 = _6386;\n            _9221.x = _6388.x;\n            _9221.y = _6388.y;\n            m = _9221;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9221;\n            _8955 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_616.fa_env_horizon.w));\n    float param_10 = _616.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6418 = fa_tex_fix(param_12, param_13);\n    float4 _9224 = mrt;\n    _9224.x = _6418.x;\n    _9224.y = _6418.y;\n    _9224.z = _6418.z;\n    mrt = _9224;\n    float4 _6448 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_616.fa_env_horizon.w));\n    float param_14 = _616.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _6448.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6459 = fa_tex_fix(param_16, param_17);\n    float param_18 = _616.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_616.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6491 = fa_tex_fix(param_20, param_21);\n    float _8960 = _616.fa_layers_a.x;\n    float _8961 = _616.fa_layers_a.y;\n    float _8964 = _616.fa_layers_a.z;\n    float _8963 = _616.fa_layers_b.w;\n    float _8966 = _616.fa_layers_c.x;\n    if (_616.fa_layers_c.z > 0.5)\n    {\n        if (mod(_616.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _8960 *= _6459.y;\n            _8961 *= _6459.z;\n            _8963 *= _6448.w;\n        }\n        if (_616.fa_layers_c.z > 1.5)\n        {\n            _8964 *= mrt.x;\n            _8966 *= mrt.w;\n        }\n    }\n    return Surface{ _6328.xyz, _6328.w, _8955, fast::clamp(_616.fa_pbr.x * _6418.z, 0.0, 1.0), fast::clamp(_616.fa_pbr.y * _6418.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_616.fa_maps.y * (_6459.x - 1.0)), _616.fa_emissive.xyz + (_616.fa_model_emissive.xyz * _6491), _8960, _8961, _616.fa_layers_b.xyz, _8963, _8964, _616.fa_layers_a.w, _8966, _616.fa_layers_c.y, _616.fa_layers_d.xyz, _616.fa_tr_a.x, _616.fa_tr_a.y, _616.fa_tr_b.xyz, _616.fa_tr_a.z, _616.fa_layers_e.x, _616.fa_layers_e.y, _616.fa_layers_e.z, _616.fa_layers_f.xyz, _616.fa_layers_e.w, _8978 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1798 = rect.zw - rect.xy;\n    float2 _1802 = _1798 * atlas;\n    float2 _1806 = ddx * _1802;\n    float2 _1810 = ddy * _1802;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1798)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1806, _1806), dot(_1810, _1810)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1843 = _616.fa_counts.y < 0.5;\n    bool _1850;\n    if (!_1843)\n    {\n        _1850 = _616.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1850 = _1843;\n    }\n    if (_1850)\n    {\n        return;\n    }\n    float3 _1856 = dfdx(world_pos);\n    float3 _1859 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1863 = fa_cluster_texel(param, _616, fa_light_tex, fa_shadow_smp);\n    int _1867 = int(_1863.w);\n    if (_1867 < 1)\n    {\n        return;\n    }\n    int _1877 = int(_616.fa_counts.y + 0.5);\n    int param_1 = _1877;\n    float4 _1881 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1884 = _1881.yz;\n    int _1888 = int(_1881.w);\n    int param_2 = _1877 + 1;\n    float4 _1893 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1894 = _1893.x;\n    int _1900 = int(_616.fa_counts.w + 0.5) - 1;\n    int _1904 = int(_1863.z);\n    float3 _2169;\n    for (int k = 0; k < _1867; k++)\n    {\n        int _1917 = _1904 + k;\n        int param_3 = _1888 + (_1917 >> 2);\n        int _1934 = (_1877 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_1917 & 3]) * 7);\n        int param_4 = _1934 + 6;\n        float4 _1939 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_1939.w + 0.5) >> _1900) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1934;\n        float4 _1954 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _1934 + 1;\n        float4 _1959 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _1934 + 2;\n        float4 _1964 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _1967 = _1954.xyz;\n        float _1972 = dot(_1967, world_pos) + _1954.w;\n        float3 _1974 = _1959.xyz;\n        float _1979 = dot(_1974, world_pos) + _1959.w;\n        float3 _1981 = _1964.xyz;\n        float _1986 = dot(_1981, world_pos) + _1964.w;\n        bool _1991 = abs(_1972) > 0.5;\n        bool _1999;\n        if (!_1991)\n        {\n            _1999 = abs(_1979) > 0.5;\n        }\n        else\n        {\n            _1999 = _1991;\n        }\n        bool _2007;\n        if (!_1999)\n        {\n            _2007 = abs(_1986) > 0.5;\n        }\n        else\n        {\n            _2007 = _1999;\n        }\n        if (_2007)\n        {\n            continue;\n        }\n        float _2022 = fast::clamp(dot(geo_normal, fast::normalize(_1981)) * _1939.z, 0.0, 1.0);\n        if (_2022 <= 0.0)\n        {\n            continue;\n        }\n        float _2042 = (fast::clamp((0.5 - abs(_1986)) * 10.0, 0.0, 1.0) * _2022) * _1939.x;\n        float2 _2050 = float2(_1972 + 0.5, 0.5 - _1979);\n        float2 _2060 = float2(dot(_1967, _1856), dot(_1974, _1856));\n        float2 _2070 = float2(dot(_1967, _1859), dot(_1974, _1859));\n        int param_8 = _1934 + 5;\n        float4 _2075 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _1934 + 3;\n        float4 _2080 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _1934 + 4;\n        float4 _2085 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2075.xyz;\n        bool _2095 = _2080.z > _2080.x;\n        if (_2095)\n        {\n            float4 param_11 = _2080;\n            float2 param_12 = _2050;\n            float2 param_13 = _1884;\n            float2 param_14 = _2060;\n            float2 param_15 = _2070;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1894 > 0.5) && (_1894 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2121 = fa_dc_to_linear(param_16);\n                float4 _9056 = tx;\n                _9056.x = _2121.x;\n                _9056.y = _2121.y;\n                _9056.z = _2121.z;\n                tx = _9056;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2042 * tex_a) * _2075.w, 0.0, 1.0)));\n        if (_2085.z > _2085.x)\n        {\n            float4 param_17 = _2085;\n            float2 param_18 = _2050;\n            float2 param_19 = _1884;\n            float2 param_20 = _2060;\n            float2 param_21 = _2070;\n            float4 _2165 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1894 > 1.5)\n            {\n                float3 param_22 = _2165.xyz;\n                float3 _2175 = fa_dc_to_srgb(param_22);\n                _2169 = _2175;\n            }\n            else\n            {\n                _2169 = _2165.xyz;\n            }\n            float3 _2184 = (_2169 * 2.0) - float3(1.0);\n            float2 _2189 = _2184.xy * _1939.y;\n            float3 _2211 = (fast::normalize(_1967) * _2189.x) + (fast::normalize(_1974) * _2189.y);\n            float3 _2214 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2214, fast::normalize((_2214 * fast::max(_2184.z, 0.0500000007450580596923828125)) + (_2211 - (_2214 * dot(_2214, _2211)))), float3(fast::clamp(_2042 * (_2095 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _6826 = ix < org.x;\n    bool _6835;\n    if (!_6826)\n    {\n        _6835 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6835 = _6826;\n    }\n    bool _6843;\n    if (!_6835)\n    {\n        _6843 = iz < org.y;\n    }\n    else\n    {\n        _6843 = _6835;\n    }\n    bool _6852;\n    if (!_6843)\n    {\n        _6852 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6852 = _6843;\n    }\n    if (_6852)\n    {\n        return 0.0;\n    }\n    int _6862 = ((ix & 31) * 32) + (iz & 31);\n    int _6867 = base + (_6862 >> 2);\n    float4 _6878 = fa_light_tex.read(uint2(int2(_6867 & 1023, _6867 >> 10)), 0);\n    int _6881 = _6862 & 3;\n    float _6885;\n    if (_6881 == 0)\n    {\n        _6885 = _6878.x;\n    }\n    else\n    {\n        float _6893;\n        if (_6881 == 1)\n        {\n            _6893 = _6878.y;\n        }\n        else\n        {\n            float _6901;\n            if (_6881 == 2)\n            {\n                _6901 = _6878.z;\n            }\n            else\n            {\n                _6901 = _6878.w;\n            }\n            _6893 = _6901;\n        }\n        _6885 = _6893;\n    }\n    return float(y < (_6885 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_616.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _6931 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _6936 = _6931.xz - float2(0.5);\n    float2 _6939 = floor(_6936);\n    float2 _6943 = _6936 - _6939;\n    int _6947 = int(_6939.x);\n    int _6951 = int(_6939.y);\n    int _6955 = int(_616.fa_weather3.x);\n    int2 _6963 = int2(int(_616.fa_weather3.y), int(_616.fa_weather3.z));\n    int param = _6947;\n    int param_1 = _6951;\n    float _6971 = _6931.y;\n    float param_2 = _6971;\n    int param_3 = _6955;\n    int2 param_4 = _6963;\n    int _6979 = _6947 + 1;\n    int param_5 = _6979;\n    int param_6 = _6951;\n    float param_7 = _6971;\n    int param_8 = _6955;\n    int2 param_9 = _6963;\n    int _6993 = _6951 + 1;\n    int param_10 = _6947;\n    int param_11 = _6993;\n    float param_12 = _6971;\n    int param_13 = _6955;\n    int2 param_14 = _6963;\n    int param_15 = _6979;\n    int param_16 = _6993;\n    float param_17 = _6971;\n    int param_18 = _6955;\n    int2 param_19 = _6963;\n    float _7023 = _6943.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _7023), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _7023), _6943.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _616)\n{\n    return _616.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _6613 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _6623 = _6613 + float3(dot(_6613, _6613.yzx + float3(33.3300018310546875)));\n    return fract((_6623.x + _6623.y) * _6623.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _6637 = floor(p);\n    float2 _6640 = fract(p);\n    float2 _6648 = (_6640 * _6640) * (float2(3.0) - (_6640 * 2.0));\n    float2 _6653 = mod(_6637, float2(period));\n    float2 _6660 = mod(_6637 + float2(1.0), float2(period));\n    float2 param = _6653;\n    float2 param_1 = float2(_6660.x, _6653.y);\n    float _6672 = _6648.x;\n    float2 param_2 = float2(_6653.x, _6660.y);\n    float2 param_3 = _6660;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _6672), mix(fa_hash21(param_2), fa_hash21(param_3), _6672), _6648.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _616)\n{\n    float _6715 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_6715 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _6723 = xz * 3.0;\n    float2 _6729 = mod(floor(_6723), float2(3840.0));\n    float2 param = _6729 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _6747 = fract(_6723) - float2(0.5);\n    float2 param_1 = _6729 + float2(3.0);\n    float2 param_2 = _6729 + float2(29.0);\n    float2 _6765 = _6747 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _6729 + float2(17.0);\n    float _6777 = fract((_616.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _6780 = length(_6765);\n    float _6785 = _6780 - (_6777 * 0.3499999940395355224609375);\n    return (_6765 / float2(fast::max(_6780, 9.9999997473787516355514526367188e-05))) * ((sin(_6785 * 70.0) * (((1.0 - _6777) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_6785)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_6747.x), abs(_6747.y))))) * _6715);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _7039 = fast::clamp(_616.fa_weather.x, 0.0, 1.0);\n    float wet = _7039;\n    float _7043 = fast::clamp(_616.fa_weather.y, 0.0, 1.0);\n    float snow = _7043;\n    float _7047 = fast::clamp(_616.fa_weather.w, 0.0, 1.0);\n    float pud = _7047;\n    if (((_7039 <= 0.0) && (_7043 <= 0.0)) && (_7047 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7065 = 1.0 - fa_shelter(param, _616, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _7067 = wet;\n    float _7068 = _7067 * _7065;\n    wet = _7068;\n    float _7070 = snow;\n    float _7071 = _7070 * _7065;\n    snow = _7071;\n    float _7073 = pud;\n    float _7074 = _7073 * _7065;\n    pud = _7074;\n    if (((_7068 <= 0.0) && (_7071 <= 0.0)) && (_7074 <= 0.0))\n    {\n        return;\n    }\n    float3 _7089 = s.normal;\n    float _7093 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_7089).y);\n    float _7096 = s.metallic;\n    float _7098 = 1.0 - fast::clamp(_7096, 0.0, 1.0);\n    float _7102 = 1.0 - _7093;\n    float _7103 = wet * _7102;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _7103) * _7098));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _7103);\n    float _7126 = (0.300000011920928955078125 * _7103) * _7098;\n    if (_7126 > s.clearcoat)\n    {\n        s.clearcoat = _7126;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _7139;\n    if (pud > 0.0)\n    {\n        _7139 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _7139 = 0.0;\n    }\n    if (_7139 > 0.0)\n    {\n        float2 _7157 = fa_world_pos.xz + fa_weather_origin(_616);\n        float2 param_1 = _7157 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_7157 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _7191 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _7139) * _7102;\n        if (_7191 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_7191));\n            float _7206 = fast::clamp(_616.fa_weather2.x, 0.0, 1.0);\n            if (_7206 > 0.0)\n            {\n                float2 param_5 = _7157;\n                float param_6 = _7206;\n                float param_7 = fa_footprint;\n                float2 _7218 = fa_ripples(param_5, param_6, param_7, _616);\n                n += (float3(_7218.x, 0.0, _7218.y) * _7191);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _7191));\n            s.metallic *= (1.0 - _7191);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _7191);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _7191);\n            s.clearcoat = fast::max(s.clearcoat, _7191);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_616.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_7093 * 0.949999988079071044921875));\n    s.metallic *= _7102;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _7093);\n    s.clearcoat *= _7102;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _616, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_616.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5355 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5355;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _616)\n{\n    return 1.0 + (3.0 * fast::clamp(_616.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _616, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5471 = (1.0 - _616.fa_rpa_tile.w) - _616.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5476 = _616.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5471 > 0.0005000000237487256526947021484375)\n    {\n        if (_5476)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _616.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _616, fa_env_smp, fa_probe_atlas) * _5471;\n            }\n        }\n        else\n        {\n            amb = _616.fa_ambient.xyz * _5471;\n        }\n    }\n    bool _5527 = _616.fa_rpa_tile.w > 0.0;\n    if (_5527)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _616.fa_rpa_tile.xy;\n            float param_4 = _616.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _616, fa_env_smp, fa_probe_atlas) * _616.fa_rpa_tile.w);\n        }\n    }\n    bool _5558 = _616.fa_rpb_tile.w > 0.0;\n    if (_5558)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _616.fa_rpb_tile.xy;\n            float param_7 = _616.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _616, fa_env_smp, fa_probe_atlas) * _616.fa_rpb_tile.w);\n        }\n    }\n    if ((_5476 || _5527) || _5558)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_616);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5375 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5378 = _5375.x;\n    float _5380 = _5375.z;\n    float2 e = float2(_5378, _5380);\n    if (_5375.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5380)) * ((_5378 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5378)) * ((_5380 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _7307 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _7312 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _7317 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _7322 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _7325 = _7322.z < 0.5;\n    bool _7333;\n    if (!_7325)\n    {\n        _7333 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _7333 = _7325;\n    }\n    if (_7333)\n    {\n        return float3(0.0);\n    }\n    float _7340 = fast::max(_7307.w, 9.9999997473787516355514526367188e-05);\n    float3 _7343 = _7312.xyz;\n    float3 _7347 = _7307.xyz;\n    float3 _7351 = (fa_world_pos - _7347) / float3(_7340);\n    float3 _7360 = fast::min(_7351 + float3(0.5), (_7343 - float3(0.5)) - _7351);\n    float _7369 = fast::min(_7360.x, fast::min(_7360.y, _7360.z));\n    if (!(_7369 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _7384 = _7343 - float3(1.0);\n    float3 _7385 = fast::clamp(_7351, float3(0.0), _7384);\n    float3 _7393 = fast::min(floor(_7385), fast::max(_7343 - float3(2.0), float3(0.0)));\n    float3 _7397 = _7385 - _7393;\n    float3 _7409 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _7340));\n    int _7414 = int(_7317.y + 0.5);\n    float _7419 = 0.3257350027561187744140625 * n.y;\n    float _7423 = 0.3257350027561187744140625 * n.z;\n    float _7427 = 0.3257350027561187744140625 * n.x;\n    float _7434 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _7441 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _7450 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _7457 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _7470 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _7477 = 8 + int(_7322.w);\n    float _7504;\n    float _7517;\n    float _7531;\n    for (int k = 0; k < _7477; k++)\n    {\n        float _7490 = float(k & 1);\n        float _7494 = float((k >> 1) & 1);\n        float _7498 = float((k >> 2) & 1);\n        if (_7490 > 0.5)\n        {\n            _7504 = _7397.x;\n        }\n        else\n        {\n            _7504 = 1.0 - _7397.x;\n        }\n        if (_7494 > 0.5)\n        {\n            _7517 = _7397.y;\n        }\n        else\n        {\n            _7517 = 1.0 - _7397.y;\n        }\n        if (_7498 > 0.5)\n        {\n            _7531 = _7397.z;\n        }\n        else\n        {\n            _7531 = 1.0 - _7397.z;\n        }\n        float _7541 = (_7504 * _7517) * _7531;\n        if (!(_7541 > 0.0))\n        {\n            continue;\n        }\n        float3 _7554 = fast::min(_7393 + float3(_7490, _7494, _7498), _7384);\n        int _7574 = int(((_7317.x + _7554.x) + (_7312.x * (_7554.y + (_7312.y * _7554.z)))) + 0.5);\n        float2 _7588 = float2(float(_7574 % _7414) * 10.0, 1024.0 + (float(_7574 / _7414) * 11.0));\n        float2 param_4 = _7588 + float2(9.5, 10.5);\n        float4 _7596 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _7599 = _7596.y < 0.5;\n        bool _7608;\n        if (!_7599)\n        {\n            _7608 = _7596.x > _7322.y;\n        }\n        else\n        {\n            _7608 = _7599;\n        }\n        if (_7608)\n        {\n            continue;\n        }\n        float3 _7620 = _7409 - (_7347 + (_7554 * _7340));\n        float _7623 = length(_7620);\n        float3 _7629 = _7620 / float3(fast::max(_7623, 9.9999997473787516355514526367188e-05));\n        float _7639 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_7629, n) + 1.0) * 0.5);\n        float w = _7541 * (_7639 * _7639);\n        float3 param_5 = _7629;\n        float2 param_6 = (_7588 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _7659 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _7666 = _7623 / fast::max(_7317.z, 9.9999997473787516355514526367188e-05);\n        float _7669 = _7659.x;\n        if (_7666 > _7669)\n        {\n            float _7682 = fast::max(_7659.y - (_7669 * _7669), 0.0);\n            float _7687 = _7666 - _7669;\n            float _7696 = _7682 / fast::max(_7682 + (_7687 * _7687), 9.9999999600419720025001879548654e-13);\n            w *= ((_7696 * _7696) * _7696);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _7588 + float2(0.5, 10.5);\n        float2 param_8 = _7588 + float2(1.5, 10.5);\n        float2 param_9 = _7588 + float2(2.5, 10.5);\n        float2 param_10 = _7588 + float2(3.5, 10.5);\n        float2 param_11 = _7588 + float2(4.5, 10.5);\n        float2 param_12 = _7588 + float2(5.5, 10.5);\n        float2 param_13 = _7588 + float2(6.5, 10.5);\n        float2 param_14 = _7588 + float2(7.5, 10.5);\n        float2 param_15 = _7588 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _7419)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _7423)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _7427)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _7434)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _7441)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _7450)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _7457)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _7470)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_7369 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _7823;\n    if (_616.fa_gi.z > 0.5)\n    {\n        _7823 = _7322.x;\n    }\n    else\n    {\n        _7823 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_7317.w * _7823);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float& left, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    left = 1.0;\n    float3 acc = float3(0.0);\n    bool _7844 = _616.fa_stereo_px.x > 0.0;\n    bool _7852;\n    if (_7844)\n    {\n        _7852 = gl_FragCoord.x >= _616.fa_stereo_px.x;\n    }\n    else\n    {\n        _7852 = _7844;\n    }\n    float4 _7853;\n    if (_7852)\n    {\n        _7853 = _616.fa_camera_pos_r;\n    }\n    else\n    {\n        _7853 = _616.fa_camera_pos;\n    }\n    float3 _7865 = fast::normalize(_7853.xyz - fa_world_pos);\n    int _7870 = int(_616.fa_gi.x + 0.5);\n    int _7875 = int(_616.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _7875) && (k < 8); k++)\n    {\n        int param = _7870 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7865;\n        float3 _7900 = fa_gi_grid(param, param_1, param_2, param_3, _616, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _7905 = param_3 * left;\n        acc += (_7900 * _7905);\n        left -= _7905;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = float3(0.0);\n    float left = 1.0;\n    if (_616.fa_gi.y > 0.5)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _7934 = fa_gi_light(param, param_1, _616, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_1;\n        gi = _7934;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2, _616, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_616.fa_gi_px.x > 0.5)\n    {\n        float4 _7976 = float4(fa_world_pos, 1.0);\n        float2 _7995 = float2(dot(_616.fa_ct_vpx, _7976), dot(_616.fa_ct_vpy, _7976)) / float2(fast::max(dot(_616.fa_ct_vpw, _7976), 9.9999997473787516355514526367188e-05));\n        float _8004;\n        if (_616.fa_ct_a.y > 0.5)\n        {\n            _8004 = (_7995.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8004 = 0.5 - (_7995.y * 0.5);\n        }\n        return fa_lightmap.read(uint2(clamp(int2(float2((_7995.x * 0.5) + 0.5, _8004) * _616.fa_ct_a.zw), int2(0), int2(_616.fa_ct_a.zw) - int2(1))), 0).xyz;\n    }\n    if (_616.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _616.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return mix(fa_ambient_light(param, _616, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_616.fa_probe_sh[0].w, 0.0, 1.0)));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, _616, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 ambient(thread const SurfaceInput& i, thread const Surface& s, thread const float3& ambientColor)\n{\n    return float3(0.0, ambientColor.y, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_616.fa_cl_info.x) + int(_616.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _616, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _616)\n{\n    return li * ((_616.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_light_baked(thread const int& li, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _616) + 3;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w > 0.5;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _5885;\n    if (fa_lm.z > 0.5)\n    {\n        _5885 = 0.0;\n    }\n    else\n    {\n        _5885 = 1.0 - fast::clamp(_616.fa_probe_sh[0].w, 0.0, 1.0);\n    }\n    bool _5895 = _5885 < 1.0;\n    bool _5901;\n    if (_5895)\n    {\n        int param = li;\n        _5901 = fa_light_baked(param, _616, fa_light_tex, fa_shadow_smp);\n    }\n    else\n    {\n        _5901 = _5895;\n    }\n    return _5901 ? _5885 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _616) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _794 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _807 = (c - (ru * hx)) - p;\n        float3 _813 = ru * (2.0 * hx);\n        float _819 = fast::max(dot(_813, _813), 9.9999999392252902907785028219223e-09);\n        float _823 = dot(_807, _813);\n        float t = fast::clamp((-_823) / _819, 0.0, 1.0);\n        if (_794)\n        {\n            float _838 = dot(r, _813);\n            float _844 = _819 - (_838 * _838);\n            if (abs(_844) > (9.9999997473787516355514526367188e-06 * _819))\n            {\n                t = fast::clamp(((dot(r, _807) * _838) - _823) / _844, 0.0, 1.0);\n            }\n        }\n        return (p + _807) + (_813 * t);\n    }\n    float3 q = p;\n    float _876 = dot(r, axis);\n    bool _884;\n    if (_794)\n    {\n        _884 = abs(_876) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _884 = _794;\n    }\n    if (_884)\n    {\n        float _894 = dot(c - p, axis) / _876;\n        if (_894 > 0.0)\n        {\n            q = p + (r * _894);\n        }\n    }\n    float3 _907 = q - c;\n    float2 xy = float2(dot(_907, ru), dot(_907, uu));\n    if (shape > 0.5)\n    {\n        float _922 = length(xy);\n        if (_922 > hx)\n        {\n            xy *= (hx / _922);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _714 = dot(d, right);\n    float _718 = dot(d, up);\n    float _729;\n    if (((_714 * _714) + (_718 * _718)) > 1.0000000133514319600180897396058e-10)\n    {\n        _729 = precise::atan2(_718, _714) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _729 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_729 - floor(_729)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _490 = abs(d);\n    float _492 = _490.x;\n    float _494 = _490.y;\n    bool _495 = _492 >= _494;\n    bool _503;\n    if (_495)\n    {\n        _503 = _492 >= _490.z;\n    }\n    else\n    {\n        _503 = _495;\n    }\n    int _504;\n    if (_503)\n    {\n        _504 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _518;\n        if (_494 >= _490.z)\n        {\n            _518 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _518 = (d.z > 0.0) ? 4 : 5;\n        }\n        _504 = _518;\n    }\n    return _504;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _960 = fa_light_base(param, _616);\n    bool _964 = _616.fa_ambient.w > 4.5;\n    int param_1 = _960;\n    float4 _968 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _960 + 1;\n    float4 _973 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _976 = _973.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _988 = _964 && (_976 > 2.5);\n    fa_light_is_area = _988;\n    bool _990 = _976 < 0.5;\n    float3 l;\n    if (_990)\n    {\n        l = fast::normalize(_968.xyz);\n        if (_964)\n        {\n            int param_3 = _960 + 6;\n            float4 _1004 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1004.z > 0.5)\n            {\n                int param_4 = _960 + 4;\n                float4 _1014 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _960 + 5;\n                float4 _1019 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1004.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1014.xyz) * _1014.w, (-dot(world_pos, _1019.xyz)) * _1019.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1049 = _968.xyz;\n        float3 _1051 = _1049 - world_pos;\n        float3 to_light = _1051;\n        float _1054 = length(_1051);\n        float reach = _1054;\n        bool front = true;\n        if (_988)\n        {\n            int param_8 = _960 + 7;\n            reach = fast::max(_1054 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _960 + 4;\n            float4 _1078 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _960 + 5;\n            float4 _1083 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _960 + 6;\n            float4 _1088 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1089 = _1088.w;\n            int param_12 = _960 + 2;\n            float3 _1096 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1098 = _1089 > 1.5;\n            bool _1106;\n            if (!_1098)\n            {\n                _1106 = dot(_1096, to_light) < 0.0;\n            }\n            else\n            {\n                _1106 = _1098;\n            }\n            front = _1106;\n            float3 r = float3(0.0);\n            bool _1113 = _616.fa_stereo_px.x > 0.0;\n            bool _1124;\n            if (_1113)\n            {\n                _1124 = gl_FragCoord.x >= _616.fa_stereo_px.x;\n            }\n            else\n            {\n                _1124 = _1113;\n            }\n            float4 _1125;\n            if (_1124)\n            {\n                _1125 = _616.fa_camera_pos_r;\n            }\n            else\n            {\n                _1125 = _616.fa_camera_pos;\n            }\n            float3 _1138 = _1125.xyz - world_pos;\n            bool _1142 = dot(n, n) > 0.5;\n            bool _1150;\n            if (_1142)\n            {\n                _1150 = dot(_1138, _1138) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1150 = _1142;\n            }\n            if (_1150)\n            {\n                r = reflect(-fast::normalize(_1138), fast::normalize(n));\n            }\n            float3 param_13 = _1049;\n            float3 param_14 = _1096;\n            float3 param_15 = _1078.xyz;\n            float3 param_16 = _1083.xyz;\n            float param_17 = _1078.w;\n            float param_18 = _1083.w;\n            float param_19 = _1089;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1186 = length(to_light);\n        dist = _1186;\n        l = to_light / float3(fast::max(_1186, 9.9999997473787516355514526367188e-05));\n        float _1200 = reach / fast::max(_968.w, 0.001000000047497451305389404296875);\n        float _1206 = fast::clamp(1.0 - (_1200 * _1200), 0.0, 1.0);\n        float _1208;\n        if (front)\n        {\n            _1208 = _1206 * _1206;\n        }\n        else\n        {\n            _1208 = 0.0;\n        }\n        atten = _1208;\n        bool _1219 = _976 < 2.5;\n        if ((_976 > 1.5) && _1219)\n        {\n            int param_22 = _960 + 2;\n            float4 _1227 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1237 = _1227.w;\n            int param_23 = _960 + 3;\n            float4 _1242 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1243 = _1242.x;\n            float cos_inner = _1243;\n            if (_1243 > 1.5)\n            {\n                cos_inner = mix(_1237, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1237, cos_inner, dot(-l, fast::normalize(_1227.xyz)));\n        }\n        if (_964 && (_976 < 1.5))\n        {\n            int param_24 = _960 + 6;\n            float4 _1267 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1267.z > 0.5)\n            {\n                float3 _1275 = -to_light;\n                int param_25 = _960 + 4;\n                int param_26 = _960 + 5;\n                float3 _1289 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1293 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1302 = float3(dot(_1275, _1289), dot(_1275, _1293), dot(_1275, cross(_1289, _1293)));\n                float3 param_27 = _1302;\n                int _1306 = fa_cube_face(param_27);\n                int param_28 = _1306;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1333 = float2(dot(_1302, cross(param_29, param_30)), dot(_1302, param_30)) / float2(fast::max(dot(_1302, param_29), 9.9999997473787516355514526367188e-05));\n                int _1337 = _1306 / 3;\n                float2 param_31 = _1267.xy + (float2(float(_1306 - (_1337 * 3)), float(_1337)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1333.x), 0.5 - (0.5 * _1333.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _960 + 7;\n            float4 _1367 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1367.z > 0.5)\n            {\n                int param_34 = _960 + 2;\n                int param_35 = _960 + 4;\n                int param_36 = _960 + 5;\n                float2 param_37 = _1367.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_964 && _1219)\n            {\n                int param_42 = _960 + 6;\n                float4 _1414 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _960 + 7;\n                float4 _1419 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1422 = _1414.z > 0.5;\n                bool _1429;\n                if (!_1422)\n                {\n                    _1429 = _1419.z > 0.5;\n                }\n                else\n                {\n                    _1429 = _1422;\n                }\n                if (_1429)\n                {\n                    int param_44 = _960 + 2;\n                    float4 _1436 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1440 = fast::normalize(_1436.xyz);\n                    int param_45 = _960 + 4;\n                    float4 _1445 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _960 + 5;\n                    float4 _1450 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1422)\n                    {\n                        float3 _1458 = -to_light;\n                        float _1465 = _1436.w;\n                        float _1481 = 0.5 / fast::max(dot(_1458, _1440) * (sqrt(fast::max(1.0 - (_1465 * _1465), 0.0)) / fast::max(_1465, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1414.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1458, _1445.xyz) * _1481), 0.5 - (dot(_1458, _1450.xyz) * _1481));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1419.z > 0.5)\n                    {\n                        float2 param_49 = _1419.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1440;\n                        float3 param_52 = _1445.xyz;\n                        float3 param_53 = _1450.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _8909 = _973.xyz * atten;\n    if (_964)\n    {\n        _8909 *= fa_light_tint;\n    }\n    int _1549;\n    if (_990)\n    {\n        _1549 = 0;\n    }\n    else\n    {\n        _1549 = ((_976 > 1.5) && (_976 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _8909, atten, 1.0, dist, _1549 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    float4 _4898 = fa_screen_tex.read(uint2(clamp(p, int2(0), size - int2(1))), 0);\n    bool _4901 = _4898.w > 0.5;\n    bool _4911;\n    if (_4901)\n    {\n        _4911 = abs(d - _4898.x) <= tol;\n    }\n    else\n    {\n        _4911 = _4901;\n    }\n    if (_4911)\n    {\n        best = fast::min(best, mod(floor(_4898.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2305)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3134 = int(face.y + 0.5);\n    int _3145 = 32 >> _3134;\n    int _3148 = 32 >> ((want < _3134) ? _3134 : want);\n    int n = _3148;\n    float2 _3160 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3172 = int2(fast::clamp(floor(_3160 * float(_3148)), float2(0.0), float2(float(_3148 - 1))));\n    int2 page = _3172;\n    int _3190 = (((((_3145 * _3145) - (_3148 * _3148)) * 4) / 3) + (_3172.y * _3148)) + _3172.x;\n    int param = int(face.x + 0.5) + (_3190 >> 2);\n    float4 _3200 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3203 = _3190 & 3;\n    float _3207;\n    if (_3203 == 0)\n    {\n        _3207 = _3200.x;\n    }\n    else\n    {\n        float _3215;\n        if (_3203 == 1)\n        {\n            _3215 = _3200.y;\n        }\n        else\n        {\n            float _3223;\n            if (_3203 == 2)\n            {\n                _3223 = _3200.z;\n            }\n            else\n            {\n                _3223 = _3200.w;\n            }\n            _3215 = _3223;\n        }\n        _3207 = _3215;\n    }\n    if (_3207 < 0.5)\n    {\n        return -1;\n    }\n    int _3242 = int(_3207 + 0.5);\n    int _3246 = (_3242 >> 14) & 15;\n    int _3248 = 32 >> _3246;\n    n = _3248;\n    float _3251 = float(_3248);\n    page = int2(fast::clamp(floor(_3160 * _3251), float2(0.0), float2(float(_3248 - 1))));\n    int _3263 = (_3242 & 16383) - 1;\n    int _3268 = int(_2305.fa_vsm_az.w + 0.5);\n    float _3279 = ((2.0 * face.z) * q.z) / (_3251 * 128.0);\n    float _3284;\n    if (biases.y > 0.0)\n    {\n        _3284 = biases.y;\n    }\n    else\n    {\n        _3284 = 1.5 * _3279;\n    }\n    float3 _3298 = q + (dq * _3284);\n    float _3306 = _3298.z;\n    int _3326 = _3263 / _3268;\n    float2 _3336 = float2(float(_3263 - (_3326 * _3268)), float(_3326)) * 136.0;\n    uv = ((_3336 + float2(4.0)) + fast::clamp(((((_3298.xy / float2((2.0 * face.z) * fast::max(_3306, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2305.fa_vsm_atlas.xy;\n    rect = float4((_3336 + float2(0.5)) / _2305.fa_vsm_atlas.xy, (_3336 + float2(135.5)) / _2305.fa_vsm_atlas.xy);\n    float _3366;\n    if (biases.x > 0.0)\n    {\n        _3366 = biases.x;\n    }\n    else\n    {\n        _3366 = 1.5 * _3279;\n    }\n    z = float4(_3306 - (_3366 * (1.0 + (0.5 * biases.z))), _3279, (_3279 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3242 >> 18);\n    return _3246;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2352 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2356;\n    if (conv.x < 0.5)\n    {\n        _2356 = _2352;\n    }\n    else\n    {\n        _2356 = (conv.y * conv.z) / (conv.z - (_2352 * (conv.z - conv.y)));\n    }\n    return _2356;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _616, thread float4& gl_FragCoord)\n{\n    float _2254;\n    if (gl_FragCoord.x >= _616.fa_stereo_px.x)\n    {\n        _2254 = _616.fa_stereo_px.x;\n    }\n    else\n    {\n        _2254 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2254, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _616, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2305, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2402 = fa_shadow_noise(_616, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2408 = float2(cos(_2402), sin(_2402));\n    float2 dir = _2408;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2417;\n        if (k < 0.0)\n        {\n            _2417 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2417 = k;\n        }\n        float _2440 = fast::clamp((_2417 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2458 = sqrt((float(i) + 0.5) * 0.0625) * _2440;\n            float2 param_3 = uv + (dir * (_2305.fa_shadow_bias.zw * _2458));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2472 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2472 < (zr - (_2458 * plane)))\n            {\n                sum += _2472;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2500 = sum / cnt;\n        float _2510;\n        if (k < 0.0)\n        {\n            _2510 = (-k) / fast::max(_2500, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2510 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2500, 0.0) * unit) * _2510) / texel_m;\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2408;\n    }\n    float lit = 0.0;\n    int _2538 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2538; i_1++)\n    {\n        float _2557 = sqrt((float(i_1) + 0.5) / float(_2538)) * radius;\n        float2 param_7 = uv + (dir * (_2305.fa_shadow_bias.zw * _2557));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2557 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2538);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2305, texture2d<float> fa_shadow_tex)\n{\n    bool _3400 = _616.fa_pbr.z < 0.5;\n    bool _3407;\n    if (!_3400)\n    {\n        _3407 = _2305.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3407 = _3400;\n    }\n    if (_3407)\n    {\n        return 1.0;\n    }\n    int param = (int(_2305.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3420 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3421 = _3420.x;\n    if (_3421 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3430 = int(_3421 + 0.5);\n    int param_1 = _3430;\n    float4 _3434 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3430 + 1;\n    float4 _3439 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3442 = _3434.y;\n    if (_3442 > 0.0)\n    {\n        float _3459 = 1.0 - smoothstep(0.75 * _3442, _3442, length(world - _2305.fa_shadow_eye.xyz));\n        fade = _3459;\n        if (_3459 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3467 = _3434.x;\n    bool _3468 = _3467 > 2.5;\n    int face = 0;\n    bool _3472 = _3467 > 3.5;\n    bool _3484;\n    if (!_3472)\n    {\n        bool _3477 = !_3468;\n        bool _3483;\n        if (_3477)\n        {\n            _3483 = _3467 > 1.5;\n        }\n        else\n        {\n            _3483 = _3477;\n        }\n        _3484 = _3483;\n    }\n    else\n    {\n        _3484 = _3472;\n    }\n    if (_3484)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3498 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3504 = sqrt(1.0 - (_3498 * _3498));\n    int _3509 = int(_3434.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3468)\n    {\n        int param_4 = _3430 + 2;\n        float4 _3528 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3430 + 3) + face;\n        float4 _3535 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3535.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3546 = world - lpos;\n        float3 axis;\n        if (_3472)\n        {\n            int param_6 = face;\n            float3 param_7 = _3546;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3504;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3430 + 4;\n            float3 _3576 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3430 + 5;\n            float3 _3582 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3430 + 6;\n            float3 _3588 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3546, _3576), dot(_3546, _3582), dot(_3546, _3588));\n            float3 _3608 = float3(dot(n, _3576), dot(n, _3582), dot(n, _3588));\n            axis = _3608;\n            dq = _3608 * _3504;\n        }\n        planes = _3528.xy;\n        bool _3618 = q.z < _3528.x;\n        bool _3627;\n        if (!_3618)\n        {\n            _3627 = q.z > planes.y;\n        }\n        else\n        {\n            _3627 = _3618;\n        }\n        bool _3640;\n        if (!_3627)\n        {\n            _3640 = abs(q.x) > (_3528.w * q.z);\n        }\n        else\n        {\n            _3640 = _3627;\n        }\n        bool _3653;\n        if (!_3640)\n        {\n            _3653 = abs(q.y) > (_3528.w * q.z);\n        }\n        else\n        {\n            _3653 = _3640;\n        }\n        if (_3653)\n        {\n            return 1.0;\n        }\n        float _3660 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3439.xy, fast::min(sqrt(1.0 - (_3660 * _3660)) / fast::max(abs(dot(n, _3546)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3535.xy, _3528.w, 0.0);\n        int _3733 = clamp(int(floor(log2(fast::max(fast::max((_2305.fa_vsm_sel.x * dot(world - _2305.fa_shadow_eye.xyz, _2305.fa_shadow_fwd.xyz)) + _2305.fa_vsm_sel.y, 0.0) / fast::max(_3528.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3439.z)), int(_3535.z + 0.5), 5);\n        own = _3733;\n        bool _3738 = (_3509 == 2) && (_3733 < 5);\n        wide = _3738;\n        tries = _3738 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3747 = (_3430 + 2) + (face * 6);\n        int param_15 = _3747;\n        int param_16 = _3747 + 1;\n        int param_17 = _3747 + 3;\n        float4 _3761 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3747 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3747 + 5;\n        float4 _3770 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3782 = _3770.x * fast::max(dot(_3761, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3799 = fast::clamp(dot(n, _3761.xyz), -1.0, 1.0);\n        float _3818 = fast::min(sqrt(1.0 - (_3799 * _3799)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3761, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3821 = _3439.y;\n        float _3823;\n        if (_3821 > 0.0)\n        {\n            _3823 = _3821;\n        }\n        else\n        {\n            _3823 = 1.5 * _3782;\n        }\n        float4 _3843 = float4(world + (n * (_3823 * _3504)), 1.0);\n        float _3847 = dot(_3761, _3843);\n        if (_3847 < _3770.y)\n        {\n            return 1.0;\n        }\n        float2 _3864 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3843), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3843)) / float2(_3847);\n        uv = _3864;\n        bool _3869 = _3864.x < rect.x;\n        bool _3878;\n        if (!_3869)\n        {\n            _3878 = uv.x > rect.z;\n        }\n        else\n        {\n            _3878 = _3869;\n        }\n        bool _3887;\n        if (!_3878)\n        {\n            _3887 = uv.y < rect.y;\n        }\n        else\n        {\n            _3887 = _3878;\n        }\n        bool _3896;\n        if (!_3887)\n        {\n            _3896 = uv.y > rect.w;\n        }\n        else\n        {\n            _3896 = _3887;\n        }\n        if (_3896)\n        {\n            return 1.0;\n        }\n        float _3902 = _3439.x;\n        float _3904;\n        if (_3902 > 0.0)\n        {\n            _3904 = _3902;\n        }\n        else\n        {\n            _3904 = 1.5 * _3782;\n        }\n        z = float4(_3847 - (_3904 * (1.0 + (0.5 * _3818))), _3782, (_3782 * fast::min(_3818, 3.0)) * 0.5, 0.0);\n        planes = _3770.yz;\n    }\n    float s = -1.0;\n    int _3944;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3468)\n        {\n            if (wide)\n            {\n                _3944 = min((own + 2), 5);\n            }\n            else\n            {\n                _3944 = own;\n            }\n            int param_20 = _3944;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3965 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2305);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3965;\n            if (_3965 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3509;\n        float param_37 = _3434.w;\n        float _4004 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, fa_shadow_rmax, fa_shadow_want, _616, fa_shadow_smp, gl_FragCoord, _2305, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            bool _4009 = _4004 < 1.0;\n            bool _4020;\n            if (_4009)\n            {\n                _4020 = (fa_shadow_want * exp2(float(got - own))) > 3.5;\n            }\n            else\n            {\n                _4020 = _4009;\n            }\n            if (!_4020)\n            {\n                continue;\n            }\n        }\n        s = _4004;\n        if (_3468)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4035;\n    if (s < 0.0)\n    {\n        _4035 = 1.0;\n    }\n    else\n    {\n        _4035 = mix(1.0, s, fade);\n    }\n    return _4035;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2305, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4931 = _616.fa_ct_b.w > 0.5;\n    bool _4937;\n    if (_4931)\n    {\n        _4937 = _616.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4937 = _4931;\n    }\n    bool _4943;\n    if (_4937)\n    {\n        _4943 = _2305.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _4943 = _4937;\n    }\n    if (_4943)\n    {\n        int param = (int(_2305.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _4955 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _4956 = _4955.z;\n        if (_4956 > 0.5)\n        {\n            traced = true;\n            float _4969 = dot(_616.fa_ct_fwd.xyz, world) + _616.fa_ct_fwd.w;\n            float _4975 = ((0.00200000009499490261077880859375 * _4969) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _4981 = float4(world, 1.0);\n            float _4986 = dot(_616.fa_ct_vpw, _4981);\n            if (_4986 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5003 = float2(dot(_616.fa_ct_vpx, _4981), dot(_616.fa_ct_vpy, _4981)) / float2(_4986);\n                float _5008 = (_5003.x * 0.5) + 0.5;\n                float _5012;\n                if (_616.fa_ct_a.y > 0.5)\n                {\n                    _5012 = (_5003.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5012 = 0.5 - (_5003.y * 0.5);\n                }\n                bool _5028 = _5008 >= 0.0;\n                bool _5034;\n                if (_5028)\n                {\n                    _5034 = _5008 < 1.0;\n                }\n                else\n                {\n                    _5034 = _5028;\n                }\n                bool _5040;\n                if (_5034)\n                {\n                    _5040 = _5012 >= 0.0;\n                }\n                else\n                {\n                    _5040 = _5034;\n                }\n                bool _5046;\n                if (_5040)\n                {\n                    _5046 = _5012 < 1.0;\n                }\n                else\n                {\n                    _5046 = _5040;\n                }\n                if (_5046)\n                {\n                    int2 _5053 = int2(_616.fa_ct_a.zw);\n                    int2 _5064 = clamp(int2(float2(_5008, _5012) * _616.fa_ct_a.zw), int2(0), _5053 - int2(1));\n                    float _5068;\n                    if (_4956 < 1.5)\n                    {\n                        _5068 = 1.0;\n                    }\n                    else\n                    {\n                        _5068 = (_4956 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5083 = fa_screen_tex.read(uint2(_5064), 0);\n                    bool _5086 = _5083.w > 0.5;\n                    bool _5096;\n                    if (_5086)\n                    {\n                        _5096 = abs(_4969 - _5083.x) <= _4975;\n                    }\n                    else\n                    {\n                        _5096 = _5086;\n                    }\n                    if (_5096)\n                    {\n                        best = mod(floor(_5083.z / _5068), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5064 + int2(-1);\n                        int2 param_2 = _5053;\n                        float param_3 = _4969;\n                        float param_4 = _4975;\n                        float param_5 = _5068;\n                        float param_6 = best;\n                        float _5121 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_shadow_smp, fa_screen_tex);\n                        best = _5121;\n                        int2 param_7 = _5064 + int2(0, -1);\n                        int2 param_8 = _5053;\n                        float param_9 = _4969;\n                        float param_10 = _4975;\n                        float param_11 = _5068;\n                        float param_12 = _5121;\n                        float _5136 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_shadow_smp, fa_screen_tex);\n                        best = _5136;\n                        int2 param_13 = _5064 + int2(1, -1);\n                        int2 param_14 = _5053;\n                        float param_15 = _4969;\n                        float param_16 = _4975;\n                        float param_17 = _5068;\n                        float param_18 = _5136;\n                        float _5151 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_shadow_smp, fa_screen_tex);\n                        best = _5151;\n                        int2 param_19 = _5064 + int2(-1, 0);\n                        int2 param_20 = _5053;\n                        float param_21 = _4969;\n                        float param_22 = _4975;\n                        float param_23 = _5068;\n                        float param_24 = _5151;\n                        float _5166 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_shadow_smp, fa_screen_tex);\n                        best = _5166;\n                        int2 param_25 = _5064 + int2(1, 0);\n                        int2 param_26 = _5053;\n                        float param_27 = _4969;\n                        float param_28 = _4975;\n                        float param_29 = _5068;\n                        float param_30 = _5166;\n                        float _5181 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_screen_tex);\n                        best = _5181;\n                        int2 param_31 = _5064 + int2(-1, 1);\n                        int2 param_32 = _5053;\n                        float param_33 = _4969;\n                        float param_34 = _4975;\n                        float param_35 = _5068;\n                        float param_36 = _5181;\n                        float _5196 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_shadow_smp, fa_screen_tex);\n                        best = _5196;\n                        int2 param_37 = _5064 + int2(0, 1);\n                        int2 param_38 = _5053;\n                        float param_39 = _4969;\n                        float param_40 = _4975;\n                        float param_41 = _5068;\n                        float param_42 = _5196;\n                        float _5211 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_shadow_smp, fa_screen_tex);\n                        best = _5211;\n                        int2 param_43 = _5064 + int2(1);\n                        int2 param_44 = _5053;\n                        float param_45 = _4969;\n                        float param_46 = _4975;\n                        float param_47 = _5068;\n                        float param_48 = _5211;\n                        float _5226 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_shadow_smp, fa_screen_tex);\n                        best = _5226;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5229 = !traced;\n    bool _5236;\n    if (!_5229)\n    {\n        _5236 = _616.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5236 = _5229;\n    }\n    if (_5236)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5249 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _616, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2305, fa_shadow_tex);\n        m = _5249;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2305)\n{\n    float _2293;\n    if (i == 0)\n    {\n        _2293 = _2305.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2311;\n        if (i == 1)\n        {\n            _2311 = _2305.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2319;\n            if (i == 2)\n            {\n                _2319 = _2305.fa_shadow_split.z;\n            }\n            else\n            {\n                _2319 = _2305.fa_shadow_split.w;\n            }\n            _2311 = _2319;\n        }\n        _2293 = _2311;\n    }\n    return _2293;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2305)\n{\n    float _2603 = fast::max(_2305.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2608 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2614 = sqrt(1.0 - (_2608 * _2608));\n    float _2622 = fast::min(_2614 / fast::max(_2608, 0.20000000298023223876953125), 4.0);\n    float _2627;\n    if (_2305.fa_shadow_bias.y > 0.0)\n    {\n        _2627 = _2305.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2627 = 1.5 * _2305.fa_shadow_info[ci].x;\n    }\n    float4 _2652 = _2305.fa_shadow_mat[ci] * float4(world + (n * (_2627 * _2614)), 1.0);\n    rect = _2305.fa_shadow_rect[ci];\n    uv = _2652.xy;\n    z = float4(0.0);\n    float _2660 = _2652.x;\n    bool _2663 = _2660 < rect.x;\n    bool _2672;\n    if (!_2663)\n    {\n        _2672 = _2660 > rect.z;\n    }\n    else\n    {\n        _2672 = _2663;\n    }\n    bool _2681;\n    if (!_2672)\n    {\n        _2681 = _2652.y < rect.y;\n    }\n    else\n    {\n        _2681 = _2672;\n    }\n    bool _2690;\n    if (!_2681)\n    {\n        _2690 = _2652.y > rect.w;\n    }\n    else\n    {\n        _2690 = _2681;\n    }\n    bool _2697;\n    if (!_2690)\n    {\n        _2697 = _2652.z > 1.0;\n    }\n    else\n    {\n        _2697 = _2690;\n    }\n    if (_2697)\n    {\n        return false;\n    }\n    float _2706;\n    if (_2305.fa_shadow_bias.x > 0.0)\n    {\n        _2706 = _2305.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2706 = 1.5 * _2305.fa_shadow_info[ci].x;\n    }\n    z = float4(_2652.z - ((_2706 * (1.0 + (0.5 * _2622))) / _2603), _2305.fa_shadow_info[ci].x, _2603, ((_2305.fa_shadow_info[ci].x * fast::min(_2622, 3.0)) * 0.5) / _2603);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2305)\n{\n    int param = (int(_2305.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2305)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2756 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2305);\n    int _2759 = entry & 3;\n    float _2762;\n    if (_2759 == 0)\n    {\n        _2762 = _2756.x;\n    }\n    else\n    {\n        float _2770;\n        if (_2759 == 1)\n        {\n            _2770 = _2756.y;\n        }\n        else\n        {\n            float _2778;\n            if (_2759 == 2)\n            {\n                _2778 = _2756.z;\n            }\n            else\n            {\n                _2778 = _2756.w;\n            }\n            _2770 = _2778;\n        }\n        _2762 = _2770;\n    }\n    return _2762;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2305)\n{\n    float _2805 = 0.125 * exp2(float(level0));\n    float _2811 = exp2(float(got - level0));\n    float _2834 = _2805 * _2811;\n    return float4(_2305.fa_vsm_win[got].xy + (floor((page + floor(((_2305.fa_vsm_win[level0].xy - _2305.fa_vsm_win[got].xy) / float2(_2805)) + float2(0.5))) / float2(_2811)) * _2834), _2834, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2305)\n{\n    float _2853 = 0.125 * exp2(float(level0));\n    float2 _2862 = floor((at - _2305.fa_vsm_win[level0].xy) / float2(_2853));\n    float _2864 = _2862.x;\n    bool _2865 = _2864 < 0.0;\n    bool _2872;\n    if (!_2865)\n    {\n        _2872 = _2862.y < 0.0;\n    }\n    else\n    {\n        _2872 = _2865;\n    }\n    bool _2879;\n    if (!_2872)\n    {\n        _2879 = _2864 >= 64.0;\n    }\n    else\n    {\n        _2879 = _2872;\n    }\n    bool _2886;\n    if (!_2879)\n    {\n        _2886 = _2862.y >= 64.0;\n    }\n    else\n    {\n        _2886 = _2879;\n    }\n    if (_2886)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _2902 = (int2(_2305.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2862)) & int2(63);\n    int param = level0;\n    int param_1 = (_2902.y * 64) + _2902.x;\n    float _2914 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2305);\n    if (_2914 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _2926 = (int(_2914 + 0.5) >> 14) & 15;\n    if (_2926 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _2926;\n        float2 param_4 = _2862;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2305).xyz, _2914);\n    }\n    return float4(_2305.fa_vsm_win[level0].xy + (_2862 * _2853), _2853, _2914);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2305)\n{\n    int _2963 = int(found.w + 0.5);\n    int _2971 = (_2963 & 16383) - 1;\n    int _2977 = int(_2305.fa_vsm_az.w + 0.5);\n    float _2981 = found.z * 0.0078125;\n    float _2986;\n    if (_2305.fa_shadow_bias.y > 0.0)\n    {\n        _2986 = _2305.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2986 = found.z * 0.01171875;\n    }\n    float _2999 = _2986 * b.z;\n    int _3025 = _2971 / _2977;\n    float2 _3036 = float2(float(_2971 - (_3025 * _2977)), float(_3025)) * 136.0;\n    uv = ((_3036 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _2999)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2305.fa_vsm_atlas.xy;\n    rect = float4((_3036 + float2(0.5)) / _2305.fa_vsm_atlas.xy, (_3036 + float2(135.5)) / _2305.fa_vsm_atlas.xy);\n    float _3070 = fast::max(_2305.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3075;\n    if (_2305.fa_shadow_bias.x > 0.0)\n    {\n        _3075 = _2305.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3075 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _2999)) - _2305.fa_vsm_ax.w) * _2305.fa_vsm_ay.w, 0.0, 1.0) - ((_3075 * (1.0 + (0.5 * b.w))) / _3070), _2981, _3070, ((_2981 * fast::min(b.w, 3.0)) * 0.5) / _3070);\n    fa_vsm_fresh = float(_2963 >> 18);\n    return (_2963 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2305, texture2d<float> fa_shadow_tex)\n{\n    if (_616.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4055 = int(_2305.fa_shadow_cfg.x + 0.5);\n    if (_4055 < 1)\n    {\n        return 1.0;\n    }\n    bool _4064 = _2305.fa_shadow_lcfg.y > 0.5;\n    float _4074 = dot(world - _2305.fa_shadow_eye.xyz, _2305.fa_shadow_fwd.xyz);\n    float _4077;\n    if (_4064)\n    {\n        _4077 = _2305.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4055 - 1;\n        _4077 = fa_shadow_split_at(param, _2305);\n    }\n    if (_4074 > _4077)\n    {\n        return 1.0;\n    }\n    int _4099 = int(_2305.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4064)\n    {\n        int _4116 = int(_2305.fa_vsm_sel.w + 0.5);\n        float _4131 = log2(fast::max(((_2305.fa_vsm_sel.x * _4074) + _2305.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2305.fa_vsm_sel.z;\n        int _4136 = clamp(int(floor(_4131)), 0, _4116);\n        own = _4136;\n        if (((_2305.fa_shadow_cfg.y > 0.0) && (_4131 > 0.0)) && (_4136 < _4116))\n        {\n            t = fast::clamp((fract(_4131) - (1.0 - _2305.fa_shadow_cfg.y)) / _2305.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4161 = (_4099 == 2) && (own < _4116);\n        wide = _4161;\n        int _4163;\n        if (_4161)\n        {\n            _4163 = min((own + 2), _4116);\n        }\n        else\n        {\n            _4163 = own;\n        }\n        m = _4163;\n        end = _4116 + 1;\n        tries = _4116 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4179 = _4055 > 1;\n        bool _4186;\n        if (_4179)\n        {\n            _4186 = _4074 > _2305.fa_shadow_split.x;\n        }\n        else\n        {\n            _4186 = _4179;\n        }\n        if (_4186)\n        {\n            m = 1;\n        }\n        bool _4190 = _4055 > 2;\n        bool _4197;\n        if (_4190)\n        {\n            _4197 = _4074 > _2305.fa_shadow_split.y;\n        }\n        else\n        {\n            _4197 = _4190;\n        }\n        if (_4197)\n        {\n            m = 2;\n        }\n        bool _4201 = _4055 > 3;\n        bool _4208;\n        if (_4201)\n        {\n            _4208 = _4074 > _2305.fa_shadow_split.z;\n        }\n        else\n        {\n            _4208 = _4201;\n        }\n        if (_4208)\n        {\n            m = 3;\n        }\n        int _4212 = min(_4055, 4);\n        end = _4212;\n        tries = _4212;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4064)\n    {\n        pa = float4(dot(world, _2305.fa_vsm_ax.xyz), dot(world, _2305.fa_vsm_ay.xyz), dot(n, _2305.fa_vsm_ax.xyz), dot(n, _2305.fa_vsm_ay.xyz));\n        float _4248 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4254 = sqrt(1.0 - (_4248 * _4248));\n        pb = float4(dot(world, _2305.fa_vsm_az.xyz), dot(n, _2305.fa_vsm_az.xyz), _4254, fast::min(_4254 / fast::max(_4248, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    int _4416;\n    float _4444;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4064)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4301 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2305);\n            float _4303 = _4301.w;\n            bool _4304 = _4303 >= 0.0;\n            has = _4304;\n            none = (_4303 > (-1.5)) && (!_4304);\n            if (_4304)\n            {\n                float4 param_3 = _4301;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4324 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2305);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4324;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4340 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2305);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4340;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4099;\n            float param_25 = _2305.fa_shadow_cfg.w;\n            float _4374 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, fa_shadow_rmax, fa_shadow_want, _616, fa_shadow_smp, gl_FragCoord, _2305, fa_shadow_tex);\n            v = _4374;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _4383 = (v >= 0.0) && (v < 1.0);\n            bool _4394;\n            if (_4383)\n            {\n                _4394 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _4394 = _4383;\n            }\n            if (!_4394)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4416 = end;\n            }\n            else\n            {\n                _4416 = m + 1;\n            }\n            m = _4416;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4064)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2305.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _4444 = fa_shadow_split_at(param_26, _2305);\n                }\n                else\n                {\n                    _4444 = _2305.fa_shadow_fwd.w;\n                }\n                int param_27 = m;\n                float _4463 = _2305.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_27, _2305) - _4444, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = fast::clamp((_4074 - (fa_shadow_split_at(param_28, _2305) - _4463)) / _4463, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4064)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4064)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4512 = fast::max(_2305.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2305.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4074 - (_2305.fa_shadow_split.x - _4512)) / _4512, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4533;\n        if ((found + 1) < _4055)\n        {\n            _4533 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4533 = 1.0;\n        }\n        s = mix(s, _4533, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2305, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4705 = _616.fa_ct_b.y > 0.5;\n    bool _4711;\n    if (_4705)\n    {\n        _4711 = _616.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4711 = _4705;\n    }\n    if (_4711)\n    {\n        float _4725 = dot(_616.fa_ct_fwd.xyz, fa_world_pos) + _616.fa_ct_fwd.w;\n        float4 _4733 = float4(fa_world_pos, 1.0);\n        float _4739 = dot(_616.fa_ct_vpw, _4733);\n        if (_4739 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4758 = float2(dot(_616.fa_ct_vpx, _4733), dot(_616.fa_ct_vpy, _4733)) / float2(_4739);\n            float _4763 = (_4758.x * 0.5) + 0.5;\n            float _4767;\n            if (_616.fa_ct_a.y > 0.5)\n            {\n                _4767 = (_4758.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4767 = 0.5 - (_4758.y * 0.5);\n            }\n            bool _4783 = _4763 >= 0.0;\n            bool _4789;\n            if (_4783)\n            {\n                _4789 = _4763 < 1.0;\n            }\n            else\n            {\n                _4789 = _4783;\n            }\n            bool _4795;\n            if (_4789)\n            {\n                _4795 = _4767 >= 0.0;\n            }\n            else\n            {\n                _4795 = _4789;\n            }\n            bool _4801;\n            if (_4795)\n            {\n                _4801 = _4767 < 1.0;\n            }\n            else\n            {\n                _4801 = _4795;\n            }\n            if (_4801)\n            {\n                float4 _4826 = fa_screen_tex.read(uint2(clamp(int2(float2(_4763, _4767) * _616.fa_ct_a.zw), int2(0), int2(_616.fa_ct_a.zw) - int2(1))), 0);\n                bool _4829 = _4826.w > 0.5;\n                bool _4845;\n                if (_4829)\n                {\n                    _4845 = abs(_4725 - _4826.x) <= (((0.00200000009499490261077880859375 * _4725) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4845 = _4829;\n                }\n                if (_4845)\n                {\n                    rt_hit = true;\n                    rt_vis = _4826.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4852 = !rt_hit;\n    bool _4859;\n    if (!_4852)\n    {\n        _4859 = _616.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _4859 = _4852;\n    }\n    if (_4859)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4868 = fa_shadow_sun(param, param_1, param_2, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _616, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2305, fa_shadow_tex);\n        sun = _4868;\n    }\n    if (rt_hit)\n    {\n        float _4875;\n        if (_616.fa_ct_b.z > 0.5)\n        {\n            _4875 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _4875 = rt_vis;\n        }\n        return _4875;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2305, texture2d<float> fa_screen_tex)\n{\n    bool _5611 = _616.fa_ct_a.x < 0.5;\n    bool _5618;\n    if (!_5611)\n    {\n        _5618 = _2305.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5618 = _5611;\n    }\n    if (_5618)\n    {\n        return 1.0;\n    }\n    int param = (int(_2305.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5631 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5632 = _5631.y;\n    float len = _5632;\n    if (_5632 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5642 = _616.fa_stereo_px.x > 0.0;\n    bool _5650;\n    if (_5642)\n    {\n        _5650 = gl_FragCoord.x >= _616.fa_stereo_px.x;\n    }\n    else\n    {\n        _5650 = _5642;\n    }\n    float4 _5651;\n    if (_5650)\n    {\n        _5651 = _616.fa_camera_pos_r;\n    }\n    else\n    {\n        _5651 = _616.fa_camera_pos;\n    }\n    float _5662 = length(world - _5651.xyz);\n    float _5671 = 1.0 - smoothstep(0.5 * _616.fa_ct_b.x, _616.fa_ct_b.x, _5662);\n    if (_5671 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5677 = len;\n    float _5680 = fast::min(_5677, 0.89999997615814208984375 * dist);\n    len = _5680;\n    float _5686 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5662);\n    float _5691 = _5686 + (0.5 * _5680);\n    float3 _5697 = world + (gn * _5686);\n    float _5699 = fa_shadow_noise(_616, gl_FragCoord);\n    float occ = 0.0;\n    float _5760;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5714 = (float(k) + _5699) * 0.083333335816860198974609375;\n        float3 _5722 = _5697 + (l * (_5714 * len));\n        float4 _5728 = float4(_5722, 1.0);\n        float _5733 = dot(_616.fa_ct_vpw, _5728);\n        if (_5733 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5751 = float2(dot(_616.fa_ct_vpx, _5728), dot(_616.fa_ct_vpy, _5728)) / float2(_5733);\n        float _5755 = _5751.x * 0.5;\n        float _5756 = _5755 + 0.5;\n        if (_616.fa_ct_a.y > 0.5)\n        {\n            _5760 = (_5751.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5760 = 0.5 - (_5751.y * 0.5);\n        }\n        bool _5776 = _5756 < 0.0;\n        bool _5783;\n        if (!_5776)\n        {\n            _5783 = _5756 >= 1.0;\n        }\n        else\n        {\n            _5783 = _5776;\n        }\n        bool _5790;\n        if (!_5783)\n        {\n            _5790 = _5760 < 0.0;\n        }\n        else\n        {\n            _5790 = _5783;\n        }\n        bool _5797;\n        if (!_5790)\n        {\n            _5797 = _5760 >= 1.0;\n        }\n        else\n        {\n            _5797 = _5790;\n        }\n        if (_5797)\n        {\n            break;\n        }\n        float4 _5821 = fa_screen_tex.read(uint2(clamp(int2(float2(_5756, _5760) * _616.fa_ct_a.zw), int2(0), int2(_616.fa_ct_a.zw) - int2(1))), 0);\n        if (_5821.w < 0.5)\n        {\n            continue;\n        }\n        float _5839 = (dot(_616.fa_ct_fwd.xyz, _5722) + _616.fa_ct_fwd.w) - _5821.x;\n        if ((_5839 > _5686) && (_5839 < _5691))\n        {\n            occ = fast::max(occ, (1.0 - (_5714 * _5714)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5756, 0.5 - _5755), fast::min(_5760, 1.0 - _5760))));\n        }\n    }\n    return 1.0 - (occ * _5671);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, constant fa_mesh_fs_params& _616, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2305, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _5968 = fa_baked_keep(param, _616, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_5968 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _616, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _5994 = fa_light_sample_n(param_2, param_3, param_4, _616, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _8935 = _5994.color;\n    float _8936 = _5994.attenuation;\n    float _8937 = _5994.shadow;\n    bool _5997 = _5994.type == 0;\n    if (_5997 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _5994.direction;\n        float _6008 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _616, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2305, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _8937 = _6008;\n        _8935 *= _6008;\n    }\n    else\n    {\n        bool _6019 = _5994.type != 0;\n        bool _6025;\n        if (_6019)\n        {\n            _6025 = _8936 > 0.0;\n        }\n        else\n        {\n            _6025 = _6019;\n        }\n        if (_6025)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _616);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _5994.direction;\n            float _6044 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _616, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2305, fa_shadow_tex, fa_screen_tex);\n            _8937 = _6044;\n            _8935 *= _6044;\n        }\n    }\n    bool _6054 = _616.fa_ct_a.x > 0.5;\n    bool _6060;\n    if (_6054)\n    {\n        _6060 = _8936 > 0.0;\n    }\n    else\n    {\n        _6060 = _6054;\n    }\n    if (_6060)\n    {\n        float _6067;\n        if (_5997)\n        {\n            _6067 = 1000000000.0;\n        }\n        else\n        {\n            _6067 = _5994._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _5994.direction;\n        float param_18 = _6067;\n        float _6085 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _616, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2305, fa_screen_tex);\n        _8937 *= _6085;\n        _8935 *= _6085;\n    }\n    float _6098 = _8936;\n    float _6099 = _6098 * _5968;\n    _8936 = _6099;\n    float3 _6103 = _8935;\n    float3 _6104 = _6103 * _5968;\n    _8935 = _6104;\n    return LightSample{ _5994.direction, _6104, _6099, _8937, _5994._distance, _5994.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l)\n{\n    return float3(0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2305)\n{\n    if (_2305.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2305.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4577 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4580;\n            if (_4577 == 0)\n            {\n                _4580 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4588;\n                if (_4577 == 1)\n                {\n                    _4588 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4596;\n                    if (_4577 == 2)\n                    {\n                        _4596 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4604;\n                        if (_4577 == 3)\n                        {\n                            _4604 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4604 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4577 == 4));\n                        }\n                        _4596 = _4604;\n                    }\n                    _4588 = _4596;\n                }\n                _4580 = _4588;\n            }\n            paint = mix(_4580, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4636 = int(_2305.fa_shadow_cfg.x + 0.5);\n    float _4646 = dot(world - _2305.fa_shadow_eye.xyz, _2305.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4649 = _4636 > 0;\n    bool _4658;\n    if (_4649)\n    {\n        int param = _4636 - 1;\n        _4658 = _4646 <= fa_shadow_split_at(param, _2305);\n    }\n    else\n    {\n        _4658 = _4649;\n    }\n    if (_4658)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4662 = _4636 > 1;\n        bool _4669;\n        if (_4662)\n        {\n            _4669 = _4646 > _2305.fa_shadow_split.x;\n        }\n        else\n        {\n            _4669 = _4662;\n        }\n        if (_4669)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4673 = _4636 > 2;\n        bool _4680;\n        if (_4673)\n        {\n            _4680 = _4646 > _2305.fa_shadow_split.y;\n        }\n        else\n        {\n            _4680 = _4673;\n        }\n        if (_4680)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4684 = _4636 > 3;\n        bool _4691;\n        if (_4684)\n        {\n            _4691 = _4646 > _2305.fa_shadow_split.z;\n        }\n        else\n        {\n            _4691 = _4684;\n        }\n        if (_4691)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6184 = int2(frag) & int2(3);\n    int _6187 = _6184.x;\n    int _6190 = _6184.y;\n    int _6191 = _6190 & 1;\n    int _6204 = _6190 >> 1;\n    return (float((4 * ((2 * ((_6187 & 1) ^ _6191)) + _6191)) + ((2 * ((_6187 >> 1) ^ _6204)) + _6204)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _616, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6227 = _616.fa_retro.z > 0.5;\n    if (_6227)\n    {\n        float3 param = c;\n        float3 _6232 = fa_linear_to_srgb(param);\n        c = _6232;\n    }\n    float _6237 = exp2(_616.fa_retro.x) - 1.0;\n    float _6242;\n    if (_616.fa_retro.y > 0.5)\n    {\n        float _6252;\n        if (gl_FragCoord.x >= _616.fa_stereo_px.x)\n        {\n            _6252 = _616.fa_stereo_px.x;\n        }\n        else\n        {\n            _6252 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6252, 0.0);\n        _6242 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6242 = 0.5;\n    }\n    c = floor((c * _6237) + float3(_6242)) / float3(_6237);\n    if (_6227)\n    {\n        float3 param_2 = c;\n        float3 _6282 = fa_srgb_to_linear(param_2);\n        c = _6282;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _616 [[buffer(1)]], constant fa_shadows& _2305 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _8638 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _8638 = -_8638;\n    }\n    float2 param = in.fa_uv;\n    float2 _8110 = fa_retro_uv(param, _616, gl_FragCoord);\n    bool _8117 = _616.fa_stereo_px.x > 0.0;\n    bool _8125;\n    if (_8117)\n    {\n        _8125 = gl_FragCoord.x >= _616.fa_stereo_px.x;\n    }\n    else\n    {\n        _8125 = _8117;\n    }\n    float4 _8126;\n    if (_8125)\n    {\n        _8126 = _616.fa_camera_pos_r;\n    }\n    else\n    {\n        _8126 = _616.fa_camera_pos;\n    }\n    float3 _8138 = fast::normalize(_8126.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _616, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _8638, in.fa_world_tangent, _8110, in.fa_vertex_color, _8138, short(gl_FrontFacing) };\n    Surface _8146 = fa_standard_surface(param_2, _616, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _8677 = _8146.albedo;\n    float _8678 = _8146.alpha;\n    float3 _8679 = _8146.normal;\n    float _8680 = _8146.metallic;\n    float _8681 = _8146.roughness;\n    float _8682 = _8146.occlusion;\n    float3 _8683 = _8146.emission;\n    float _8684 = _8146.clearcoat;\n    float _8685 = _8146.clearcoat_roughness;\n    float3 _8686 = _8146.sheen_color;\n    float _8687 = _8146.sheen_roughness;\n    float _8688 = _8146.anisotropy;\n    float _8689 = _8146.anisotropy_rotation;\n    float _8690 = _8146.specular;\n    float _8691 = _8146.ior;\n    float3 _8692 = _8146.specular_color;\n    float _8693 = _8146.transmission;\n    float _8694 = _8146.thickness;\n    float3 _8695 = _8146.attenuation_color;\n    float _8696 = _8146.attenuation_distance;\n    float _8697 = _8146.hair;\n    float _8698 = _8146.hair_shift;\n    float _8699 = _8146.hair_secondary_shift;\n    float3 _8700 = _8146.hair_secondary_color;\n    float _8701 = _8146.hair_wrap;\n    float2 _8702 = _8146.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _8638, in.fa_world_tangent, _8110, in.fa_vertex_color, _8138, short(gl_FrontFacing) };\n    Surface param_4 = _8146;\n    surface(param_3, param_4);\n    _8677 = param_4.albedo;\n    _8678 = param_4.alpha;\n    _8679 = param_4.normal;\n    _8680 = param_4.metallic;\n    _8681 = param_4.roughness;\n    _8682 = param_4.occlusion;\n    _8683 = param_4.emission;\n    _8684 = param_4.clearcoat;\n    _8685 = param_4.clearcoat_roughness;\n    _8686 = param_4.sheen_color;\n    _8687 = param_4.sheen_roughness;\n    _8688 = param_4.anisotropy;\n    _8689 = param_4.anisotropy_rotation;\n    _8690 = param_4.specular;\n    _8691 = param_4.ior;\n    _8692 = param_4.specular_color;\n    _8693 = param_4.transmission;\n    _8694 = param_4.thickness;\n    _8695 = param_4.attenuation_color;\n    _8696 = param_4.attenuation_distance;\n    _8697 = param_4.hair;\n    _8698 = param_4.hair_shift;\n    _8699 = param_4.hair_secondary_shift;\n    _8700 = param_4.hair_secondary_color;\n    _8701 = param_4.hair_wrap;\n    _8702 = param_4.hair_flow;\n    float3 param_5 = in.fa_world_pos;\n    float3 param_6 = _8638;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8, _616, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _8677 = param_7;\n    _8679 = param_8;\n    if (_616.fa_emissive.w < 0.5)\n    {\n        Surface param_9 = Surface{ _8677, _8678, _8679, _8680, _8681, _8682, _8683, _8684, _8685, _8686, _8687, _8688, _8689, _8690, _8691, _8692, _8693, _8694, _8695, _8696, _8697, _8698, _8699, _8700, _8701, _8702 };\n        float3 param_10 = _8638;\n        fa_apply_weather(param_9, param_10, fa_footprint, _616, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _8677 = param_9.albedo;\n        _8678 = param_9.alpha;\n        _8679 = param_9.normal;\n        _8680 = param_9.metallic;\n        _8681 = param_9.roughness;\n        _8682 = param_9.occlusion;\n        _8683 = param_9.emission;\n        _8684 = param_9.clearcoat;\n        _8685 = param_9.clearcoat_roughness;\n        _8686 = param_9.sheen_color;\n        _8687 = param_9.sheen_roughness;\n        _8688 = param_9.anisotropy;\n        _8689 = param_9.anisotropy_rotation;\n        _8690 = param_9.specular;\n        _8691 = param_9.ior;\n        _8692 = param_9.specular_color;\n        _8693 = param_9.transmission;\n        _8694 = param_9.thickness;\n        _8695 = param_9.attenuation_color;\n        _8696 = param_9.attenuation_distance;\n        _8697 = param_9.hair;\n        _8698 = param_9.hair_shift;\n        _8699 = param_9.hair_secondary_shift;\n        _8700 = param_9.hair_secondary_color;\n        _8701 = param_9.hair_wrap;\n        _8702 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_616.fa_emissive.w > 0.5)\n    {\n        result = _8677;\n    }\n    else\n    {\n        float3 _8197 = _8679;\n        float3 _8198 = fast::normalize(_8197);\n        _8679 = _8198;\n        float3 param_11 = _8198;\n        SurfaceInput param_12 = SurfaceInput{ in.fa_world_pos, _8638, in.fa_world_tangent, _8110, in.fa_vertex_color, _8138, short(gl_FrontFacing) };\n        Surface param_13 = Surface{ _8677, _8678, _8679, _8680, _8681, _8682, _8683, _8684, _8685, _8686, _8687, _8688, _8689, _8690, _8691, _8692, _8693, _8694, _8695, _8696, _8697, _8698, _8699, _8700, _8701, _8702 };\n        float3 param_14 = fa_indirect_diffuse(param_11, _616, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap);\n        float3 lit = ambient(param_12, param_13, param_14);\n        int _8217 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8217; ln++)\n        {\n            int param_15 = ln;\n            int _8230 = fa_cl_light(param_15, _616, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_16 = _8230;\n            if (fa_baked_keep(param_16, _616, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _8230;\n            float3 param_18 = in.fa_world_pos;\n            float3 param_19 = _8638;\n            LightSample _8246 = fa_light_shadowed(param_17, param_18, param_19, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, _616, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2305, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_20 = SurfaceInput{ in.fa_world_pos, _8638, in.fa_world_tangent, _8110, in.fa_vertex_color, _8138, short(gl_FrontFacing) };\n            Surface param_21 = Surface{ _8677, _8678, _8679, _8680, _8681, _8682, _8683, _8684, _8685, _8686, _8687, _8688, _8689, _8690, _8691, _8692, _8693, _8694, _8695, _8696, _8697, _8698, _8699, _8700, _8701, _8702 };\n            LightSample param_22 = _8246;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8261 = result;\n    float3 _8262 = _8261 + _8683;\n    result = _8262;\n    float3 param_23 = _8262;\n    float3 param_24 = in.fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24, fa_vsm_level, fa_vsm_fresh, _2305);\n    bool _8271 = _616.fa_fog.w > 0.0;\n    bool _8278;\n    if (!_8271)\n    {\n        _8278 = _616.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _8278 = _8271;\n    }\n    if (_8278)\n    {\n        bool _8294;\n        if (_8117)\n        {\n            _8294 = gl_FragCoord.x >= _616.fa_stereo_px.x;\n        }\n        else\n        {\n            _8294 = _8117;\n        }\n        float4 _8295;\n        if (_8294)\n        {\n            _8295 = _616.fa_camera_pos_r;\n        }\n        else\n        {\n            _8295 = _616.fa_camera_pos;\n        }\n        float3 _8305 = in.fa_world_pos - _8295.xyz;\n        float _8311 = dot(_8305, _616.fa_fog_c.xyz);\n        bool _8315 = _616.fa_fog_c.w > 0.5;\n        float _8316;\n        if (_8315)\n        {\n            _8316 = _8311;\n        }\n        else\n        {\n            _8316 = length(_8305);\n        }\n        float _8328 = _8316 - _616.fa_fog_b.x;\n        if (_8328 > 0.0)\n        {\n            float _8337 = _616.fa_fog.w * _8328;\n            float tau = _8337 * _8337;\n            if (_616.fa_fog_b.y > 0.0)\n            {\n                float _8353;\n                if (_8315)\n                {\n                    _8353 = in.fa_world_pos.y - (_616.fa_fog_c.y * _8311);\n                }\n                else\n                {\n                    bool _8373;\n                    if (_8117)\n                    {\n                        _8373 = gl_FragCoord.x >= _616.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8373 = _8117;\n                    }\n                    float4 _8374;\n                    if (_8373)\n                    {\n                        _8374 = _616.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8374 = _616.fa_camera_pos;\n                    }\n                    _8353 = _8374.y;\n                }\n                float _8393 = mix(_8353, in.fa_world_pos.y, fast::clamp(_616.fa_fog_b.x / _8316, 0.0, 1.0));\n                float _8397 = in.fa_world_pos.y - _8393;\n                float _8402 = _8393 - _616.fa_fog_b.z;\n                float _8407 = in.fa_world_pos.y - _616.fa_fog_b.z;\n                bool _8410 = _8402 <= 0.0;\n                bool _8411 = !_8410;\n                bool _8417;\n                if (_8411)\n                {\n                    _8417 = _616.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8417 = _8410;\n                }\n                float _8418;\n                if (_8417)\n                {\n                    _8418 = _616.fa_fog_b.y;\n                }\n                else\n                {\n                    _8418 = _616.fa_fog_b.y * exp(-fast::min(_616.fa_fog_b.w * _8402, 80.0));\n                }\n                bool _8445;\n                if (_8411)\n                {\n                    _8445 = _616.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8445 = _8410;\n                }\n                float _8446;\n                if (_8445)\n                {\n                    _8446 = _616.fa_fog_b.y * _8402;\n                }\n                else\n                {\n                    _8446 = (_616.fa_fog_b.y * (1.0 - exp(-fast::min(_616.fa_fog_b.w * _8402, 80.0)))) / _616.fa_fog_b.w;\n                }\n                bool _8471 = _8407 <= 0.0;\n                bool _8478;\n                if (!_8471)\n                {\n                    _8478 = _616.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _8478 = _8471;\n                }\n                float _8479;\n                if (_8478)\n                {\n                    _8479 = _616.fa_fog_b.y * _8407;\n                }\n                else\n                {\n                    _8479 = (_616.fa_fog_b.y * (1.0 - exp(-fast::min(_616.fa_fog_b.w * _8407, 80.0)))) / _616.fa_fog_b.w;\n                }\n                float _8506;\n                if (abs(_8397) < 0.001000000047497451305389404296875)\n                {\n                    _8506 = _8418;\n                }\n                else\n                {\n                    _8506 = (_8479 - _8446) / _8397;\n                }\n                tau += (_8328 * fast::max(_8506, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_616.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_8316 - _616.fa_retro_b.x) / fast::max(_616.fa_retro_b.y - _616.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _616.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_616.fa_retro.x > 0.0)\n    {\n        float3 param_25 = result;\n        float3 _8576 = fa_retro_depth(param_25, _616, gl_FragCoord);\n        result = _8576;\n    }\n    out.fa_frag_color = float4(result, _8678);\n    return out;\n}\n\n",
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
            "inst_name": "_616",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2305",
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
            "inst_name": "_616",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2305",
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
            "inst_name": "_616",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2305",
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
            "inst_name": "_616",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2305",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _78)\n{\n    return _78.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _78)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex)\n{\n    bool _87 = _78.fa_stereo.x > 0.5;\n    bool _97;\n    if (_87)\n    {\n        _97 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78.fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78.fa_view_proj;\n    }\n    return _99;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _78)\n{\n    bool _115 = _78.fa_retro.x > 0.0;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78.fa_retro.x * _78.fa_retro.y, _78.fa_retro.x) * 0.5;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / float2(_139)) * _135) + float2(0.5)) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _78)\n{\n    float2 _163;\n    if (_78.fa_retro.z > 0.5)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, constant fa_mesh_vs_params& _78, thread uint& gl_InstanceIndex, constant fa_vel_params& _372, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now(_78);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _78);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = fa_view_proj_eye(_78, gl_InstanceIndex) * _401;\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6, _78);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _78);\n    fa_pre_depth = -(_78.fa_light_vp * _401).z;\n    fa_pre_r0 = float3(_78.fa_light_vp[0].x, _78.fa_light_vp[1].x, _78.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78.fa_light_vp[0].y, _78.fa_light_vp[1].y, _78.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78.fa_light_vp[0].z, _78.fa_light_vp[1].z, _78.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0);\n        fa_vel_cur = float3((_372.fa_vel_vp * _401).xyw);\n        fa_vel_prev = float3((_372.fa_vel_prev_vp * float4((_639 + (fa_prev_model(fa_prev_r0, fa_prev_r1, fa_prev_r2) * _489).xyz) - (model * _489).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _78 [[buffer(0)]], constant fa_vel_params& _372 [[buffer(2)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6, fa_inst_tint, fa_vtime, _78, gl_InstanceIndex, _372, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _199, thread float4& gl_FragCoord)\n{\n    float2 _205;\n    if (_199.fa_retro_b.z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _67;\n    if (bool(i.front_facing))\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = fast::normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = fast::normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (bool(i.front_facing))\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _199, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float4 base_t = fa_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param = _199.fa_maps.w;\n    float param_1 = 1.0;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1020 = base_t;\n    _1020.x = _258.x;\n    _1020.y = _258.y;\n    _1020.z = _258.z;\n    base_t = _1020;\n    float4 _274 = (_1020 * _199.fa_base_color) * i.vertex_color;\n    float3 _963 = i.world_normal;\n    float2 _986 = float2(0.0);\n    if (_199.fa_maps.z > 0.5)\n    {\n        float param_4 = _199.fa_maps.w;\n        float param_5 = 16.0;\n        float3 param_6 = fa_normal_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0) - float3(1.0);\n        bool _321 = _199.fa_layers_f.w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _986 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199.fa_maps.x;\n            float3 _1028 = _337;\n            _1028.x = _339.x;\n            _1028.y = _339.y;\n            m = _1028;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1028;\n            _963 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_10 = _199.fa_maps.w;\n    float param_11 = 64.0;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1031 = mrt;\n    _1031.x = _370.x;\n    _1031.y = _370.y;\n    _1031.z = _370.z;\n    mrt = _1031;\n    float4 _402 = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w));\n    float param_14 = _199.fa_maps.w;\n    float param_15 = 256.0;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199.fa_maps.w;\n    float param_19 = 4.0;\n    float3 param_20 = fa_emissive_tex.sample(fa_smp, i.uv, bias(_199.fa_env_horizon.w)).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _968 = _199.fa_layers_a.x;\n    float _969 = _199.fa_layers_a.y;\n    float _972 = _199.fa_layers_a.z;\n    float _971 = _199.fa_layers_b.w;\n    float _974 = _199.fa_layers_c.x;\n    if (_199.fa_layers_c.z > 0.5)\n    {\n        if (mod(_199.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _968 *= _414.y;\n            _969 *= _414.z;\n            _971 *= _402.w;\n        }\n        if (_199.fa_layers_c.z > 1.5)\n        {\n            _972 *= mrt.x;\n            _974 *= mrt.w;\n        }\n    }\n    return Surface{ _274.xyz, _274.w, _963, fast::clamp(_199.fa_pbr.x * _370.z, 0.0, 1.0), fast::clamp(_199.fa_pbr.y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_199.fa_maps.y * (_414.x - 1.0)), _199.fa_emissive.xyz + (_199.fa_model_emissive.xyz * _446), _968, _969, _199.fa_layers_b.xyz, _971, _972, _199.fa_layers_a.w, _974, _199.fa_layers_c.y, _199.fa_layers_d.xyz, _199.fa_tr_a.x, _199.fa_tr_a.y, _199.fa_tr_b.xyz, _199.fa_tr_a.z, _199.fa_layers_e.x, _199.fa_layers_e.y, _199.fa_layers_e.z, _199.fa_layers_f.xyz, _199.fa_layers_e.w, _986 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _199 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], sampler fa_smp [[sampler(0)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _834 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _834 = -_834;\n    }\n    float2 param = in.fa_uv;\n    float2 _616 = fa_retro_uv(param, _199, gl_FragCoord);\n    bool _624 = _199.fa_stereo_px.x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199.fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199.fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199.fa_camera_pos;\n    }\n    float3 _646 = fast::normalize(_633.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _834, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _834, in.fa_world_tangent, _616, in.fa_vertex_color, _646, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _199, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _661 = fast::normalize(param_3.normal);\n    float3 _676 = fast::normalize(float3(dot(in.fa_pre_r0, _661), dot(in.fa_pre_r1, _661), dot(in.fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / float2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _731 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
