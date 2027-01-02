{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "metal_macos",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float dark;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _718, thread float4& gl_FragCoord)\n{\n    float2 _6861;\n    if (_718.fa_retro_b.z > 0.5)\n    {\n        _6861 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6861 = uv;\n    }\n    return _6861;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _1655 = _718.fa_cl_info.x < 0.0;\n    bool _1662;\n    if (!_1655)\n    {\n        _1662 = _718.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _1662 = _1655;\n    }\n    bool _1670;\n    if (!_1662)\n    {\n        _1670 = _718.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _1670 = _1662;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = _718.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    bool _1684;\n    if (!_1677)\n    {\n        _1684 = _718.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _1684 = _1677;\n    }\n    if (_1684)\n    {\n        return float4(0.0);\n    }\n    float4 _1694 = float4(world_pos, 1.0);\n    float _1700 = dot(_718.fa_cl_vpw, _1694);\n    if (!(_1700 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _1722 = float2(dot(_718.fa_cl_vpx, _1694), dot(_718.fa_cl_vpy, _1694)) / float2(_1700);\n    int _1726 = int(_718.fa_cl_grid.x);\n    int _1730 = int(_718.fa_cl_grid.y);\n    int param = (int(_718.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_718.fa_cl_fwd.xyz, world_pos) + _718.fa_cl_fwd.w, _718.fa_cl_grid.w) / _718.fa_cl_grid.w) * _718.fa_cl_grid.z)), 0, int(_718.fa_cl_info.y) - 1) * _1730) + clamp(int(floor(((_1722.y * 0.5) + 0.5) * _718.fa_cl_grid.y)), 0, _1730 - 1)) * _1726)) + clamp(int(floor(((_1722.x * 0.5) + 0.5) * _718.fa_cl_grid.x)), 0, _1726 - 1);\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float3 param = world_pos;\n    float4 _1806 = fa_cluster_texel(param, _718, fa_light_tex, fa_shadow_smp);\n    return int2(int(_1806.x), int(_1806.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6142 = dot(_718.fa_ct_fwd.xyz, world_pos) + _718.fa_ct_fwd.w;\n    float _6145 = fwidth(_6142);\n    bool _6148 = _718.fa_ct_b.y > 0.5;\n    bool _6155;\n    if (!_6148)\n    {\n        _6155 = _718.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6155 = _6148;\n    }\n    if (_6155)\n    {\n        fa_rt_slope = fast::min(1.5 * _6145, 0.100000001490116119384765625 * _6142);\n    }\n    fa_cl_ndir = int(_718.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6170 = fa_cluster_lookup(param, _718, fa_light_tex, fa_shadow_smp);\n    fa_cl_slot = _6170.x;\n    fa_cl_local = _6170.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _6429;\n    if (info.x < 0.0)\n    {\n        _6429 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6429 = info.x;\n    }\n    int _6440 = int(_6429);\n    int param = _6440 + (level0 >> 1);\n    float4 _6447 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _6452;\n    if ((level0 & 1) == 0)\n    {\n        _6452 = _6447.xy;\n    }\n    else\n    {\n        _6452 = _6447.zw;\n    }\n    float2 _6471 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _6474 = fract(uv);\n    float2 _6488 = fast::min(floor((_6474 * _6471) * float2(0.0078125)), ceil(_6471 * float2(0.0078125)) - float2(1.0));\n    int _6504 = (int(_6452.x) + (int(_6488.y) * int(_6452.y))) + int(_6488.x);\n    int param_1 = (_6440 + 8) + (_6504 >> 2);\n    float4 _6512 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _6515 = _6504 & 3;\n    float _6519;\n    if (_6515 == 0)\n    {\n        _6519 = _6512.x;\n    }\n    else\n    {\n        float _6527;\n        if (_6515 == 1)\n        {\n            _6527 = _6512.y;\n        }\n        else\n        {\n            float _6535;\n            if (_6515 == 2)\n            {\n                _6535 = _6512.z;\n            }\n            else\n            {\n                _6535 = _6512.w;\n            }\n            _6527 = _6535;\n        }\n        _6519 = _6527;\n    }\n    float _6549 = fast::max(_6519 - 1.0, 0.0);\n    float _6554 = floor(_6549 * 0.000244140625);\n    float _6559 = _6549 - (_6554 * 4096.0);\n    float _6563 = floor(_6559 * 0.015625);\n    int _6573 = int(_6554);\n    float2 _6584 = float2(max((int2(info.yz + float2(0.5)) >> int2(_6573)), int2(1)));\n    return float4((((float2(_6559 - (_6563 * 64.0), _6563) * 136.0) + float2(4.0)) + fast::clamp((_6474 * _6584) - (fast::min(float2(int2(_6488 + float2(0.5)) >> int2(max((_6573 - level0), 0))), ceil(_6584 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _6584 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _6640 = dx * info.yz;\n    float2 _6645 = dy * info.yz;\n    float _6649 = dot(_6640, _6640);\n    float _6653 = dot(_6645, _6645);\n    float _6674 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _6683 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_6649, _6653), fast::max(_6649, _6653) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _6674);\n    float _6686 = floor(_6683);\n    weight = _6683 - _6686;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6686);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_6686 + 1.0, _6674));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _6713 = dx * tap.zw;\n    float2 _6718 = dy * tap.zw;\n    float _6726 = fast::max(length(_6713), length(_6718)) * side;\n    float _6730;\n    if (_6726 > 4.0)\n    {\n        _6730 = 4.0 / _6726;\n    }\n    else\n    {\n        _6730 = 1.0;\n    }\n    return float4(_6713 * _6730, _6718 * _6730);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _6772 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _6778 = fast::min(_6772, float2(128.0) - _6772);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_6778.x, _6778.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _6845 = fa_linear_to_srgb(param);\n        c = _6845;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _6853 = fa_srgb_to_linear(param_1);\n            c = _6853;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _525;\n    if (bool(i.front_facing))\n    {\n        _525 = i.world_normal;\n    }\n    else\n    {\n        _525 = -i.world_normal;\n    }\n    float3 _549 = fast::normalize(i.world_tangent.xyz - (_525 * dot(_525, i.world_tangent.xyz)));\n    float3 _576 = fast::normalize(((_549 * m.x) + ((cross(_525, _549) * i.world_tangent.w) * m.y)) + (_525 * m.z));\n    float3 _579;\n    if (bool(i.front_facing))\n    {\n        _579 = _576;\n    }\n    else\n    {\n        _579 = -_576;\n    }\n    return _579;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _6990 = dfdx(i.uv);\n    float2 _6994 = dfdy(i.uv);\n    float4 base_t;\n    if (_718.fa_vt[0].z > 0.5)\n    {\n        float4 param = _718.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6990;\n        float2 param_3 = _6994;\n        float param_4 = _718.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _6990;\n        float2 param_9 = _6994;\n        float4 param_10 = param_5;\n        float param_11 = _718.fa_vt[0].w;\n        float4 _7034 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6990;\n        float2 param_13 = _6994;\n        float4 param_14 = param_6;\n        float param_15 = _718.fa_vt[0].w;\n        float4 _7045 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_7034.xy, _7034.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_7045.xy, _7045.zw)), float4(param_7));\n        if (_718.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _718.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_718.fa_env_horizon.w));\n    }\n    float param_19 = _718.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7104 = fa_tex_fix(param_21, param_22);\n    float4 _12409 = base_t;\n    _12409.x = _7104.x;\n    _12409.y = _7104.y;\n    _12409.z = _7104.z;\n    base_t = _12409;\n    float4 _7118 = (_12409 * _718.fa_base_color) * i.vertex_color;\n    float3 _12134 = i.world_normal;\n    float2 _12157 = float2(0.0);\n    if (_718.fa_maps.z > 0.5)\n    {\n        float2 _7138 = dfdx(i.uv);\n        float2 _7142 = dfdy(i.uv);\n        float4 normal_t;\n        if (_718.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _718.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7138;\n            float2 param_26 = _7142;\n            float param_27 = _718.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _7138;\n            float2 param_32 = _7142;\n            float4 param_33 = param_28;\n            float param_34 = _718.fa_vt[1].w;\n            float4 _7181 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7138;\n            float2 param_36 = _7142;\n            float4 param_37 = param_29;\n            float param_38 = _718.fa_vt[1].w;\n            float4 _7192 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_7181.xy, _7181.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_7192.xy, _7192.zw)), float4(param_30));\n            if (_718.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _718.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_718.fa_env_horizon.w));\n        }\n        float param_42 = _718.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7251 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7251 * 2.0) - float3(1.0);\n        bool _7258 = _718.fa_layers_f.w > 0.5;\n        bool _7265;\n        if (_7258)\n        {\n            _7265 = _718.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _7265 = _7258;\n        }\n        if (_7265)\n        {\n            _12157 = m.xy;\n        }\n        else\n        {\n            float3 _7274 = m;\n            float2 _7276 = _7274.xy * _718.fa_maps.x;\n            float3 _12418 = _7274;\n            _12418.x = _7276.x;\n            _12418.y = _7276.y;\n            m = _12418;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12418;\n            _12134 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7290 = dfdx(i.uv);\n    float2 _7294 = dfdy(i.uv);\n    float4 mrt;\n    if (_718.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _718.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7290;\n        float2 param_51 = _7294;\n        float param_52 = _718.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _7290;\n        float2 param_57 = _7294;\n        float4 param_58 = param_53;\n        float param_59 = _718.fa_vt[2].w;\n        float4 _7333 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7290;\n        float2 param_61 = _7294;\n        float4 param_62 = param_54;\n        float param_63 = _718.fa_vt[2].w;\n        float4 _7344 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_7333.xy, _7333.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_7344.xy, _7344.zw)), float4(param_55));\n        if (_718.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _718.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_718.fa_env_horizon.w));\n    }\n    float param_67 = _718.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7402 = fa_tex_fix(param_69, param_70);\n    float4 _12422 = mrt;\n    _12422.x = _7402.x;\n    _12422.y = _7402.y;\n    _12422.z = _7402.z;\n    mrt = _12422;\n    float2 _7426 = dfdx(i.uv);\n    float2 _7430 = dfdy(i.uv);\n    float4 occ_t;\n    if (_718.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _718.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7426;\n        float2 param_74 = _7430;\n        float param_75 = _718.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _7426;\n        float2 param_80 = _7430;\n        float4 param_81 = param_76;\n        float param_82 = _718.fa_vt[3].w;\n        float4 _7469 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7426;\n        float2 param_84 = _7430;\n        float4 param_85 = param_77;\n        float param_86 = _718.fa_vt[3].w;\n        float4 _7480 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_7469.xy, _7469.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_7480.xy, _7480.zw)), float4(param_78));\n        if (_718.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _718.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_718.fa_env_horizon.w));\n    }\n    float param_90 = _718.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7539 = fa_tex_fix(param_92, param_93);\n    float2 _7551 = dfdx(i.uv);\n    float2 _7555 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_718.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _718.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7551;\n        float2 param_97 = _7555;\n        float param_98 = _718.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _7551;\n        float2 param_103 = _7555;\n        float4 param_104 = param_99;\n        float param_105 = _718.fa_vt[4].w;\n        float4 _7594 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7551;\n        float2 param_107 = _7555;\n        float4 param_108 = param_100;\n        float param_109 = _718.fa_vt[4].w;\n        float4 _7605 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_7594.xy, _7594.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_7605.xy, _7605.zw)), float4(param_101));\n        if (_718.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _718.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_718.fa_env_horizon.w));\n    }\n    if (_718.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _718.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7675 = fa_tex_fix(param_115, param_116);\n    float _12139 = _718.fa_layers_a.x;\n    float _12140 = _718.fa_layers_a.y;\n    float _12143 = _718.fa_layers_a.z;\n    float _12142 = _718.fa_layers_b.w;\n    float _12145 = _718.fa_layers_c.x;\n    if (_718.fa_layers_c.z > 0.5)\n    {\n        if (mod(_718.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _12139 *= _7539.y;\n            _12140 *= _7539.z;\n            _12142 *= occ_t.w;\n        }\n        if (_718.fa_layers_c.z > 1.5)\n        {\n            _12143 *= mrt.x;\n            _12145 *= mrt.w;\n        }\n    }\n    return Surface{ _7118.xyz, _7118.w, _12134, fast::clamp(_718.fa_pbr.x * _7402.z, 0.0, 1.0), fast::clamp(_718.fa_pbr.y * _7402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_718.fa_maps.y * (_7539.x - 1.0)), _718.fa_emissive.xyz + (_718.fa_model_emissive.xyz * _7675), _12139, _12140, _718.fa_layers_b.xyz, _12142, _12143, _718.fa_layers_a.w, _12145, _718.fa_layers_c.y, _718.fa_layers_d.xyz, _718.fa_tr_a.x, _718.fa_tr_a.y, _718.fa_tr_b.xyz, _718.fa_tr_a.z, _718.fa_layers_e.x, _718.fa_layers_e.y, _718.fa_layers_e.z, _718.fa_layers_f.xyz, _718.fa_layers_e.w, _12157 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _10547 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _10552;\n    if ((level0 & 1) == 0)\n    {\n        _10552 = _10547.xy;\n    }\n    else\n    {\n        _10552 = _10547.zw;\n    }\n    float2 _10571 = float2(max((int2(g0.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _10585 = fast::min(floor((uv * _10571) * float2(0.0078125)), ceil(_10571 * float2(0.0078125)) - float2(1.0));\n    int _10601 = (int(_10552.x) + (int(_10585.y) * int(_10552.y))) + int(_10585.x);\n    int param_1 = (base_levels + 8) + (_10601 >> 2);\n    float4 _10609 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _10612 = _10601 & 3;\n    float _10616;\n    if (_10612 == 0)\n    {\n        _10616 = _10609.x;\n    }\n    else\n    {\n        float _10624;\n        if (_10612 == 1)\n        {\n            _10624 = _10609.y;\n        }\n        else\n        {\n            float _10632;\n            if (_10612 == 2)\n            {\n                _10632 = _10609.z;\n            }\n            else\n            {\n                _10632 = _10609.w;\n            }\n            _10624 = _10632;\n        }\n        _10616 = _10624;\n    }\n    float _10646 = fast::max(_10616 - 1.0, 0.0);\n    float _10650 = floor(_10646 * 0.000244140625);\n    float _10655 = _10646 - (_10650 * 4096.0);\n    float _10659 = floor(_10655 * 0.015625);\n    int _10669 = int(_10650);\n    float2 _10680 = float2(max((int2(g0.yz + float2(0.5)) >> int2(_10669)), int2(1)));\n    return float4(((float2(_10655 - (_10659 * 64.0), _10659) * 136.0) + float2(4.0)) + fast::clamp((uv * _10680) - (fast::min(float2(int2(_10585 + float2(0.5)) >> int2(max((_10669 - level0), 0))), ceil(_10680 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _10680);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _10730 = int(_718.fa_retro_b.w + 0.5);\n    int param = _10730 - 1;\n    float4 _10735 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = _10730;\n    float4 _10740 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _10730 + 1;\n    float4 _10745 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = _10730 + 2;\n    float4 _10750 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    int param_4 = _10730 + 3;\n    float4 _10755 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n    int param_5 = _10730 + 4;\n    float4 _10760 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n    float4 _10766 = float4(world, 1.0);\n    float _10773 = dot(_10740, _10766);\n    float3 _10780 = dfdx(world);\n    float3 _10783 = dfdy(world);\n    float2 _10788 = _10755.xy;\n    float2 _10791 = (float3(dot(_10735, _10766), _10773, dot(_10745, _10766)).xz * _10788) + float2(0.5);\n    bool _10795 = any(_10791 < float2(0.0));\n    bool _10802;\n    if (!_10795)\n    {\n        _10802 = any(_10791 > float2(1.0));\n    }\n    else\n    {\n        _10802 = _10795;\n    }\n    if (_10802)\n    {\n        return;\n    }\n    float3 _10808 = _10735.xyz;\n    float3 _10812 = _10745.xyz;\n    float2 _10820 = _10750.yz;\n    float2 _10821 = (float2(dot(_10808, _10780), dot(_10812, _10780)) * _10788) * _10820;\n    float2 _10837 = (float2(dot(_10808, _10783), dot(_10812, _10783)) * _10788) * _10820;\n    float _10841 = dot(_10821, _10821);\n    float _10845 = dot(_10837, _10837);\n    float4 param_6 = _10750;\n    int param_7 = int(_10750.x + 0.5);\n    float2 param_8 = _10791;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10841, _10845), fast::max(_10841, _10845) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10755.z - 1.0));\n    float4 _10878 = fa_ground_page(param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp);\n    float2 _10883 = _10878.xy - float2(0.5);\n    float2 _10886 = floor(_10883);\n    int2 _10887 = int2(_10886);\n    float2 _10898 = _10883 - _10886;\n    float4 _10905 = fa_emissive_tex.read(uint2(_10887), 0);\n    float4 _10913 = fa_emissive_tex.read(uint2((_10887 + int2(1, 0))), 0);\n    float4 _10921 = fa_emissive_tex.read(uint2((_10887 + int2(0, 1))), 0);\n    float4 _10929 = fa_emissive_tex.read(uint2((_10887 + int2(1))), 0);\n    int2 _10936 = _10887 + int2(int(_10750.w + 0.5), 0);\n    float4 _10938 = fa_emissive_tex.read(uint2(_10936), 0);\n    float4 _10948 = fa_emissive_tex.read(uint2((_10936 + int2(1, 0))), 0);\n    float4 _10958 = fa_emissive_tex.read(uint2((_10936 + int2(0, 1))), 0);\n    float4 _10968 = fa_emissive_tex.read(uint2((_10936 + int2(1))), 0);\n    float _10979 = ((_10905.w * 65280.0) + (_10938.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10988 = ((_10913.w * 65280.0) + (_10948.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10997 = ((_10921.w * 65280.0) + (_10958.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11006 = ((_10929.w * 65280.0) + (_10968.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11013 = _10898.x;\n    float _11021 = _10898.y;\n    float _11024 = _10760.y;\n    float _11039 = 1.0 - smoothstep(0.0, _718.fa_leaf_b.w, (_10773 - (_10760.x + (mix(mix(_10979, _10988, _11013), mix(_10997, _11006, _11013), _11021) * _11024))) * _10760.z);\n    if (_11039 <= 0.0)\n    {\n        return;\n    }\n    float4 _11050 = float4(_11013);\n    float4 _11060 = float4(_11021);\n    float4 _11061 = mix(mix(_10905, _10913, _11050), mix(_10921, _10929, _11050), _11060);\n    float4 _11078 = mix(mix(_10938, _10948, _11050), mix(_10958, _10968, _11050), _11060);\n    float2 _11088 = float2(1.0) / fast::max(_10788 * _10878.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _11126 = (_11078.xy * 2.0) - float2(1.0);\n    float3 _11146 = (fast::normalize(float3(-((mix(_10988 - _10979, _11006 - _10997, _11021) * _11024) / _11088.x), 1.0, -((mix(_10997 - _10979, _11006 - _10988, _11013) * _11024) / _11088.y))) * sqrt(fast::max(1.0 - dot(_11126, _11126), 0.0))) + float3(_11126.x, 0.0, _11126.y);\n    float3 _11171;\n    if (_10755.w > 0.5)\n    {\n        float3 param_10 = _11061.xyz;\n        float param_11 = 1.0;\n        float3 _11178 = fa_tex_fix(param_10, param_11);\n        _11171 = _11178;\n    }\n    else\n    {\n        _11171 = _11061.xyz;\n    }\n    float3 _11184 = float3(_11039);\n    s.albedo = mix(s.albedo, _11171, _11184);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_10808 * _11146.x) + (_10740.xyz * _11146.y)) + (_10812 * _11146.z)), _11184));\n    s.roughness = mix(s.roughness, _11078.z, _11039);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _1886 = rect.zw - rect.xy;\n    float2 _1890 = _1886 * atlas;\n    float2 _1894 = ddx * _1890;\n    float2 _1898 = ddy * _1890;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _1886)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_1894, _1894), dot(_1898, _1898)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _1931 = _718.fa_counts.y < 0.5;\n    bool _1938;\n    if (!_1931)\n    {\n        _1938 = _718.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _1938 = _1931;\n    }\n    if (_1938)\n    {\n        return;\n    }\n    float3 _1944 = dfdx(world_pos);\n    float3 _1947 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _1951 = fa_cluster_texel(param, _718, fa_light_tex, fa_shadow_smp);\n    int _1955 = int(_1951.w);\n    if (_1955 < 1)\n    {\n        return;\n    }\n    int _1965 = int(_718.fa_counts.y + 0.5);\n    int param_1 = _1965;\n    float4 _1969 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    float2 _1972 = _1969.yz;\n    int _1976 = int(_1969.w);\n    int param_2 = _1965 + 1;\n    float4 _1981 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1982 = _1981.x;\n    int _1988 = int(_718.fa_counts.w + 0.5) - 1;\n    int _1992 = int(_1951.z);\n    float3 _2257;\n    for (int k = 0; k < _1955; k++)\n    {\n        int _2005 = _1992 + k;\n        int param_3 = _1976 + (_2005 >> 2);\n        int _2022 = (_1965 + 2) + (int(fa_light_texel(param_3, fa_light_tex, fa_shadow_smp)[_2005 & 3]) * 7);\n        int param_4 = _2022 + 6;\n        float4 _2027 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        if (((int(_2027.w + 0.5) >> _1988) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2022;\n        float4 _2042 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        int param_6 = _2022 + 1;\n        float4 _2047 = fa_light_texel(param_6, fa_light_tex, fa_shadow_smp);\n        int param_7 = _2022 + 2;\n        float4 _2052 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n        float3 _2055 = _2042.xyz;\n        float _2060 = dot(_2055, world_pos) + _2042.w;\n        float3 _2062 = _2047.xyz;\n        float _2067 = dot(_2062, world_pos) + _2047.w;\n        float3 _2069 = _2052.xyz;\n        float _2074 = dot(_2069, world_pos) + _2052.w;\n        bool _2079 = abs(_2060) > 0.5;\n        bool _2087;\n        if (!_2079)\n        {\n            _2087 = abs(_2067) > 0.5;\n        }\n        else\n        {\n            _2087 = _2079;\n        }\n        bool _2095;\n        if (!_2087)\n        {\n            _2095 = abs(_2074) > 0.5;\n        }\n        else\n        {\n            _2095 = _2087;\n        }\n        if (_2095)\n        {\n            continue;\n        }\n        float _2110 = fast::clamp(dot(geo_normal, fast::normalize(_2069)) * _2027.z, 0.0, 1.0);\n        if (_2110 <= 0.0)\n        {\n            continue;\n        }\n        float _2130 = (fast::clamp((0.5 - abs(_2074)) * 10.0, 0.0, 1.0) * _2110) * _2027.x;\n        float2 _2138 = float2(_2060 + 0.5, 0.5 - _2067);\n        float2 _2148 = float2(dot(_2055, _1944), dot(_2062, _1944));\n        float2 _2158 = float2(dot(_2055, _1947), dot(_2062, _1947));\n        int param_8 = _2022 + 5;\n        float4 _2163 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp);\n        int param_9 = _2022 + 3;\n        float4 _2168 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        int param_10 = _2022 + 4;\n        float4 _2173 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n        float tex_a = 1.0;\n        float3 col = _2163.xyz;\n        bool _2183 = _2168.z > _2168.x;\n        if (_2183)\n        {\n            float4 param_11 = _2168;\n            float2 param_12 = _2138;\n            float2 param_13 = _1972;\n            float2 param_14 = _2148;\n            float2 param_15 = _2158;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_1982 > 0.5) && (_1982 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2209 = fa_dc_to_linear(param_16);\n                float4 _12235 = tx;\n                _12235.x = _2209.x;\n                _12235.y = _2209.y;\n                _12235.z = _2209.z;\n                tx = _12235;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2130 * tex_a) * _2163.w, 0.0, 1.0)));\n        if (_2173.z > _2173.x)\n        {\n            float4 param_17 = _2173;\n            float2 param_18 = _2138;\n            float2 param_19 = _1972;\n            float2 param_20 = _2148;\n            float2 param_21 = _2158;\n            float4 _2253 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_1982 > 1.5)\n            {\n                float3 param_22 = _2253.xyz;\n                float3 _2263 = fa_dc_to_srgb(param_22);\n                _2257 = _2263;\n            }\n            else\n            {\n                _2257 = _2253.xyz;\n            }\n            float3 _2272 = (_2257 * 2.0) - float3(1.0);\n            float2 _2277 = _2272.xy * _2027.y;\n            float3 _2299 = (fast::normalize(_2055) * _2277.x) + (fast::normalize(_2062) * _2277.y);\n            float3 _2302 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2302, fast::normalize((_2302 * fast::max(_2272.z, 0.0500000007450580596923828125)) + (_2299 - (_2302 * dot(_2302, _2299)))), float3(fast::clamp(_2130 * (_2183 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    bool _8010 = ix < org.x;\n    bool _8019;\n    if (!_8010)\n    {\n        _8019 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8019 = _8010;\n    }\n    bool _8027;\n    if (!_8019)\n    {\n        _8027 = iz < org.y;\n    }\n    else\n    {\n        _8027 = _8019;\n    }\n    bool _8036;\n    if (!_8027)\n    {\n        _8036 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8036 = _8027;\n    }\n    if (_8036)\n    {\n        return 0.0;\n    }\n    int _8046 = ((ix & 31) * 32) + (iz & 31);\n    int _8051 = base + (_8046 >> 2);\n    float4 _8062 = fa_light_tex.read(uint2(int2(_8051 & 1023, _8051 >> 10)), 0);\n    int _8065 = _8046 & 3;\n    float _8069;\n    if (_8065 == 0)\n    {\n        _8069 = _8062.x;\n    }\n    else\n    {\n        float _8077;\n        if (_8065 == 1)\n        {\n            _8077 = _8062.y;\n        }\n        else\n        {\n            float _8085;\n            if (_8065 == 2)\n            {\n                _8085 = _8062.z;\n            }\n            else\n            {\n                _8085 = _8062.w;\n            }\n            _8077 = _8085;\n        }\n        _8069 = _8077;\n    }\n    return float(y < (_8069 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    if (_718.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8115 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8120 = _8115.xz - float2(0.5);\n    float2 _8123 = floor(_8120);\n    float2 _8127 = _8120 - _8123;\n    int _8131 = int(_8123.x);\n    int _8135 = int(_8123.y);\n    int _8139 = int(_718.fa_weather3.x);\n    int2 _8147 = int2(int(_718.fa_weather3.y), int(_718.fa_weather3.z));\n    int param = _8131;\n    int param_1 = _8135;\n    float _8155 = _8115.y;\n    float param_2 = _8155;\n    int param_3 = _8139;\n    int2 param_4 = _8147;\n    int _8163 = _8131 + 1;\n    int param_5 = _8163;\n    int param_6 = _8135;\n    float param_7 = _8155;\n    int param_8 = _8139;\n    int2 param_9 = _8147;\n    int _8177 = _8135 + 1;\n    int param_10 = _8131;\n    int param_11 = _8177;\n    float param_12 = _8155;\n    int param_13 = _8139;\n    int2 param_14 = _8147;\n    int param_15 = _8163;\n    int param_16 = _8177;\n    float param_17 = _8155;\n    int param_18 = _8139;\n    int2 param_19 = _8147;\n    float _8207 = _8127.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_light_tex, fa_shadow_smp), _8207), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_light_tex, fa_shadow_smp), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_light_tex, fa_shadow_smp), _8207), _8127.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _718)\n{\n    return _718.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _7797 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _7807 = _7797 + float3(dot(_7797, _7797.yzx + float3(33.3300018310546875)));\n    return fract((_7807.x + _7807.y) * _7807.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _7821 = floor(p);\n    float2 _7824 = fract(p);\n    float2 _7832 = (_7824 * _7824) * (float2(3.0) - (_7824 * 2.0));\n    float2 _7837 = mod(_7821, float2(period));\n    float2 _7844 = mod(_7821 + float2(1.0), float2(period));\n    float2 param = _7837;\n    float2 param_1 = float2(_7844.x, _7837.y);\n    float _7856 = _7832.x;\n    float2 param_2 = float2(_7837.x, _7844.y);\n    float2 param_3 = _7844;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _7856), mix(fa_hash21(param_2), fa_hash21(param_3), _7856), _7832.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _718)\n{\n    float _7899 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_7899 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _7907 = xz * 3.0;\n    float2 _7913 = mod(floor(_7907), float2(3840.0));\n    float2 param = _7913 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _7931 = fract(_7907) - float2(0.5);\n    float2 param_1 = _7913 + float2(3.0);\n    float2 param_2 = _7913 + float2(29.0);\n    float2 _7949 = _7931 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _7913 + float2(17.0);\n    float _7961 = fract((_718.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _7964 = length(_7949);\n    float _7969 = _7964 - (_7961 * 0.3499999940395355224609375);\n    return (_7949 / float2(fast::max(_7964, 9.9999997473787516355514526367188e-05))) * ((sin(_7969 * 70.0) * (((1.0 - _7961) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_7969)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_7931.x), abs(_7931.y))))) * _7899);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_world_pos)\n{\n    float _8223 = fast::clamp(_718.fa_weather.x, 0.0, 1.0);\n    float wet = _8223;\n    float _8227 = fast::clamp(_718.fa_weather.y, 0.0, 1.0);\n    float snow = _8227;\n    float _8231 = fast::clamp(_718.fa_weather.w, 0.0, 1.0);\n    float pud = _8231;\n    if (((_8223 <= 0.0) && (_8227 <= 0.0)) && (_8231 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8249 = 1.0 - fa_shelter(param, _718, fa_light_tex, fa_shadow_smp, fa_world_pos);\n    float _8251 = wet;\n    float _8252 = _8251 * _8249;\n    wet = _8252;\n    float _8254 = snow;\n    float _8255 = _8254 * _8249;\n    snow = _8255;\n    float _8257 = pud;\n    float _8258 = _8257 * _8249;\n    pud = _8258;\n    if (((_8252 <= 0.0) && (_8255 <= 0.0)) && (_8258 <= 0.0))\n    {\n        return;\n    }\n    float3 _8273 = s.normal;\n    float _8277 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8273).y);\n    float _8280 = s.metallic;\n    float _8282 = 1.0 - fast::clamp(_8280, 0.0, 1.0);\n    float _8286 = 1.0 - _8277;\n    float _8287 = wet * _8286;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8287) * _8282));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8287);\n    float _8310 = (0.300000011920928955078125 * _8287) * _8282;\n    if (_8310 > s.clearcoat)\n    {\n        s.clearcoat = _8310;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8323;\n    if (pud > 0.0)\n    {\n        _8323 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8323 = 0.0;\n    }\n    if (_8323 > 0.0)\n    {\n        float2 _8341 = fa_world_pos.xz + fa_weather_origin(_718);\n        float2 param_1 = _8341 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_8341 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8375 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8323) * _8286;\n        if (_8375 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8375));\n            float _8390 = fast::clamp(_718.fa_weather2.x, 0.0, 1.0);\n            if (_8390 > 0.0)\n            {\n                float2 param_5 = _8341;\n                float param_6 = _8390;\n                float param_7 = fa_footprint;\n                float2 _8402 = fa_ripples(param_5, param_6, param_7, _718);\n                n += (float3(_8402.x, 0.0, _8402.y) * _8375);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8375));\n            s.metallic *= (1.0 - _8375);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8375);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8375);\n            s.clearcoat = fast::max(s.clearcoat, _8375);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_718.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8277 * 0.949999988079071044921875));\n    s.metallic *= _8286;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8277);\n    s.clearcoat *= _8286;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _9110 = float(3 << rootLevel);\n    float span = _9110;\n    float3 _9116 = floor(rel / float3(_9110));\n    bool _9119 = any(_9116 < float3(0.0));\n    bool _9127;\n    if (!_9119)\n    {\n        _9127 = any(_9116 >= dims);\n    }\n    else\n    {\n        _9127 = _9119;\n    }\n    if (_9127)\n    {\n        return 0;\n    }\n    int _9147 = int((_9116.x + (dims.x * (_9116.y + (dims.y * _9116.z)))) + 0.5);\n    int param = base + (_9147 / 4);\n    int code = int(fa_light_texel(param, fa_light_tex, fa_shadow_smp)[_9147 & 3]);\n    float3 org = _9116 * span;\n    int _9165 = rootLevel + 2;\n    for (int k = 0; (k < _9165) && (code > 0); k++)\n    {\n        float _9178 = span;\n        float _9179 = _9178 * 0.5;\n        span = _9179;\n        float3 _9181 = org;\n        float3 _9186 = step(_9181 + float3(_9179), rel);\n        org = _9181 + (_9186 * _9179);\n        int _9204 = int(((_9186.x + (2.0 * _9186.y)) + (4.0 * _9186.z)) + 0.5);\n        int param_1 = (base + code) + (_9204 / 4);\n        code = int(fa_light_texel(param_1, fa_light_tex, fa_shadow_smp)[_9204 & 3]);\n    }\n    int _9221;\n    if (code < 0)\n    {\n        _9221 = -code;\n    }\n    else\n    {\n        _9221 = 0;\n    }\n    return _9221;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5562 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5565 = _5562.x;\n    float _5567 = _5562.z;\n    float2 e = float2(_5565, _5567);\n    if (_5562.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5567)) * ((_5565 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5565)) * ((_5567 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _9236 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9244 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9252 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _9256 = fast::max(_9236.w, 9.9999997473787516355514526367188e-05);\n    float3 _9264 = (fa_world_pos - _9236.xyz) / float3(_9256);\n    int _9271 = region + int(_9252.x + 0.5);\n    int param_3 = _9271;\n    float3 param_4 = _9264;\n    float3 param_5 = _9244.xyz;\n    int param_6 = int(_9244.w + 0.5);\n    int _9285 = fa_pv_find(param_3, param_4, param_5, param_6, fa_light_tex, fa_shadow_smp);\n    if (_9285 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _9299 = _9264 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9303 = _9271 + _9285;\n    int param_7 = _9303;\n    float4 _9305 = fa_light_texel(param_7, fa_light_tex, fa_shadow_smp);\n    bool _9309 = _9305.x < 0.0;\n    int _9312;\n    if (_9309)\n    {\n        _9312 = min(int(_9305.y + 0.5), 8);\n    }\n    else\n    {\n        _9312 = 1;\n    }\n    float _9326 = 0.3257350027561187744140625 * n.y;\n    float _9330 = 0.3257350027561187744140625 * n.z;\n    float _9334 = 0.3257350027561187744140625 * n.x;\n    float _9341 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9348 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9357 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9364 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9377 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9387 = 8 + int(_9252.w);\n    int _9399;\n    float _9555;\n    float _9568;\n    float _9582;\n    for (int i = 0; i < _9312; i++)\n    {\n        if (_9309)\n        {\n            int param_8 = (_9303 + 1) + (i / 4);\n            _9399 = int(fa_light_texel(param_8, fa_light_tex, fa_shadow_smp)[i & 3]);\n        }\n        else\n        {\n            _9399 = _9285;\n        }\n        float4 brick = _9305;\n        if (_9309)\n        {\n            int param_9 = _9271 + _9399;\n            brick = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n        }\n        int _9432 = int(brick.x + 0.5);\n        int _9435 = _9432 & 15;\n        float _9439 = float(1 << _9435);\n        bool _9442 = !_9309;\n        bool _9448;\n        if (_9442)\n        {\n            _9448 = (_9432 & 16) != 0;\n        }\n        else\n        {\n            _9448 = _9442;\n        }\n        bool _9452 = (_9432 & 32) != 0;\n        float3 spot = _9264;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9309)\n        {\n            float3 _9461 = spot;\n            float3 _9470 = fast::clamp(_9461, brick.yzw, brick.yzw + float3(3.0 * _9439));\n            float _9477 = 1.0 - (length(_9461 - _9470) / _9439);\n            within = _9477;\n            spot = _9470;\n            if (!(_9477 > 0.0))\n            {\n                continue;\n            }\n            float _9487 = 1.0 - within;\n            pull = within / fast::max(_9487 * _9487, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9256 * _9439;\n            info.x = float(_9435);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _9514 = (spot - brick.yzw) / float3(_9439);\n        float3 _9517 = floor(_9514);\n        float3 _9518 = fast::clamp(_9517, float3(0.0), float3(2.0));\n        float3 _9523 = fast::clamp(_9514 - _9518, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _9387; k++)\n        {\n            float _9541 = float(k & 1);\n            float _9545 = float((k >> 1) & 1);\n            float _9549 = float((k >> 2) & 1);\n            if (_9541 > 0.5)\n            {\n                _9555 = _9523.x;\n            }\n            else\n            {\n                _9555 = 1.0 - _9523.x;\n            }\n            if (_9545 > 0.5)\n            {\n                _9568 = _9523.y;\n            }\n            else\n            {\n                _9568 = 1.0 - _9523.y;\n            }\n            if (_9549 > 0.5)\n            {\n                _9582 = _9523.z;\n            }\n            else\n            {\n                _9582 = 1.0 - _9523.z;\n            }\n            float w = (_9555 * _9568) * _9582;\n            float3 _9596 = _9518 + float3(_9541, _9545, _9549);\n            int _9609 = int(((_9596.x + (4.0 * _9596.y)) + (16.0 * _9596.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9271 + _9399) + 1) + (_9609 / 4);\n                blocks = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            }\n            int _9629 = int(blocks[_9609 & 3]);\n            if (_9629 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9629 < 0))\n            {\n                continue;\n            }\n            float2 _9656 = float2(float(_9629 % 102) * 10.0, 1024.0 + (float(_9629 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_9452)\n            {\n                float2 param_11 = _9656 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _9679 = ((_9299 - (brick.yzw + (_9596 * _9439))) * _9256) - moved;\n            float _9682 = length(_9679);\n            if (_9682 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _9691 = _9679 / float3(_9682);\n                float _9698 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9691, n)) * 0.5);\n                w *= (_9698 * _9698);\n                if (!_9448)\n                {\n                    float3 param_12 = _9691;\n                    float2 param_13 = (_9656 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _9719 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _9726 = fast::min(_9682 / _9252.y, 1.0);\n                    float _9729 = _9719.x;\n                    if (_9726 > _9729)\n                    {\n                        float _9742 = fast::max(_9719.y - (_9729 * _9729), 0.0);\n                        float _9747 = _9726 - _9729;\n                        float _9756 = _9742 / fast::max(_9742 + (_9747 * _9747), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9756 * _9756) * _9756);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _9656 + float2(0.5, 10.5);\n            float4 _9776 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _9656 + float2(1.5, 10.5);\n            float4 _9781 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _9656 + float2(2.5, 10.5);\n            float4 _9786 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _9656 + float2(3.5, 10.5);\n            float4 _9791 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _9656 + float2(4.5, 10.5);\n            float4 _9796 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _9656 + float2(5.5, 10.5);\n            float4 _9801 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _9656 + float2(6.5, 10.5);\n            here += ((((((((((_9776.xyz * 0.2820948064327239990234375) + (float3(_9776.w, _9781.xy) * _9326)) + (float3(_9781.zw, _9786.x) * _9330)) + (_9786.yzw * _9334)) + (_9791.xyz * _9341)) + (float3(_9791.w, _9796.xy) * _9348)) + (float3(_9796.zw, _9801.x) * _9357)) + (_9801.yzw * _9364)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _9377)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9892 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9892 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9892 / total));\n        weights += _9892;\n        if (_9442 || (_9892 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9517, float3(1.0)), 2.0);\n        }\n        if (_9309 && (_9892 > strongest))\n        {\n            strongest = _9892;\n            spacing = _9256 * _9439;\n            info.x = float(_9435);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _9252.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _9966 = !moving;\n    bool _9973;\n    if (_9966)\n    {\n        _9973 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9973 = _9966;\n    }\n    if (_9973)\n    {\n        return;\n    }\n    float4 _9978 = slot;\n    float _9980 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9978;\n    spacing = _9980;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _9989 = left * layer.w;\n    bool _9992 = !(left > 0.001000000047497451305389404296875);\n    bool _9999;\n    if (!_9992)\n    {\n        _9999 = !(_9989 > 0.0);\n    }\n    else\n    {\n        _9999 = _9992;\n    }\n    if (_9999)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9989);\n    left -= _9989;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _10017 = int(_718.fa_pv.x + 0.5);\n    int _10022 = int(_718.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10022) && (i < 8); i++)\n    {\n        int param = _10017;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10065 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _10065;\n        if (!(_10065.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10022 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _718, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_718.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5542 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5542;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _718)\n{\n    return 1.0 + (3.0 * fast::clamp(_718.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _718, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _5658 = (1.0 - _718.fa_rpa_tile.w) - _718.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _5663 = _718.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_5658 > 0.0005000000237487256526947021484375)\n    {\n        if (_5663)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _718.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _718, fa_env_smp, fa_probe_atlas) * _5658;\n            }\n        }\n        else\n        {\n            amb = _718.fa_ambient.xyz * _5658;\n        }\n    }\n    bool _5714 = _718.fa_rpa_tile.w > 0.0;\n    if (_5714)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _718.fa_rpa_tile.xy;\n            float param_4 = _718.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _718, fa_env_smp, fa_probe_atlas) * _718.fa_rpa_tile.w);\n        }\n    }\n    bool _5745 = _718.fa_rpb_tile.w > 0.0;\n    if (_5745)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _718.fa_rpb_tile.xy;\n            float param_7 = _718.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _718, fa_env_smp, fa_probe_atlas) * _718.fa_rpb_tile.w);\n        }\n    }\n    if ((_5663 || _5714) || _5745)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_718);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8491 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int param_1 = rec + 1;\n    float4 _8496 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = rec + 2;\n    float4 _8501 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    int param_3 = rec + 3;\n    float4 _8506 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n    bool _8509 = _8506.z < 0.5;\n    bool _8517;\n    if (!_8509)\n    {\n        _8517 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8517 = _8509;\n    }\n    if (_8517)\n    {\n        return float3(0.0);\n    }\n    float _8524 = fast::max(_8491.w, 9.9999997473787516355514526367188e-05);\n    float3 _8527 = _8496.xyz;\n    float3 _8531 = _8491.xyz;\n    float3 _8535 = (fa_world_pos - _8531) / float3(_8524);\n    float3 _8544 = fast::min(_8535 + float3(0.5), (_8527 - float3(0.5)) - _8535);\n    float _8553 = fast::min(_8544.x, fast::min(_8544.y, _8544.z));\n    if (!(_8553 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _8568 = _8527 - float3(1.0);\n    float3 _8569 = fast::clamp(_8535, float3(0.0), _8568);\n    float3 _8577 = fast::min(floor(_8569), fast::max(_8527 - float3(2.0), float3(0.0)));\n    float3 _8581 = _8569 - _8577;\n    float3 _8593 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8524));\n    int _8598 = int(_8501.y + 0.5);\n    float _8603 = 0.3257350027561187744140625 * n.y;\n    float _8607 = 0.3257350027561187744140625 * n.z;\n    float _8611 = 0.3257350027561187744140625 * n.x;\n    float _8618 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8625 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8634 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8641 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8654 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _8661 = 8 + int(_8506.w);\n    float _8688;\n    float _8701;\n    float _8715;\n    for (int k = 0; k < _8661; k++)\n    {\n        float _8674 = float(k & 1);\n        float _8678 = float((k >> 1) & 1);\n        float _8682 = float((k >> 2) & 1);\n        if (_8674 > 0.5)\n        {\n            _8688 = _8581.x;\n        }\n        else\n        {\n            _8688 = 1.0 - _8581.x;\n        }\n        if (_8678 > 0.5)\n        {\n            _8701 = _8581.y;\n        }\n        else\n        {\n            _8701 = 1.0 - _8581.y;\n        }\n        if (_8682 > 0.5)\n        {\n            _8715 = _8581.z;\n        }\n        else\n        {\n            _8715 = 1.0 - _8581.z;\n        }\n        float _8725 = (_8688 * _8701) * _8715;\n        if (!(_8725 > 0.0))\n        {\n            continue;\n        }\n        float3 _8738 = fast::min(_8577 + float3(_8674, _8678, _8682), _8568);\n        int _8758 = int(((_8501.x + _8738.x) + (_8496.x * (_8738.y + (_8496.y * _8738.z)))) + 0.5);\n        float2 _8772 = float2(float(_8758 % _8598) * 10.0, 1024.0 + (float(_8758 / _8598) * 11.0));\n        float2 param_4 = _8772 + float2(9.5, 10.5);\n        float4 _8780 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _8783 = _8780.y < 0.5;\n        bool _8792;\n        if (!_8783)\n        {\n            _8792 = _8780.x > _8506.y;\n        }\n        else\n        {\n            _8792 = _8783;\n        }\n        if (_8792)\n        {\n            continue;\n        }\n        float3 _8804 = _8593 - (_8531 + (_8738 * _8524));\n        float _8807 = length(_8804);\n        float3 _8813 = _8804 / float3(fast::max(_8807, 9.9999997473787516355514526367188e-05));\n        float _8823 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_8813, n) + 1.0) * 0.5);\n        float w = _8725 * (_8823 * _8823);\n        float3 param_5 = _8813;\n        float2 param_6 = (_8772 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _8843 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _8850 = _8807 / fast::max(_8501.z, 9.9999997473787516355514526367188e-05);\n        float _8853 = _8843.x;\n        if (_8850 > _8853)\n        {\n            float _8866 = fast::max(_8843.y - (_8853 * _8853), 0.0);\n            float _8871 = _8850 - _8853;\n            float _8880 = _8866 / fast::max(_8866 + (_8871 * _8871), 9.9999999600419720025001879548654e-13);\n            w *= ((_8880 * _8880) * _8880);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _8772 + float2(0.5, 10.5);\n        float2 param_8 = _8772 + float2(1.5, 10.5);\n        float2 param_9 = _8772 + float2(2.5, 10.5);\n        float2 param_10 = _8772 + float2(3.5, 10.5);\n        float2 param_11 = _8772 + float2(4.5, 10.5);\n        float2 param_12 = _8772 + float2(5.5, 10.5);\n        float2 param_13 = _8772 + float2(6.5, 10.5);\n        float2 param_14 = _8772 + float2(7.5, 10.5);\n        float2 param_15 = _8772 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _8603)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _8607)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _8611)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _8618)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _8625)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _8634)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _8641)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _8654)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8553 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9007;\n    if (_718.fa_gi.z > 0.5)\n    {\n        _9007 = _8506.x;\n    }\n    else\n    {\n        _9007 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8501.w * _9007);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _9027 = _718.fa_stereo_px.x > 0.0;\n    bool _9035;\n    if (_9027)\n    {\n        _9035 = gl_FragCoord.x >= _718.fa_stereo_px.x;\n    }\n    else\n    {\n        _9035 = _9027;\n    }\n    float4 _9036;\n    if (_9035)\n    {\n        _9036 = _718.fa_camera_pos_r;\n    }\n    else\n    {\n        _9036 = _718.fa_camera_pos;\n    }\n    float3 _9048 = fast::normalize(_9036.xyz - fa_world_pos);\n    int _9053 = int(_718.fa_gi.x + 0.5);\n    int _9058 = int(_718.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9058) && (k < 8); k++)\n    {\n        int param = _9053 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9048;\n        float3 _9083 = fa_gi_grid(param, param_1, param_2, param_3, _718, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9088 = param_3 * left;\n        acc += (_9083 * _9088);\n        left -= _9088;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _10366 = 1.0 - fa_pv_cover;\n    float left = _10366;\n    if ((_718.fa_gi.y > 0.5) && (_10366 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10381 = fa_gi_light(param, param_1, param_2, _718, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _10381;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _718, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_718.fa_gi_px.x > 0.5)\n    {\n        float4 _10422 = float4(fa_world_pos, 1.0);\n        float2 _10441 = float2(dot(_718.fa_ct_vpx, _10422), dot(_718.fa_ct_vpy, _10422)) / float2(fast::max(dot(_718.fa_ct_vpw, _10422), 9.9999997473787516355514526367188e-05));\n        float _10450;\n        if (_718.fa_ct_a.y > 0.5)\n        {\n            _10450 = (_10441.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10450 = 0.5 - (_10441.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_10441.x * 0.5) + 0.5, _10450) * _718.fa_ct_a.zw), int2(0), int2(_718.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_718.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _718.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _718, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_718.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, _718, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = (int(_718.fa_cl_info.x) + int(_718.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, _718, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _718)\n{\n    return li * ((_718.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float3& fa_lm)\n{\n    float _6072;\n    if (fa_lm.z > 0.5)\n    {\n        _6072 = 0.0;\n    }\n    else\n    {\n        _6072 = (1.0 - fast::clamp(_718.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6088 = _718.fa_gi_px.y > 0.5;\n    if ((_6072 >= 1.0) && (!_6088))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _718) + 3;\n    float4 _6103 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    bool _6118;\n    if (_6088)\n    {\n        _6118 = (int(_6103.y + 0.5) & (int(_718.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6118 = _6088;\n    }\n    if (_6118)\n    {\n        return 0.0;\n    }\n    bool _6123 = _6072 < 1.0;\n    bool _6129;\n    if (_6123)\n    {\n        _6129 = _6103.w > 0.5;\n    }\n    else\n    {\n        _6129 = _6123;\n    }\n    return _6129 ? _6072 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _718) + 1;\n    return fa_light_texel(param_1, fa_light_tex, fa_shadow_smp).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _885 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _898 = (c - (ru * hx)) - p;\n        float3 _904 = ru * (2.0 * hx);\n        float _910 = fast::max(dot(_904, _904), 9.9999999392252902907785028219223e-09);\n        float _914 = dot(_898, _904);\n        float t = fast::clamp((-_914) / _910, 0.0, 1.0);\n        if (_885)\n        {\n            float _929 = dot(r, _904);\n            float _935 = _910 - (_929 * _929);\n            if (abs(_935) > (9.9999997473787516355514526367188e-06 * _910))\n            {\n                t = fast::clamp(((dot(r, _898) * _929) - _914) / _935, 0.0, 1.0);\n            }\n        }\n        return (p + _898) + (_904 * t);\n    }\n    float3 q = p;\n    float _967 = dot(r, axis);\n    bool _975;\n    if (_885)\n    {\n        _975 = abs(_967) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _975 = _885;\n    }\n    if (_975)\n    {\n        float _985 = dot(c - p, axis) / _967;\n        if (_985 > 0.0)\n        {\n            q = p + (r * _985);\n        }\n    }\n    float3 _998 = q - c;\n    float2 xy = float2(dot(_998, ru), dot(_998, uu));\n    if (shape > 0.5)\n    {\n        float _1013 = length(xy);\n        if (_1013 > hx)\n        {\n            xy *= (hx / _1013);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _591 = abs(d);\n    float _593 = _591.x;\n    float _595 = _591.y;\n    bool _596 = _593 >= _595;\n    bool _604;\n    if (_596)\n    {\n        _604 = _593 >= _591.z;\n    }\n    else\n    {\n        _604 = _596;\n    }\n    int _605;\n    if (_604)\n    {\n        _605 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _618;\n        if (_595 >= _591.z)\n        {\n            _618 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _618 = (d.z > 0.0) ? 4 : 5;\n        }\n        _605 = _618;\n    }\n    return _605;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _804 = dot(d, right);\n    float _808 = dot(d, up);\n    float _819;\n    if (((_804 * _804) + (_808 * _808)) > 1.0000000133514319600180897396058e-10)\n    {\n        _819 = precise::atan2(_808, _804) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _819 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_819 - floor(_819)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1051 = fa_light_base(param, _718);\n    bool _1055 = _718.fa_ambient.w > 4.5;\n    int param_1 = _1051;\n    float4 _1059 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _1051 + 1;\n    float4 _1064 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float _1067 = _1064.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1077 = _1055 && (_1067 > 2.5);\n    fa_light_is_area = _1077;\n    bool _1079 = _1067 < 0.5;\n    float3 l;\n    if (_1079)\n    {\n        l = fast::normalize(_1059.xyz);\n        if (_1055)\n        {\n            int param_3 = _1051 + 6;\n            float4 _1093 = fa_light_texel(param_3, fa_light_tex, fa_shadow_smp);\n            if (_1093.z > 0.5)\n            {\n                int param_4 = _1051 + 4;\n                float4 _1103 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n                int param_5 = _1051 + 5;\n                float4 _1108 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n                float2 param_6 = _1093.xy;\n                float2 param_7 = fract(float2(dot(world_pos, _1103.xyz) * _1103.w, (-dot(world_pos, _1108.xyz)) * _1108.w) + float2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n            }\n        }\n    }\n    else\n    {\n        float3 _1138 = _1059.xyz;\n        float3 _1140 = _1138 - world_pos;\n        float3 to_light = _1140;\n        float _1143 = length(_1140);\n        float reach = _1143;\n        bool front = true;\n        if (_1077)\n        {\n            int param_8 = _1051 + 7;\n            reach = fast::max(_1143 - fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).w, 0.0);\n            int param_9 = _1051 + 4;\n            float4 _1167 = fa_light_texel(param_9, fa_light_tex, fa_shadow_smp);\n            int param_10 = _1051 + 5;\n            float4 _1172 = fa_light_texel(param_10, fa_light_tex, fa_shadow_smp);\n            int param_11 = _1051 + 6;\n            float4 _1177 = fa_light_texel(param_11, fa_light_tex, fa_shadow_smp);\n            float _1178 = _1177.w;\n            int param_12 = _1051 + 2;\n            float3 _1185 = fast::normalize(fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz);\n            bool _1187 = _1178 > 1.5;\n            bool _1195;\n            if (!_1187)\n            {\n                _1195 = dot(_1185, to_light) < 0.0;\n            }\n            else\n            {\n                _1195 = _1187;\n            }\n            front = _1195;\n            float3 r = float3(0.0);\n            bool _1201 = _718.fa_stereo_px.x > 0.0;\n            bool _1212;\n            if (_1201)\n            {\n                _1212 = gl_FragCoord.x >= _718.fa_stereo_px.x;\n            }\n            else\n            {\n                _1212 = _1201;\n            }\n            float4 _1213;\n            if (_1212)\n            {\n                _1213 = _718.fa_camera_pos_r;\n            }\n            else\n            {\n                _1213 = _718.fa_camera_pos;\n            }\n            float3 _1226 = _1213.xyz - world_pos;\n            bool _1230 = dot(n, n) > 0.5;\n            bool _1238;\n            if (_1230)\n            {\n                _1238 = dot(_1226, _1226) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1238 = _1230;\n            }\n            if (_1238)\n            {\n                r = reflect(-fast::normalize(_1226), fast::normalize(n));\n            }\n            float3 param_13 = _1138;\n            float3 param_14 = _1185;\n            float3 param_15 = _1167.xyz;\n            float3 param_16 = _1172.xyz;\n            float param_17 = _1167.w;\n            float param_18 = _1172.w;\n            float param_19 = _1178;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1274 = length(to_light);\n        dist = _1274;\n        l = to_light / float3(fast::max(_1274, 9.9999997473787516355514526367188e-05));\n        float _1288 = reach / fast::max(_1059.w, 0.001000000047497451305389404296875);\n        float _1294 = fast::clamp(1.0 - (_1288 * _1288), 0.0, 1.0);\n        float _1296;\n        if (front)\n        {\n            _1296 = _1294 * _1294;\n        }\n        else\n        {\n            _1296 = 0.0;\n        }\n        atten = _1296;\n        bool _1307 = _1067 < 2.5;\n        if ((_1067 > 1.5) && _1307)\n        {\n            int param_22 = _1051 + 2;\n            float4 _1315 = fa_light_texel(param_22, fa_light_tex, fa_shadow_smp);\n            float _1325 = _1315.w;\n            int param_23 = _1051 + 3;\n            float4 _1330 = fa_light_texel(param_23, fa_light_tex, fa_shadow_smp);\n            float _1331 = _1330.x;\n            float cos_inner = _1331;\n            if (_1331 > 1.5)\n            {\n                cos_inner = mix(_1325, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1325, cos_inner, dot(-l, fast::normalize(_1315.xyz)));\n        }\n        if (_1055 && (_1067 < 1.5))\n        {\n            int param_24 = _1051 + 6;\n            float4 _1355 = fa_light_texel(param_24, fa_light_tex, fa_shadow_smp);\n            if (_1355.z > 0.5)\n            {\n                float3 _1363 = -to_light;\n                int param_25 = _1051 + 4;\n                int param_26 = _1051 + 5;\n                float3 _1377 = fa_light_texel(param_25, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1381 = fa_light_texel(param_26, fa_light_tex, fa_shadow_smp).xyz;\n                float3 _1390 = float3(dot(_1363, _1377), dot(_1363, _1381), dot(_1363, cross(_1377, _1381)));\n                float3 param_27 = _1390;\n                int _1394 = fa_cube_face(param_27);\n                int param_28 = _1394;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1421 = float2(dot(_1390, cross(param_29, param_30)), dot(_1390, param_30)) / float2(fast::max(dot(_1390, param_29), 9.9999997473787516355514526367188e-05));\n                int _1425 = _1394 / 3;\n                float2 param_31 = _1355.xy + (float2(float(_1394 - (_1425 * 3)), float(_1425)) * 256.0);\n                float2 param_32 = float2(0.5 + (0.5 * _1421.x), 0.5 - (0.5 * _1421.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32, fa_light_atlas, fa_env_smp);\n            }\n            int param_33 = _1051 + 7;\n            float4 _1455 = fa_light_texel(param_33, fa_light_tex, fa_shadow_smp);\n            if (_1455.z > 0.5)\n            {\n                int param_34 = _1051 + 2;\n                int param_35 = _1051 + 4;\n                int param_36 = _1051 + 5;\n                float2 param_37 = _1455.xy;\n                float3 param_38 = -l;\n                float3 param_39 = fast::normalize(fa_light_texel(param_34, fa_light_tex, fa_shadow_smp).xyz);\n                float3 param_40 = fa_light_texel(param_35, fa_light_tex, fa_shadow_smp).xyz;\n                float3 param_41 = fa_light_texel(param_36, fa_light_tex, fa_shadow_smp).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1055 && _1307)\n            {\n                int param_42 = _1051 + 6;\n                float4 _1502 = fa_light_texel(param_42, fa_light_tex, fa_shadow_smp);\n                int param_43 = _1051 + 7;\n                float4 _1507 = fa_light_texel(param_43, fa_light_tex, fa_shadow_smp);\n                bool _1510 = _1502.z > 0.5;\n                bool _1517;\n                if (!_1510)\n                {\n                    _1517 = _1507.z > 0.5;\n                }\n                else\n                {\n                    _1517 = _1510;\n                }\n                if (_1517)\n                {\n                    int param_44 = _1051 + 2;\n                    float4 _1524 = fa_light_texel(param_44, fa_light_tex, fa_shadow_smp);\n                    float3 _1528 = fast::normalize(_1524.xyz);\n                    int param_45 = _1051 + 4;\n                    float4 _1533 = fa_light_texel(param_45, fa_light_tex, fa_shadow_smp);\n                    int param_46 = _1051 + 5;\n                    float4 _1538 = fa_light_texel(param_46, fa_light_tex, fa_shadow_smp);\n                    if (_1510)\n                    {\n                        float3 _1546 = -to_light;\n                        float _1553 = _1524.w;\n                        float _1569 = 0.5 / fast::max(dot(_1546, _1528) * (sqrt(fast::max(1.0 - (_1553 * _1553), 0.0)) / fast::max(_1553, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_47 = _1502.xy;\n                        float2 param_48 = float2(0.5 + (dot(_1546, _1533.xyz) * _1569), 0.5 - (dot(_1546, _1538.xyz) * _1569));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1507.z > 0.5)\n                    {\n                        float2 param_49 = _1507.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1528;\n                        float3 param_52 = _1533.xyz;\n                        float3 param_53 = _1538.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12088 = _1064.xyz * atten;\n    if (_1055)\n    {\n        _12088 *= fa_light_tint;\n    }\n    int _1637;\n    if (_1079)\n    {\n        _1637 = 0;\n    }\n    else\n    {\n        _1637 = ((_1067 > 1.5) && (_1067 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _12088, atten, 1.0, dist, _1637 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2393)\n{\n    float _2381;\n    if (i == 0)\n    {\n        _2381 = _2393.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2399;\n        if (i == 1)\n        {\n            _2399 = _2393.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2407;\n            if (i == 2)\n            {\n                _2407 = _2393.fa_shadow_split.z;\n            }\n            else\n            {\n                _2407 = _2393.fa_shadow_split.w;\n            }\n            _2399 = _2407;\n        }\n        _2381 = _2399;\n    }\n    return _2381;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2393)\n{\n    int param = (int(_2393.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2393)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _2850 = fa_vsm_texel(param, fa_light_tex, fa_shadow_smp, _2393);\n    int _2853 = entry & 3;\n    float _2856;\n    if (_2853 == 0)\n    {\n        _2856 = _2850.x;\n    }\n    else\n    {\n        float _2864;\n        if (_2853 == 1)\n        {\n            _2864 = _2850.y;\n        }\n        else\n        {\n            float _2872;\n            if (_2853 == 2)\n            {\n                _2872 = _2850.z;\n            }\n            else\n            {\n                _2872 = _2850.w;\n            }\n            _2864 = _2872;\n        }\n        _2856 = _2864;\n    }\n    return _2856;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2393)\n{\n    float _2899 = 0.125 * exp2(float(level0));\n    float _2905 = exp2(float(got - level0));\n    float _2928 = _2899 * _2905;\n    return float4(_2393.fa_vsm_win[got].xy + (floor((page + floor(((_2393.fa_vsm_win[level0].xy - _2393.fa_vsm_win[got].xy) / float2(_2899)) + float2(0.5))) / float2(_2905)) * _2928), _2928, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2393)\n{\n    float _2947 = 0.125 * exp2(float(level0));\n    float2 _2956 = floor((at - _2393.fa_vsm_win[level0].xy) / float2(_2947));\n    float _2958 = _2956.x;\n    bool _2959 = _2958 < 0.0;\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2956.y < 0.0;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2958 >= 64.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    bool _2980;\n    if (!_2973)\n    {\n        _2980 = _2956.y >= 64.0;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    if (_2980)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _2996 = (int2(_2393.fa_vsm_win[level0].zw + float2(0.5)) + int2(_2956)) & int2(63);\n    int param = level0;\n    int param_1 = (_2996.y * 64) + _2996.x;\n    float _3008 = fa_vsm_entry(param, param_1, fa_light_tex, fa_shadow_smp, _2393);\n    if (_3008 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3020 = (int(_3008 + 0.5) >> 14) & 15;\n    if (_3020 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3020;\n        float2 param_4 = _2956;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2393).xyz, _3008);\n    }\n    return float4(_2393.fa_vsm_win[level0].xy + (_2956 * _2947), _2947, _3008);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2393)\n{\n    int _3057 = int(found.w + 0.5);\n    int _3065 = (_3057 & 16383) - 1;\n    int _3071 = int(_2393.fa_vsm_az.w + 0.5);\n    float _3075 = found.z * 0.0078125;\n    float _3080;\n    if (_2393.fa_shadow_bias.y > 0.0)\n    {\n        _3080 = _2393.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3080 = found.z * 0.01171875;\n    }\n    float _3093 = _3080 * b.z;\n    int _3119 = _3065 / _3071;\n    float2 _3130 = float2(float(_3065 - (_3119 * _3071)), float(_3119)) * 136.0;\n    uv = ((_3130 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3093)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2393.fa_vsm_atlas.xy;\n    rect = float4((_3130 + float2(0.5)) / _2393.fa_vsm_atlas.xy, (_3130 + float2(135.5)) / _2393.fa_vsm_atlas.xy);\n    float _3164 = fast::max(_2393.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3169;\n    if (_2393.fa_shadow_bias.x > 0.0)\n    {\n        _3169 = _2393.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3169 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3093)) - _2393.fa_vsm_ax.w) * _2393.fa_vsm_ay.w, 0.0, 1.0) - ((_3169 * (1.0 + (0.5 * b.w))) / _3164), _3075, _3164, ((_3075 * fast::min(b.w, 3.0)) * 0.5) / _3164);\n    fa_vsm_fresh = float(_3057 >> 18);\n    return (_3057 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2393)\n{\n    float _2697 = fast::max(_2393.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _2702 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _2708 = sqrt(1.0 - (_2702 * _2702));\n    float _2716 = fast::min(_2708 / fast::max(_2702, 0.20000000298023223876953125), 4.0);\n    float _2721;\n    if (_2393.fa_shadow_bias.y > 0.0)\n    {\n        _2721 = _2393.fa_shadow_bias.y;\n    }\n    else\n    {\n        _2721 = 1.5 * _2393.fa_shadow_info[ci].x;\n    }\n    float4 _2746 = _2393.fa_shadow_mat[ci] * float4(world + (n * (_2721 * _2708)), 1.0);\n    rect = _2393.fa_shadow_rect[ci];\n    uv = _2746.xy;\n    z = float4(0.0);\n    float _2754 = _2746.x;\n    bool _2757 = _2754 < rect.x;\n    bool _2766;\n    if (!_2757)\n    {\n        _2766 = _2754 > rect.z;\n    }\n    else\n    {\n        _2766 = _2757;\n    }\n    bool _2775;\n    if (!_2766)\n    {\n        _2775 = _2746.y < rect.y;\n    }\n    else\n    {\n        _2775 = _2766;\n    }\n    bool _2784;\n    if (!_2775)\n    {\n        _2784 = _2746.y > rect.w;\n    }\n    else\n    {\n        _2784 = _2775;\n    }\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = _2746.z > 1.0;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return false;\n    }\n    float _2800;\n    if (_2393.fa_shadow_bias.x > 0.0)\n    {\n        _2800 = _2393.fa_shadow_bias.x;\n    }\n    else\n    {\n        _2800 = 1.5 * _2393.fa_shadow_info[ci].x;\n    }\n    z = float4(_2746.z - ((_2800 * (1.0 + (0.5 * _2716))) / _2697), _2393.fa_shadow_info[ci].x, _2697, ((_2393.fa_shadow_info[ci].x * fast::min(_2716, 3.0)) * 0.5) / _2697);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2440 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2444;\n    if (conv.x < 0.5)\n    {\n        _2444 = _2440;\n    }\n    else\n    {\n        _2444 = (conv.y * conv.z) / (conv.z - (_2440 * (conv.z - conv.y)));\n    }\n    return _2444;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _718, thread float4& gl_FragCoord)\n{\n    float _2342;\n    if (gl_FragCoord.x >= _718.fa_stereo_px.x)\n    {\n        _2342 = _718.fa_stereo_px.x;\n    }\n    else\n    {\n        _2342 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2342, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, constant fa_mesh_fs_params& _718, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2393, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2490 = fa_shadow_noise(_718, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2496 = float2(cos(_2490), sin(_2490));\n    float2 dir = _2496;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2505;\n        if (k < 0.0)\n        {\n            _2505 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2505 = k;\n        }\n        float _2528 = fast::clamp((_2505 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2546 = sqrt((float(i) + 0.5) * 0.0625) * _2528;\n            float2 param_3 = uv + (dir * (_2393.fa_shadow_bias.zw * _2546));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2560 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2560 < (zr - (_2546 * plane)))\n            {\n                sum += _2560;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2588 = sum / cnt;\n        float _2598;\n        if (k < 0.0)\n        {\n            _2598 = (-k) / fast::max(_2588, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2598 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _2588, 0.0) * unit) * _2598) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2496;\n    }\n    float lit = 0.0;\n    int _2632 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2632; i_1++)\n    {\n        float _2651 = sqrt((float(i_1) + 0.5) / float(_2632)) * radius;\n        float2 param_7 = uv + (dir * (_2393.fa_shadow_bias.zw * _2651));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2651 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2632);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2393, texture2d<float> fa_shadow_tex)\n{\n    if (_718.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4153 = int(_2393.fa_shadow_cfg.x + 0.5);\n    if (_4153 < 1)\n    {\n        return 1.0;\n    }\n    bool _4162 = _2393.fa_shadow_lcfg.y > 0.5;\n    float _4172 = dot(world - _2393.fa_shadow_eye.xyz, _2393.fa_shadow_fwd.xyz);\n    float _4175;\n    if (_4162)\n    {\n        _4175 = _2393.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4153 - 1;\n        _4175 = fa_shadow_split_at(param, _2393);\n    }\n    if (_4172 > _4175)\n    {\n        return 1.0;\n    }\n    int _4197 = int(_2393.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4162)\n    {\n        int _4214 = int(_2393.fa_vsm_sel.w + 0.5);\n        float _4229 = log2(fast::max(((_2393.fa_vsm_sel.x * _4172) + _2393.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2393.fa_vsm_sel.z;\n        int _4234 = clamp(int(floor(_4229)), 0, _4214);\n        own = _4234;\n        if (((_2393.fa_shadow_cfg.y > 0.0) && (_4229 > 0.0)) && (_4234 < _4214))\n        {\n            t = fast::clamp((fract(_4229) - (1.0 - _2393.fa_shadow_cfg.y)) / _2393.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4259 = (_4197 == 2) && (own < _4214);\n        wide = _4259;\n        int _4261;\n        if (_4259)\n        {\n            _4261 = min((own + 2), _4214);\n        }\n        else\n        {\n            _4261 = own;\n        }\n        m = _4261;\n        end = _4214 + 1;\n        tries = _4214 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4277 = _4153 > 1;\n        bool _4284;\n        if (_4277)\n        {\n            _4284 = _4172 > _2393.fa_shadow_split.x;\n        }\n        else\n        {\n            _4284 = _4277;\n        }\n        if (_4284)\n        {\n            m = 1;\n        }\n        bool _4288 = _4153 > 2;\n        bool _4295;\n        if (_4288)\n        {\n            _4295 = _4172 > _2393.fa_shadow_split.y;\n        }\n        else\n        {\n            _4295 = _4288;\n        }\n        if (_4295)\n        {\n            m = 2;\n        }\n        bool _4299 = _4153 > 3;\n        bool _4306;\n        if (_4299)\n        {\n            _4306 = _4172 > _2393.fa_shadow_split.z;\n        }\n        else\n        {\n            _4306 = _4299;\n        }\n        if (_4306)\n        {\n            m = 3;\n        }\n        int _4310 = min(_4153, 4);\n        end = _4310;\n        tries = _4310;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4162)\n    {\n        pa = float4(dot(world, _2393.fa_vsm_ax.xyz), dot(world, _2393.fa_vsm_ay.xyz), dot(n, _2393.fa_vsm_ax.xyz), dot(n, _2393.fa_vsm_ay.xyz));\n        float _4346 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4352 = sqrt(1.0 - (_4346 * _4346));\n        pb = float4(dot(world, _2393.fa_vsm_az.xyz), dot(n, _2393.fa_vsm_az.xyz), _4352, fast::min(_4352 / fast::max(_4346, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4445;\n    int _4516;\n    float _4544;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4162)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4399 = fa_vsm_page_at(param_1, param_2, fa_light_tex, fa_shadow_smp, _2393);\n            float _4401 = _4399.w;\n            bool _4402 = _4401 >= 0.0;\n            has = _4402;\n            none = (_4401 > (-1.5)) && (!_4402);\n            if (_4402)\n            {\n                float4 param_3 = _4399;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4422 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2393);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4422;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4438 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2393);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4438;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4445 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4445 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4197;\n            float param_25 = _2393.fa_shadow_cfg.w;\n            float param_26 = _4445;\n            float _4487 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, _718, fa_shadow_smp, gl_FragCoord, _2393, fa_shadow_tex);\n            v = _4487;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4516 = end;\n            }\n            else\n            {\n                _4516 = m + 1;\n            }\n            m = _4516;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4162)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2393.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4544 = fa_shadow_split_at(param_27, _2393);\n                }\n                else\n                {\n                    _4544 = _2393.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4563 = _2393.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2393) - _4544, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4172 - (fa_shadow_split_at(param_29, _2393) - _4563)) / _4563, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4162)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4162)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4612 = fast::max(_2393.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2393.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4172 - (_2393.fa_shadow_split.x - _4612)) / _4612, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4633;\n        if ((found + 1) < _4153)\n        {\n            _4633 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4633 = 1.0;\n        }\n        s = mix(s, _4633, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2393, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _4823 = _718.fa_ct_b.y > 0.5;\n    bool _4829;\n    if (_4823)\n    {\n        _4829 = _718.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _4829 = _4823;\n    }\n    if (_4829)\n    {\n        float _4843 = dot(_718.fa_ct_fwd.xyz, fa_world_pos) + _718.fa_ct_fwd.w;\n        float4 _4851 = float4(fa_world_pos, 1.0);\n        float _4857 = dot(_718.fa_ct_vpw, _4851);\n        if (_4857 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _4876 = float2(dot(_718.fa_ct_vpx, _4851), dot(_718.fa_ct_vpy, _4851)) / float2(_4857);\n            float _4881 = (_4876.x * 0.5) + 0.5;\n            float _4885;\n            if (_718.fa_ct_a.y > 0.5)\n            {\n                _4885 = (_4876.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4885 = 0.5 - (_4876.y * 0.5);\n            }\n            bool _4901 = _4881 >= 0.0;\n            bool _4907;\n            if (_4901)\n            {\n                _4907 = _4881 < 1.0;\n            }\n            else\n            {\n                _4907 = _4901;\n            }\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4885 >= 0.0;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            bool _4919;\n            if (_4913)\n            {\n                _4919 = _4885 < 1.0;\n            }\n            else\n            {\n                _4919 = _4913;\n            }\n            if (_4919)\n            {\n                int2 _4935 = clamp(int2(float2(_4881, _4885) * _718.fa_ct_a.zw), int2(0), int2(_718.fa_ct_a.zw) - int2(1));\n                float4 _4943 = fa_screen_tex.read(uint2(_4935), 0);\n                bool _4946 = _4943.w > 0.5;\n                bool _4962;\n                if (_4946)\n                {\n                    _4962 = abs(_4843 - _4943.x) <= (((0.00200000009499490261077880859375 * _4843) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4962 = _4946;\n                }\n                if (_4962)\n                {\n                    rt_hit = true;\n                    rt_vis = _4943.y;\n                    if (_718.fa_ct_b.y > 1.5)\n                    {\n                        float4 _4982 = fa_screen_tex.read(uint2((_4935 + int2(int(_718.fa_ct_a.z), 0))), 0);\n                        float _4983 = _4982.x;\n                        if (_4983 < 16777214.0)\n                        {\n                            float param = _4983;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4996 = _718.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _4996)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5009 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _718, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2393, fa_shadow_tex);\n        sun = _5009;\n    }\n    if (rt_hit)\n    {\n        float _5014;\n        if (_4996)\n        {\n            _5014 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5014 = rt_vis;\n        }\n        return _5014;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, sampler fa_shadow_smp, texture2d<float> fa_screen_tex)\n{\n    int2 _5032 = clamp(p, int2(0), size - int2(1));\n    float4 _5039 = fa_screen_tex.read(uint2(_5032), 0);\n    bool _5042 = _5039.w > 0.5;\n    bool _5052;\n    if (_5042)\n    {\n        _5052 = abs(d - _5039.x) <= tol;\n    }\n    else\n    {\n        _5052 = _5042;\n    }\n    if (_5052)\n    {\n        best = fast::min(best, mod(floor(_5039.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5032;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_shadows& _2393)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3228 = int(face.y + 0.5);\n    int _3239 = 32 >> _3228;\n    int _3242 = 32 >> ((want < _3228) ? _3228 : want);\n    int n = _3242;\n    float2 _3254 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3266 = int2(fast::clamp(floor(_3254 * float(_3242)), float2(0.0), float2(float(_3242 - 1))));\n    int2 page = _3266;\n    int _3284 = (((((_3239 * _3239) - (_3242 * _3242)) * 4) / 3) + (_3266.y * _3242)) + _3266.x;\n    int param = int(face.x + 0.5) + (_3284 >> 2);\n    float4 _3294 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    int _3297 = _3284 & 3;\n    float _3301;\n    if (_3297 == 0)\n    {\n        _3301 = _3294.x;\n    }\n    else\n    {\n        float _3309;\n        if (_3297 == 1)\n        {\n            _3309 = _3294.y;\n        }\n        else\n        {\n            float _3317;\n            if (_3297 == 2)\n            {\n                _3317 = _3294.z;\n            }\n            else\n            {\n                _3317 = _3294.w;\n            }\n            _3309 = _3317;\n        }\n        _3301 = _3309;\n    }\n    if (_3301 < 0.5)\n    {\n        return -1;\n    }\n    int _3336 = int(_3301 + 0.5);\n    int _3340 = (_3336 >> 14) & 15;\n    int _3342 = 32 >> _3340;\n    n = _3342;\n    float _3345 = float(_3342);\n    page = int2(fast::clamp(floor(_3254 * _3345), float2(0.0), float2(float(_3342 - 1))));\n    int _3357 = (_3336 & 16383) - 1;\n    int _3362 = int(_2393.fa_vsm_az.w + 0.5);\n    float _3373 = ((2.0 * face.z) * q.z) / (_3345 * 128.0);\n    float _3378;\n    if (biases.y > 0.0)\n    {\n        _3378 = biases.y;\n    }\n    else\n    {\n        _3378 = 1.5 * _3373;\n    }\n    float3 _3392 = q + (dq * _3378);\n    float _3400 = _3392.z;\n    int _3420 = _3357 / _3362;\n    float2 _3430 = float2(float(_3357 - (_3420 * _3362)), float(_3420)) * 136.0;\n    uv = ((_3430 + float2(4.0)) + fast::clamp(((((_3392.xy / float2((2.0 * face.z) * fast::max(_3400, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2393.fa_vsm_atlas.xy;\n    rect = float4((_3430 + float2(0.5)) / _2393.fa_vsm_atlas.xy, (_3430 + float2(135.5)) / _2393.fa_vsm_atlas.xy);\n    float _3460;\n    if (biases.x > 0.0)\n    {\n        _3460 = biases.x;\n    }\n    else\n    {\n        _3460 = 1.5 * _3373;\n    }\n    z = float4(_3400 - (_3460 * (1.0 + (0.5 * biases.z))), _3373, (_3373 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3336 >> 18);\n    return _3340;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2393, texture2d<float> fa_shadow_tex)\n{\n    bool _3494 = _718.fa_pbr.z < 0.5;\n    bool _3501;\n    if (!_3494)\n    {\n        _3501 = _2393.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3501 = _3494;\n    }\n    if (_3501)\n    {\n        return 1.0;\n    }\n    int param = (int(_2393.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3514 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _3515 = _3514.x;\n    if (_3515 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3524 = int(_3515 + 0.5);\n    int param_1 = _3524;\n    float4 _3528 = fa_light_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int param_2 = _3524 + 1;\n    float4 _3533 = fa_light_texel(param_2, fa_light_tex, fa_shadow_smp);\n    float fade = 1.0;\n    float _3536 = _3528.y;\n    if (_3536 > 0.0)\n    {\n        float _3553 = 1.0 - smoothstep(0.75 * _3536, _3536, length(world - _2393.fa_shadow_eye.xyz));\n        fade = _3553;\n        if (_3553 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3561 = _3528.x;\n    bool _3562 = _3561 > 2.5;\n    int face = 0;\n    bool _3566 = _3561 > 3.5;\n    bool _3578;\n    if (!_3566)\n    {\n        bool _3571 = !_3562;\n        bool _3577;\n        if (_3571)\n        {\n            _3577 = _3561 > 1.5;\n        }\n        else\n        {\n            _3577 = _3571;\n        }\n        _3578 = _3577;\n    }\n    else\n    {\n        _3578 = _3566;\n    }\n    if (_3578)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3592 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3598 = sqrt(1.0 - (_3592 * _3592));\n    int _3603 = int(_3528.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3562)\n    {\n        int param_4 = _3524 + 2;\n        float4 _3622 = fa_light_texel(param_4, fa_light_tex, fa_shadow_smp);\n        int param_5 = (_3524 + 3) + face;\n        float4 _3629 = fa_light_texel(param_5, fa_light_tex, fa_shadow_smp);\n        if (_3629.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _3640 = world - lpos;\n        float3 axis;\n        if (_3566)\n        {\n            int param_6 = face;\n            float3 param_7 = _3640;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3598;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3524 + 4;\n            float3 _3670 = fa_light_texel(param_12, fa_light_tex, fa_shadow_smp).xyz;\n            int param_13 = _3524 + 5;\n            float3 _3676 = fa_light_texel(param_13, fa_light_tex, fa_shadow_smp).xyz;\n            int param_14 = _3524 + 6;\n            float3 _3682 = fa_light_texel(param_14, fa_light_tex, fa_shadow_smp).xyz;\n            q = float3(dot(_3640, _3670), dot(_3640, _3676), dot(_3640, _3682));\n            float3 _3702 = float3(dot(n, _3670), dot(n, _3676), dot(n, _3682));\n            axis = _3702;\n            dq = _3702 * _3598;\n        }\n        planes = _3622.xy;\n        bool _3712 = q.z < _3622.x;\n        bool _3721;\n        if (!_3712)\n        {\n            _3721 = q.z > planes.y;\n        }\n        else\n        {\n            _3721 = _3712;\n        }\n        bool _3734;\n        if (!_3721)\n        {\n            _3734 = abs(q.x) > (_3622.w * q.z);\n        }\n        else\n        {\n            _3734 = _3721;\n        }\n        bool _3747;\n        if (!_3734)\n        {\n            _3747 = abs(q.y) > (_3622.w * q.z);\n        }\n        else\n        {\n            _3747 = _3734;\n        }\n        if (_3747)\n        {\n            return 1.0;\n        }\n        float _3754 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3533.xy, fast::min(sqrt(1.0 - (_3754 * _3754)) / fast::max(abs(dot(n, _3640)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_3629.xy, _3622.w, 0.0);\n        int _3827 = clamp(int(floor(log2(fast::max(fast::max((_2393.fa_vsm_sel.x * dot(world - _2393.fa_shadow_eye.xyz, _2393.fa_shadow_fwd.xyz)) + _2393.fa_vsm_sel.y, 0.0) / fast::max(_3622.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3533.z)), int(_3629.z + 0.5), 5);\n        own = _3827;\n        bool _3832 = (_3603 == 2) && (_3827 < 5);\n        wide = _3832;\n        tries = _3832 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3841 = (_3524 + 2) + (face * 6);\n        int param_15 = _3841;\n        int param_16 = _3841 + 1;\n        int param_17 = _3841 + 3;\n        float4 _3855 = fa_light_texel(param_17, fa_light_tex, fa_shadow_smp);\n        int param_18 = _3841 + 4;\n        rect = fa_light_texel(param_18, fa_light_tex, fa_shadow_smp);\n        int param_19 = _3841 + 5;\n        float4 _3864 = fa_light_texel(param_19, fa_light_tex, fa_shadow_smp);\n        float _3876 = _3864.x * fast::max(dot(_3855, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3893 = fast::clamp(dot(n, _3855.xyz), -1.0, 1.0);\n        float _3912 = fast::min(sqrt(1.0 - (_3893 * _3893)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_3855, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3915 = _3533.y;\n        float _3917;\n        if (_3915 > 0.0)\n        {\n            _3917 = _3915;\n        }\n        else\n        {\n            _3917 = 1.5 * _3876;\n        }\n        float4 _3937 = float4(world + (n * (_3917 * _3598)), 1.0);\n        float _3941 = dot(_3855, _3937);\n        if (_3941 < _3864.y)\n        {\n            return 1.0;\n        }\n        float2 _3958 = float2(dot(fa_light_texel(param_15, fa_light_tex, fa_shadow_smp), _3937), dot(fa_light_texel(param_16, fa_light_tex, fa_shadow_smp), _3937)) / float2(_3941);\n        uv = _3958;\n        bool _3963 = _3958.x < rect.x;\n        bool _3972;\n        if (!_3963)\n        {\n            _3972 = uv.x > rect.z;\n        }\n        else\n        {\n            _3972 = _3963;\n        }\n        bool _3981;\n        if (!_3972)\n        {\n            _3981 = uv.y < rect.y;\n        }\n        else\n        {\n            _3981 = _3972;\n        }\n        bool _3990;\n        if (!_3981)\n        {\n            _3990 = uv.y > rect.w;\n        }\n        else\n        {\n            _3990 = _3981;\n        }\n        if (_3990)\n        {\n            return 1.0;\n        }\n        float _3996 = _3533.x;\n        float _3998;\n        if (_3996 > 0.0)\n        {\n            _3998 = _3996;\n        }\n        else\n        {\n            _3998 = 1.5 * _3876;\n        }\n        z = float4(_3941 - (_3998 * (1.0 + (0.5 * _3912))), _3876, (_3876 * fast::min(_3912, 3.0)) * 0.5, 0.0);\n        planes = _3864.yz;\n    }\n    float s = -1.0;\n    int _4038;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4070;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3562)\n        {\n            if (wide)\n            {\n                _4038 = min((own + 2), 5);\n            }\n            else\n            {\n                _4038 = own;\n            }\n            int param_20 = _4038;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4059 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_light_tex, fa_shadow_smp, _2393);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4059;\n            if (_4059 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4070 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4070 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _3603;\n        float param_37 = _3528.w;\n        float param_38 = _4070;\n        float _4113 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, _718, fa_shadow_smp, gl_FragCoord, _2393, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4113 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4113;\n        if (_3562)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4133;\n    if (s < 0.0)\n    {\n        _4133 = 1.0;\n    }\n    else\n    {\n        _4133 = mix(1.0, s, fade);\n    }\n    return _4133;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2393, texture2d<float> fa_shadow_tex, texture2d<float> fa_screen_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5072 = _718.fa_ct_b.w > 0.5;\n    bool _5078;\n    if (_5072)\n    {\n        _5078 = _718.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5078 = _5072;\n    }\n    bool _5084;\n    if (_5078)\n    {\n        _5084 = _2393.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5084 = _5078;\n    }\n    if (_5084)\n    {\n        int param = (int(_2393.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5096 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n        float _5097 = _5096.z;\n        if (_5097 > 0.5)\n        {\n            traced = true;\n            float _5110 = dot(_718.fa_ct_fwd.xyz, world) + _718.fa_ct_fwd.w;\n            float _5116 = ((0.00200000009499490261077880859375 * _5110) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5122 = float4(world, 1.0);\n            float _5127 = dot(_718.fa_ct_vpw, _5122);\n            if (_5127 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5144 = float2(dot(_718.fa_ct_vpx, _5122), dot(_718.fa_ct_vpy, _5122)) / float2(_5127);\n                float _5149 = (_5144.x * 0.5) + 0.5;\n                float _5153;\n                if (_718.fa_ct_a.y > 0.5)\n                {\n                    _5153 = (_5144.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5153 = 0.5 - (_5144.y * 0.5);\n                }\n                bool _5169 = _5149 >= 0.0;\n                bool _5175;\n                if (_5169)\n                {\n                    _5175 = _5149 < 1.0;\n                }\n                else\n                {\n                    _5175 = _5169;\n                }\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5153 >= 0.0;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                bool _5187;\n                if (_5181)\n                {\n                    _5187 = _5153 < 1.0;\n                }\n                else\n                {\n                    _5187 = _5181;\n                }\n                if (_5187)\n                {\n                    int2 _5194 = int2(_718.fa_ct_a.zw);\n                    int2 _5205 = clamp(int2(float2(_5149, _5153) * _718.fa_ct_a.zw), int2(0), _5194 - int2(1));\n                    bool _5208 = _5097 < 1.5;\n                    float _5209;\n                    if (_5208)\n                    {\n                        _5209 = 1.0;\n                    }\n                    else\n                    {\n                        _5209 = (_5097 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5223 = fa_screen_tex.read(uint2(_5205), 0);\n                    bool _5226 = _5223.w > 0.5;\n                    bool _5236;\n                    if (_5226)\n                    {\n                        _5236 = abs(_5110 - _5223.x) <= _5116;\n                    }\n                    else\n                    {\n                        _5236 = _5226;\n                    }\n                    if (_5236)\n                    {\n                        best = mod(floor(_5223.z / _5209), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5205;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5205 + int2(-1);\n                        int2 param_2 = _5194;\n                        float param_3 = _5110;\n                        float param_4 = _5116;\n                        float param_5 = _5209;\n                        float param_6 = best;\n                        float _5261 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5261;\n                        int2 param_7 = _5205 + int2(0, -1);\n                        int2 param_8 = _5194;\n                        float param_9 = _5110;\n                        float param_10 = _5116;\n                        float param_11 = _5209;\n                        float param_12 = _5261;\n                        float _5276 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5276;\n                        int2 param_13 = _5205 + int2(1, -1);\n                        int2 param_14 = _5194;\n                        float param_15 = _5110;\n                        float param_16 = _5116;\n                        float param_17 = _5209;\n                        float param_18 = _5276;\n                        float _5291 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5291;\n                        int2 param_19 = _5205 + int2(-1, 0);\n                        int2 param_20 = _5194;\n                        float param_21 = _5110;\n                        float param_22 = _5116;\n                        float param_23 = _5209;\n                        float param_24 = _5291;\n                        float _5306 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5306;\n                        int2 param_25 = _5205 + int2(1, 0);\n                        int2 param_26 = _5194;\n                        float param_27 = _5110;\n                        float param_28 = _5116;\n                        float param_29 = _5209;\n                        float param_30 = _5306;\n                        float _5321 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5321;\n                        int2 param_31 = _5205 + int2(-1, 1);\n                        int2 param_32 = _5194;\n                        float param_33 = _5110;\n                        float param_34 = _5116;\n                        float param_35 = _5209;\n                        float param_36 = _5321;\n                        float _5336 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5336;\n                        int2 param_37 = _5205 + int2(0, 1);\n                        int2 param_38 = _5194;\n                        float param_39 = _5110;\n                        float param_40 = _5116;\n                        float param_41 = _5209;\n                        float param_42 = _5336;\n                        float _5351 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5351;\n                        int2 param_43 = _5205 + int2(1);\n                        int2 param_44 = _5194;\n                        float param_45 = _5110;\n                        float param_46 = _5116;\n                        float param_47 = _5209;\n                        float param_48 = _5351;\n                        float _5366 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_shadow_smp, fa_screen_tex);\n                        best = _5366;\n                    }\n                    if ((_718.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5385 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5194.x, 0))), 0);\n                        float _5389;\n                        if (_5208)\n                        {\n                            _5389 = _5385.y;\n                        }\n                        else\n                        {\n                            float _5397;\n                            if (_5097 < 2.5)\n                            {\n                                _5397 = _5385.z;\n                            }\n                            else\n                            {\n                                _5397 = _5385.w;\n                            }\n                            _5389 = _5397;\n                        }\n                        if (_5389 < 16777214.0)\n                        {\n                            float param_49 = _5389;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5416 = !traced;\n    bool _5423;\n    if (!_5416)\n    {\n        _5423 = _718.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5423 = _5416;\n    }\n    if (_5423)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5436 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, _718, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2393, fa_shadow_tex);\n        m = _5436;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, thread float4& gl_FragCoord, constant fa_shadows& _2393, texture2d<float> fa_screen_tex)\n{\n    bool _5798 = _718.fa_ct_a.x < 0.5;\n    bool _5805;\n    if (!_5798)\n    {\n        _5805 = _2393.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _5805 = _5798;\n    }\n    if (_5805)\n    {\n        return 1.0;\n    }\n    int param = (int(_2393.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _5818 = fa_light_texel(param, fa_light_tex, fa_shadow_smp);\n    float _5819 = _5818.y;\n    float len = _5819;\n    if (_5819 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _5829 = _718.fa_stereo_px.x > 0.0;\n    bool _5837;\n    if (_5829)\n    {\n        _5837 = gl_FragCoord.x >= _718.fa_stereo_px.x;\n    }\n    else\n    {\n        _5837 = _5829;\n    }\n    float4 _5838;\n    if (_5837)\n    {\n        _5838 = _718.fa_camera_pos_r;\n    }\n    else\n    {\n        _5838 = _718.fa_camera_pos;\n    }\n    float _5849 = length(world - _5838.xyz);\n    float _5858 = 1.0 - smoothstep(0.5 * _718.fa_ct_b.x, _718.fa_ct_b.x, _5849);\n    if (_5858 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _5864 = len;\n    float _5867 = fast::min(_5864, 0.89999997615814208984375 * dist);\n    len = _5867;\n    float _5873 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _5849);\n    float _5878 = _5873 + (0.5 * _5867);\n    float3 _5884 = world + (gn * _5873);\n    float _5886 = fa_shadow_noise(_718, gl_FragCoord);\n    float occ = 0.0;\n    float _5947;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5901 = (float(k) + _5886) * 0.083333335816860198974609375;\n        float3 _5909 = _5884 + (l * (_5901 * len));\n        float4 _5915 = float4(_5909, 1.0);\n        float _5920 = dot(_718.fa_ct_vpw, _5915);\n        if (_5920 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _5938 = float2(dot(_718.fa_ct_vpx, _5915), dot(_718.fa_ct_vpy, _5915)) / float2(_5920);\n        float _5942 = _5938.x * 0.5;\n        float _5943 = _5942 + 0.5;\n        if (_718.fa_ct_a.y > 0.5)\n        {\n            _5947 = (_5938.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _5947 = 0.5 - (_5938.y * 0.5);\n        }\n        bool _5963 = _5943 < 0.0;\n        bool _5970;\n        if (!_5963)\n        {\n            _5970 = _5943 >= 1.0;\n        }\n        else\n        {\n            _5970 = _5963;\n        }\n        bool _5977;\n        if (!_5970)\n        {\n            _5977 = _5947 < 0.0;\n        }\n        else\n        {\n            _5977 = _5970;\n        }\n        bool _5984;\n        if (!_5977)\n        {\n            _5984 = _5947 >= 1.0;\n        }\n        else\n        {\n            _5984 = _5977;\n        }\n        if (_5984)\n        {\n            break;\n        }\n        float4 _6008 = fa_screen_tex.read(uint2(clamp(int2(float2(_5943, _5947) * _718.fa_ct_a.zw), int2(0), int2(_718.fa_ct_a.zw) - int2(1))), 0);\n        if (_6008.w < 0.5)\n        {\n            continue;\n        }\n        float _6026 = (dot(_718.fa_ct_fwd.xyz, _5909) + _718.fa_ct_fwd.w) - _6008.x;\n        if ((_6026 > _5873) && (_6026 < _5878))\n        {\n            occ = fast::max(occ, (1.0 - (_5901 * _5901)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_5943, 0.5 - _5942), fast::min(_5947, 1.0 - _5947))));\n        }\n    }\n    return 1.0 - (occ * _5858);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, constant fa_mesh_fs_params& _718, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2393, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_screen_tex, thread float3& fa_lm)\n{\n    int param = li;\n    float _6196 = fa_baked_keep(param, fa_pv_cover, _718, fa_light_tex, fa_shadow_smp, fa_lm);\n    if (_6196 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, _718, fa_light_tex, fa_shadow_smp) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6222 = fa_light_sample_n(param_2, param_3, param_4, _718, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _12114 = _6222.color;\n    float _12115 = _6222.attenuation;\n    float _12116 = _6222.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _6226 = shadow_always || fa_light_is_area;\n    bool _6233;\n    if (!_6226)\n    {\n        _6233 = _2393.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _6233 = _6226;\n    }\n    bool _6242;\n    if (!_6233)\n    {\n        _6242 = dot(seen, _6222.direction) > 0.0;\n    }\n    else\n    {\n        _6242 = _6233;\n    }\n    bool _6251;\n    if (!_6242)\n    {\n        _6251 = dot(coat, _6222.direction) > 0.0;\n    }\n    else\n    {\n        _6251 = _6242;\n    }\n    bool _6258;\n    if (_6251)\n    {\n        _6258 = _6222.type == 0;\n    }\n    else\n    {\n        _6258 = _6251;\n    }\n    if (_6258 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6222.direction;\n        float _6269 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, _718, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2393, fa_shadow_tex, fa_world_pos, fa_screen_tex);\n        _12116 = _6269;\n        _12114 = (_12114 * _6269) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6286;\n        if (_6251)\n        {\n            _6286 = _6222.type != 0;\n        }\n        else\n        {\n            _6286 = _6251;\n        }\n        bool _6292;\n        if (_6286)\n        {\n            _6292 = _12115 > 0.0;\n        }\n        else\n        {\n            _6292 = _6286;\n        }\n        if (_6292)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _718);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_light_tex, fa_shadow_smp).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6222.direction;\n            float _6311 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _718, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2393, fa_shadow_tex, fa_screen_tex);\n            _12116 = _6311;\n            _12114 = (_12114 * _6311) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6330;\n    if (_6251)\n    {\n        _6330 = _718.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _6330 = _6251;\n    }\n    bool _6336;\n    if (_6330)\n    {\n        _6336 = _12115 > 0.0;\n    }\n    else\n    {\n        _6336 = _6330;\n    }\n    if (_6336)\n    {\n        float _6343;\n        if (_6222.type == 0)\n        {\n            _6343 = 1000000000.0;\n        }\n        else\n        {\n            _6343 = _6222._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6222.direction;\n        float param_18 = _6343;\n        float _6361 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, _718, fa_light_tex, fa_shadow_smp, gl_FragCoord, _2393, fa_screen_tex);\n        _12116 *= _6361;\n        _12114 *= _6361;\n    }\n    float _6374 = _12115;\n    float _6375 = _6374 * _6196;\n    _12115 = _6375;\n    float3 _6379 = _12114;\n    float3 _6380 = _6379 * _6196;\n    _12114 = _6380;\n    return LightSample{ _6222.direction, _6380, _6375, _12116, _6222._distance, _6222.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l, constant fa_material& _6400)\n{\n    float _6394;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6394 = 1.0;\n    }\n    else\n    {\n        _6394 = _6400.dark;\n    }\n    return (s.albedo * l.color) * _6394;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2393)\n{\n    if (_2393.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2393.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4677 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4680;\n            if (_4677 == 0)\n            {\n                _4680 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _4688;\n                if (_4677 == 1)\n                {\n                    _4688 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _4696;\n                    if (_4677 == 2)\n                    {\n                        _4696 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _4704;\n                        if (_4677 == 3)\n                        {\n                            _4704 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _4704 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_4677 == 4));\n                        }\n                        _4696 = _4704;\n                    }\n                    _4688 = _4696;\n                }\n                _4680 = _4688;\n            }\n            paint = mix(_4680, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _4736 = int(_2393.fa_shadow_cfg.x + 0.5);\n    float _4746 = dot(world - _2393.fa_shadow_eye.xyz, _2393.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _4749 = _4736 > 0;\n    bool _4758;\n    if (_4749)\n    {\n        int param = _4736 - 1;\n        _4758 = _4746 <= fa_shadow_split_at(param, _2393);\n    }\n    else\n    {\n        _4758 = _4749;\n    }\n    if (_4758)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4762 = _4736 > 1;\n        bool _4769;\n        if (_4762)\n        {\n            _4769 = _4746 > _2393.fa_shadow_split.x;\n        }\n        else\n        {\n            _4769 = _4762;\n        }\n        if (_4769)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4773 = _4736 > 2;\n        bool _4780;\n        if (_4773)\n        {\n            _4780 = _4746 > _2393.fa_shadow_split.y;\n        }\n        else\n        {\n            _4780 = _4773;\n        }\n        if (_4780)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4784 = _4736 > 3;\n        bool _4791;\n        if (_4784)\n        {\n            _4791 = _4746 > _2393.fa_shadow_split.z;\n        }\n        else\n        {\n            _4791 = _4784;\n        }\n        if (_4791)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _718)\n{\n    if (_718.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10314 = int(fa_pv_info.x + 0.5);\n    float3 _10318;\n    if (_10314 == 0)\n    {\n        _10318 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _10325;\n        if (_10314 == 1)\n        {\n            _10325 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _10325 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_10314 == 2));\n        }\n        _10318 = _10325;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10318 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _6877 = int2(frag) & int2(3);\n    int _6880 = _6877.x;\n    int _6883 = _6877.y;\n    int _6884 = _6883 & 1;\n    int _6897 = _6883 >> 1;\n    return (float((4 * ((2 * ((_6880 & 1) ^ _6884)) + _6884)) + ((2 * ((_6880 >> 1) ^ _6897)) + _6897)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _718, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _6920 = _718.fa_retro.z > 0.5;\n    if (_6920)\n    {\n        float3 param = c;\n        float3 _6925 = fa_linear_to_srgb(param);\n        c = _6925;\n    }\n    float _6930 = exp2(_718.fa_retro.x) - 1.0;\n    float _6935;\n    if (_718.fa_retro.y > 0.5)\n    {\n        float _6945;\n        if (gl_FragCoord.x >= _718.fa_stereo_px.x)\n        {\n            _6945 = _718.fa_stereo_px.x;\n        }\n        else\n        {\n            _6945 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6945, 0.0);\n        _6935 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6935 = 0.5;\n    }\n    c = floor((c * _6930) + float3(_6935)) / float3(_6930);\n    if (_6920)\n    {\n        float3 param_2 = c;\n        float3 _6975 = fa_srgb_to_linear(param_2);\n        c = _6975;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _718 [[buffer(1)]], constant fa_material& _6400 [[buffer(5)]], constant fa_shadows& _2393 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11799 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11799 = -_11799;\n    }\n    float2 param = in.fa_uv;\n    float2 _11231 = fa_retro_uv(param, _718, gl_FragCoord);\n    bool _11238 = _718.fa_stereo_px.x > 0.0;\n    bool _11246;\n    if (_11238)\n    {\n        _11246 = gl_FragCoord.x >= _718.fa_stereo_px.x;\n    }\n    else\n    {\n        _11246 = _11238;\n    }\n    float4 _11247;\n    if (_11246)\n    {\n        _11247 = _718.fa_camera_pos_r;\n    }\n    else\n    {\n        _11247 = _718.fa_camera_pos;\n    }\n    float3 _11259 = fast::normalize(_11247.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, _718, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11799, in.fa_world_tangent, _11231, in.fa_vertex_color, _11259, short(gl_FrontFacing) };\n    Surface _11267 = fa_standard_surface(param_2, _718, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11830 = _11267.albedo;\n    float _11831 = _11267.alpha;\n    float3 _11832 = _11267.normal;\n    float _11833 = _11267.metallic;\n    float _11834 = _11267.roughness;\n    float _11835 = _11267.occlusion;\n    float3 _11836 = _11267.emission;\n    float _11837 = _11267.clearcoat;\n    float _11838 = _11267.clearcoat_roughness;\n    float3 _11839 = _11267.sheen_color;\n    float _11840 = _11267.sheen_roughness;\n    float _11841 = _11267.anisotropy;\n    float _11842 = _11267.anisotropy_rotation;\n    float _11843 = _11267.specular;\n    float _11844 = _11267.ior;\n    float3 _11845 = _11267.specular_color;\n    float _11846 = _11267.transmission;\n    float _11847 = _11267.thickness;\n    float3 _11848 = _11267.attenuation_color;\n    float _11849 = _11267.attenuation_distance;\n    float _11850 = _11267.hair;\n    float _11851 = _11267.hair_shift;\n    float _11852 = _11267.hair_secondary_shift;\n    float3 _11853 = _11267.hair_secondary_color;\n    float _11854 = _11267.hair_wrap;\n    float2 _11855 = _11267.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11799, in.fa_world_tangent, _11231, in.fa_vertex_color, _11259, short(gl_FrontFacing) };\n    Surface param_4 = _11267;\n    surface(param_3, param_4);\n    _11830 = param_4.albedo;\n    _11831 = param_4.alpha;\n    _11832 = param_4.normal;\n    _11833 = param_4.metallic;\n    _11834 = param_4.roughness;\n    _11835 = param_4.occlusion;\n    _11836 = param_4.emission;\n    _11837 = param_4.clearcoat;\n    _11838 = param_4.clearcoat_roughness;\n    _11839 = param_4.sheen_color;\n    _11840 = param_4.sheen_roughness;\n    _11841 = param_4.anisotropy;\n    _11842 = param_4.anisotropy_rotation;\n    _11843 = param_4.specular;\n    _11844 = param_4.ior;\n    _11845 = param_4.specular_color;\n    _11846 = param_4.transmission;\n    _11847 = param_4.thickness;\n    _11848 = param_4.attenuation_color;\n    _11849 = param_4.attenuation_distance;\n    _11850 = param_4.hair;\n    _11851 = param_4.hair_shift;\n    _11852 = param_4.hair_secondary_shift;\n    _11853 = param_4.hair_secondary_color;\n    _11854 = param_4.hair_wrap;\n    _11855 = param_4.hair_flow;\n    if (_718.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853, _11854, _11855 };\n        fa_ground_blend(param_5, param_6, _718, fa_light_tex, fa_shadow_smp, fa_smp, fa_emissive_tex);\n        _11830 = param_6.albedo;\n        _11831 = param_6.alpha;\n        _11832 = param_6.normal;\n        _11833 = param_6.metallic;\n        _11834 = param_6.roughness;\n        _11835 = param_6.occlusion;\n        _11836 = param_6.emission;\n        _11837 = param_6.clearcoat;\n        _11838 = param_6.clearcoat_roughness;\n        _11839 = param_6.sheen_color;\n        _11840 = param_6.sheen_roughness;\n        _11841 = param_6.anisotropy;\n        _11842 = param_6.anisotropy_rotation;\n        _11843 = param_6.specular;\n        _11844 = param_6.ior;\n        _11845 = param_6.specular_color;\n        _11846 = param_6.transmission;\n        _11847 = param_6.thickness;\n        _11848 = param_6.attenuation_color;\n        _11849 = param_6.attenuation_distance;\n        _11850 = param_6.hair;\n        _11851 = param_6.hair_shift;\n        _11852 = param_6.hair_secondary_shift;\n        _11853 = param_6.hair_secondary_color;\n        _11854 = param_6.hair_wrap;\n        _11855 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _11799;\n    float3 param_9 = _11830;\n    float3 param_10 = _11832;\n    fa_apply_decals(param_7, param_8, param_9, param_10, _718, fa_light_tex, fa_shadow_smp, fa_env_smp, fa_decal_tex);\n    _11830 = param_9;\n    _11832 = param_10;\n    if (_718.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853, _11854, _11855 };\n        float3 param_12 = _11799;\n        fa_apply_weather(param_11, param_12, fa_footprint, _718, fa_light_tex, fa_shadow_smp, in.fa_world_pos);\n        _11830 = param_11.albedo;\n        _11831 = param_11.alpha;\n        _11832 = param_11.normal;\n        _11833 = param_11.metallic;\n        _11834 = param_11.roughness;\n        _11835 = param_11.occlusion;\n        _11836 = param_11.emission;\n        _11837 = param_11.clearcoat;\n        _11838 = param_11.clearcoat_roughness;\n        _11839 = param_11.sheen_color;\n        _11840 = param_11.sheen_roughness;\n        _11841 = param_11.anisotropy;\n        _11842 = param_11.anisotropy_rotation;\n        _11843 = param_11.specular;\n        _11844 = param_11.ior;\n        _11845 = param_11.specular_color;\n        _11846 = param_11.transmission;\n        _11847 = param_11.thickness;\n        _11848 = param_11.attenuation_color;\n        _11849 = param_11.attenuation_distance;\n        _11850 = param_11.hair;\n        _11851 = param_11.hair_shift;\n        _11852 = param_11.hair_secondary_shift;\n        _11853 = param_11.hair_secondary_color;\n        _11854 = param_11.hair_wrap;\n        _11855 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    float3 result;\n    if (_718.fa_emissive.w > 0.5)\n    {\n        result = _11830;\n    }\n    else\n    {\n        float3 _11330 = _11832;\n        float3 _11331 = fast::normalize(_11330);\n        bool _11337 = _718.fa_pv.y > 0.5;\n        bool _11343;\n        if (_11337)\n        {\n            _11343 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11343 = _11337;\n        }\n        if (_11343)\n        {\n            float3 param_13 = _11331;\n            float3 param_14 = _11259;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, _718, fa_light_tex, fa_shadow_smp, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        _11832 = _11331;\n        float3 param_15 = _11331;\n        float3 lit = (fa_indirect_diffuse(param_15, fa_pv_light, fa_pv_cover, _718, fa_light_tex, fa_shadow_smp, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _11830) * _11835;\n        int _11366 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11366; ln++)\n        {\n            int param_16 = ln;\n            int _11379 = fa_cl_light(param_16, _718, fa_light_tex, fa_shadow_smp, fa_cl_ndir, fa_cl_slot);\n            int param_17 = _11379;\n            if (fa_baked_keep(param_17, fa_pv_cover, _718, fa_light_tex, fa_shadow_smp, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _11379;\n            float3 param_19 = in.fa_world_pos;\n            float3 param_20 = _11799;\n            float3 param_21 = _11799;\n            float3 param_22 = _11799;\n            bool param_23 = true;\n            LightSample _11400 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, _718, fa_light_tex, fa_shadow_smp, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2393, fa_shadow_tex, in.fa_world_pos, fa_screen_tex, in.fa_lm);\n            SurfaceInput param_24 = SurfaceInput{ in.fa_world_pos, _11799, in.fa_world_tangent, _11231, in.fa_vertex_color, _11259, short(gl_FrontFacing) };\n            Surface param_25 = Surface{ _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853, _11854, _11855 };\n            LightSample param_26 = _11400;\n            lit += light(param_24, param_25, param_26, _6400);\n        }\n        result = lit;\n    }\n    float3 _11415 = result;\n    float3 _11416 = _11415 + _11836;\n    result = _11416;\n    float3 param_27 = _11416;\n    float3 param_28 = in.fa_world_pos;\n    float3 _11422 = fa_shadow_debug(param_27, param_28, fa_vsm_level, fa_vsm_fresh, _2393);\n    result = _11422;\n    float3 param_29 = _11422;\n    result = fa_pv_debug(param_29, fa_pv_cover, fa_pv_info, _718);\n    bool _11428 = _718.fa_fog.w > 0.0;\n    bool _11435;\n    if (!_11428)\n    {\n        _11435 = _718.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _11435 = _11428;\n    }\n    if (_11435)\n    {\n        bool _11451;\n        if (_11238)\n        {\n            _11451 = gl_FragCoord.x >= _718.fa_stereo_px.x;\n        }\n        else\n        {\n            _11451 = _11238;\n        }\n        float4 _11452;\n        if (_11451)\n        {\n            _11452 = _718.fa_camera_pos_r;\n        }\n        else\n        {\n            _11452 = _718.fa_camera_pos;\n        }\n        float3 _11462 = in.fa_world_pos - _11452.xyz;\n        float _11468 = dot(_11462, _718.fa_fog_c.xyz);\n        bool _11472 = _718.fa_fog_c.w > 0.5;\n        float _11473;\n        if (_11472)\n        {\n            _11473 = _11468;\n        }\n        else\n        {\n            _11473 = length(_11462);\n        }\n        float _11485 = _11473 - _718.fa_fog_b.x;\n        if (_11485 > 0.0)\n        {\n            float _11494 = _718.fa_fog.w * _11485;\n            float tau = _11494 * _11494;\n            if (_718.fa_fog_b.y > 0.0)\n            {\n                float _11510;\n                if (_11472)\n                {\n                    _11510 = in.fa_world_pos.y - (_718.fa_fog_c.y * _11468);\n                }\n                else\n                {\n                    bool _11530;\n                    if (_11238)\n                    {\n                        _11530 = gl_FragCoord.x >= _718.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11530 = _11238;\n                    }\n                    float4 _11531;\n                    if (_11530)\n                    {\n                        _11531 = _718.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11531 = _718.fa_camera_pos;\n                    }\n                    _11510 = _11531.y;\n                }\n                float _11550 = mix(_11510, in.fa_world_pos.y, fast::clamp(_718.fa_fog_b.x / _11473, 0.0, 1.0));\n                float _11554 = in.fa_world_pos.y - _11550;\n                float _11559 = _11550 - _718.fa_fog_b.z;\n                float _11564 = in.fa_world_pos.y - _718.fa_fog_b.z;\n                bool _11567 = _11559 <= 0.0;\n                bool _11568 = !_11567;\n                bool _11574;\n                if (_11568)\n                {\n                    _11574 = _718.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11574 = _11567;\n                }\n                float _11575;\n                if (_11574)\n                {\n                    _11575 = _718.fa_fog_b.y;\n                }\n                else\n                {\n                    _11575 = _718.fa_fog_b.y * exp(-fast::min(_718.fa_fog_b.w * _11559, 80.0));\n                }\n                bool _11602;\n                if (_11568)\n                {\n                    _11602 = _718.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11602 = _11567;\n                }\n                float _11603;\n                if (_11602)\n                {\n                    _11603 = _718.fa_fog_b.y * _11559;\n                }\n                else\n                {\n                    _11603 = (_718.fa_fog_b.y * (1.0 - exp(-fast::min(_718.fa_fog_b.w * _11559, 80.0)))) / _718.fa_fog_b.w;\n                }\n                bool _11628 = _11564 <= 0.0;\n                bool _11635;\n                if (!_11628)\n                {\n                    _11635 = _718.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11635 = _11628;\n                }\n                float _11636;\n                if (_11635)\n                {\n                    _11636 = _718.fa_fog_b.y * _11564;\n                }\n                else\n                {\n                    _11636 = (_718.fa_fog_b.y * (1.0 - exp(-fast::min(_718.fa_fog_b.w * _11564, 80.0)))) / _718.fa_fog_b.w;\n                }\n                float _11663;\n                if (abs(_11554) < 0.001000000047497451305389404296875)\n                {\n                    _11663 = _11575;\n                }\n                else\n                {\n                    _11663 = (_11636 - _11603) / _11554;\n                }\n                tau += (_11485 * fast::max(_11663, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_718.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_11473 - _718.fa_retro_b.x) / fast::max(_718.fa_retro_b.y - _718.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _718.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11711 = fa_tr_blend;\n    float _11715 = fast::max(_11711, fast::min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11715;\n    if (_11715 > 0.0)\n    {\n        float _11721 = 1.0 - fa_tr_blend;\n        result /= float3(_11721);\n        _11831 *= _11721;\n    }\n    if (_718.fa_retro.x > 0.0)\n    {\n        float3 param_30 = result;\n        float3 _11738 = fa_retro_depth(param_30, _718, gl_FragCoord);\n        result = _11738;\n    }\n    out.fa_frag_color = float4(result, _11831);\n    return out;\n}\n\n",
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
            "inst_name": "_718",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
            "inst_name": "_718",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
            "inst_name": "_718",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
            "inst_name": "_718",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _663, thread float4& gl_FragCoord)\n{\n    float2 _669;\n    if (_663.fa_retro_b.z > 0.5)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _201;\n    if (info.x < 0.0)\n    {\n        _201 = (-1.0) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level0 >> 1);\n    float4 _220 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _225;\n    if ((level0 & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    float2 _246 = float2(max((int2(info.yz + float2(0.5)) >> int2(level0)), int2(1)));\n    float2 _249 = fract(uv);\n    float2 _264 = fast::min(floor((_249 * _246) * float2(0.0078125)), ceil(_246 * float2(0.0078125)) - float2(1.0));\n    int _280 = (int(_225.x) + (int(_264.y) * int(_225.y))) + int(_264.x);\n    int param_1 = (_213 + 8) + (_280 >> 2);\n    float4 _289 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _293 = _280 & 3;\n    float _297;\n    if (_293 == 0)\n    {\n        _297 = _289.x;\n    }\n    else\n    {\n        float _305;\n        if (_293 == 1)\n        {\n            _305 = _289.y;\n        }\n        else\n        {\n            float _313;\n            if (_293 == 2)\n            {\n                _313 = _289.z;\n            }\n            else\n            {\n                _313 = _289.w;\n            }\n            _305 = _313;\n        }\n        _297 = _305;\n    }\n    float _327 = fast::max(_297 - 1.0, 0.0);\n    float _332 = floor(_327 * 0.000244140625);\n    float _337 = _327 - (_332 * 4096.0);\n    float _342 = floor(_337 * 0.015625);\n    int _352 = int(_332);\n    float2 _363 = float2(max((int2(info.yz + float2(0.5)) >> int2(_352)), int2(1)));\n    return float4((((float2(_337 - (_342 * 64.0), _342) * 136.0) + float2(4.0)) + fast::clamp((_249 * _363) - (fast::min(float2(int2(_264 + float2(0.5)) >> int2(max((_352 - level0), 0))), ceil(_363 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _363 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _423 = dx * info.yz;\n    float2 _428 = dy * info.yz;\n    float _432 = dot(_423, _423);\n    float _436 = dot(_428, _428);\n    float _458 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _468 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_432, _436), fast::max(_432, _436) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _458);\n    float _471 = floor(_468);\n    weight = _468 - _471;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_471);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_471 + 1.0, _458));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _498 = dx * tap.zw;\n    float2 _503 = dy * tap.zw;\n    float _511 = fast::max(length(_498), length(_503)) * side;\n    float _515;\n    if (_511 > 4.0)\n    {\n        _515 = 4.0 / _511;\n    }\n    else\n    {\n        _515 = 1.0;\n    }\n    return float4(_498 * _515, _503 * _515);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _557 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _563 = fast::min(_557, float2(128.0) - _557);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_563.x, _563.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _109;\n    if (bool(i.front_facing))\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = fast::normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = fast::normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (bool(i.front_facing))\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _663, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _696 = dfdx(i.uv);\n    float2 _700 = dfdy(i.uv);\n    float4 base_t;\n    if (_663.fa_vt[0].z > 0.5)\n    {\n        float4 param = _663.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _696;\n        float2 param_3 = _700;\n        float param_4 = _663.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _696;\n        float2 param_9 = _700;\n        float4 param_10 = param_5;\n        float param_11 = _663.fa_vt[0].w;\n        float4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _696;\n        float2 param_13 = _700;\n        float4 param_14 = param_6;\n        float param_15 = _663.fa_vt[0].w;\n        float4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_742.xy, _742.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_753.xy, _753.zw)), float4(param_7));\n        if (_663.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _663.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_19 = _663.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _812 = fa_tex_fix(param_21, param_22);\n    float4 _1972 = base_t;\n    _1972.x = _812.x;\n    _1972.y = _812.y;\n    _1972.z = _812.z;\n    base_t = _1972;\n    float4 _827 = (_1972 * _663.fa_base_color) * i.vertex_color;\n    float3 _1904 = i.world_normal;\n    float2 _1927 = float2(0.0);\n    if (_663.fa_maps.z > 0.5)\n    {\n        float2 _849 = dfdx(i.uv);\n        float2 _853 = dfdy(i.uv);\n        float4 normal_t;\n        if (_663.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _663.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _849;\n            float2 param_26 = _853;\n            float param_27 = _663.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _849;\n            float2 param_32 = _853;\n            float4 param_33 = param_28;\n            float param_34 = _663.fa_vt[1].w;\n            float4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _849;\n            float2 param_36 = _853;\n            float4 param_37 = param_29;\n            float param_38 = _663.fa_vt[1].w;\n            float4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_892.xy, _892.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_903.xy, _903.zw)), float4(param_30));\n            if (_663.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _663.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n        }\n        float param_42 = _663.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _962 = fa_tex_fix(param_44, param_45);\n        float3 m = (_962 * 2.0) - float3(1.0);\n        bool _969 = _663.fa_layers_f.w > 0.5;\n        bool _976;\n        if (_969)\n        {\n            _976 = _663.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1927 = m.xy;\n        }\n        else\n        {\n            float3 _985 = m;\n            float2 _987 = _985.xy * _663.fa_maps.x;\n            float3 _1981 = _985;\n            _1981.x = _987.x;\n            _1981.y = _987.y;\n            m = _1981;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1981;\n            _1904 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1001 = dfdx(i.uv);\n    float2 _1005 = dfdy(i.uv);\n    float4 mrt;\n    if (_663.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _663.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1001;\n        float2 param_51 = _1005;\n        float param_52 = _663.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1001;\n        float2 param_57 = _1005;\n        float4 param_58 = param_53;\n        float param_59 = _663.fa_vt[2].w;\n        float4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1001;\n        float2 param_61 = _1005;\n        float4 param_62 = param_54;\n        float param_63 = _663.fa_vt[2].w;\n        float4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1044.xy, _1044.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1055.xy, _1055.zw)), float4(param_55));\n        if (_663.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _663.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_67 = _663.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1113 = fa_tex_fix(param_69, param_70);\n    float4 _1985 = mrt;\n    _1985.x = _1113.x;\n    _1985.y = _1113.y;\n    _1985.z = _1113.z;\n    mrt = _1985;\n    float2 _1139 = dfdx(i.uv);\n    float2 _1143 = dfdy(i.uv);\n    float4 occ_t;\n    if (_663.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _663.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1139;\n        float2 param_74 = _1143;\n        float param_75 = _663.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1139;\n        float2 param_80 = _1143;\n        float4 param_81 = param_76;\n        float param_82 = _663.fa_vt[3].w;\n        float4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1139;\n        float2 param_84 = _1143;\n        float4 param_85 = param_77;\n        float param_86 = _663.fa_vt[3].w;\n        float4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1182.xy, _1182.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1193.xy, _1193.zw)), float4(param_78));\n        if (_663.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _663.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    float param_90 = _663.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1253 = fa_tex_fix(param_92, param_93);\n    float2 _1265 = dfdx(i.uv);\n    float2 _1269 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_663.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _663.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1265;\n        float2 param_97 = _1269;\n        float param_98 = _663.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1265;\n        float2 param_103 = _1269;\n        float4 param_104 = param_99;\n        float param_105 = _663.fa_vt[4].w;\n        float4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1265;\n        float2 param_107 = _1269;\n        float4 param_108 = param_100;\n        float param_109 = _663.fa_vt[4].w;\n        float4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1308.xy, _1308.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1319.xy, _1319.zw)), float4(param_101));\n        if (_663.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _663.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_663.fa_env_horizon.w));\n    }\n    if (_663.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _663.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1389 = fa_tex_fix(param_115, param_116);\n    float _1909 = _663.fa_layers_a.x;\n    float _1910 = _663.fa_layers_a.y;\n    float _1913 = _663.fa_layers_a.z;\n    float _1912 = _663.fa_layers_b.w;\n    float _1915 = _663.fa_layers_c.x;\n    if (_663.fa_layers_c.z > 0.5)\n    {\n        if (mod(_663.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1909 *= _1253.y;\n            _1910 *= _1253.z;\n            _1912 *= occ_t.w;\n        }\n        if (_663.fa_layers_c.z > 1.5)\n        {\n            _1913 *= mrt.x;\n            _1915 *= mrt.w;\n        }\n    }\n    return Surface{ _827.xyz, _827.w, _1904, fast::clamp(_663.fa_pbr.x * _1113.z, 0.0, 1.0), fast::clamp(_663.fa_pbr.y * _1113.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_663.fa_maps.y * (_1253.x - 1.0)), _663.fa_emissive.xyz + (_663.fa_model_emissive.xyz * _1389), _1909, _1910, _663.fa_layers_b.xyz, _1912, _1913, _663.fa_layers_a.w, _1915, _663.fa_layers_c.y, _663.fa_layers_d.xyz, _663.fa_tr_a.x, _663.fa_tr_a.y, _663.fa_tr_b.xyz, _663.fa_tr_a.z, _663.fa_layers_e.x, _663.fa_layers_e.y, _663.fa_layers_e.z, _663.fa_layers_f.xyz, _663.fa_layers_e.w, _1927 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _663 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float fa_water_see = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1775 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1775 = -_1775;\n    }\n    float2 param = in.fa_uv;\n    float2 _1557 = fa_retro_uv(param, _663, gl_FragCoord);\n    bool _1565 = _663.fa_stereo_px.x > 0.0;\n    bool _1573;\n    if (_1565)\n    {\n        _1573 = gl_FragCoord.x >= _663.fa_stereo_px.x;\n    }\n    else\n    {\n        _1573 = _1565;\n    }\n    float4 _1574;\n    if (_1573)\n    {\n        _1574 = _663.fa_camera_pos_r;\n    }\n    else\n    {\n        _1574 = _663.fa_camera_pos;\n    }\n    float3 _1587 = fast::normalize(_1574.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1775, in.fa_world_tangent, _1557, in.fa_vertex_color, _1587, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1775, in.fa_world_tangent, _1557, in.fa_vertex_color, _1587, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _663, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1602 = fast::normalize(param_3.normal);\n    float3 _1617 = fast::normalize(float3(dot(in.fa_pre_r0, _1602), dot(in.fa_pre_r1, _1602), dot(in.fa_pre_r2, _1602)));\n    float _1629 = _1617.z;\n    float2 e = _1617.xy / float2((abs(_1617.x) + abs(_1617.y)) + abs(_1629));\n    if (_1629 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1672 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1679;\n    if (_1672)\n    {\n        _1679 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    if (_1679)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
