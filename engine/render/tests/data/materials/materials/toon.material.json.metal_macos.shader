{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "metal_macos",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex)\n{\n    bool _71 = _62.fa_stereo.x > 0.5;\n    bool _81;\n    if (_71)\n    {\n        _81 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62.fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62.fa_view_proj;\n    }\n    return _83;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _62)\n{\n    bool _100 = _62.fa_retro.x > 0.0;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62.fa_retro.x * _62.fa_retro.y, _62.fa_retro.x) * 0.5;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / float2(_124)) * _120) + float2(0.5)) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _62)\n{\n    float2 _148;\n    if (_62.fa_retro.z > 0.5)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _62, thread uint& gl_InstanceIndex, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = fa_view_proj_eye(_62, gl_InstanceIndex) * float4(_482, 1.0);\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6, _62);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8, _62);\n    float inside = 1.0;\n    if (_62.fa_stereo.x > 0.5)\n    {\n        float _356 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5 * _487.x) + ((0.5 * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _62 [[buffer(0)]], uint gl_InstanceIndex [[instance_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float4x4 param = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_1 = in.fa_position;\n    float3 param_2 = in.fa_normal;\n    float4 param_3 = in.fa_tangent;\n    float2 param_4 = in.fa_texcoord0;\n    float4 param_5 = in.fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _62, gl_InstanceIndex, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float dark;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _1024, thread float4& gl_FragCoord)\n{\n    float2 _7270;\n    if (_1024.fa_retro_b.z > 0.5)\n    {\n        _7270 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7270 = uv;\n    }\n    return _7270;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex)\n{\n    bool _2077 = _1024.fa_cl_info.x < 0.0;\n    bool _2084;\n    if (!_2077)\n    {\n        _2084 = _1024.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2084 = _2077;\n    }\n    bool _2092;\n    if (!_2084)\n    {\n        _2092 = _1024.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2092 = _2084;\n    }\n    bool _2099;\n    if (!_2092)\n    {\n        _2099 = _1024.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2099 = _2092;\n    }\n    bool _2106;\n    if (!_2099)\n    {\n        _2106 = _1024.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2106 = _2099;\n    }\n    if (_2106)\n    {\n        return float4(0.0);\n    }\n    float4 _2115 = float4(world_pos, 1.0);\n    float _2121 = dot(_1024.fa_cl_vpw, _2115);\n    if (!(_2121 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2143 = float2(dot(_1024.fa_cl_vpx, _2115), dot(_1024.fa_cl_vpy, _2115)) / float2(_2121);\n    int _2147 = int(_1024.fa_cl_grid.x);\n    int _2151 = int(_1024.fa_cl_grid.y);\n    int param = (int(_1024.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_1024.fa_cl_fwd.xyz, world_pos) + _1024.fa_cl_fwd.w, _1024.fa_cl_grid.w) / _1024.fa_cl_grid.w) * _1024.fa_cl_grid.z)), 0, int(_1024.fa_cl_info.y) - 1) * _2151) + clamp(int(floor(((_2143.y * 0.5) + 0.5) * _1024.fa_cl_grid.y)), 0, _2151 - 1)) * _2147)) + clamp(int(floor(((_2143.x * 0.5) + 0.5) * _1024.fa_cl_grid.x)), 0, _2147 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2227 = fa_cluster_texel(param, fa_shadow_smp, _1024, fa_light_tex);\n    return int2(int(_2227.x), int(_2227.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6561 = dot(_1024.fa_ct_fwd.xyz, world_pos) + _1024.fa_ct_fwd.w;\n    float _6564 = fwidth(_6561);\n    bool _6567 = _1024.fa_ct_b.y > 0.5;\n    bool _6574;\n    if (!_6567)\n    {\n        _6574 = _1024.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6574 = _6567;\n    }\n    if (_6574)\n    {\n        fa_rt_slope = fast::min(1.5 * _6564, 0.100000001490116119384765625 * _6561);\n    }\n    fa_cl_ndir = int(_1024.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6589 = fa_cluster_lookup(param, fa_shadow_smp, _1024, fa_light_tex);\n    fa_cl_slot = _6589.x;\n    fa_cl_local = _6589.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _6848;\n    if (info.x < 0.0)\n    {\n        _6848 = (-1.0) - info.x;\n    }\n    else\n    {\n        _6848 = info.x;\n    }\n    int _6859 = int(_6848);\n    int param = _6859 + (level0 >> 1);\n    float4 _6866 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _6871;\n    if ((level0 & 1) == 0)\n    {\n        _6871 = _6866.xy;\n    }\n    else\n    {\n        _6871 = _6866.zw;\n    }\n    float2 _6889 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _6892 = fract(uv);\n    float2 _6906 = fast::min(floor((_6892 * _6889) * float2(0.0078125)), ceil(_6889 * float2(0.0078125)) - float2(1.0));\n    int _6922 = (int(_6871.x) + (int(_6906.y) * int(_6871.y))) + int(_6906.x);\n    int param_1 = (_6859 + 8) + (_6922 >> 2);\n    float4 _6930 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _6933 = _6922 & 3;\n    float _6937;\n    if (_6933 == 0)\n    {\n        _6937 = _6930.x;\n    }\n    else\n    {\n        float _6945;\n        if (_6933 == 1)\n        {\n            _6945 = _6930.y;\n        }\n        else\n        {\n            float _6953;\n            if (_6933 == 2)\n            {\n                _6953 = _6930.z;\n            }\n            else\n            {\n                _6953 = _6930.w;\n            }\n            _6945 = _6953;\n        }\n        _6937 = _6945;\n    }\n    float _6967 = fast::max(_6937 - 1.0, 0.0);\n    float _6971 = floor(_6967 * 0.000244140625);\n    float _6976 = _6967 - (_6971 * 4096.0);\n    float _6980 = floor(_6976 * 0.015625);\n    float2 _6996 = fast::max(floor(info.yz * exp2(-_6971)), float2(1.0));\n    return float4((((float2(_6976 - (_6980 * 64.0), _6980) * 136.0) + float2(4.0)) + fast::clamp((_6892 * _6996) - (fast::min(floor(_6906 * exp2(float(level0) - _6971)), ceil(_6996 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _6996 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _7049 = dx * info.yz;\n    float2 _7054 = dy * info.yz;\n    float _7058 = dot(_7049, _7049);\n    float _7062 = dot(_7054, _7054);\n    float _7083 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7092 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_7058, _7062), fast::max(_7058, _7062) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _7083);\n    float _7095 = floor(_7092);\n    weight = _7092 - _7095;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7095);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_7095 + 1.0, _7083));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _7122 = dx * tap.zw;\n    float2 _7127 = dy * tap.zw;\n    float _7135 = fast::max(length(_7122), length(_7127)) * side;\n    float _7139;\n    if (_7135 > 4.0)\n    {\n        _7139 = 4.0 / _7135;\n    }\n    else\n    {\n        _7139 = 1.0;\n    }\n    return float4(_7122 * _7139, _7127 * _7139);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _7181 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _7187 = fast::min(_7181, float2(128.0) - _7181);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_7187.x, _7187.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _7254 = fa_linear_to_srgb(param);\n        c = _7254;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _7262 = fa_srgb_to_linear(param_1);\n            c = _7262;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _836;\n    if (bool(i.front_facing))\n    {\n        _836 = i.world_normal;\n    }\n    else\n    {\n        _836 = -i.world_normal;\n    }\n    float3 _859 = fast::normalize(i.world_tangent.xyz - (_836 * dot(_836, i.world_tangent.xyz)));\n    float3 _882 = fast::normalize(((_859 * m.x) + ((cross(_836, _859) * i.world_tangent.w) * m.y)) + (_836 * m.z));\n    float3 _885;\n    if (bool(i.front_facing))\n    {\n        _885 = _882;\n    }\n    else\n    {\n        _885 = -_882;\n    }\n    return _885;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _7399 = dfdx(i.uv);\n    float2 _7403 = dfdy(i.uv);\n    float4 base_t;\n    if (_1024.fa_vt[0].z > 0.5)\n    {\n        float4 param = _1024.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _7399;\n        float2 param_3 = _7403;\n        float param_4 = _1024.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _7399;\n        float2 param_9 = _7403;\n        float4 param_10 = param_5;\n        float param_11 = _1024.fa_vt[0].w;\n        float4 _7443 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _7399;\n        float2 param_13 = _7403;\n        float4 param_14 = param_6;\n        float param_15 = _1024.fa_vt[0].w;\n        float4 _7454 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_7443.xy, _7443.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_7454.xy, _7454.zw)), float4(param_7));\n        if (_1024.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _1024.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_1024.fa_env_horizon.w));\n    }\n    float param_19 = _1024.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7513 = fa_tex_fix(param_21, param_22);\n    float4 _12889 = base_t;\n    _12889.x = _7513.x;\n    _12889.y = _7513.y;\n    _12889.z = _7513.z;\n    base_t = _12889;\n    float4 _7527 = (_12889 * _1024.fa_base_color) * i.vertex_color;\n    float3 _12596 = i.world_normal;\n    float2 _12619 = float2(0.0);\n    if (_1024.fa_maps.z > 0.5)\n    {\n        float2 _7547 = dfdx(i.uv);\n        float2 _7551 = dfdy(i.uv);\n        float4 normal_t;\n        if (_1024.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _1024.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7547;\n            float2 param_26 = _7551;\n            float param_27 = _1024.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _7547;\n            float2 param_32 = _7551;\n            float4 param_33 = param_28;\n            float param_34 = _1024.fa_vt[1].w;\n            float4 _7590 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7547;\n            float2 param_36 = _7551;\n            float4 param_37 = param_29;\n            float param_38 = _1024.fa_vt[1].w;\n            float4 _7601 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_7590.xy, _7590.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_7601.xy, _7601.zw)), float4(param_30));\n            if (_1024.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _1024.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_1024.fa_env_horizon.w));\n        }\n        float param_42 = _1024.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7660 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7660 * 2.0) - float3(1.0);\n        bool _7667 = _1024.fa_layers_f.w > 0.5;\n        bool _7674;\n        if (_7667)\n        {\n            _7674 = _1024.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _7674 = _7667;\n        }\n        if (_7674)\n        {\n            _12619 = m.xy;\n        }\n        else\n        {\n            float3 _7683 = m;\n            float2 _7685 = _7683.xy * _1024.fa_maps.x;\n            float3 _12898 = _7683;\n            _12898.x = _7685.x;\n            _12898.y = _7685.y;\n            m = _12898;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12898;\n            _12596 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7699 = dfdx(i.uv);\n    float2 _7703 = dfdy(i.uv);\n    float4 mrt;\n    if (_1024.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _1024.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7699;\n        float2 param_51 = _7703;\n        float param_52 = _1024.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _7699;\n        float2 param_57 = _7703;\n        float4 param_58 = param_53;\n        float param_59 = _1024.fa_vt[2].w;\n        float4 _7742 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7699;\n        float2 param_61 = _7703;\n        float4 param_62 = param_54;\n        float param_63 = _1024.fa_vt[2].w;\n        float4 _7753 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_7742.xy, _7742.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_7753.xy, _7753.zw)), float4(param_55));\n        if (_1024.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _1024.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_1024.fa_env_horizon.w));\n    }\n    float param_67 = _1024.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7811 = fa_tex_fix(param_69, param_70);\n    float4 _12902 = mrt;\n    _12902.x = _7811.x;\n    _12902.y = _7811.y;\n    _12902.z = _7811.z;\n    mrt = _12902;\n    float2 _7835 = dfdx(i.uv);\n    float2 _7839 = dfdy(i.uv);\n    float4 occ_t;\n    if (_1024.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _1024.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7835;\n        float2 param_74 = _7839;\n        float param_75 = _1024.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _7835;\n        float2 param_80 = _7839;\n        float4 param_81 = param_76;\n        float param_82 = _1024.fa_vt[3].w;\n        float4 _7878 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7835;\n        float2 param_84 = _7839;\n        float4 param_85 = param_77;\n        float param_86 = _1024.fa_vt[3].w;\n        float4 _7889 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_7878.xy, _7878.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_7889.xy, _7889.zw)), float4(param_78));\n        if (_1024.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _1024.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_1024.fa_env_horizon.w));\n    }\n    float param_90 = _1024.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7948 = fa_tex_fix(param_92, param_93);\n    float2 _7960 = dfdx(i.uv);\n    float2 _7964 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_1024.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _1024.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7960;\n        float2 param_97 = _7964;\n        float param_98 = _1024.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _7960;\n        float2 param_103 = _7964;\n        float4 param_104 = param_99;\n        float param_105 = _1024.fa_vt[4].w;\n        float4 _8003 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7960;\n        float2 param_107 = _7964;\n        float4 param_108 = param_100;\n        float param_109 = _1024.fa_vt[4].w;\n        float4 _8014 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_8003.xy, _8003.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_8014.xy, _8014.zw)), float4(param_101));\n        if (_1024.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _1024.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_1024.fa_env_horizon.w));\n    }\n    if (_1024.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _1024.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8084 = fa_tex_fix(param_115, param_116);\n    float _12601 = _1024.fa_layers_a.x;\n    float _12602 = _1024.fa_layers_a.y;\n    float _12605 = _1024.fa_layers_a.z;\n    float _12604 = _1024.fa_layers_b.w;\n    float _12607 = _1024.fa_layers_c.x;\n    if (_1024.fa_layers_c.z > 0.5)\n    {\n        if (mod(_1024.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _12601 *= _7948.y;\n            _12602 *= _7948.z;\n            _12604 *= occ_t.w;\n        }\n        if (_1024.fa_layers_c.z > 1.5)\n        {\n            _12605 *= mrt.x;\n            _12607 *= mrt.w;\n        }\n    }\n    return Surface{ _7527.xyz, _7527.w, _12596, fast::clamp(_1024.fa_pbr.x * _7811.z, 0.0, 1.0), fast::clamp(_1024.fa_pbr.y * _7811.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_1024.fa_maps.y * (_7948.x - 1.0)), _1024.fa_emissive.xyz + (_1024.fa_model_emissive.xyz * _8084), _12601, _12602, _1024.fa_layers_b.xyz, _12604, _12605, _1024.fa_layers_a.w, _12607, _1024.fa_layers_c.y, _1024.fa_layers_d.xyz, _1024.fa_tr_a.x, _1024.fa_tr_a.y, _1024.fa_tr_b.xyz, _1024.fa_tr_a.z, _1024.fa_layers_e.x, _1024.fa_layers_e.y, _1024.fa_layers_e.z, _1024.fa_layers_f.xyz, _1024.fa_layers_e.w, _12619 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _10955 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10960;\n    if ((level0 & 1) == 0)\n    {\n        _10960 = _10955.xy;\n    }\n    else\n    {\n        _10960 = _10955.zw;\n    }\n    float2 _10978 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10992 = fast::min(floor((uv * _10978) * float2(0.0078125)), ceil(_10978 * float2(0.0078125)) - float2(1.0));\n    int _11008 = (int(_10960.x) + (int(_10992.y) * int(_10960.y))) + int(_10992.x);\n    int param_1 = (base_levels + 8) + (_11008 >> 2);\n    float4 _11016 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _11019 = _11008 & 3;\n    float _11023;\n    if (_11019 == 0)\n    {\n        _11023 = _11016.x;\n    }\n    else\n    {\n        float _11031;\n        if (_11019 == 1)\n        {\n            _11031 = _11016.y;\n        }\n        else\n        {\n            float _11039;\n            if (_11019 == 2)\n            {\n                _11039 = _11016.z;\n            }\n            else\n            {\n                _11039 = _11016.w;\n            }\n            _11031 = _11039;\n        }\n        _11023 = _11031;\n    }\n    float _11053 = fast::max(_11023 - 1.0, 0.0);\n    float _11057 = floor(_11053 * 0.000244140625);\n    float _11062 = _11053 - (_11057 * 4096.0);\n    float _11066 = floor(_11062 * 0.015625);\n    float2 _11082 = fast::max(floor(g0.yz * exp2(-_11057)), float2(1.0));\n    return float4(((float2(_11062 - (_11066 * 64.0), _11066) * 136.0) + float2(4.0)) + fast::clamp((uv * _11082) - (fast::min(floor(_10992 * exp2(float(level0) - _11057)), ceil(_11082 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _11082);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _11129 = int(_1024.fa_retro_b.w + 0.5);\n    int param = _11129 - 1;\n    float4 _11134 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _11129;\n    float4 _11139 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _11129 + 1;\n    float4 _11144 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _11129 + 2;\n    float4 _11149 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _11129 + 3;\n    float4 _11154 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _11129 + 4;\n    float4 _11159 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _11165 = float4(world, 1.0);\n    float _11172 = dot(_11139, _11165);\n    float3 _11179 = dfdx(world);\n    float3 _11182 = dfdy(world);\n    float2 _11187 = _11154.xy;\n    float2 _11190 = (float3(dot(_11134, _11165), _11172, dot(_11144, _11165)).xz * _11187) + float2(0.5);\n    bool _11194 = any(_11190 < float2(0.0));\n    bool _11201;\n    if (!_11194)\n    {\n        _11201 = any(_11190 > float2(1.0));\n    }\n    else\n    {\n        _11201 = _11194;\n    }\n    if (_11201)\n    {\n        return;\n    }\n    float3 _11207 = _11134.xyz;\n    float3 _11211 = _11144.xyz;\n    float2 _11219 = _11149.yz;\n    float2 _11220 = (float2(dot(_11207, _11179), dot(_11211, _11179)) * _11187) * _11219;\n    float2 _11236 = (float2(dot(_11207, _11182), dot(_11211, _11182)) * _11187) * _11219;\n    float _11240 = dot(_11220, _11220);\n    float _11244 = dot(_11236, _11236);\n    float4 param_6 = _11149;\n    int param_7 = int(_11149.x + 0.5);\n    float2 param_8 = _11190;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_11240, _11244), fast::max(_11240, _11244) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _11154.z - 1.0));\n    float4 _11277 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _11282 = _11277.xy - float2(0.5);\n    float2 _11285 = floor(_11282);\n    int2 _11286 = int2(_11285);\n    float2 _11297 = _11282 - _11285;\n    float4 _11304 = fa_emissive_tex.read(uint2(_11286), 0);\n    float4 _11312 = fa_emissive_tex.read(uint2((_11286 + int2(1, 0))), 0);\n    float4 _11320 = fa_emissive_tex.read(uint2((_11286 + int2(0, 1))), 0);\n    float4 _11328 = fa_emissive_tex.read(uint2((_11286 + int2(1))), 0);\n    int2 _11335 = _11286 + int2(int(_11149.w + 0.5), 0);\n    float4 _11337 = fa_emissive_tex.read(uint2(_11335), 0);\n    float4 _11347 = fa_emissive_tex.read(uint2((_11335 + int2(1, 0))), 0);\n    float4 _11357 = fa_emissive_tex.read(uint2((_11335 + int2(0, 1))), 0);\n    float4 _11367 = fa_emissive_tex.read(uint2((_11335 + int2(1))), 0);\n    float _11378 = ((_11304.w * 65280.0) + (_11337.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11387 = ((_11312.w * 65280.0) + (_11347.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11396 = ((_11320.w * 65280.0) + (_11357.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11405 = ((_11328.w * 65280.0) + (_11367.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11412 = _11297.x;\n    float _11420 = _11297.y;\n    float _11423 = _11159.y;\n    float _11438 = 1.0 - smoothstep(0.0, _1024.fa_leaf_b.w, (_11172 - (_11159.x + (mix(mix(_11378, _11387, _11412), mix(_11396, _11405, _11412), _11420) * _11423))) * _11159.z);\n    if (_11438 <= 0.0)\n    {\n        return;\n    }\n    float4 _11449 = float4(_11412);\n    float4 _11459 = float4(_11420);\n    float4 _11460 = mix(mix(_11304, _11312, _11449), mix(_11320, _11328, _11449), _11459);\n    float4 _11477 = mix(mix(_11337, _11347, _11449), mix(_11357, _11367, _11449), _11459);\n    float2 _11487 = float2(1.0) / fast::max(_11187 * _11277.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _11525 = (_11477.xy * 2.0) - float2(1.0);\n    float3 _11545 = (fast::normalize(float3(-((mix(_11387 - _11378, _11405 - _11396, _11420) * _11423) / _11487.x), 1.0, -((mix(_11396 - _11378, _11405 - _11387, _11412) * _11423) / _11487.y))) * sqrt(fast::max(1.0 - dot(_11525, _11525), 0.0))) + float3(_11525.x, 0.0, _11525.y);\n    float3 _11570;\n    if (_11154.w > 0.5)\n    {\n        float3 param_10 = _11460.xyz;\n        float param_11 = 1.0;\n        float3 _11577 = fa_tex_fix(param_10, param_11);\n        _11570 = _11577;\n    }\n    else\n    {\n        _11570 = _11460.xyz;\n    }\n    float3 _11583 = float3(_11438);\n    s.albedo = mix(s.albedo, _11570, _11583);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_11207 * _11545.x) + (_11139.xyz * _11545.y)) + (_11211 * _11545.z)), _11583));\n    s.roughness = mix(s.roughness, _11477.z, _11438);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2307 = rect.zw - rect.xy;\n    float2 _2311 = _2307 * atlas;\n    float2 _2315 = ddx * _2311;\n    float2 _2319 = ddy * _2311;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2307)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2315, _2315), dot(_2319, _2319)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2352 = _1024.fa_counts.y < 0.5;\n    bool _2359;\n    if (!_2352)\n    {\n        _2359 = _1024.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2359 = _2352;\n    }\n    if (_2359)\n    {\n        return;\n    }\n    float3 _2365 = dfdx(world_pos);\n    float3 _2368 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2372 = fa_cluster_texel(param, fa_shadow_smp, _1024, fa_light_tex);\n    int _2376 = int(_2372.w);\n    if (_2376 < 1)\n    {\n        return;\n    }\n    int _2386 = int(_1024.fa_counts.y + 0.5);\n    int param_1 = _2386;\n    float4 _2390 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2393 = _2390.yz;\n    int _2397 = int(_2390.w);\n    int param_2 = _2386 + 1;\n    float4 _2402 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2403 = _2402.x;\n    int _2409 = int(_1024.fa_counts.w + 0.5) - 1;\n    int _2413 = int(_2372.z);\n    float3 _2678;\n    for (int k = 0; k < _2376; k++)\n    {\n        int _2426 = _2413 + k;\n        int param_3 = _2397 + (_2426 >> 2);\n        int _2443 = (_2386 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2426 & 3]) * 7);\n        int param_4 = _2443 + 6;\n        float4 _2448 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2448.w + 0.5) >> _2409) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2443;\n        float4 _2463 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2443 + 1;\n        float4 _2468 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2443 + 2;\n        float4 _2473 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2476 = _2463.xyz;\n        float _2481 = dot(_2476, world_pos) + _2463.w;\n        float3 _2483 = _2468.xyz;\n        float _2488 = dot(_2483, world_pos) + _2468.w;\n        float3 _2490 = _2473.xyz;\n        float _2495 = dot(_2490, world_pos) + _2473.w;\n        bool _2500 = abs(_2481) > 0.5;\n        bool _2508;\n        if (!_2500)\n        {\n            _2508 = abs(_2488) > 0.5;\n        }\n        else\n        {\n            _2508 = _2500;\n        }\n        bool _2516;\n        if (!_2508)\n        {\n            _2516 = abs(_2495) > 0.5;\n        }\n        else\n        {\n            _2516 = _2508;\n        }\n        if (_2516)\n        {\n            continue;\n        }\n        float _2531 = fast::clamp(dot(geo_normal, fast::normalize(_2490)) * _2448.z, 0.0, 1.0);\n        if (_2531 <= 0.0)\n        {\n            continue;\n        }\n        float _2551 = (fast::clamp((0.5 - abs(_2495)) * 10.0, 0.0, 1.0) * _2531) * _2448.x;\n        float2 _2559 = float2(_2481 + 0.5, 0.5 - _2488);\n        float2 _2569 = float2(dot(_2476, _2365), dot(_2483, _2365));\n        float2 _2579 = float2(dot(_2476, _2368), dot(_2483, _2368));\n        int param_8 = _2443 + 5;\n        float4 _2584 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2443 + 3;\n        float4 _2589 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2443 + 4;\n        float4 _2594 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2584.xyz;\n        bool _2604 = _2589.z > _2589.x;\n        if (_2604)\n        {\n            float4 param_11 = _2589;\n            float2 param_12 = _2559;\n            float2 param_13 = _2393;\n            float2 param_14 = _2569;\n            float2 param_15 = _2579;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2403 > 0.5) && (_2403 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2630 = fa_dc_to_linear(param_16);\n                float4 _12715 = tx;\n                _12715.x = _2630.x;\n                _12715.y = _2630.y;\n                _12715.z = _2630.z;\n                tx = _12715;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2551 * tex_a) * _2584.w, 0.0, 1.0)));\n        if (_2594.z > _2594.x)\n        {\n            float4 param_17 = _2594;\n            float2 param_18 = _2559;\n            float2 param_19 = _2393;\n            float2 param_20 = _2569;\n            float2 param_21 = _2579;\n            float4 _2674 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2403 > 1.5)\n            {\n                float3 param_22 = _2674.xyz;\n                float3 _2684 = fa_dc_to_srgb(param_22);\n                _2678 = _2684;\n            }\n            else\n            {\n                _2678 = _2674.xyz;\n            }\n            float3 _2693 = (_2678 * 2.0) - float3(1.0);\n            float2 _2698 = _2693.xy * _2448.y;\n            float3 _2720 = (fast::normalize(_2476) * _2698.x) + (fast::normalize(_2483) * _2698.y);\n            float3 _2723 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2723, fast::normalize((_2723 * fast::max(_2693.z, 0.0500000007450580596923828125)) + (_2720 - (_2723 * dot(_2723, _2720)))), float3(fast::clamp(_2551 * (_2604 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _8419 = ix < org.x;\n    bool _8428;\n    if (!_8419)\n    {\n        _8428 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8428 = _8419;\n    }\n    bool _8436;\n    if (!_8428)\n    {\n        _8436 = iz < org.y;\n    }\n    else\n    {\n        _8436 = _8428;\n    }\n    bool _8445;\n    if (!_8436)\n    {\n        _8445 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8445 = _8436;\n    }\n    if (_8445)\n    {\n        return 0.0;\n    }\n    int _8455 = ((ix & 31) * 32) + (iz & 31);\n    int _8460 = base + (_8455 >> 2);\n    float4 _8471 = fa_light_tex.read(uint2(int2(_8460 & 1023, _8460 >> 10)), 0);\n    int _8474 = _8455 & 3;\n    float _8478;\n    if (_8474 == 0)\n    {\n        _8478 = _8471.x;\n    }\n    else\n    {\n        float _8486;\n        if (_8474 == 1)\n        {\n            _8486 = _8471.y;\n        }\n        else\n        {\n            float _8494;\n            if (_8474 == 2)\n            {\n                _8494 = _8471.z;\n            }\n            else\n            {\n                _8494 = _8471.w;\n            }\n            _8486 = _8494;\n        }\n        _8478 = _8486;\n    }\n    return float(y < (_8478 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_1024.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8524 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8529 = _8524.xz - float2(0.5);\n    float2 _8532 = floor(_8529);\n    float2 _8536 = _8529 - _8532;\n    int _8540 = int(_8532.x);\n    int _8544 = int(_8532.y);\n    int _8548 = int(_1024.fa_weather3.x);\n    int2 _8556 = int2(int(_1024.fa_weather3.y), int(_1024.fa_weather3.z));\n    int param = _8540;\n    int param_1 = _8544;\n    float _8564 = _8524.y;\n    float param_2 = _8564;\n    int param_3 = _8548;\n    int2 param_4 = _8556;\n    int _8572 = _8540 + 1;\n    int param_5 = _8572;\n    int param_6 = _8544;\n    float param_7 = _8564;\n    int param_8 = _8548;\n    int2 param_9 = _8556;\n    int _8586 = _8544 + 1;\n    int param_10 = _8540;\n    int param_11 = _8586;\n    float param_12 = _8564;\n    int param_13 = _8548;\n    int2 param_14 = _8556;\n    int param_15 = _8572;\n    int param_16 = _8586;\n    float param_17 = _8564;\n    int param_18 = _8548;\n    int2 param_19 = _8556;\n    float _8616 = _8536.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _8616), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _8616), _8536.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _1024)\n{\n    return _1024.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8206 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8216 = _8206 + float3(dot(_8206, _8206.yzx + float3(33.3300018310546875)));\n    return fract((_8216.x + _8216.y) * _8216.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8230 = floor(p);\n    float2 _8233 = fract(p);\n    float2 _8241 = (_8233 * _8233) * (float2(3.0) - (_8233 * 2.0));\n    float2 _8246 = mod(_8230, float2(period));\n    float2 _8253 = mod(_8230 + float2(1.0), float2(period));\n    float2 param = _8246;\n    float2 param_1 = float2(_8253.x, _8246.y);\n    float _8265 = _8241.x;\n    float2 param_2 = float2(_8246.x, _8253.y);\n    float2 param_3 = _8253;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8265), mix(fa_hash21(param_2), fa_hash21(param_3), _8265), _8241.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _1024)\n{\n    float _8308 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8308 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8316 = xz * 3.0;\n    float2 _8322 = mod(floor(_8316), float2(3840.0));\n    float2 param = _8322 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8340 = fract(_8316) - float2(0.5);\n    float2 param_1 = _8322 + float2(3.0);\n    float2 param_2 = _8322 + float2(29.0);\n    float2 _8358 = _8340 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8322 + float2(17.0);\n    float _8370 = fract((_1024.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8373 = length(_8358);\n    float _8378 = _8373 - (_8370 * 0.3499999940395355224609375);\n    return (_8358 / float2(fast::max(_8373, 9.9999997473787516355514526367188e-05))) * ((sin(_8378 * 70.0) * (((1.0 - _8370) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8378)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8340.x), abs(_8340.y))))) * _8308);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _8632 = fast::clamp(_1024.fa_weather.x, 0.0, 1.0);\n    float wet = _8632;\n    float _8636 = fast::clamp(_1024.fa_weather.y, 0.0, 1.0);\n    float snow = _8636;\n    float _8640 = fast::clamp(_1024.fa_weather.w, 0.0, 1.0);\n    float pud = _8640;\n    if (((_8632 <= 0.0) && (_8636 <= 0.0)) && (_8640 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8658 = 1.0 - fa_shelter(param, fa_shadow_smp, _1024, fa_light_tex, fa_world_pos);\n    float _8660 = wet;\n    float _8661 = _8660 * _8658;\n    wet = _8661;\n    float _8663 = snow;\n    float _8664 = _8663 * _8658;\n    snow = _8664;\n    float _8666 = pud;\n    float _8667 = _8666 * _8658;\n    pud = _8667;\n    if (((_8661 <= 0.0) && (_8664 <= 0.0)) && (_8667 <= 0.0))\n    {\n        return;\n    }\n    float3 _8682 = s.normal;\n    float _8686 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8682).y);\n    float _8689 = s.metallic;\n    float _8691 = 1.0 - fast::clamp(_8689, 0.0, 1.0);\n    float _8695 = 1.0 - _8686;\n    float _8696 = wet * _8695;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8696) * _8691));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8696);\n    float _8719 = (0.300000011920928955078125 * _8696) * _8691;\n    if (_8719 > s.clearcoat)\n    {\n        s.clearcoat = _8719;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8732;\n    if (pud > 0.0)\n    {\n        _8732 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8732 = 0.0;\n    }\n    if (_8732 > 0.0)\n    {\n        float2 _8750 = fa_world_pos.xz + fa_weather_origin(_1024);\n        float2 param_1 = _8750 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_8750 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8783 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8732) * _8695;\n        if (_8783 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8783));\n            float _8798 = fast::clamp(_1024.fa_weather2.x, 0.0, 1.0);\n            if (_8798 > 0.0)\n            {\n                float2 param_5 = _8750;\n                float param_6 = _8798;\n                float param_7 = fa_footprint;\n                float2 _8810 = fa_ripples(param_5, param_6, param_7, _1024);\n                n += (float3(_8810.x, 0.0, _8810.y) * _8783);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8783));\n            s.metallic *= (1.0 - _8783);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8783);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8783);\n            s.clearcoat = fast::max(s.clearcoat, _8783);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_1024.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8686 * 0.949999988079071044921875));\n    s.metallic *= _8695;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8686);\n    s.clearcoat *= _8695;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _9518 = float(3 << rootLevel);\n    float span = _9518;\n    float3 _9524 = floor(rel / float3(_9518));\n    bool _9527 = any(_9524 < float3(0.0));\n    bool _9535;\n    if (!_9527)\n    {\n        _9535 = any(_9524 >= dims);\n    }\n    else\n    {\n        _9535 = _9527;\n    }\n    if (_9535)\n    {\n        return 0;\n    }\n    int _9555 = int((_9524.x + (dims.x * (_9524.y + (dims.y * _9524.z)))) + 0.5);\n    int param = base + (_9555 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_9555 & 3]);\n    float3 org = _9524 * span;\n    int _9573 = rootLevel + 2;\n    for (int k = 0; (k < _9573) && (code > 0); k++)\n    {\n        float _9586 = span;\n        float _9587 = _9586 * 0.5;\n        span = _9587;\n        float3 _9589 = org;\n        float3 _9594 = step(_9589 + float3(_9587), rel);\n        org = _9589 + (_9594 * _9587);\n        int _9612 = int(((_9594.x + (2.0 * _9594.y)) + (4.0 * _9594.z)) + 0.5);\n        int param_1 = (base + code) + (_9612 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_9612 & 3]);\n    }\n    int _9629;\n    if (code < 0)\n    {\n        _9629 = -code;\n    }\n    else\n    {\n        _9629 = 0;\n    }\n    return _9629;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5981 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5984 = _5981.x;\n    float _5986 = _5981.z;\n    float2 e = float2(_5984, _5986);\n    if (_5981.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5986)) * ((_5984 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5984)) * ((_5986 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _9644 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9652 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9660 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _9664 = fast::max(_9644.w, 9.9999997473787516355514526367188e-05);\n    float3 _9672 = (fa_world_pos - _9644.xyz) / float3(_9664);\n    int _9679 = region + int(_9660.x + 0.5);\n    int param_3 = _9679;\n    float3 param_4 = _9672;\n    float3 param_5 = _9652.xyz;\n    int param_6 = int(_9652.w + 0.5);\n    int _9693 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_9693 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _9707 = _9672 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9711 = _9679 + _9693;\n    int param_7 = _9711;\n    float4 _9713 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _9717 = _9713.x < 0.0;\n    int _9720;\n    if (_9717)\n    {\n        _9720 = min(int(_9713.y + 0.5), 8);\n    }\n    else\n    {\n        _9720 = 1;\n    }\n    float _9734 = 0.3257350027561187744140625 * n.y;\n    float _9738 = 0.3257350027561187744140625 * n.z;\n    float _9742 = 0.3257350027561187744140625 * n.x;\n    float _9749 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9756 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9765 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9772 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9785 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9795 = 8 + int(_9660.w);\n    int _9807;\n    float _9963;\n    float _9976;\n    float _9990;\n    for (int i = 0; i < _9720; i++)\n    {\n        if (_9717)\n        {\n            int param_8 = (_9711 + 1) + (i / 4);\n            _9807 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _9807 = _9693;\n        }\n        float4 brick = _9713;\n        if (_9717)\n        {\n            int param_9 = _9679 + _9807;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _9840 = int(brick.x + 0.5);\n        int _9843 = _9840 & 15;\n        float _9847 = float(1 << _9843);\n        bool _9850 = !_9717;\n        bool _9856;\n        if (_9850)\n        {\n            _9856 = (_9840 & 16) != 0;\n        }\n        else\n        {\n            _9856 = _9850;\n        }\n        bool _9860 = (_9840 & 32) != 0;\n        float3 spot = _9672;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9717)\n        {\n            float3 _9869 = spot;\n            float3 _9878 = fast::clamp(_9869, brick.yzw, brick.yzw + float3(3.0 * _9847));\n            float _9885 = 1.0 - (length(_9869 - _9878) / _9847);\n            within = _9885;\n            spot = _9878;\n            if (!(_9885 > 0.0))\n            {\n                continue;\n            }\n            float _9895 = 1.0 - within;\n            pull = within / fast::max(_9895 * _9895, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9664 * _9847;\n            info.x = float(_9843);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _9922 = (spot - brick.yzw) / float3(_9847);\n        float3 _9925 = floor(_9922);\n        float3 _9926 = fast::clamp(_9925, float3(0.0), float3(2.0));\n        float3 _9931 = fast::clamp(_9922 - _9926, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _9795; k++)\n        {\n            float _9949 = float(k & 1);\n            float _9953 = float((k >> 1) & 1);\n            float _9957 = float((k >> 2) & 1);\n            if (_9949 > 0.5)\n            {\n                _9963 = _9931.x;\n            }\n            else\n            {\n                _9963 = 1.0 - _9931.x;\n            }\n            if (_9953 > 0.5)\n            {\n                _9976 = _9931.y;\n            }\n            else\n            {\n                _9976 = 1.0 - _9931.y;\n            }\n            if (_9957 > 0.5)\n            {\n                _9990 = _9931.z;\n            }\n            else\n            {\n                _9990 = 1.0 - _9931.z;\n            }\n            float w = (_9963 * _9976) * _9990;\n            float3 _10004 = _9926 + float3(_9949, _9953, _9957);\n            int _10017 = int(((_10004.x + (4.0 * _10004.y)) + (16.0 * _10004.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9679 + _9807) + 1) + (_10017 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _10037 = int(blocks[_10017 & 3]);\n            if (_10037 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10037 < 0))\n            {\n                continue;\n            }\n            float2 _10064 = float2(float(_10037 % 102) * 10.0, 1024.0 + (float(_10037 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_9860)\n            {\n                float2 param_11 = _10064 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _10087 = ((_9707 - (brick.yzw + (_10004 * _9847))) * _9664) - moved;\n            float _10090 = length(_10087);\n            if (_10090 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _10099 = _10087 / float3(_10090);\n                float _10106 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10099, n)) * 0.5);\n                w *= (_10106 * _10106);\n                if (!_9856)\n                {\n                    float3 param_12 = _10099;\n                    float2 param_13 = (_10064 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _10127 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _10134 = fast::min(_10090 / _9660.y, 1.0);\n                    float _10137 = _10127.x;\n                    if (_10134 > _10137)\n                    {\n                        float _10150 = fast::max(_10127.y - (_10137 * _10137), 0.0);\n                        float _10155 = _10134 - _10137;\n                        float _10164 = _10150 / fast::max(_10150 + (_10155 * _10155), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10164 * _10164) * _10164);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _10064 + float2(0.5, 10.5);\n            float4 _10184 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _10064 + float2(1.5, 10.5);\n            float4 _10189 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _10064 + float2(2.5, 10.5);\n            float4 _10194 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _10064 + float2(3.5, 10.5);\n            float4 _10199 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _10064 + float2(4.5, 10.5);\n            float4 _10204 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _10064 + float2(5.5, 10.5);\n            float4 _10209 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _10064 + float2(6.5, 10.5);\n            here += ((((((((((_10184.xyz * 0.2820948064327239990234375) + (float3(_10184.w, _10189.xy) * _9734)) + (float3(_10189.zw, _10194.x) * _9738)) + (_10194.yzw * _9742)) + (_10199.xyz * _9749)) + (float3(_10199.w, _10204.xy) * _9756)) + (float3(_10204.zw, _10209.x) * _9765)) + (_10209.yzw * _9772)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _9785)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10300 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10300 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10300 / total));\n        weights += _10300;\n        if (_9850 || (_10300 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9925, float3(1.0)), 2.0);\n        }\n        if (_9717 && (_10300 > strongest))\n        {\n            strongest = _10300;\n            spacing = _9664 * _9847;\n            info.x = float(_9843);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _9660.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _10374 = !moving;\n    bool _10381;\n    if (_10374)\n    {\n        _10381 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10381 = _10374;\n    }\n    if (_10381)\n    {\n        return;\n    }\n    float4 _10386 = slot;\n    float _10388 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10386;\n    spacing = _10388;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _10397 = left * layer.w;\n    bool _10400 = !(left > 0.001000000047497451305389404296875);\n    bool _10407;\n    if (!_10400)\n    {\n        _10407 = !(_10397 > 0.0);\n    }\n    else\n    {\n        _10407 = _10400;\n    }\n    if (_10407)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10397);\n    left -= _10397;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _10425 = int(_1024.fa_pv.x + 0.5);\n    int _10430 = int(_1024.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10430) && (i < 8); i++)\n    {\n        int param = _10425;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10473 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _10473;\n        if (!(_10473.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10430 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _1024, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_1024.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5961 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5961;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _1024)\n{\n    return 1.0 + (3.0 * fast::clamp(_1024.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _1024, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6077 = (1.0 - _1024.fa_rpa_tile.w) - _1024.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6082 = _1024.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6077 > 0.0005000000237487256526947021484375)\n    {\n        if (_6082)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1024.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _1024, fa_env_smp, fa_probe_atlas) * _6077;\n            }\n        }\n        else\n        {\n            amb = _1024.fa_ambient.xyz * _6077;\n        }\n    }\n    bool _6133 = _1024.fa_rpa_tile.w > 0.0;\n    if (_6133)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1024.fa_rpa_tile.xy;\n            float param_4 = _1024.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _1024, fa_env_smp, fa_probe_atlas) * _1024.fa_rpa_tile.w);\n        }\n    }\n    bool _6164 = _1024.fa_rpb_tile.w > 0.0;\n    if (_6164)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1024.fa_rpb_tile.xy;\n            float param_7 = _1024.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _1024, fa_env_smp, fa_probe_atlas) * _1024.fa_rpb_tile.w);\n        }\n    }\n    if ((_6082 || _6133) || _6164)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_1024);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_grid(thread const int& rec, thread const float3& n, thread const float3& v, thread float& cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    cover = 0.0;\n    int param = rec;\n    float4 _8899 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = rec + 1;\n    float4 _8904 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = rec + 2;\n    float4 _8909 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = rec + 3;\n    float4 _8914 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    bool _8917 = _8914.z < 0.5;\n    bool _8925;\n    if (!_8917)\n    {\n        _8925 = fa_atlas_size(fa_env_smp, fa_probe_atlas).y < 1155.0;\n    }\n    else\n    {\n        _8925 = _8917;\n    }\n    if (_8925)\n    {\n        return float3(0.0);\n    }\n    float _8932 = fast::max(_8899.w, 9.9999997473787516355514526367188e-05);\n    float3 _8935 = _8904.xyz;\n    float3 _8939 = _8899.xyz;\n    float3 _8943 = (fa_world_pos - _8939) / float3(_8932);\n    float3 _8952 = fast::min(_8943 + float3(0.5), (_8935 - float3(0.5)) - _8943);\n    float _8961 = fast::min(_8952.x, fast::min(_8952.y, _8952.z));\n    if (!(_8961 > 0.0))\n    {\n        return float3(0.0);\n    }\n    float3 _8976 = _8935 - float3(1.0);\n    float3 _8977 = fast::clamp(_8943, float3(0.0), _8976);\n    float3 _8985 = fast::min(floor(_8977), fast::max(_8935 - float3(2.0), float3(0.0)));\n    float3 _8989 = _8977 - _8985;\n    float3 _9001 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8932));\n    int _9006 = int(_8909.y + 0.5);\n    float _9011 = 0.3257350027561187744140625 * n.y;\n    float _9015 = 0.3257350027561187744140625 * n.z;\n    float _9019 = 0.3257350027561187744140625 * n.x;\n    float _9026 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9033 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9042 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9049 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9062 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float wsum = 0.0;\n    int _9069 = 8 + int(_8914.w);\n    float _9096;\n    float _9109;\n    float _9123;\n    for (int k = 0; k < _9069; k++)\n    {\n        float _9082 = float(k & 1);\n        float _9086 = float((k >> 1) & 1);\n        float _9090 = float((k >> 2) & 1);\n        if (_9082 > 0.5)\n        {\n            _9096 = _8989.x;\n        }\n        else\n        {\n            _9096 = 1.0 - _8989.x;\n        }\n        if (_9086 > 0.5)\n        {\n            _9109 = _8989.y;\n        }\n        else\n        {\n            _9109 = 1.0 - _8989.y;\n        }\n        if (_9090 > 0.5)\n        {\n            _9123 = _8989.z;\n        }\n        else\n        {\n            _9123 = 1.0 - _8989.z;\n        }\n        float _9133 = (_9096 * _9109) * _9123;\n        if (!(_9133 > 0.0))\n        {\n            continue;\n        }\n        float3 _9146 = fast::min(_8985 + float3(_9082, _9086, _9090), _8976);\n        int _9166 = int(((_8909.x + _9146.x) + (_8904.x * (_9146.y + (_8904.y * _9146.z)))) + 0.5);\n        float2 _9180 = float2(float(_9166 % _9006) * 10.0, 1024.0 + (float(_9166 / _9006) * 11.0));\n        float2 param_4 = _9180 + float2(9.5, 10.5);\n        float4 _9188 = fa_gi_fetch(param_4, fa_env_smp, fa_probe_atlas);\n        bool _9191 = _9188.y < 0.5;\n        bool _9200;\n        if (!_9191)\n        {\n            _9200 = _9188.x > _8914.y;\n        }\n        else\n        {\n            _9200 = _9191;\n        }\n        if (_9200)\n        {\n            continue;\n        }\n        float3 _9212 = _9001 - (_8939 + (_9146 * _8932));\n        float _9215 = length(_9212);\n        float3 _9221 = _9212 / float3(fast::max(_9215, 9.9999997473787516355514526367188e-05));\n        float _9231 = fast::max(9.9999997473787516355514526367188e-05, (dot(-_9221, n) + 1.0) * 0.5);\n        float w = _9133 * (_9231 * _9231);\n        float3 param_5 = _9221;\n        float2 param_6 = (_9180 + float2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + float2(0.5)) * 8.0);\n        float4 _9251 = fa_gi_fetch(param_6, fa_env_smp, fa_probe_atlas);\n        float _9258 = _9215 / fast::max(_8909.z, 9.9999997473787516355514526367188e-05);\n        float _9261 = _9251.x;\n        if (_9258 > _9261)\n        {\n            float _9274 = fast::max(_9251.y - (_9261 * _9261), 0.0);\n            float _9279 = _9258 - _9261;\n            float _9288 = _9274 / fast::max(_9274 + (_9279 * _9279), 9.9999999600419720025001879548654e-13);\n            w *= ((_9288 * _9288) * _9288);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        float2 param_7 = _9180 + float2(0.5, 10.5);\n        float2 param_8 = _9180 + float2(1.5, 10.5);\n        float2 param_9 = _9180 + float2(2.5, 10.5);\n        float2 param_10 = _9180 + float2(3.5, 10.5);\n        float2 param_11 = _9180 + float2(4.5, 10.5);\n        float2 param_12 = _9180 + float2(5.5, 10.5);\n        float2 param_13 = _9180 + float2(6.5, 10.5);\n        float2 param_14 = _9180 + float2(7.5, 10.5);\n        float2 param_15 = _9180 + float2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7, fa_env_smp, fa_probe_atlas).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8, fa_env_smp, fa_probe_atlas).xyz * _9011)) + (fa_gi_fetch(param_9, fa_env_smp, fa_probe_atlas).xyz * _9015)) + (fa_gi_fetch(param_10, fa_env_smp, fa_probe_atlas).xyz * _9019)) + (fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz * _9026)) + (fa_gi_fetch(param_12, fa_env_smp, fa_probe_atlas).xyz * _9033)) + (fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas).xyz * _9042)) + (fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas).xyz * _9049)) + (fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas).xyz * _9062)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return float3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, fast::clamp(_8961 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9415;\n    if (_1024.fa_gi.z > 0.5)\n    {\n        _9415 = _8914.x;\n    }\n    else\n    {\n        _9415 = 1.0;\n    }\n    return fast::max(acc / float3(wsum), float3(0.0)) * (_8909.w * _9415);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_gi_light(thread const float3& n, thread float3& acc, thread float& left, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    bool _9435 = _1024.fa_stereo_px.x > 0.0;\n    bool _9443;\n    if (_9435)\n    {\n        _9443 = gl_FragCoord.x >= _1024.fa_stereo_px.x;\n    }\n    else\n    {\n        _9443 = _9435;\n    }\n    float4 _9444;\n    if (_9443)\n    {\n        _9444 = _1024.fa_camera_pos_r;\n    }\n    else\n    {\n        _9444 = _1024.fa_camera_pos;\n    }\n    float3 _9456 = fast::normalize(_9444.xyz - fa_world_pos);\n    int _9461 = int(_1024.fa_gi.x + 0.5);\n    int _9466 = int(_1024.fa_gi.y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9466) && (k < 8); k++)\n    {\n        int param = _9461 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9456;\n        float3 _9491 = fa_gi_grid(param, param_1, param_2, param_3, fa_shadow_smp, _1024, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float _9496 = param_3 * left;\n        acc += (_9491 * _9496);\n        left -= _9496;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_realtime_or_ambient(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    float3 gi = fa_pv_light;\n    float _10774 = 1.0 - fa_pv_cover;\n    float left = _10774;\n    if ((_1024.fa_gi.y > 0.5) && (_10774 > 0.0))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10789 = fa_gi_light(param, param_1, param_2, fa_shadow_smp, _1024, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n        left = param_2;\n        gi = _10789;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3, _1024, fa_env_smp, fa_probe_atlas) * left);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_indirect_diffuse(thread const float3& n, thread float3& fa_pv_light, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float4& gl_FragCoord, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, texture2d<float> fa_lightmap)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return fa_lightmap.sample(fa_env_smp, fa_lm.xy, level(0.0)).xyz;\n    }\n    if (_1024.fa_gi_px.x > 0.5)\n    {\n        float4 _10830 = float4(fa_world_pos, 1.0);\n        float2 _10849 = float2(dot(_1024.fa_ct_vpx, _10830), dot(_1024.fa_ct_vpy, _10830)) / float2(fast::max(dot(_1024.fa_ct_vpw, _10830), 9.9999997473787516355514526367188e-05));\n        float _10858;\n        if (_1024.fa_ct_a.y > 0.5)\n        {\n            _10858 = (_10849.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10858 = 0.5 - (_10849.y * 0.5);\n        }\n        return fa_pv_light + (fa_lightmap.read(uint2(clamp(int2(float2((_10849.x * 0.5) + 0.5, _10858) * _1024.fa_ct_a.zw), int2(0), int2(_1024.fa_ct_a.zw) - int2(1))), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (_1024.fa_probe_sh[0].w > 0.0)\n    {\n        spvUnsafeArray<float3, 9> c;\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1024.fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        spvUnsafeArray<float3, 9> param_1 = c;\n        float3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param, _1024, fa_env_smp, fa_probe_atlas), fa_sh_eval(param_1, param_2), float3(fast::clamp(_1024.fa_probe_sh[0].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1024, fa_light_tex, fa_env_smp, gl_FragCoord, fa_world_pos, fa_probe_atlas);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex)\n{\n    int param = (int(_1024.fa_cl_info.x) + int(_1024.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _1024, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _1024)\n{\n    return li * ((_1024.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _6491;\n    if (fa_lm.z > 0.5)\n    {\n        _6491 = 0.0;\n    }\n    else\n    {\n        _6491 = (1.0 - fast::clamp(_1024.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6507 = _1024.fa_gi_px.y > 0.5;\n    if ((_6491 >= 1.0) && (!_6507))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _1024) + 3;\n    float4 _6522 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _6537;\n    if (_6507)\n    {\n        _6537 = (int(_6522.y + 0.5) & (int(_1024.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6537 = _6507;\n    }\n    if (_6537)\n    {\n        return 0.0;\n    }\n    bool _6542 = _6491 < 1.0;\n    bool _6548;\n    if (_6542)\n    {\n        _6548 = _6522.w > 0.5;\n    }\n    else\n    {\n        _6548 = _6542;\n    }\n    return _6548 ? _6491 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_type(thread const int& li, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex)\n{\n    int param = li;\n    int param_1 = fa_light_base(param, _1024) + 1;\n    return fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).w;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1271 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1284 = (c - (ru * hx)) - p;\n        float3 _1290 = ru * (2.0 * hx);\n        float _1296 = fast::max(dot(_1290, _1290), 9.9999999392252902907785028219223e-09);\n        float _1300 = dot(_1284, _1290);\n        float t = fast::clamp((-_1300) / _1296, 0.0, 1.0);\n        if (_1271)\n        {\n            float _1315 = dot(r, _1290);\n            float _1321 = _1296 - (_1315 * _1315);\n            if (abs(_1321) > (9.9999997473787516355514526367188e-06 * _1296))\n            {\n                t = fast::clamp(((dot(r, _1284) * _1315) - _1300) / _1321, 0.0, 1.0);\n            }\n        }\n        return (p + _1284) + (_1290 * t);\n    }\n    float3 q = p;\n    float _1353 = dot(r, axis);\n    bool _1360;\n    if (_1271)\n    {\n        _1360 = abs(_1353) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1360 = _1271;\n    }\n    if (_1360)\n    {\n        float _1370 = dot(c - p, axis) / _1353;\n        if (_1370 > 0.0)\n        {\n            q = p + (r * _1370);\n        }\n    }\n    float3 _1383 = q - c;\n    float2 xy = float2(dot(_1383, ru), dot(_1383, uu));\n    if (shape > 0.5)\n    {\n        float _1398 = length(xy);\n        if (_1398 > hx)\n        {\n            xy *= (hx / _1398);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1191 = dot(d, right);\n    float _1195 = dot(d, up);\n    float _1206;\n    if (((_1191 * _1191) + (_1195 * _1195)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1206 = precise::atan2(_1195, _1191) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1206 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1206 - floor(_1206)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _897 = abs(d);\n    float _899 = _897.x;\n    float _901 = _897.y;\n    bool _902 = _899 >= _901;\n    bool _910;\n    if (_902)\n    {\n        _910 = _899 >= _897.z;\n    }\n    else\n    {\n        _910 = _902;\n    }\n    int _911;\n    if (_910)\n    {\n        _911 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _924;\n        if (_901 >= _897.z)\n        {\n            _924 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _924 = (d.z > 0.0) ? 4 : 5;\n        }\n        _911 = _924;\n    }\n    return _911;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1117 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1130 = abs(_1117 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1136 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1136 * 4096.0), _1136);\n    float2 param_1 = fract(_1117);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1130.x, _1130.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1436 = fa_light_base(param, _1024);\n    bool _1440 = _1024.fa_ambient.w > 4.5;\n    int param_1 = _1436;\n    float4 _1444 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1436 + 1;\n    float4 _1449 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1452 = _1449.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1462 = _1440 && (_1452 > 2.5);\n    fa_light_is_area = _1462;\n    bool _1464 = _1452 < 0.5;\n    float3 l;\n    if (_1464)\n    {\n        l = fast::normalize(_1444.xyz);\n        if (_1440)\n        {\n            int param_3 = _1436 + 6;\n            float4 _1478 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1480 = _1478.z;\n            if (_1480 > 0.5)\n            {\n                int param_4 = _1436 + 4;\n                float4 _1488 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1436 + 5;\n                float4 _1493 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1514 = _1480 < 1.5;\n                bool _1521;\n                if (!_1514)\n                {\n                    _1521 = _1480 > 2.5;\n                }\n                else\n                {\n                    _1521 = _1514;\n                }\n                if (_1521)\n                {\n                    float2 param_6 = _1478.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1488.xyz) * _1488.w, (-dot(world_pos, _1493.xyz)) * _1493.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1480 > 1.5)\n                {\n                    int param_8 = _1436 + 7;\n                    int param_9 = _1436 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1478.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1561 = _1444.xyz;\n        float3 _1563 = _1561 - world_pos;\n        float3 to_light = _1563;\n        float _1566 = length(_1563);\n        float reach = _1566;\n        bool front = true;\n        if (_1462)\n        {\n            int param_14 = _1436 + 7;\n            reach = fast::max(_1566 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1436 + 4;\n            float4 _1589 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1436 + 5;\n            float4 _1594 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1436 + 6;\n            float4 _1599 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1600 = _1599.w;\n            int param_18 = _1436 + 2;\n            float3 _1607 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1609 = _1600 > 1.5;\n            bool _1617;\n            if (!_1609)\n            {\n                _1617 = dot(_1607, to_light) < 0.0;\n            }\n            else\n            {\n                _1617 = _1609;\n            }\n            front = _1617;\n            float3 r = float3(0.0);\n            bool _1623 = _1024.fa_stereo_px.x > 0.0;\n            bool _1634;\n            if (_1623)\n            {\n                _1634 = gl_FragCoord.x >= _1024.fa_stereo_px.x;\n            }\n            else\n            {\n                _1634 = _1623;\n            }\n            float4 _1635;\n            if (_1634)\n            {\n                _1635 = _1024.fa_camera_pos_r;\n            }\n            else\n            {\n                _1635 = _1024.fa_camera_pos;\n            }\n            float3 _1648 = _1635.xyz - world_pos;\n            bool _1652 = dot(n, n) > 0.5;\n            bool _1660;\n            if (_1652)\n            {\n                _1660 = dot(_1648, _1648) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1660 = _1652;\n            }\n            if (_1660)\n            {\n                r = reflect(-fast::normalize(_1648), fast::normalize(n));\n            }\n            float3 param_19 = _1561;\n            float3 param_20 = _1607;\n            float3 param_21 = _1589.xyz;\n            float3 param_22 = _1594.xyz;\n            float param_23 = _1589.w;\n            float param_24 = _1594.w;\n            float param_25 = _1600;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1696 = length(to_light);\n        dist = _1696;\n        l = to_light / float3(fast::max(_1696, 9.9999997473787516355514526367188e-05));\n        float _1710 = reach / fast::max(_1444.w, 0.001000000047497451305389404296875);\n        float _1716 = fast::clamp(1.0 - (_1710 * _1710), 0.0, 1.0);\n        float _1718;\n        if (front)\n        {\n            _1718 = _1716 * _1716;\n        }\n        else\n        {\n            _1718 = 0.0;\n        }\n        atten = _1718;\n        bool _1729 = _1452 < 2.5;\n        if ((_1452 > 1.5) && _1729)\n        {\n            int param_28 = _1436 + 2;\n            float4 _1737 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _1747 = _1737.w;\n            int param_29 = _1436 + 3;\n            float4 _1752 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _1753 = _1752.x;\n            float cos_inner = _1753;\n            if (_1753 > 1.5)\n            {\n                cos_inner = mix(_1747, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1747, cos_inner, dot(-l, fast::normalize(_1737.xyz)));\n        }\n        if (_1440 && (_1452 < 1.5))\n        {\n            int param_30 = _1436 + 6;\n            float4 _1777 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_1777.z > 0.5)\n            {\n                float3 _1785 = -to_light;\n                int param_31 = _1436 + 4;\n                int param_32 = _1436 + 5;\n                float3 _1799 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1803 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1812 = float3(dot(_1785, _1799), dot(_1785, _1803), dot(_1785, cross(_1799, _1803)));\n                float3 param_33 = _1812;\n                int _1816 = fa_cube_face(param_33);\n                int param_34 = _1816;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1843 = float2(dot(_1812, cross(param_35, param_36)), dot(_1812, param_36)) / float2(fast::max(dot(_1812, param_35), 9.9999997473787516355514526367188e-05));\n                int _1847 = _1816 / 3;\n                float2 param_37 = _1777.xy + (float2(float(_1816 - (_1847 * 3)), float(_1847)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _1843.x), 0.5 - (0.5 * _1843.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1436 + 7;\n            float4 _1877 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_1877.z > 0.5)\n            {\n                int param_40 = _1436 + 2;\n                int param_41 = _1436 + 4;\n                int param_42 = _1436 + 5;\n                float2 param_43 = _1877.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1440 && _1729)\n            {\n                int param_48 = _1436 + 6;\n                float4 _1924 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1436 + 7;\n                float4 _1929 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _1932 = _1924.z > 0.5;\n                bool _1939;\n                if (!_1932)\n                {\n                    _1939 = _1929.z > 0.5;\n                }\n                else\n                {\n                    _1939 = _1932;\n                }\n                if (_1939)\n                {\n                    int param_50 = _1436 + 2;\n                    float4 _1946 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _1950 = fast::normalize(_1946.xyz);\n                    int param_51 = _1436 + 4;\n                    float4 _1955 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1436 + 5;\n                    float4 _1960 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_1932)\n                    {\n                        float3 _1968 = -to_light;\n                        float _1975 = _1946.w;\n                        float _1991 = 0.5 / fast::max(dot(_1968, _1950) * (sqrt(fast::max(1.0 - (_1975 * _1975), 0.0)) / fast::max(_1975, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _1924.xy;\n                        float2 param_54 = float2(0.5 + (dot(_1968, _1955.xyz) * _1991), 0.5 - (dot(_1968, _1960.xyz) * _1991));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1929.z > 0.5)\n                    {\n                        float2 param_55 = _1929.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _1950;\n                        float3 param_58 = _1955.xyz;\n                        float3 param_59 = _1960.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12550 = _1449.xyz * atten;\n    if (_1440)\n    {\n        _12550 *= fa_light_tint;\n    }\n    int _2059;\n    if (_1464)\n    {\n        _2059 = 0;\n    }\n    else\n    {\n        _2059 = ((_1452 > 1.5) && (_1452 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _12550, atten, 1.0, dist, _2059 };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5451 = clamp(p, int2(0), size - int2(1));\n    float4 _5458 = fa_screen_tex.read(uint2(_5451), 0);\n    bool _5461 = _5458.w > 0.5;\n    bool _5471;\n    if (_5461)\n    {\n        _5471 = abs(d - _5458.x) <= tol;\n    }\n    else\n    {\n        _5471 = _5461;\n    }\n    if (_5471)\n    {\n        best = fast::min(best, mod(floor(_5458.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5451;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2814)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3648 = int(face.y + 0.5);\n    int _3659 = 32 >> _3648;\n    int _3662 = 32 >> ((want < _3648) ? _3648 : want);\n    int n = _3662;\n    float2 _3674 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3686 = int2(fast::clamp(floor(_3674 * float(_3662)), float2(0.0), float2(float(_3662 - 1))));\n    int2 page = _3686;\n    int _3704 = (((((_3659 * _3659) - (_3662 * _3662)) * 4) / 3) + (_3686.y * _3662)) + _3686.x;\n    int param = int(face.x + 0.5) + (_3704 >> 2);\n    float4 _3714 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3717 = _3704 & 3;\n    float _3721;\n    if (_3717 == 0)\n    {\n        _3721 = _3714.x;\n    }\n    else\n    {\n        float _3729;\n        if (_3717 == 1)\n        {\n            _3729 = _3714.y;\n        }\n        else\n        {\n            float _3737;\n            if (_3717 == 2)\n            {\n                _3737 = _3714.z;\n            }\n            else\n            {\n                _3737 = _3714.w;\n            }\n            _3729 = _3737;\n        }\n        _3721 = _3729;\n    }\n    if (_3721 < 0.5)\n    {\n        return -1;\n    }\n    int _3756 = int(_3721 + 0.5);\n    int _3760 = (_3756 >> 14) & 15;\n    int _3762 = 32 >> _3760;\n    n = _3762;\n    float _3765 = float(_3762);\n    page = int2(fast::clamp(floor(_3674 * _3765), float2(0.0), float2(float(_3762 - 1))));\n    int _3777 = (_3756 & 16383) - 1;\n    int _3782 = int(_2814.fa_vsm_az.w + 0.5);\n    float _3793 = ((2.0 * face.z) * q.z) / (_3765 * 128.0);\n    float _3798;\n    if (biases.y > 0.0)\n    {\n        _3798 = biases.y;\n    }\n    else\n    {\n        _3798 = 1.5 * _3793;\n    }\n    float3 _3812 = q + (dq * _3798);\n    float _3820 = _3812.z;\n    int _3840 = _3777 / _3782;\n    float2 _3850 = float2(float(_3777 - (_3840 * _3782)), float(_3840)) * 136.0;\n    uv = ((_3850 + float2(4.0)) + fast::clamp(((((_3812.xy / float2((2.0 * face.z) * fast::max(_3820, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2814.fa_vsm_atlas.xy;\n    rect = float4((_3850 + float2(0.5)) / _2814.fa_vsm_atlas.xy, (_3850 + float2(135.5)) / _2814.fa_vsm_atlas.xy);\n    float _3880;\n    if (biases.x > 0.0)\n    {\n        _3880 = biases.x;\n    }\n    else\n    {\n        _3880 = 1.5 * _3793;\n    }\n    z = float4(_3820 - (_3880 * (1.0 + (0.5 * biases.z))), _3793, (_3793 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3756 >> 18);\n    return _3760;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2861 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2865;\n    if (conv.x < 0.5)\n    {\n        _2865 = _2861;\n    }\n    else\n    {\n        _2865 = (conv.y * conv.z) / (conv.z - (_2861 * (conv.z - conv.y)));\n    }\n    return _2865;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _1024, thread float4& gl_FragCoord)\n{\n    float _2763;\n    if (gl_FragCoord.x >= _1024.fa_stereo_px.x)\n    {\n        _2763 = _1024.fa_stereo_px.x;\n    }\n    else\n    {\n        _2763 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2763, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, thread float4& gl_FragCoord, constant fa_shadows& _2814, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2911 = fa_shadow_noise(_1024, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2917 = float2(cos(_2911), sin(_2911));\n    float2 dir = _2917;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2926;\n        if (k < 0.0)\n        {\n            _2926 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2926 = k;\n        }\n        float _2949 = fast::clamp((_2926 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2967 = sqrt((float(i) + 0.5) * 0.0625) * _2949;\n            float2 param_3 = uv + (dir * (_2814.fa_shadow_bias.zw * _2967));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2981 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2981 < (zr - (_2967 * plane)))\n            {\n                sum += _2981;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3009 = sum / cnt;\n        float _3019;\n        if (k < 0.0)\n        {\n            _3019 = (-k) / fast::max(_3009, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3019 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3009, 0.0) * unit) * _3019) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2917;\n    }\n    float lit = 0.0;\n    int _3053 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3053; i_1++)\n    {\n        float _3072 = sqrt((float(i_1) + 0.5) / float(_3053)) * radius;\n        float2 param_7 = uv + (dir * (_2814.fa_shadow_bias.zw * _3072));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3072 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3053);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2814, texture2d<float> fa_shadow_tex)\n{\n    bool _3914 = _1024.fa_pbr.z < 0.5;\n    bool _3921;\n    if (!_3914)\n    {\n        _3921 = _2814.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3921 = _3914;\n    }\n    if (_3921)\n    {\n        return 1.0;\n    }\n    int param = (int(_2814.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3934 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _3935 = _3934.x;\n    if (_3935 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3944 = int(_3935 + 0.5);\n    int param_1 = _3944;\n    float4 _3948 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _3944 + 1;\n    float4 _3953 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _3956 = _3948.y;\n    if (_3956 > 0.0)\n    {\n        float _3973 = 1.0 - smoothstep(0.75 * _3956, _3956, length(world - _2814.fa_shadow_eye.xyz));\n        fade = _3973;\n        if (_3973 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3981 = _3948.x;\n    bool _3982 = _3981 > 2.5;\n    int face = 0;\n    bool _3986 = _3981 > 3.5;\n    bool _3998;\n    if (!_3986)\n    {\n        bool _3991 = !_3982;\n        bool _3997;\n        if (_3991)\n        {\n            _3997 = _3981 > 1.5;\n        }\n        else\n        {\n            _3997 = _3991;\n        }\n        _3998 = _3997;\n    }\n    else\n    {\n        _3998 = _3986;\n    }\n    if (_3998)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4012 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4018 = sqrt(1.0 - (_4012 * _4012));\n    int _4023 = int(_3948.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3982)\n    {\n        int param_4 = _3944 + 2;\n        float4 _4042 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_3944 + 3) + face;\n        float4 _4049 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4049.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4060 = world - lpos;\n        float3 axis;\n        if (_3986)\n        {\n            int param_6 = face;\n            float3 param_7 = _4060;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4018;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3944 + 4;\n            float3 _4090 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _3944 + 5;\n            float3 _4096 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _3944 + 6;\n            float3 _4102 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4060, _4090), dot(_4060, _4096), dot(_4060, _4102));\n            float3 _4122 = float3(dot(n, _4090), dot(n, _4096), dot(n, _4102));\n            axis = _4122;\n            dq = _4122 * _4018;\n        }\n        planes = _4042.xy;\n        bool _4132 = q.z < _4042.x;\n        bool _4141;\n        if (!_4132)\n        {\n            _4141 = q.z > planes.y;\n        }\n        else\n        {\n            _4141 = _4132;\n        }\n        bool _4154;\n        if (!_4141)\n        {\n            _4154 = abs(q.x) > (_4042.w * q.z);\n        }\n        else\n        {\n            _4154 = _4141;\n        }\n        bool _4167;\n        if (!_4154)\n        {\n            _4167 = abs(q.y) > (_4042.w * q.z);\n        }\n        else\n        {\n            _4167 = _4154;\n        }\n        if (_4167)\n        {\n            return 1.0;\n        }\n        float _4174 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3953.xy, fast::min(sqrt(1.0 - (_4174 * _4174)) / fast::max(abs(dot(n, _4060)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4049.xy, _4042.w, 0.0);\n        int _4247 = clamp(int(floor(log2(fast::max(fast::max((_2814.fa_vsm_sel.x * dot(world - _2814.fa_shadow_eye.xyz, _2814.fa_shadow_fwd.xyz)) + _2814.fa_vsm_sel.y, 0.0) / fast::max(_4042.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3953.z)), int(_4049.z + 0.5), 5);\n        own = _4247;\n        bool _4252 = (_4023 == 2) && (_4247 < 5);\n        wide = _4252;\n        tries = _4252 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4261 = (_3944 + 2) + (face * 6);\n        int param_15 = _4261;\n        int param_16 = _4261 + 1;\n        int param_17 = _4261 + 3;\n        float4 _4275 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4261 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4261 + 5;\n        float4 _4284 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4296 = _4284.x * fast::max(dot(_4275, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4313 = fast::clamp(dot(n, _4275.xyz), -1.0, 1.0);\n        float _4332 = fast::min(sqrt(1.0 - (_4313 * _4313)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4275, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4335 = _3953.y;\n        float _4337;\n        if (_4335 > 0.0)\n        {\n            _4337 = _4335;\n        }\n        else\n        {\n            _4337 = 1.5 * _4296;\n        }\n        float4 _4357 = float4(world + (n * (_4337 * _4018)), 1.0);\n        float _4361 = dot(_4275, _4357);\n        if (_4361 < _4284.y)\n        {\n            return 1.0;\n        }\n        float2 _4378 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4357), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4357)) / float2(_4361);\n        uv = _4378;\n        bool _4383 = _4378.x < rect.x;\n        bool _4392;\n        if (!_4383)\n        {\n            _4392 = uv.x > rect.z;\n        }\n        else\n        {\n            _4392 = _4383;\n        }\n        bool _4401;\n        if (!_4392)\n        {\n            _4401 = uv.y < rect.y;\n        }\n        else\n        {\n            _4401 = _4392;\n        }\n        bool _4410;\n        if (!_4401)\n        {\n            _4410 = uv.y > rect.w;\n        }\n        else\n        {\n            _4410 = _4401;\n        }\n        if (_4410)\n        {\n            return 1.0;\n        }\n        float _4416 = _3953.x;\n        float _4418;\n        if (_4416 > 0.0)\n        {\n            _4418 = _4416;\n        }\n        else\n        {\n            _4418 = 1.5 * _4296;\n        }\n        z = float4(_4361 - (_4418 * (1.0 + (0.5 * _4332))), _4296, (_4296 * fast::min(_4332, 3.0)) * 0.5, 0.0);\n        planes = _4284.yz;\n    }\n    float s = -1.0;\n    int _4458;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4490;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3982)\n        {\n            if (wide)\n            {\n                _4458 = min((own + 2), 5);\n            }\n            else\n            {\n                _4458 = own;\n            }\n            int param_20 = _4458;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4479 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _2814);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4479;\n            if (_4479 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4490 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4490 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4023;\n        float param_37 = _3948.w;\n        float param_38 = _4490;\n        float _4533 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1024, gl_FragCoord, _2814, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4533 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4533;\n        if (_3982)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4553;\n    if (s < 0.0)\n    {\n        _4553 = 1.0;\n    }\n    else\n    {\n        _4553 = mix(1.0, s, fade);\n    }\n    return _4553;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2814, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5491 = _1024.fa_ct_b.w > 0.5;\n    bool _5497;\n    if (_5491)\n    {\n        _5497 = _1024.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5497 = _5491;\n    }\n    bool _5503;\n    if (_5497)\n    {\n        _5503 = _2814.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5503 = _5497;\n    }\n    if (_5503)\n    {\n        int param = (int(_2814.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5515 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _5516 = _5515.z;\n        if (_5516 > 0.5)\n        {\n            traced = true;\n            float _5529 = dot(_1024.fa_ct_fwd.xyz, world) + _1024.fa_ct_fwd.w;\n            float _5535 = ((0.00200000009499490261077880859375 * _5529) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5541 = float4(world, 1.0);\n            float _5546 = dot(_1024.fa_ct_vpw, _5541);\n            if (_5546 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5563 = float2(dot(_1024.fa_ct_vpx, _5541), dot(_1024.fa_ct_vpy, _5541)) / float2(_5546);\n                float _5568 = (_5563.x * 0.5) + 0.5;\n                float _5572;\n                if (_1024.fa_ct_a.y > 0.5)\n                {\n                    _5572 = (_5563.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5572 = 0.5 - (_5563.y * 0.5);\n                }\n                bool _5588 = _5568 >= 0.0;\n                bool _5594;\n                if (_5588)\n                {\n                    _5594 = _5568 < 1.0;\n                }\n                else\n                {\n                    _5594 = _5588;\n                }\n                bool _5600;\n                if (_5594)\n                {\n                    _5600 = _5572 >= 0.0;\n                }\n                else\n                {\n                    _5600 = _5594;\n                }\n                bool _5606;\n                if (_5600)\n                {\n                    _5606 = _5572 < 1.0;\n                }\n                else\n                {\n                    _5606 = _5600;\n                }\n                if (_5606)\n                {\n                    int2 _5613 = int2(_1024.fa_ct_a.zw);\n                    int2 _5624 = clamp(int2(float2(_5568, _5572) * _1024.fa_ct_a.zw), int2(0), _5613 - int2(1));\n                    bool _5627 = _5516 < 1.5;\n                    float _5628;\n                    if (_5627)\n                    {\n                        _5628 = 1.0;\n                    }\n                    else\n                    {\n                        _5628 = (_5516 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5642 = fa_screen_tex.read(uint2(_5624), 0);\n                    bool _5645 = _5642.w > 0.5;\n                    bool _5655;\n                    if (_5645)\n                    {\n                        _5655 = abs(_5529 - _5642.x) <= _5535;\n                    }\n                    else\n                    {\n                        _5655 = _5645;\n                    }\n                    if (_5655)\n                    {\n                        best = mod(floor(_5642.z / _5628), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5624;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5624 + int2(-1);\n                        int2 param_2 = _5613;\n                        float param_3 = _5529;\n                        float param_4 = _5535;\n                        float param_5 = _5628;\n                        float param_6 = best;\n                        float _5680 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5680;\n                        int2 param_7 = _5624 + int2(0, -1);\n                        int2 param_8 = _5613;\n                        float param_9 = _5529;\n                        float param_10 = _5535;\n                        float param_11 = _5628;\n                        float param_12 = _5680;\n                        float _5695 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5695;\n                        int2 param_13 = _5624 + int2(1, -1);\n                        int2 param_14 = _5613;\n                        float param_15 = _5529;\n                        float param_16 = _5535;\n                        float param_17 = _5628;\n                        float param_18 = _5695;\n                        float _5710 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5710;\n                        int2 param_19 = _5624 + int2(-1, 0);\n                        int2 param_20 = _5613;\n                        float param_21 = _5529;\n                        float param_22 = _5535;\n                        float param_23 = _5628;\n                        float param_24 = _5710;\n                        float _5725 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5725;\n                        int2 param_25 = _5624 + int2(1, 0);\n                        int2 param_26 = _5613;\n                        float param_27 = _5529;\n                        float param_28 = _5535;\n                        float param_29 = _5628;\n                        float param_30 = _5725;\n                        float _5740 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5740;\n                        int2 param_31 = _5624 + int2(-1, 1);\n                        int2 param_32 = _5613;\n                        float param_33 = _5529;\n                        float param_34 = _5535;\n                        float param_35 = _5628;\n                        float param_36 = _5740;\n                        float _5755 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5755;\n                        int2 param_37 = _5624 + int2(0, 1);\n                        int2 param_38 = _5613;\n                        float param_39 = _5529;\n                        float param_40 = _5535;\n                        float param_41 = _5628;\n                        float param_42 = _5755;\n                        float _5770 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5770;\n                        int2 param_43 = _5624 + int2(1);\n                        int2 param_44 = _5613;\n                        float param_45 = _5529;\n                        float param_46 = _5535;\n                        float param_47 = _5628;\n                        float param_48 = _5770;\n                        float _5785 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5785;\n                    }\n                    if ((_1024.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5804 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5613.x, 0))), 0);\n                        float _5808;\n                        if (_5627)\n                        {\n                            _5808 = _5804.y;\n                        }\n                        else\n                        {\n                            float _5816;\n                            if (_5516 < 2.5)\n                            {\n                                _5816 = _5804.z;\n                            }\n                            else\n                            {\n                                _5816 = _5804.w;\n                            }\n                            _5808 = _5816;\n                        }\n                        if (_5808 < 16777214.0)\n                        {\n                            float param_49 = _5808;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5835 = !traced;\n    bool _5842;\n    if (!_5835)\n    {\n        _5842 = _1024.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5842 = _5835;\n    }\n    if (_5842)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5855 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1024, fa_light_tex, gl_FragCoord, _2814, fa_shadow_tex);\n        m = _5855;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2814)\n{\n    float _2802;\n    if (i == 0)\n    {\n        _2802 = _2814.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2820;\n        if (i == 1)\n        {\n            _2820 = _2814.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2828;\n            if (i == 2)\n            {\n                _2828 = _2814.fa_shadow_split.z;\n            }\n            else\n            {\n                _2828 = _2814.fa_shadow_split.w;\n            }\n            _2820 = _2828;\n        }\n        _2802 = _2820;\n    }\n    return _2802;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2814)\n{\n    float _3118 = fast::max(_2814.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3123 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3129 = sqrt(1.0 - (_3123 * _3123));\n    float _3137 = fast::min(_3129 / fast::max(_3123, 0.20000000298023223876953125), 4.0);\n    float _3142;\n    if (_2814.fa_shadow_bias.y > 0.0)\n    {\n        _3142 = _2814.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3142 = 1.5 * _2814.fa_shadow_info[ci].x;\n    }\n    float4 _3167 = _2814.fa_shadow_mat[ci] * float4(world + (n * (_3142 * _3129)), 1.0);\n    rect = _2814.fa_shadow_rect[ci];\n    uv = _3167.xy;\n    z = float4(0.0);\n    float _3175 = _3167.x;\n    bool _3178 = _3175 < rect.x;\n    bool _3187;\n    if (!_3178)\n    {\n        _3187 = _3175 > rect.z;\n    }\n    else\n    {\n        _3187 = _3178;\n    }\n    bool _3196;\n    if (!_3187)\n    {\n        _3196 = _3167.y < rect.y;\n    }\n    else\n    {\n        _3196 = _3187;\n    }\n    bool _3205;\n    if (!_3196)\n    {\n        _3205 = _3167.y > rect.w;\n    }\n    else\n    {\n        _3205 = _3196;\n    }\n    bool _3212;\n    if (!_3205)\n    {\n        _3212 = _3167.z > 1.0;\n    }\n    else\n    {\n        _3212 = _3205;\n    }\n    if (_3212)\n    {\n        return false;\n    }\n    float _3221;\n    if (_2814.fa_shadow_bias.x > 0.0)\n    {\n        _3221 = _2814.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3221 = 1.5 * _2814.fa_shadow_info[ci].x;\n    }\n    z = float4(_3167.z - ((_3221 * (1.0 + (0.5 * _3137))) / _3118), _2814.fa_shadow_info[ci].x, _3118, ((_2814.fa_shadow_info[ci].x * fast::min(_3137, 3.0)) * 0.5) / _3118);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2814)\n{\n    int param = (int(_2814.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2814)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3271 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _2814);\n    int _3274 = entry & 3;\n    float _3277;\n    if (_3274 == 0)\n    {\n        _3277 = _3271.x;\n    }\n    else\n    {\n        float _3285;\n        if (_3274 == 1)\n        {\n            _3285 = _3271.y;\n        }\n        else\n        {\n            float _3293;\n            if (_3274 == 2)\n            {\n                _3293 = _3271.z;\n            }\n            else\n            {\n                _3293 = _3271.w;\n            }\n            _3285 = _3293;\n        }\n        _3277 = _3285;\n    }\n    return _3277;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2814)\n{\n    float _3320 = 0.125 * exp2(float(level0));\n    float _3326 = exp2(float(got - level0));\n    float _3349 = _3320 * _3326;\n    return float4(_2814.fa_vsm_win[got].xy + (floor((page + floor(((_2814.fa_vsm_win[level0].xy - _2814.fa_vsm_win[got].xy) / float2(_3320)) + float2(0.5))) / float2(_3326)) * _3349), _3349, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2814)\n{\n    float _3368 = 0.125 * exp2(float(level0));\n    float2 _3377 = floor((at - _2814.fa_vsm_win[level0].xy) / float2(_3368));\n    float _3379 = _3377.x;\n    bool _3380 = _3379 < 0.0;\n    bool _3387;\n    if (!_3380)\n    {\n        _3387 = _3377.y < 0.0;\n    }\n    else\n    {\n        _3387 = _3380;\n    }\n    bool _3394;\n    if (!_3387)\n    {\n        _3394 = _3379 >= 64.0;\n    }\n    else\n    {\n        _3394 = _3387;\n    }\n    bool _3401;\n    if (!_3394)\n    {\n        _3401 = _3377.y >= 64.0;\n    }\n    else\n    {\n        _3401 = _3394;\n    }\n    if (_3401)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3417 = (int2(_2814.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3377)) & int2(63);\n    int param = level0;\n    int param_1 = (_3417.y * 64) + _3417.x;\n    float _3429 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _2814);\n    if (_3429 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3441 = (int(_3429 + 0.5) >> 14) & 15;\n    if (_3441 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3441;\n        float2 param_4 = _3377;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2814).xyz, _3429);\n    }\n    return float4(_2814.fa_vsm_win[level0].xy + (_3377 * _3368), _3368, _3429);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2814)\n{\n    int _3478 = int(found.w + 0.5);\n    int _3486 = (_3478 & 16383) - 1;\n    int _3492 = int(_2814.fa_vsm_az.w + 0.5);\n    float _3496 = found.z * 0.0078125;\n    float _3501;\n    if (_2814.fa_shadow_bias.y > 0.0)\n    {\n        _3501 = _2814.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3501 = found.z * 0.01171875;\n    }\n    float _3514 = _3501 * b.z;\n    int _3540 = _3486 / _3492;\n    float2 _3551 = float2(float(_3486 - (_3540 * _3492)), float(_3540)) * 136.0;\n    uv = ((_3551 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3514)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2814.fa_vsm_atlas.xy;\n    rect = float4((_3551 + float2(0.5)) / _2814.fa_vsm_atlas.xy, (_3551 + float2(135.5)) / _2814.fa_vsm_atlas.xy);\n    float _3585 = fast::max(_2814.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3590;\n    if (_2814.fa_shadow_bias.x > 0.0)\n    {\n        _3590 = _2814.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3590 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3514)) - _2814.fa_vsm_ax.w) * _2814.fa_vsm_ay.w, 0.0, 1.0) - ((_3590 * (1.0 + (0.5 * b.w))) / _3585), _3496, _3585, ((_3496 * fast::min(b.w, 3.0)) * 0.5) / _3585);\n    fa_vsm_fresh = float(_3478 >> 18);\n    return (_3478 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2814, texture2d<float> fa_shadow_tex)\n{\n    if (_1024.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4573 = int(_2814.fa_shadow_cfg.x + 0.5);\n    if (_4573 < 1)\n    {\n        return 1.0;\n    }\n    bool _4582 = _2814.fa_shadow_lcfg.y > 0.5;\n    float _4592 = dot(world - _2814.fa_shadow_eye.xyz, _2814.fa_shadow_fwd.xyz);\n    float _4595;\n    if (_4582)\n    {\n        _4595 = _2814.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4573 - 1;\n        _4595 = fa_shadow_split_at(param, _2814);\n    }\n    if (_4592 > _4595)\n    {\n        return 1.0;\n    }\n    int _4617 = int(_2814.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4582)\n    {\n        int _4634 = int(_2814.fa_vsm_sel.w + 0.5);\n        float _4649 = log2(fast::max(((_2814.fa_vsm_sel.x * _4592) + _2814.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2814.fa_vsm_sel.z;\n        int _4654 = clamp(int(floor(_4649)), 0, _4634);\n        own = _4654;\n        if (((_2814.fa_shadow_cfg.y > 0.0) && (_4649 > 0.0)) && (_4654 < _4634))\n        {\n            t = fast::clamp((fract(_4649) - (1.0 - _2814.fa_shadow_cfg.y)) / _2814.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4679 = (_4617 == 2) && (own < _4634);\n        wide = _4679;\n        int _4681;\n        if (_4679)\n        {\n            _4681 = min((own + 2), _4634);\n        }\n        else\n        {\n            _4681 = own;\n        }\n        m = _4681;\n        end = _4634 + 1;\n        tries = _4634 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4697 = _4573 > 1;\n        bool _4704;\n        if (_4697)\n        {\n            _4704 = _4592 > _2814.fa_shadow_split.x;\n        }\n        else\n        {\n            _4704 = _4697;\n        }\n        if (_4704)\n        {\n            m = 1;\n        }\n        bool _4708 = _4573 > 2;\n        bool _4715;\n        if (_4708)\n        {\n            _4715 = _4592 > _2814.fa_shadow_split.y;\n        }\n        else\n        {\n            _4715 = _4708;\n        }\n        if (_4715)\n        {\n            m = 2;\n        }\n        bool _4719 = _4573 > 3;\n        bool _4726;\n        if (_4719)\n        {\n            _4726 = _4592 > _2814.fa_shadow_split.z;\n        }\n        else\n        {\n            _4726 = _4719;\n        }\n        if (_4726)\n        {\n            m = 3;\n        }\n        int _4730 = min(_4573, 4);\n        end = _4730;\n        tries = _4730;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4582)\n    {\n        pa = float4(dot(world, _2814.fa_vsm_ax.xyz), dot(world, _2814.fa_vsm_ay.xyz), dot(n, _2814.fa_vsm_ax.xyz), dot(n, _2814.fa_vsm_ay.xyz));\n        float _4766 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4772 = sqrt(1.0 - (_4766 * _4766));\n        pb = float4(dot(world, _2814.fa_vsm_az.xyz), dot(n, _2814.fa_vsm_az.xyz), _4772, fast::min(_4772 / fast::max(_4766, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4865;\n    int _4936;\n    float _4964;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4582)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4819 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _2814);\n            float _4821 = _4819.w;\n            bool _4822 = _4821 >= 0.0;\n            has = _4822;\n            none = (_4821 > (-1.5)) && (!_4822);\n            if (_4822)\n            {\n                float4 param_3 = _4819;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4842 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2814);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4842;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4858 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2814);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4858;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4865 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4865 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4617;\n            float param_25 = _2814.fa_shadow_cfg.w;\n            float param_26 = _4865;\n            float _4907 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _1024, gl_FragCoord, _2814, fa_shadow_tex);\n            v = _4907;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4936 = end;\n            }\n            else\n            {\n                _4936 = m + 1;\n            }\n            m = _4936;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4582)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2814.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4964 = fa_shadow_split_at(param_27, _2814);\n                }\n                else\n                {\n                    _4964 = _2814.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4983 = _2814.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2814) - _4964, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4592 - (fa_shadow_split_at(param_29, _2814) - _4983)) / _4983, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4582)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4582)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5032 = fast::max(_2814.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2814.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4592 - (_2814.fa_shadow_split.x - _5032)) / _5032, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5053;\n        if ((found + 1) < _4573)\n        {\n            _5053 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5053 = 1.0;\n        }\n        s = mix(s, _5053, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2814, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5243 = _1024.fa_ct_b.y > 0.5;\n    bool _5249;\n    if (_5243)\n    {\n        _5249 = _1024.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5249 = _5243;\n    }\n    if (_5249)\n    {\n        float _5263 = dot(_1024.fa_ct_fwd.xyz, fa_world_pos) + _1024.fa_ct_fwd.w;\n        float4 _5271 = float4(fa_world_pos, 1.0);\n        float _5277 = dot(_1024.fa_ct_vpw, _5271);\n        if (_5277 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5296 = float2(dot(_1024.fa_ct_vpx, _5271), dot(_1024.fa_ct_vpy, _5271)) / float2(_5277);\n            float _5301 = (_5296.x * 0.5) + 0.5;\n            float _5305;\n            if (_1024.fa_ct_a.y > 0.5)\n            {\n                _5305 = (_5296.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5305 = 0.5 - (_5296.y * 0.5);\n            }\n            bool _5321 = _5301 >= 0.0;\n            bool _5327;\n            if (_5321)\n            {\n                _5327 = _5301 < 1.0;\n            }\n            else\n            {\n                _5327 = _5321;\n            }\n            bool _5333;\n            if (_5327)\n            {\n                _5333 = _5305 >= 0.0;\n            }\n            else\n            {\n                _5333 = _5327;\n            }\n            bool _5339;\n            if (_5333)\n            {\n                _5339 = _5305 < 1.0;\n            }\n            else\n            {\n                _5339 = _5333;\n            }\n            if (_5339)\n            {\n                int2 _5355 = clamp(int2(float2(_5301, _5305) * _1024.fa_ct_a.zw), int2(0), int2(_1024.fa_ct_a.zw) - int2(1));\n                float4 _5362 = fa_screen_tex.read(uint2(_5355), 0);\n                bool _5365 = _5362.w > 0.5;\n                bool _5381;\n                if (_5365)\n                {\n                    _5381 = abs(_5263 - _5362.x) <= (((0.00200000009499490261077880859375 * _5263) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5381 = _5365;\n                }\n                if (_5381)\n                {\n                    rt_hit = true;\n                    rt_vis = _5362.y;\n                    if (_1024.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5401 = fa_screen_tex.read(uint2((_5355 + int2(int(_1024.fa_ct_a.z), 0))), 0);\n                        float _5402 = _5401.x;\n                        if (_5402 < 16777214.0)\n                        {\n                            float param = _5402;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5415 = _1024.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5415)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5428 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _1024, fa_light_tex, gl_FragCoord, _2814, fa_shadow_tex);\n        sun = _5428;\n    }\n    if (rt_hit)\n    {\n        float _5433;\n        if (_5415)\n        {\n            _5433 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5433 = rt_vis;\n        }\n        return _5433;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2814)\n{\n    bool _6217 = _1024.fa_ct_a.x < 0.5;\n    bool _6224;\n    if (!_6217)\n    {\n        _6224 = _2814.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6224 = _6217;\n    }\n    if (_6224)\n    {\n        return 1.0;\n    }\n    int param = (int(_2814.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6237 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _6238 = _6237.y;\n    float len = _6238;\n    if (_6238 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6248 = _1024.fa_stereo_px.x > 0.0;\n    bool _6256;\n    if (_6248)\n    {\n        _6256 = gl_FragCoord.x >= _1024.fa_stereo_px.x;\n    }\n    else\n    {\n        _6256 = _6248;\n    }\n    float4 _6257;\n    if (_6256)\n    {\n        _6257 = _1024.fa_camera_pos_r;\n    }\n    else\n    {\n        _6257 = _1024.fa_camera_pos;\n    }\n    float _6268 = length(world - _6257.xyz);\n    float _6277 = 1.0 - smoothstep(0.5 * _1024.fa_ct_b.x, _1024.fa_ct_b.x, _6268);\n    if (_6277 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6283 = len;\n    float _6286 = fast::min(_6283, 0.89999997615814208984375 * dist);\n    len = _6286;\n    float _6292 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6268);\n    float _6297 = _6292 + (0.5 * _6286);\n    float3 _6303 = world + (gn * _6292);\n    float _6305 = fa_shadow_noise(_1024, gl_FragCoord);\n    float occ = 0.0;\n    float _6366;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6320 = (float(k) + _6305) * 0.083333335816860198974609375;\n        float3 _6328 = _6303 + (l * (_6320 * len));\n        float4 _6334 = float4(_6328, 1.0);\n        float _6339 = dot(_1024.fa_ct_vpw, _6334);\n        if (_6339 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6357 = float2(dot(_1024.fa_ct_vpx, _6334), dot(_1024.fa_ct_vpy, _6334)) / float2(_6339);\n        float _6361 = _6357.x * 0.5;\n        float _6362 = _6361 + 0.5;\n        if (_1024.fa_ct_a.y > 0.5)\n        {\n            _6366 = (_6357.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6366 = 0.5 - (_6357.y * 0.5);\n        }\n        bool _6382 = _6362 < 0.0;\n        bool _6389;\n        if (!_6382)\n        {\n            _6389 = _6362 >= 1.0;\n        }\n        else\n        {\n            _6389 = _6382;\n        }\n        bool _6396;\n        if (!_6389)\n        {\n            _6396 = _6366 < 0.0;\n        }\n        else\n        {\n            _6396 = _6389;\n        }\n        bool _6403;\n        if (!_6396)\n        {\n            _6403 = _6366 >= 1.0;\n        }\n        else\n        {\n            _6403 = _6396;\n        }\n        if (_6403)\n        {\n            break;\n        }\n        float4 _6427 = fa_screen_tex.read(uint2(clamp(int2(float2(_6362, _6366) * _1024.fa_ct_a.zw), int2(0), int2(_1024.fa_ct_a.zw) - int2(1))), 0);\n        if (_6427.w < 0.5)\n        {\n            continue;\n        }\n        float _6445 = (dot(_1024.fa_ct_fwd.xyz, _6328) + _1024.fa_ct_fwd.w) - _6427.x;\n        if ((_6445 > _6292) && (_6445 < _6297))\n        {\n            occ = fast::max(occ, (1.0 - (_6320 * _6320)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6362, 0.5 - _6361), fast::min(_6366, 1.0 - _6366))));\n        }\n    }\n    return 1.0 - (occ * _6277);\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_shadowed(thread const int& li, thread const float3& world_pos, thread const float3& gn, thread const float3& seen, thread const float3& coat, thread const bool& shadow_always, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _1024, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2814, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread float3& fa_lm)\n{\n    int param = li;\n    float _6615 = fa_baked_keep(param, fa_pv_cover, fa_shadow_smp, _1024, fa_light_tex, fa_lm);\n    if (_6615 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1, fa_shadow_smp, _1024, fa_light_tex) + 0.5) };\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6641 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _1024, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    float3 _12576 = _6641.color;\n    float _12577 = _6641.attenuation;\n    float _12578 = _6641.shadow;\n    fa_rt_tint = float3(1.0);\n    bool _6645 = shadow_always || fa_light_is_area;\n    bool _6652;\n    if (!_6645)\n    {\n        _6652 = _2814.fa_shadow_eye.w > 0.5;\n    }\n    else\n    {\n        _6652 = _6645;\n    }\n    bool _6661;\n    if (!_6652)\n    {\n        _6661 = dot(seen, _6641.direction) > 0.0;\n    }\n    else\n    {\n        _6661 = _6652;\n    }\n    bool _6670;\n    if (!_6661)\n    {\n        _6670 = dot(coat, _6641.direction) > 0.0;\n    }\n    else\n    {\n        _6670 = _6661;\n    }\n    bool _6677;\n    if (_6670)\n    {\n        _6677 = _6641.type == 0;\n    }\n    else\n    {\n        _6677 = _6670;\n    }\n    if (_6677 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6641.direction;\n        float _6688 = fa_shadow_factor(param_5, param_6, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _1024, fa_light_tex, gl_FragCoord, _2814, fa_shadow_tex, fa_world_pos);\n        _12578 = _6688;\n        _12576 = (_12576 * _6688) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6705;\n        if (_6670)\n        {\n            _6705 = _6641.type != 0;\n        }\n        else\n        {\n            _6705 = _6670;\n        }\n        bool _6711;\n        if (_6705)\n        {\n            _6711 = _12577 > 0.0;\n        }\n        else\n        {\n            _6711 = _6705;\n        }\n        if (_6711)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7, _1024);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6641.direction;\n            float _6730 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1024, fa_light_tex, gl_FragCoord, _2814, fa_shadow_tex);\n            _12578 = _6730;\n            _12576 = (_12576 * _6730) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6749;\n    if (_6670)\n    {\n        _6749 = _1024.fa_ct_a.x > 0.5;\n    }\n    else\n    {\n        _6749 = _6670;\n    }\n    bool _6755;\n    if (_6749)\n    {\n        _6755 = _12577 > 0.0;\n    }\n    else\n    {\n        _6755 = _6749;\n    }\n    if (_6755)\n    {\n        float _6762;\n        if (_6641.type == 0)\n        {\n            _6762 = 1000000000.0;\n        }\n        else\n        {\n            _6762 = _6641._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6641.direction;\n        float param_18 = _6762;\n        float _6780 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18, fa_screen_tex, fa_shadow_smp, _1024, fa_light_tex, gl_FragCoord, _2814);\n        _12578 *= _6780;\n        _12576 *= _6780;\n    }\n    float _6793 = _12577;\n    float _6794 = _6793 * _6615;\n    _12577 = _6794;\n    float3 _6798 = _12576;\n    float3 _6799 = _6798 * _6615;\n    _12576 = _6799;\n    return LightSample{ _6641.direction, _6799, _6794, _12578, _6641._distance, _6641.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 light(thread const SurfaceInput& i, thread const Surface& s, thread const LightSample& l, constant fa_material& _6819)\n{\n    float _6813;\n    if (dot(s.normal, l.direction) > 0.5)\n    {\n        _6813 = 1.0;\n    }\n    else\n    {\n        _6813 = _6819.dark;\n    }\n    return (s.albedo * l.color) * _6813;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2814)\n{\n    if (_2814.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2814.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5097 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5100;\n            if (_5097 == 0)\n            {\n                _5100 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5108;\n                if (_5097 == 1)\n                {\n                    _5108 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5116;\n                    if (_5097 == 2)\n                    {\n                        _5116 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5124;\n                        if (_5097 == 3)\n                        {\n                            _5124 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5124 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5097 == 4));\n                        }\n                        _5116 = _5124;\n                    }\n                    _5108 = _5116;\n                }\n                _5100 = _5108;\n            }\n            paint = mix(_5100, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5156 = int(_2814.fa_shadow_cfg.x + 0.5);\n    float _5166 = dot(world - _2814.fa_shadow_eye.xyz, _2814.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5169 = _5156 > 0;\n    bool _5178;\n    if (_5169)\n    {\n        int param = _5156 - 1;\n        _5178 = _5166 <= fa_shadow_split_at(param, _2814);\n    }\n    else\n    {\n        _5178 = _5169;\n    }\n    if (_5178)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5182 = _5156 > 1;\n        bool _5189;\n        if (_5182)\n        {\n            _5189 = _5166 > _2814.fa_shadow_split.x;\n        }\n        else\n        {\n            _5189 = _5182;\n        }\n        if (_5189)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5193 = _5156 > 2;\n        bool _5200;\n        if (_5193)\n        {\n            _5200 = _5166 > _2814.fa_shadow_split.y;\n        }\n        else\n        {\n            _5200 = _5193;\n        }\n        if (_5200)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5204 = _5156 > 3;\n        bool _5211;\n        if (_5204)\n        {\n            _5211 = _5166 > _2814.fa_shadow_split.z;\n        }\n        else\n        {\n            _5211 = _5204;\n        }\n        if (_5211)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _1024)\n{\n    if (_1024.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10722 = int(fa_pv_info.x + 0.5);\n    float3 _10726;\n    if (_10722 == 0)\n    {\n        _10726 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _10733;\n        if (_10722 == 1)\n        {\n            _10733 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _10733 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_10722 == 2));\n        }\n        _10726 = _10733;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10726 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _547 = int(g0.w);\n    float2 _561 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _564 = int2(_561);\n    int2 _575 = min((_564 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _580 = _561 - float2(_564);\n    int2 _606 = int2((k - ((k / _547) * _547)) * int(g0.x), ((k / _547) * int(g0.y)) + int(g1.w));\n    float4 _637 = float4(_580.x);\n    return mix(mix(fa_screen_tex.read(uint2((_606 + _564)), 0), fa_screen_tex.read(uint2((_606 + int2(_575.x, _564.y))), 0), _637), mix(fa_screen_tex.read(uint2((_606 + int2(_564.x, _575.y))), 0), fa_screen_tex.read(uint2((_606 + _575)), 0), _637), float4(_580.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _683 = fast::clamp(r, 0.0, g1.y);\n    float _688;\n    if (_683 < g1.x)\n    {\n        _688 = _683 / g1.x;\n    }\n    else\n    {\n        _688 = 1.0 + (((g0.z - 1.0) * log(_683 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _713 = g0.z - 1.0;\n    int _715 = int(fast::clamp(floor(_688), 0.0, _713));\n    float _719;\n    if (_715 == 0)\n    {\n        _719 = 0.0;\n    }\n    else\n    {\n        _719 = g1.x * exp((g1.z * float(_715 - 1)) / _713);\n    }\n    float _757 = fast::clamp((_683 - _719) / fast::max((g1.x * exp((g1.z * float(_715)) / _713)) - _719, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_715 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _715 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _715;\n    float2 param_7 = s;\n    float4 _783 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _786 = _783.w;\n    float _790 = fast::max(_786 - lo.w, 0.0);\n    float _794;\n    if (_790 > 9.9999997473787516355514526367188e-05)\n    {\n        float _798 = -_790;\n        _794 = (1.0 - exp(_798 * _757)) / (1.0 - exp(_798));\n    }\n    else\n    {\n        _794 = _757;\n    }\n    return float4(mix(lo.xyz, _783.xyz, float3(_794)), exp(-mix(lo.w, _786, _757)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _7286 = int2(frag) & int2(3);\n    int _7289 = _7286.x;\n    int _7292 = _7286.y;\n    int _7293 = _7292 & 1;\n    int _7306 = _7292 >> 1;\n    return (float((4 * ((2 * ((_7289 & 1) ^ _7293)) + _7293)) + ((2 * ((_7289 >> 1) ^ _7306)) + _7306)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _1024, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _7329 = _1024.fa_retro.z > 0.5;\n    if (_7329)\n    {\n        float3 param = c;\n        float3 _7334 = fa_linear_to_srgb(param);\n        c = _7334;\n    }\n    float _7339 = exp2(_1024.fa_retro.x) - 1.0;\n    float _7344;\n    if (_1024.fa_retro.y > 0.5)\n    {\n        float _7354;\n        if (gl_FragCoord.x >= _1024.fa_stereo_px.x)\n        {\n            _7354 = _1024.fa_stereo_px.x;\n        }\n        else\n        {\n            _7354 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7354, 0.0);\n        _7344 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7344 = 0.5;\n    }\n    c = floor((c * _7339) + float3(_7344)) / float3(_7339);\n    if (_7329)\n    {\n        float3 param_2 = c;\n        float3 _7384 = fa_srgb_to_linear(param_2);\n        c = _7384;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _1024 [[buffer(1)]], constant fa_material& _6819 [[buffer(5)]], constant fa_shadows& _2814 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> fa_probe_atlas [[texture(6)]], texture2d<float> fa_light_tex [[texture(7)]], texture2d<float> fa_light_atlas [[texture(8)]], texture2d<float> fa_lightmap [[texture(9)]], texture2d<float> fa_decal_tex [[texture(10)]], texture2d<float> fa_screen_tex [[texture(11)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _12261 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _12261 = -_12261;\n    }\n    float2 param = in.fa_uv;\n    float2 _11630 = fa_retro_uv(param, _1024, gl_FragCoord);\n    bool _11637 = _1024.fa_stereo_px.x > 0.0;\n    bool _11645;\n    if (_11637)\n    {\n        _11645 = gl_FragCoord.x >= _1024.fa_stereo_px.x;\n    }\n    else\n    {\n        _11645 = _11637;\n    }\n    float4 _11646;\n    if (_11645)\n    {\n        _11646 = _1024.fa_camera_pos_r;\n    }\n    else\n    {\n        _11646 = _1024.fa_camera_pos;\n    }\n    float3 _11658 = fast::normalize(_11646.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _1024, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _12261, in.fa_world_tangent, _11630, in.fa_vertex_color, _11658, short(gl_FrontFacing) };\n    Surface _11666 = fa_standard_surface(param_2, fa_shadow_smp, _1024, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _12292 = _11666.albedo;\n    float _12293 = _11666.alpha;\n    float3 _12294 = _11666.normal;\n    float _12295 = _11666.metallic;\n    float _12296 = _11666.roughness;\n    float _12297 = _11666.occlusion;\n    float3 _12298 = _11666.emission;\n    float _12299 = _11666.clearcoat;\n    float _12300 = _11666.clearcoat_roughness;\n    float3 _12301 = _11666.sheen_color;\n    float _12302 = _11666.sheen_roughness;\n    float _12303 = _11666.anisotropy;\n    float _12304 = _11666.anisotropy_rotation;\n    float _12305 = _11666.specular;\n    float _12306 = _11666.ior;\n    float3 _12307 = _11666.specular_color;\n    float _12308 = _11666.transmission;\n    float _12309 = _11666.thickness;\n    float3 _12310 = _11666.attenuation_color;\n    float _12311 = _11666.attenuation_distance;\n    float _12312 = _11666.hair;\n    float _12313 = _11666.hair_shift;\n    float _12314 = _11666.hair_secondary_shift;\n    float3 _12315 = _11666.hair_secondary_color;\n    float _12316 = _11666.hair_wrap;\n    float2 _12317 = _11666.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _12261, in.fa_world_tangent, _11630, in.fa_vertex_color, _11658, short(gl_FrontFacing) };\n    Surface param_4 = _11666;\n    surface(param_3, param_4);\n    _12292 = param_4.albedo;\n    _12293 = param_4.alpha;\n    _12294 = param_4.normal;\n    _12295 = param_4.metallic;\n    _12296 = param_4.roughness;\n    _12297 = param_4.occlusion;\n    _12298 = param_4.emission;\n    _12299 = param_4.clearcoat;\n    _12300 = param_4.clearcoat_roughness;\n    _12301 = param_4.sheen_color;\n    _12302 = param_4.sheen_roughness;\n    _12303 = param_4.anisotropy;\n    _12304 = param_4.anisotropy_rotation;\n    _12305 = param_4.specular;\n    _12306 = param_4.ior;\n    _12307 = param_4.specular_color;\n    _12308 = param_4.transmission;\n    _12309 = param_4.thickness;\n    _12310 = param_4.attenuation_color;\n    _12311 = param_4.attenuation_distance;\n    _12312 = param_4.hair;\n    _12313 = param_4.hair_shift;\n    _12314 = param_4.hair_secondary_shift;\n    _12315 = param_4.hair_secondary_color;\n    _12316 = param_4.hair_wrap;\n    _12317 = param_4.hair_flow;\n    if (_1024.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310, _12311, _12312, _12313, _12314, _12315, _12316, _12317 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _1024, fa_light_tex, fa_smp, fa_emissive_tex);\n        _12292 = param_6.albedo;\n        _12293 = param_6.alpha;\n        _12294 = param_6.normal;\n        _12295 = param_6.metallic;\n        _12296 = param_6.roughness;\n        _12297 = param_6.occlusion;\n        _12298 = param_6.emission;\n        _12299 = param_6.clearcoat;\n        _12300 = param_6.clearcoat_roughness;\n        _12301 = param_6.sheen_color;\n        _12302 = param_6.sheen_roughness;\n        _12303 = param_6.anisotropy;\n        _12304 = param_6.anisotropy_rotation;\n        _12305 = param_6.specular;\n        _12306 = param_6.ior;\n        _12307 = param_6.specular_color;\n        _12308 = param_6.transmission;\n        _12309 = param_6.thickness;\n        _12310 = param_6.attenuation_color;\n        _12311 = param_6.attenuation_distance;\n        _12312 = param_6.hair;\n        _12313 = param_6.hair_shift;\n        _12314 = param_6.hair_secondary_shift;\n        _12315 = param_6.hair_secondary_color;\n        _12316 = param_6.hair_wrap;\n        _12317 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _12261;\n    float3 param_9 = _12292;\n    float3 param_10 = _12294;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _1024, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _12292 = param_9;\n    _12294 = param_10;\n    if (_1024.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310, _12311, _12312, _12313, _12314, _12315, _12316, _12317 };\n        float3 param_12 = _12261;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _1024, fa_light_tex, in.fa_world_pos);\n        _12292 = param_11.albedo;\n        _12293 = param_11.alpha;\n        _12294 = param_11.normal;\n        _12295 = param_11.metallic;\n        _12296 = param_11.roughness;\n        _12297 = param_11.occlusion;\n        _12298 = param_11.emission;\n        _12299 = param_11.clearcoat;\n        _12300 = param_11.clearcoat_roughness;\n        _12301 = param_11.sheen_color;\n        _12302 = param_11.sheen_roughness;\n        _12303 = param_11.anisotropy;\n        _12304 = param_11.anisotropy_rotation;\n        _12305 = param_11.specular;\n        _12306 = param_11.ior;\n        _12307 = param_11.specular_color;\n        _12308 = param_11.transmission;\n        _12309 = param_11.thickness;\n        _12310 = param_11.attenuation_color;\n        _12311 = param_11.attenuation_distance;\n        _12312 = param_11.hair;\n        _12313 = param_11.hair_shift;\n        _12314 = param_11.hair_secondary_shift;\n        _12315 = param_11.hair_secondary_color;\n        _12316 = param_11.hair_wrap;\n        _12317 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_1024.fa_emissive.w > 0.5)\n    {\n        result = _12292;\n    }\n    else\n    {\n        float3 _11729 = _12294;\n        float3 _11730 = fast::normalize(_11729);\n        bool _11736 = _1024.fa_pv.y > 0.5;\n        bool _11742;\n        if (_11736)\n        {\n            _11742 = in.fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11742 = _11736;\n        }\n        if (_11742)\n        {\n            float3 param_13 = _11730;\n            float3 param_14 = _11658;\n            fa_pv_apply(param_13, param_14, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _1024, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n        }\n        _12294 = _11730;\n        float3 param_15 = _11730;\n        float3 lit = (fa_indirect_diffuse(param_15, fa_pv_light, fa_pv_cover, fa_shadow_smp, _1024, fa_light_tex, fa_env_smp, gl_FragCoord, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_lightmap) * _12292) * _12297;\n        int _11765 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11765; ln++)\n        {\n            int param_16 = ln;\n            int _11778 = fa_cl_light(param_16, fa_shadow_smp, _1024, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n            int param_17 = _11778;\n            if (fa_baked_keep(param_17, fa_pv_cover, fa_shadow_smp, _1024, fa_light_tex, in.fa_lm) <= 0.0)\n            {\n                continue;\n            }\n            int param_18 = _11778;\n            float3 param_19 = in.fa_world_pos;\n            float3 param_20 = _12261;\n            float3 param_21 = _12261;\n            float3 param_22 = _12261;\n            bool param_23 = true;\n            LightSample _11799 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _1024, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2814, fa_shadow_tex, in.fa_world_pos, in.fa_lm);\n            SurfaceInput param_24 = SurfaceInput{ in.fa_world_pos, _12261, in.fa_world_tangent, _11630, in.fa_vertex_color, _11658, short(gl_FrontFacing) };\n            Surface param_25 = Surface{ _12292, _12293, _12294, _12295, _12296, _12297, _12298, _12299, _12300, _12301, _12302, _12303, _12304, _12305, _12306, _12307, _12308, _12309, _12310, _12311, _12312, _12313, _12314, _12315, _12316, _12317 };\n            LightSample param_26 = _11799;\n            lit += light(param_24, param_25, param_26, _6819);\n        }\n        result = lit;\n    }\n    float3 _11814 = result;\n    float3 _11815 = _11814 + _12298;\n    result = _11815;\n    float3 param_27 = _11815;\n    float3 param_28 = in.fa_world_pos;\n    float3 _11821 = fa_shadow_debug(param_27, param_28, fa_vsm_level, fa_vsm_fresh, _2814);\n    result = _11821;\n    float3 param_29 = _11821;\n    result = fa_pv_debug(param_29, fa_pv_cover, fa_pv_info, _1024);\n    bool _11827 = _1024.fa_fog.w > 0.0;\n    bool _11834;\n    if (!_11827)\n    {\n        _11834 = _1024.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _11834 = _11827;\n    }\n    if (_11834)\n    {\n        bool _11850;\n        if (_11637)\n        {\n            _11850 = gl_FragCoord.x >= _1024.fa_stereo_px.x;\n        }\n        else\n        {\n            _11850 = _11637;\n        }\n        float4 _11851;\n        if (_11850)\n        {\n            _11851 = _1024.fa_camera_pos_r;\n        }\n        else\n        {\n            _11851 = _1024.fa_camera_pos;\n        }\n        float3 _11861 = in.fa_world_pos - _11851.xyz;\n        float _11867 = dot(_11861, _1024.fa_fog_c.xyz);\n        bool _11871 = _1024.fa_fog_c.w > 0.5;\n        float _11872;\n        if (_11871)\n        {\n            _11872 = _11867;\n        }\n        else\n        {\n            _11872 = length(_11861);\n        }\n        float _11884 = _11872 - _1024.fa_fog_b.x;\n        if (_11884 > 0.0)\n        {\n            float _11893 = _1024.fa_fog.w * _11884;\n            float tau = _11893 * _11893;\n            if (_1024.fa_fog_b.y > 0.0)\n            {\n                float _11909;\n                if (_11871)\n                {\n                    _11909 = in.fa_world_pos.y - (_1024.fa_fog_c.y * _11867);\n                }\n                else\n                {\n                    bool _11929;\n                    if (_11637)\n                    {\n                        _11929 = gl_FragCoord.x >= _1024.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11929 = _11637;\n                    }\n                    float4 _11930;\n                    if (_11929)\n                    {\n                        _11930 = _1024.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11930 = _1024.fa_camera_pos;\n                    }\n                    _11909 = _11930.y;\n                }\n                float _11949 = mix(_11909, in.fa_world_pos.y, fast::clamp(_1024.fa_fog_b.x / _11872, 0.0, 1.0));\n                float _11953 = in.fa_world_pos.y - _11949;\n                float _11958 = _11949 - _1024.fa_fog_b.z;\n                float _11963 = in.fa_world_pos.y - _1024.fa_fog_b.z;\n                bool _11966 = _11958 <= 0.0;\n                bool _11967 = !_11966;\n                bool _11973;\n                if (_11967)\n                {\n                    _11973 = _1024.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11973 = _11966;\n                }\n                float _11974;\n                if (_11973)\n                {\n                    _11974 = _1024.fa_fog_b.y;\n                }\n                else\n                {\n                    _11974 = _1024.fa_fog_b.y * exp(-fast::min(_1024.fa_fog_b.w * _11958, 80.0));\n                }\n                bool _12001;\n                if (_11967)\n                {\n                    _12001 = _1024.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12001 = _11966;\n                }\n                float _12002;\n                if (_12001)\n                {\n                    _12002 = _1024.fa_fog_b.y * _11958;\n                }\n                else\n                {\n                    _12002 = (_1024.fa_fog_b.y * (1.0 - exp(-fast::min(_1024.fa_fog_b.w * _11958, 80.0)))) / _1024.fa_fog_b.w;\n                }\n                bool _12027 = _11963 <= 0.0;\n                bool _12034;\n                if (!_12027)\n                {\n                    _12034 = _1024.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12034 = _12027;\n                }\n                float _12035;\n                if (_12034)\n                {\n                    _12035 = _1024.fa_fog_b.y * _11963;\n                }\n                else\n                {\n                    _12035 = (_1024.fa_fog_b.y * (1.0 - exp(-fast::min(_1024.fa_fog_b.w * _11963, 80.0)))) / _1024.fa_fog_b.w;\n                }\n                float _12062;\n                if (abs(_11953) < 0.001000000047497451305389404296875)\n                {\n                    _12062 = _11974;\n                }\n                else\n                {\n                    _12062 = (_12035 - _12002) / _11953;\n                }\n                tau += (_11884 * fast::max(_12062, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_1024.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_11872 - _1024.fa_retro_b.x) / fast::max(_1024.fa_retro_b.y - _1024.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _1024.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_1024.fa_fg0.x > 0.0)\n    {\n        bool _12156;\n        if (_11637)\n        {\n            _12156 = gl_FragCoord.x >= _1024.fa_stereo_px.x;\n        }\n        else\n        {\n            _12156 = _11637;\n        }\n        float4 _12157;\n        if (_12156)\n        {\n            _12157 = _1024.fa_camera_pos_r;\n        }\n        else\n        {\n            _12157 = _1024.fa_camera_pos;\n        }\n        float4 param_30 = _1024.fa_fg0;\n        float4 param_31 = _1024.fa_fg1;\n        float2 param_32 = (gl_FragCoord.xy - _1024.fa_fg_rect.xy) * _1024.fa_fg_rect.zw;\n        float param_33 = length(in.fa_world_pos - _12157.xyz);\n        float4 _12177 = fa_fog_read(param_30, param_31, param_32, param_33, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _12177.w) + (_12177.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_1024.fa_retro.x > 0.0)\n    {\n        float3 param_34 = result;\n        float3 _12200 = fa_retro_depth(param_34, _1024, gl_FragCoord);\n        result = _12200;\n    }\n    out.fa_frag_color = float4(result, _12293);\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6819",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6819",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6819",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1024",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2814",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6819",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _655, thread float4& gl_FragCoord)\n{\n    float2 _661;\n    if (_655.fa_retro_b.z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level0 >> 1);\n    float4 _221 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _226;\n    if ((level0 & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    float2 _245 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _248 = fract(uv);\n    float2 _263 = fast::min(floor((_248 * _245) * float2(0.0078125)), ceil(_245 * float2(0.0078125)) - float2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    float4 _288 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = fast::max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    float2 _357 = fast::max(floor(info.yz * exp2(-_331)), float2(1.0));\n    return float4((((float2(_336 - (_341 * 64.0), _341) * 136.0) + float2(4.0)) + fast::clamp((_248 * _357) - (fast::min(floor(_263 * exp2(float(level0) - _331)), ceil(_357 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _357 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _414 = dx * info.yz;\n    float2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_423, _427), fast::max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _490 = dx * tap.zw;\n    float2 _495 = dy * tap.zw;\n    float _503 = fast::max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return float4(_490 * _507, _495 * _507);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _549 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _555 = fast::min(_549, float2(128.0) - _549);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_555.x, _555.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _110;\n    if (bool(i.front_facing))\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = fast::normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = fast::normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (bool(i.front_facing))\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, texture2d<float> fa_light_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _655, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _688 = dfdx(i.uv);\n    float2 _692 = dfdy(i.uv);\n    float4 base_t;\n    if (_655.fa_vt[0].z > 0.5)\n    {\n        float4 param = _655.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _688;\n        float2 param_3 = _692;\n        float param_4 = _655.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _688;\n        float2 param_9 = _692;\n        float4 param_10 = param_5;\n        float param_11 = _655.fa_vt[0].w;\n        float4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _688;\n        float2 param_13 = _692;\n        float4 param_14 = param_6;\n        float param_15 = _655.fa_vt[0].w;\n        float4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_734.xy, _734.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_745.xy, _745.zw)), float4(param_7));\n        if (_655.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _655.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_19 = _655.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _804 = fa_tex_fix(param_21, param_22);\n    float4 _1964 = base_t;\n    _1964.x = _804.x;\n    _1964.y = _804.y;\n    _1964.z = _804.z;\n    base_t = _1964;\n    float4 _819 = (_1964 * _655.fa_base_color) * i.vertex_color;\n    float3 _1896 = i.world_normal;\n    float2 _1919 = float2(0.0);\n    if (_655.fa_maps.z > 0.5)\n    {\n        float2 _841 = dfdx(i.uv);\n        float2 _845 = dfdy(i.uv);\n        float4 normal_t;\n        if (_655.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _655.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _841;\n            float2 param_26 = _845;\n            float param_27 = _655.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _841;\n            float2 param_32 = _845;\n            float4 param_33 = param_28;\n            float param_34 = _655.fa_vt[1].w;\n            float4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _841;\n            float2 param_36 = _845;\n            float4 param_37 = param_29;\n            float param_38 = _655.fa_vt[1].w;\n            float4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_884.xy, _884.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_895.xy, _895.zw)), float4(param_30));\n            if (_655.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _655.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n        }\n        float param_42 = _655.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _954 = fa_tex_fix(param_44, param_45);\n        float3 m = (_954 * 2.0) - float3(1.0);\n        bool _961 = _655.fa_layers_f.w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = _655.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1919 = m.xy;\n        }\n        else\n        {\n            float3 _977 = m;\n            float2 _979 = _977.xy * _655.fa_maps.x;\n            float3 _1973 = _977;\n            _1973.x = _979.x;\n            _1973.y = _979.y;\n            m = _1973;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1973;\n            _1896 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _993 = dfdx(i.uv);\n    float2 _997 = dfdy(i.uv);\n    float4 mrt;\n    if (_655.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _655.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _993;\n        float2 param_51 = _997;\n        float param_52 = _655.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _993;\n        float2 param_57 = _997;\n        float4 param_58 = param_53;\n        float param_59 = _655.fa_vt[2].w;\n        float4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _993;\n        float2 param_61 = _997;\n        float4 param_62 = param_54;\n        float param_63 = _655.fa_vt[2].w;\n        float4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1036.xy, _1036.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1047.xy, _1047.zw)), float4(param_55));\n        if (_655.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _655.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_67 = _655.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1105 = fa_tex_fix(param_69, param_70);\n    float4 _1977 = mrt;\n    _1977.x = _1105.x;\n    _1977.y = _1105.y;\n    _1977.z = _1105.z;\n    mrt = _1977;\n    float2 _1131 = dfdx(i.uv);\n    float2 _1135 = dfdy(i.uv);\n    float4 occ_t;\n    if (_655.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _655.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1131;\n        float2 param_74 = _1135;\n        float param_75 = _655.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1131;\n        float2 param_80 = _1135;\n        float4 param_81 = param_76;\n        float param_82 = _655.fa_vt[3].w;\n        float4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1131;\n        float2 param_84 = _1135;\n        float4 param_85 = param_77;\n        float param_86 = _655.fa_vt[3].w;\n        float4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1174.xy, _1174.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1185.xy, _1185.zw)), float4(param_78));\n        if (_655.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _655.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    float param_90 = _655.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1245 = fa_tex_fix(param_92, param_93);\n    float2 _1257 = dfdx(i.uv);\n    float2 _1261 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_655.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _655.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1257;\n        float2 param_97 = _1261;\n        float param_98 = _655.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1257;\n        float2 param_103 = _1261;\n        float4 param_104 = param_99;\n        float param_105 = _655.fa_vt[4].w;\n        float4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1257;\n        float2 param_107 = _1261;\n        float4 param_108 = param_100;\n        float param_109 = _655.fa_vt[4].w;\n        float4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1300.xy, _1300.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1311.xy, _1311.zw)), float4(param_101));\n        if (_655.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _655.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_655.fa_env_horizon.w));\n    }\n    if (_655.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _655.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1901 = _655.fa_layers_a.x;\n    float _1902 = _655.fa_layers_a.y;\n    float _1905 = _655.fa_layers_a.z;\n    float _1904 = _655.fa_layers_b.w;\n    float _1907 = _655.fa_layers_c.x;\n    if (_655.fa_layers_c.z > 0.5)\n    {\n        if (mod(_655.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1901 *= _1245.y;\n            _1902 *= _1245.z;\n            _1904 *= occ_t.w;\n        }\n        if (_655.fa_layers_c.z > 1.5)\n        {\n            _1905 *= mrt.x;\n            _1907 *= mrt.w;\n        }\n    }\n    return Surface{ _819.xyz, _819.w, _1896, fast::clamp(_655.fa_pbr.x * _1105.z, 0.0, 1.0), fast::clamp(_655.fa_pbr.y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_655.fa_maps.y * (_1245.x - 1.0)), _655.fa_emissive.xyz + (_655.fa_model_emissive.xyz * _1381), _1901, _1902, _655.fa_layers_b.xyz, _1904, _1905, _655.fa_layers_a.w, _1907, _655.fa_layers_c.y, _655.fa_layers_d.xyz, _655.fa_tr_a.x, _655.fa_tr_a.y, _655.fa_tr_b.xyz, _655.fa_tr_a.z, _655.fa_layers_e.x, _655.fa_layers_e.y, _655.fa_layers_e.z, _655.fa_layers_f.xyz, _655.fa_layers_e.w, _1919 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s)\n{\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _655 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> fa_light_tex [[texture(5)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1767 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1767 = -_1767;\n    }\n    float2 param = in.fa_uv;\n    float2 _1549 = fa_retro_uv(param, _655, gl_FragCoord);\n    bool _1557 = _655.fa_stereo_px.x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= _655.fa_stereo_px.x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    float4 _1566;\n    if (_1565)\n    {\n        _1566 = _655.fa_camera_pos_r;\n    }\n    else\n    {\n        _1566 = _655.fa_camera_pos;\n    }\n    float3 _1579 = fast::normalize(_1566.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1767, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1767, in.fa_world_tangent, _1549, in.fa_vertex_color, _1579, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, fa_light_tex, fa_shadow_smp, _655, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3);\n    float3 _1594 = fast::normalize(param_3.normal);\n    float3 _1609 = fast::normalize(float3(dot(in.fa_pre_r0, _1594), dot(in.fa_pre_r1, _1594), dot(in.fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    float2 e = _1609.xy / float2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1664 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
