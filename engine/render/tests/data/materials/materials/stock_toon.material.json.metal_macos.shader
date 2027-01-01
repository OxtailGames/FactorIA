{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n#pragma clang diagnostic ignored \"-Wmissing-braces\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\ntemplate<typename T, size_t Num>\nstruct spvUnsafeArray\n{\n    T elements[Num ? Num : 1];\n    \n    thread T& operator [] (size_t pos) thread\n    {\n        return elements[pos];\n    }\n    constexpr const thread T& operator [] (size_t pos) const thread\n    {\n        return elements[pos];\n    }\n    \n    device T& operator [] (size_t pos) device\n    {\n        return elements[pos];\n    }\n    constexpr const device T& operator [] (size_t pos) const device\n    {\n        return elements[pos];\n    }\n    \n    constexpr const constant T& operator [] (size_t pos) const constant\n    {\n        return elements[pos];\n    }\n    \n    threadgroup T& operator [] (size_t pos) threadgroup\n    {\n        return elements[pos];\n    }\n    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup\n    {\n        return elements[pos];\n    }\n};\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct fa_shadows\n{\n    float4x4 fa_shadow_mat[4];\n    float4 fa_shadow_rect[4];\n    float4 fa_shadow_info[4];\n    float4 fa_shadow_split;\n    float4 fa_shadow_cfg;\n    float4 fa_shadow_bias;\n    float4 fa_shadow_eye;\n    float4 fa_shadow_fwd;\n    float4 fa_shadow_lcfg;\n    float4 fa_vsm_win[12];\n    float4 fa_vsm_ax;\n    float4 fa_vsm_ay;\n    float4 fa_vsm_az;\n    float4 fa_vsm_sel;\n    float4 fa_vsm_atlas;\n};\n\nstruct fa_material\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _912, thread float4& gl_FragCoord)\n{\n    float2 _7482;\n    if (_912.fa_retro_b.z > 0.5)\n    {\n        _7482 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7482 = uv;\n    }\n    return _7482;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_light_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_cluster_texel(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex)\n{\n    bool _2092 = _912.fa_cl_info.x < 0.0;\n    bool _2099;\n    if (!_2092)\n    {\n        _2099 = _912.fa_cl_info.w < 1.0;\n    }\n    else\n    {\n        _2099 = _2092;\n    }\n    bool _2107;\n    if (!_2099)\n    {\n        _2107 = _912.fa_cl_grid.x < 1.0;\n    }\n    else\n    {\n        _2107 = _2099;\n    }\n    bool _2114;\n    if (!_2107)\n    {\n        _2114 = _912.fa_cl_grid.y < 1.0;\n    }\n    else\n    {\n        _2114 = _2107;\n    }\n    bool _2121;\n    if (!_2114)\n    {\n        _2121 = _912.fa_cl_info.y < 1.0;\n    }\n    else\n    {\n        _2121 = _2114;\n    }\n    if (_2121)\n    {\n        return float4(0.0);\n    }\n    float4 _2130 = float4(world_pos, 1.0);\n    float _2136 = dot(_912.fa_cl_vpw, _2130);\n    if (!(_2136 > 9.9999999747524270787835121154785e-07))\n    {\n        return float4(0.0);\n    }\n    float2 _2158 = float2(dot(_912.fa_cl_vpx, _2130), dot(_912.fa_cl_vpy, _2130)) / float2(_2136);\n    int _2162 = int(_912.fa_cl_grid.x);\n    int _2166 = int(_912.fa_cl_grid.y);\n    int param = (int(_912.fa_cl_info.x) + (((clamp(int(floor(log2(fast::max(dot(_912.fa_cl_fwd.xyz, world_pos) + _912.fa_cl_fwd.w, _912.fa_cl_grid.w) / _912.fa_cl_grid.w) * _912.fa_cl_grid.z)), 0, int(_912.fa_cl_info.y) - 1) * _2166) + clamp(int(floor(((_2158.y * 0.5) + 0.5) * _912.fa_cl_grid.y)), 0, _2166 - 1)) * _2162)) + clamp(int(floor(((_2158.x * 0.5) + 0.5) * _912.fa_cl_grid.x)), 0, _2162 - 1);\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint2 fa_cluster_lookup(thread const float3& world_pos, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex)\n{\n    float3 param = world_pos;\n    float4 _2242 = fa_cluster_texel(param, fa_shadow_smp, _912, fa_light_tex);\n    return int2(int(_2242.x), int(_2242.y));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cluster_begin(thread const float3& world_pos, thread float& fa_rt_slope, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    float _6578 = dot(_912.fa_ct_fwd.xyz, world_pos) + _912.fa_ct_fwd.w;\n    float _6581 = fwidth(_6578);\n    bool _6584 = _912.fa_ct_b.y > 0.5;\n    bool _6591;\n    if (!_6584)\n    {\n        _6591 = _912.fa_ct_b.w > 0.5;\n    }\n    else\n    {\n        _6591 = _6584;\n    }\n    if (_6591)\n    {\n        fa_rt_slope = fast::min(1.5 * _6581, 0.100000001490116119384765625 * _6578);\n    }\n    fa_cl_ndir = int(_912.fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6606 = fa_cluster_lookup(param, fa_shadow_smp, _912, fa_light_tex);\n    fa_cl_slot = _6606.x;\n    fa_cl_local = _6606.y;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _7060;\n    if (info.x < 0.0)\n    {\n        _7060 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7060 = info.x;\n    }\n    int _7071 = int(_7060);\n    int param = _7071 + (level0 >> 1);\n    float4 _7078 = fa_vt_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _7083;\n    if ((level0 & 1) == 0)\n    {\n        _7083 = _7078.xy;\n    }\n    else\n    {\n        _7083 = _7078.zw;\n    }\n    float2 _7101 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _7104 = fract(uv);\n    float2 _7118 = fast::min(floor((_7104 * _7101) * float2(0.0078125)), ceil(_7101 * float2(0.0078125)) - float2(1.0));\n    int _7134 = (int(_7083.x) + (int(_7118.y) * int(_7083.y))) + int(_7118.x);\n    int param_1 = (_7071 + 8) + (_7134 >> 2);\n    float4 _7142 = fa_vt_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _7145 = _7134 & 3;\n    float _7149;\n    if (_7145 == 0)\n    {\n        _7149 = _7142.x;\n    }\n    else\n    {\n        float _7157;\n        if (_7145 == 1)\n        {\n            _7157 = _7142.y;\n        }\n        else\n        {\n            float _7165;\n            if (_7145 == 2)\n            {\n                _7165 = _7142.z;\n            }\n            else\n            {\n                _7165 = _7142.w;\n            }\n            _7157 = _7165;\n        }\n        _7149 = _7157;\n    }\n    float _7179 = fast::max(_7149 - 1.0, 0.0);\n    float _7183 = floor(_7179 * 0.000244140625);\n    float _7188 = _7179 - (_7183 * 4096.0);\n    float _7192 = floor(_7188 * 0.015625);\n    float2 _7208 = fast::max(floor(info.yz * exp2(-_7183)), float2(1.0));\n    return float4((((float2(_7188 - (_7192 * 64.0), _7192) * 136.0) + float2(4.0)) + fast::clamp((_7104 * _7208) - (fast::min(floor(_7118 * exp2(float(level0) - _7183)), ceil(_7208 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _7208 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float2 _7261 = dx * info.yz;\n    float2 _7266 = dy * info.yz;\n    float _7270 = dot(_7261, _7261);\n    float _7274 = dot(_7266, _7266);\n    float _7295 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7304 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_7270, _7274), fast::max(_7270, _7274) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _7295);\n    float _7307 = floor(_7304);\n    weight = _7304 - _7307;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7307);\n    fine = fa_vt_page(param, param_1, param_2, fa_shadow_smp, fa_light_tex);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_7307 + 1.0, _7295));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _7334 = dx * tap.zw;\n    float2 _7339 = dy * tap.zw;\n    float _7347 = fast::max(length(_7334), length(_7339)) * side;\n    float _7351;\n    if (_7347 > 4.0)\n    {\n        _7351 = 4.0 / _7347;\n    }\n    else\n    {\n        _7351 = 1.0;\n    }\n    return float4(_7334 * _7351, _7339 * _7351);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _7393 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _7399 = fast::min(_7393, float2(128.0) - _7393);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_7399.x, _7399.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _7466 = fa_linear_to_srgb(param);\n        c = _7466;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _7474 = fa_srgb_to_linear(param_1);\n            c = _7474;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _825;\n    if (bool(i.front_facing))\n    {\n        _825 = i.world_normal;\n    }\n    else\n    {\n        _825 = -i.world_normal;\n    }\n    float3 _848 = fast::normalize(i.world_tangent.xyz - (_825 * dot(_825, i.world_tangent.xyz)));\n    float3 _871 = fast::normalize(((_848 * m.x) + ((cross(_825, _848) * i.world_tangent.w) * m.y)) + (_825 * m.z));\n    float3 _874;\n    if (bool(i.front_facing))\n    {\n        _874 = _871;\n    }\n    else\n    {\n        _874 = -_871;\n    }\n    return _874;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _7610 = dfdx(i.uv);\n    float2 _7614 = dfdy(i.uv);\n    float4 base_t;\n    if (_912.fa_vt[0].z > 0.5)\n    {\n        float4 param = _912.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _7610;\n        float2 param_3 = _7614;\n        float param_4 = _912.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_shadow_smp, fa_light_tex);\n        float2 param_8 = _7610;\n        float2 param_9 = _7614;\n        float4 param_10 = param_5;\n        float param_11 = _912.fa_vt[0].w;\n        float4 _7654 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _7610;\n        float2 param_13 = _7614;\n        float4 param_14 = param_6;\n        float param_15 = _912.fa_vt[0].w;\n        float4 _7665 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_7654.xy, _7654.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_7665.xy, _7665.zw)), float4(param_7));\n        if (_912.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _912.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_912.fa_env_horizon.w));\n    }\n    float param_19 = _912.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7724 = fa_tex_fix(param_21, param_22);\n    float4 _12287 = base_t;\n    _12287.x = _7724.x;\n    _12287.y = _7724.y;\n    _12287.z = _7724.z;\n    base_t = _12287;\n    float4 _7738 = (_12287 * _912.fa_base_color) * i.vertex_color;\n    float3 _11992 = i.world_normal;\n    float2 _12015 = float2(0.0);\n    if (_912.fa_maps.z > 0.5)\n    {\n        float2 _7758 = dfdx(i.uv);\n        float2 _7762 = dfdy(i.uv);\n        float4 normal_t;\n        if (_912.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _912.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7758;\n            float2 param_26 = _7762;\n            float param_27 = _912.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_shadow_smp, fa_light_tex);\n            float2 param_31 = _7758;\n            float2 param_32 = _7762;\n            float4 param_33 = param_28;\n            float param_34 = _912.fa_vt[1].w;\n            float4 _7801 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7758;\n            float2 param_36 = _7762;\n            float4 param_37 = param_29;\n            float param_38 = _912.fa_vt[1].w;\n            float4 _7812 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_7801.xy, _7801.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_7812.xy, _7812.zw)), float4(param_30));\n            if (_912.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _912.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_912.fa_env_horizon.w));\n        }\n        float param_42 = _912.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7871 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7871 * 2.0) - float3(1.0);\n        bool _7878 = _912.fa_layers_f.w > 0.5;\n        bool _7885;\n        if (_7878)\n        {\n            _7885 = _912.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _7885 = _7878;\n        }\n        if (_7885)\n        {\n            _12015 = m.xy;\n        }\n        else\n        {\n            float3 _7894 = m;\n            float2 _7896 = _7894.xy * _912.fa_maps.x;\n            float3 _12296 = _7894;\n            _12296.x = _7896.x;\n            _12296.y = _7896.y;\n            m = _12296;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12296;\n            _11992 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7910 = dfdx(i.uv);\n    float2 _7914 = dfdy(i.uv);\n    float4 mrt;\n    if (_912.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _912.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7910;\n        float2 param_51 = _7914;\n        float param_52 = _912.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_shadow_smp, fa_light_tex);\n        float2 param_56 = _7910;\n        float2 param_57 = _7914;\n        float4 param_58 = param_53;\n        float param_59 = _912.fa_vt[2].w;\n        float4 _7953 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7910;\n        float2 param_61 = _7914;\n        float4 param_62 = param_54;\n        float param_63 = _912.fa_vt[2].w;\n        float4 _7964 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_7953.xy, _7953.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_7964.xy, _7964.zw)), float4(param_55));\n        if (_912.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _912.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_912.fa_env_horizon.w));\n    }\n    float param_67 = _912.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8022 = fa_tex_fix(param_69, param_70);\n    float4 _12300 = mrt;\n    _12300.x = _8022.x;\n    _12300.y = _8022.y;\n    _12300.z = _8022.z;\n    mrt = _12300;\n    float2 _8046 = dfdx(i.uv);\n    float2 _8050 = dfdy(i.uv);\n    float4 occ_t;\n    if (_912.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _912.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8046;\n        float2 param_74 = _8050;\n        float param_75 = _912.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_shadow_smp, fa_light_tex);\n        float2 param_79 = _8046;\n        float2 param_80 = _8050;\n        float4 param_81 = param_76;\n        float param_82 = _912.fa_vt[3].w;\n        float4 _8089 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8046;\n        float2 param_84 = _8050;\n        float4 param_85 = param_77;\n        float param_86 = _912.fa_vt[3].w;\n        float4 _8100 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_8089.xy, _8089.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_8100.xy, _8100.zw)), float4(param_78));\n        if (_912.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _912.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_912.fa_env_horizon.w));\n    }\n    float param_90 = _912.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8159 = fa_tex_fix(param_92, param_93);\n    float2 _8171 = dfdx(i.uv);\n    float2 _8175 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_912.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _912.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8171;\n        float2 param_97 = _8175;\n        float param_98 = _912.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_shadow_smp, fa_light_tex);\n        float2 param_102 = _8171;\n        float2 param_103 = _8175;\n        float4 param_104 = param_99;\n        float param_105 = _912.fa_vt[4].w;\n        float4 _8214 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8171;\n        float2 param_107 = _8175;\n        float4 param_108 = param_100;\n        float param_109 = _912.fa_vt[4].w;\n        float4 _8225 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_8214.xy, _8214.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_8225.xy, _8225.zw)), float4(param_101));\n        if (_912.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _912.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_912.fa_env_horizon.w));\n    }\n    if (_912.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _912.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8295 = fa_tex_fix(param_115, param_116);\n    float _11997 = _912.fa_layers_a.x;\n    float _11998 = _912.fa_layers_a.y;\n    float _12001 = _912.fa_layers_a.z;\n    float _12000 = _912.fa_layers_b.w;\n    float _12003 = _912.fa_layers_c.x;\n    if (_912.fa_layers_c.z > 0.5)\n    {\n        if (mod(_912.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _11997 *= _8159.y;\n            _11998 *= _8159.z;\n            _12000 *= occ_t.w;\n        }\n        if (_912.fa_layers_c.z > 1.5)\n        {\n            _12001 *= mrt.x;\n            _12003 *= mrt.w;\n        }\n    }\n    return Surface{ _7738.xyz, _7738.w, _11992, fast::clamp(_912.fa_pbr.x * _8022.z, 0.0, 1.0), fast::clamp(_912.fa_pbr.y * _8022.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_912.fa_maps.y * (_8159.x - 1.0)), _912.fa_emissive.xyz + (_912.fa_model_emissive.xyz * _8295), _11997, _11998, _912.fa_layers_b.xyz, _12000, _12001, _912.fa_layers_a.w, _12003, _912.fa_layers_c.y, _912.fa_layers_d.xyz, _912.fa_tr_a.x, _912.fa_tr_a.y, _912.fa_tr_b.xyz, _912.fa_tr_a.z, _912.fa_layers_e.x, _912.fa_layers_e.y, _912.fa_layers_e.z, _912.fa_layers_f.xyz, _912.fa_layers_e.w, _12015 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, constant fa_mesh_fs_params& _912, texture2d<float> shadeTex, sampler shadeTex_smp, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _6805 = fast::normalize(s.normal);\n    float3 _6818 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_912.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_6818, _6805), -dot(cross(i.view_dir, _6818), _6805)) * 0.49500000476837158203125) + float2(0.5)), bias(_912.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_912.fa_env_horizon.w)).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_ground_page(thread const float4& g0, thread const int& base_levels, thread const float2& uv, thread const int& level0, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    int param = base_levels + (level0 >> 1);\n    float4 _10385 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float2 _10390;\n    if ((level0 & 1) == 0)\n    {\n        _10390 = _10385.xy;\n    }\n    else\n    {\n        _10390 = _10385.zw;\n    }\n    float2 _10408 = fast::max(floor(g0.yz * exp2(-float(level0))), float2(1.0));\n    float2 _10422 = fast::min(floor((uv * _10408) * float2(0.0078125)), ceil(_10408 * float2(0.0078125)) - float2(1.0));\n    int _10438 = (int(_10390.x) + (int(_10422.y) * int(_10390.y))) + int(_10422.x);\n    int param_1 = (base_levels + 8) + (_10438 >> 2);\n    float4 _10446 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int _10449 = _10438 & 3;\n    float _10453;\n    if (_10449 == 0)\n    {\n        _10453 = _10446.x;\n    }\n    else\n    {\n        float _10461;\n        if (_10449 == 1)\n        {\n            _10461 = _10446.y;\n        }\n        else\n        {\n            float _10469;\n            if (_10449 == 2)\n            {\n                _10469 = _10446.z;\n            }\n            else\n            {\n                _10469 = _10446.w;\n            }\n            _10461 = _10469;\n        }\n        _10453 = _10461;\n    }\n    float _10483 = fast::max(_10453 - 1.0, 0.0);\n    float _10487 = floor(_10483 * 0.000244140625);\n    float _10492 = _10483 - (_10487 * 4096.0);\n    float _10496 = floor(_10492 * 0.015625);\n    float2 _10512 = fast::max(floor(g0.yz * exp2(-_10487)), float2(1.0));\n    return float4(((float2(_10492 - (_10496 * 64.0), _10496) * 136.0) + float2(4.0)) + fast::clamp((uv * _10512) - (fast::min(floor(_10422 * exp2(float(level0) - _10487)), ceil(_10512 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.0), float2(131.0)), _10512);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_ground_blend(thread const float3& world, thread Surface& s, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, sampler fa_smp, texture2d<float> fa_emissive_tex)\n{\n    int _10559 = int(_912.fa_retro_b.w + 0.5);\n    int param = _10559 - 1;\n    float4 _10564 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = _10559;\n    float4 _10569 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _10559 + 1;\n    float4 _10574 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    int param_3 = _10559 + 2;\n    float4 _10579 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n    int param_4 = _10559 + 3;\n    float4 _10584 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n    int param_5 = _10559 + 4;\n    float4 _10589 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n    float4 _10595 = float4(world, 1.0);\n    float _10602 = dot(_10569, _10595);\n    float3 _10609 = dfdx(world);\n    float3 _10612 = dfdy(world);\n    float2 _10617 = _10584.xy;\n    float2 _10620 = (float3(dot(_10564, _10595), _10602, dot(_10574, _10595)).xz * _10617) + float2(0.5);\n    bool _10624 = any(_10620 < float2(0.0));\n    bool _10631;\n    if (!_10624)\n    {\n        _10631 = any(_10620 > float2(1.0));\n    }\n    else\n    {\n        _10631 = _10624;\n    }\n    if (_10631)\n    {\n        return;\n    }\n    float3 _10637 = _10564.xyz;\n    float3 _10641 = _10574.xyz;\n    float2 _10649 = _10579.yz;\n    float2 _10650 = (float2(dot(_10637, _10609), dot(_10641, _10609)) * _10617) * _10649;\n    float2 _10666 = (float2(dot(_10637, _10612), dot(_10641, _10612)) * _10617) * _10649;\n    float _10670 = dot(_10650, _10650);\n    float _10674 = dot(_10666, _10666);\n    float4 param_6 = _10579;\n    int param_7 = int(_10579.x + 0.5);\n    float2 param_8 = _10620;\n    int param_9 = int(fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_10670, _10674), fast::max(_10670, _10674) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _10584.z - 1.0));\n    float4 _10707 = fa_ground_page(param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex);\n    float2 _10712 = _10707.xy - float2(0.5);\n    float2 _10715 = floor(_10712);\n    int2 _10716 = int2(_10715);\n    float2 _10727 = _10712 - _10715;\n    float4 _10734 = fa_emissive_tex.read(uint2(_10716), 0);\n    float4 _10742 = fa_emissive_tex.read(uint2((_10716 + int2(1, 0))), 0);\n    float4 _10750 = fa_emissive_tex.read(uint2((_10716 + int2(0, 1))), 0);\n    float4 _10758 = fa_emissive_tex.read(uint2((_10716 + int2(1))), 0);\n    int2 _10765 = _10716 + int2(int(_10579.w + 0.5), 0);\n    float4 _10767 = fa_emissive_tex.read(uint2(_10765), 0);\n    float4 _10777 = fa_emissive_tex.read(uint2((_10765 + int2(1, 0))), 0);\n    float4 _10787 = fa_emissive_tex.read(uint2((_10765 + int2(0, 1))), 0);\n    float4 _10797 = fa_emissive_tex.read(uint2((_10765 + int2(1))), 0);\n    float _10808 = ((_10734.w * 65280.0) + (_10767.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10817 = ((_10742.w * 65280.0) + (_10777.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10826 = ((_10750.w * 65280.0) + (_10787.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10835 = ((_10758.w * 65280.0) + (_10797.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _10842 = _10727.x;\n    float _10850 = _10727.y;\n    float _10853 = _10589.y;\n    float _10868 = 1.0 - smoothstep(0.0, _912.fa_leaf_b.w, (_10602 - (_10589.x + (mix(mix(_10808, _10817, _10842), mix(_10826, _10835, _10842), _10850) * _10853))) * _10589.z);\n    if (_10868 <= 0.0)\n    {\n        return;\n    }\n    float4 _10879 = float4(_10842);\n    float4 _10889 = float4(_10850);\n    float4 _10890 = mix(mix(_10734, _10742, _10879), mix(_10750, _10758, _10879), _10889);\n    float4 _10907 = mix(mix(_10767, _10777, _10879), mix(_10787, _10797, _10879), _10889);\n    float2 _10917 = float2(1.0) / fast::max(_10617 * _10707.zw, float2(9.9999999747524270787835121154785e-07));\n    float2 _10955 = (_10907.xy * 2.0) - float2(1.0);\n    float3 _10975 = (fast::normalize(float3(-((mix(_10817 - _10808, _10835 - _10826, _10850) * _10853) / _10917.x), 1.0, -((mix(_10826 - _10808, _10835 - _10817, _10842) * _10853) / _10917.y))) * sqrt(fast::max(1.0 - dot(_10955, _10955), 0.0))) + float3(_10955.x, 0.0, _10955.y);\n    float3 _11000;\n    if (_10584.w > 0.5)\n    {\n        float3 param_10 = _10890.xyz;\n        float param_11 = 1.0;\n        float3 _11007 = fa_tex_fix(param_10, param_11);\n        _11000 = _11007;\n    }\n    else\n    {\n        _11000 = _10890.xyz;\n    }\n    float3 _11013 = float3(_10868);\n    s.albedo = mix(s.albedo, _11000, _11013);\n    s.normal = fast::normalize(mix(s.normal, fast::normalize(((_10637 * _10975.x) + (_10569.xyz * _10975.y)) + (_10641 * _10975.z)), _11013));\n    s.roughness = mix(s.roughness, _10907.z, _10868);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_decal_tile(thread const float4& rect, thread const float2& uv, thread const float2& atlas, thread const float2& ddx, thread const float2& ddy, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    float2 _2315 = rect.zw - rect.xy;\n    float2 _2319 = _2315 * atlas;\n    float2 _2323 = ddx * _2319;\n    float2 _2327 = ddy * _2319;\n    return fa_decal_tex.sample(fa_env_smp, (rect.xy + (fast::clamp(uv, float2(0.0), float2(1.0)) * _2315)), level(fast::clamp(0.5 * log2(fast::max(fast::max(dot(_2323, _2323), dot(_2327, _2327)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_dc_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_decals(thread const float3& world_pos, thread const float3& geo_normal, thread float3& albedo, thread float3& normal, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, sampler fa_env_smp, texture2d<float> fa_decal_tex)\n{\n    bool _2360 = _912.fa_counts.y < 0.5;\n    bool _2367;\n    if (!_2360)\n    {\n        _2367 = _912.fa_counts.w < 0.5;\n    }\n    else\n    {\n        _2367 = _2360;\n    }\n    if (_2367)\n    {\n        return;\n    }\n    float3 _2373 = dfdx(world_pos);\n    float3 _2376 = dfdy(world_pos);\n    float3 param = world_pos;\n    float4 _2380 = fa_cluster_texel(param, fa_shadow_smp, _912, fa_light_tex);\n    int _2384 = int(_2380.w);\n    if (_2384 < 1)\n    {\n        return;\n    }\n    int _2394 = int(_912.fa_counts.y + 0.5);\n    int param_1 = _2394;\n    float4 _2398 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    float2 _2401 = _2398.yz;\n    int _2405 = int(_2398.w);\n    int param_2 = _2394 + 1;\n    float4 _2410 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _2411 = _2410.x;\n    int _2417 = int(_912.fa_counts.w + 0.5) - 1;\n    int _2421 = int(_2380.z);\n    float3 _2686;\n    for (int k = 0; k < _2384; k++)\n    {\n        int _2434 = _2421 + k;\n        int param_3 = _2405 + (_2434 >> 2);\n        int _2451 = (_2394 + 2) + (int(fa_light_texel(param_3, fa_shadow_smp, fa_light_tex)[_2434 & 3]) * 7);\n        int param_4 = _2451 + 6;\n        float4 _2456 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        if (((int(_2456.w + 0.5) >> _2417) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2451;\n        float4 _2471 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        int param_6 = _2451 + 1;\n        float4 _2476 = fa_light_texel(param_6, fa_shadow_smp, fa_light_tex);\n        int param_7 = _2451 + 2;\n        float4 _2481 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n        float3 _2484 = _2471.xyz;\n        float _2489 = dot(_2484, world_pos) + _2471.w;\n        float3 _2491 = _2476.xyz;\n        float _2496 = dot(_2491, world_pos) + _2476.w;\n        float3 _2498 = _2481.xyz;\n        float _2503 = dot(_2498, world_pos) + _2481.w;\n        bool _2508 = abs(_2489) > 0.5;\n        bool _2516;\n        if (!_2508)\n        {\n            _2516 = abs(_2496) > 0.5;\n        }\n        else\n        {\n            _2516 = _2508;\n        }\n        bool _2524;\n        if (!_2516)\n        {\n            _2524 = abs(_2503) > 0.5;\n        }\n        else\n        {\n            _2524 = _2516;\n        }\n        if (_2524)\n        {\n            continue;\n        }\n        float _2539 = fast::clamp(dot(geo_normal, fast::normalize(_2498)) * _2456.z, 0.0, 1.0);\n        if (_2539 <= 0.0)\n        {\n            continue;\n        }\n        float _2559 = (fast::clamp((0.5 - abs(_2503)) * 10.0, 0.0, 1.0) * _2539) * _2456.x;\n        float2 _2567 = float2(_2489 + 0.5, 0.5 - _2496);\n        float2 _2577 = float2(dot(_2484, _2373), dot(_2491, _2373));\n        float2 _2587 = float2(dot(_2484, _2376), dot(_2491, _2376));\n        int param_8 = _2451 + 5;\n        float4 _2592 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n        int param_9 = _2451 + 3;\n        float4 _2597 = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        int param_10 = _2451 + 4;\n        float4 _2602 = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n        float tex_a = 1.0;\n        float3 col = _2592.xyz;\n        bool _2612 = _2597.z > _2597.x;\n        if (_2612)\n        {\n            float4 param_11 = _2597;\n            float2 param_12 = _2567;\n            float2 param_13 = _2401;\n            float2 param_14 = _2577;\n            float2 param_15 = _2587;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15, fa_env_smp, fa_decal_tex);\n            if ((_2411 > 0.5) && (_2411 < 1.5))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2638 = fa_dc_to_linear(param_16);\n                float4 _12111 = tx;\n                _12111.x = _2638.x;\n                _12111.y = _2638.y;\n                _12111.z = _2638.z;\n                tx = _12111;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, float3(fast::clamp((_2559 * tex_a) * _2592.w, 0.0, 1.0)));\n        if (_2602.z > _2602.x)\n        {\n            float4 param_17 = _2602;\n            float2 param_18 = _2567;\n            float2 param_19 = _2401;\n            float2 param_20 = _2577;\n            float2 param_21 = _2587;\n            float4 _2682 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21, fa_env_smp, fa_decal_tex);\n            if (_2411 > 1.5)\n            {\n                float3 param_22 = _2682.xyz;\n                float3 _2692 = fa_dc_to_srgb(param_22);\n                _2686 = _2692;\n            }\n            else\n            {\n                _2686 = _2682.xyz;\n            }\n            float3 _2701 = (_2686 * 2.0) - float3(1.0);\n            float2 _2706 = _2701.xy * _2456.y;\n            float3 _2728 = (fast::normalize(_2484) * _2706.x) + (fast::normalize(_2491) * _2706.y);\n            float3 _2731 = fast::normalize(normal);\n            normal = fast::normalize(mix(_2731, fast::normalize((_2731 * fast::max(_2701.z, 0.0500000007450580596923828125)) + (_2728 - (_2731 * dot(_2731, _2728)))), float3(fast::clamp(_2559 * (_2612 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_cover_cell(thread const int& ix, thread const int& iz, thread const float& y, thread const int& base, thread const int2& org, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    bool _8629 = ix < org.x;\n    bool _8638;\n    if (!_8629)\n    {\n        _8638 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8638 = _8629;\n    }\n    bool _8646;\n    if (!_8638)\n    {\n        _8646 = iz < org.y;\n    }\n    else\n    {\n        _8646 = _8638;\n    }\n    bool _8655;\n    if (!_8646)\n    {\n        _8655 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8655 = _8646;\n    }\n    if (_8655)\n    {\n        return 0.0;\n    }\n    int _8665 = ((ix & 31) * 32) + (iz & 31);\n    int _8670 = base + (_8665 >> 2);\n    float4 _8681 = fa_light_tex.read(uint2(int2(_8670 & 1023, _8670 >> 10)), 0);\n    int _8684 = _8665 & 3;\n    float _8688;\n    if (_8684 == 0)\n    {\n        _8688 = _8681.x;\n    }\n    else\n    {\n        float _8696;\n        if (_8684 == 1)\n        {\n            _8696 = _8681.y;\n        }\n        else\n        {\n            float _8704;\n            if (_8684 == 2)\n            {\n                _8704 = _8681.z;\n            }\n            else\n            {\n                _8704 = _8681.w;\n            }\n            _8696 = _8704;\n        }\n        _8688 = _8696;\n    }\n    return float(y < (_8688 - 0.0500000007450580596923828125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shelter(thread const float3& geo_n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    if (_912.fa_weather3.x < 0.0)\n    {\n        return 0.0;\n    }\n    float3 _8734 = fa_world_pos + (fast::normalize(geo_n) * 0.300000011920928955078125);\n    float2 _8739 = _8734.xz - float2(0.5);\n    float2 _8742 = floor(_8739);\n    float2 _8746 = _8739 - _8742;\n    int _8750 = int(_8742.x);\n    int _8754 = int(_8742.y);\n    int _8758 = int(_912.fa_weather3.x);\n    int2 _8766 = int2(int(_912.fa_weather3.y), int(_912.fa_weather3.z));\n    int param = _8750;\n    int param_1 = _8754;\n    float _8774 = _8734.y;\n    float param_2 = _8774;\n    int param_3 = _8758;\n    int2 param_4 = _8766;\n    int _8782 = _8750 + 1;\n    int param_5 = _8782;\n    int param_6 = _8754;\n    float param_7 = _8774;\n    int param_8 = _8758;\n    int2 param_9 = _8766;\n    int _8796 = _8754 + 1;\n    int param_10 = _8750;\n    int param_11 = _8796;\n    float param_12 = _8774;\n    int param_13 = _8758;\n    int2 param_14 = _8766;\n    int param_15 = _8782;\n    int param_16 = _8796;\n    float param_17 = _8774;\n    int param_18 = _8758;\n    int2 param_19 = _8766;\n    float _8826 = _8746.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_5, param_6, param_7, param_8, param_9, fa_shadow_smp, fa_light_tex), _8826), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14, fa_shadow_smp, fa_light_tex), fa_cover_cell(param_15, param_16, param_17, param_18, param_19, fa_shadow_smp, fa_light_tex), _8826), _8746.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_weather_origin(constant fa_mesh_fs_params& _912)\n{\n    return _912.fa_weather4.xy;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_hash21(thread const float2& p)\n{\n    float3 _8416 = fract(p.xyx * 0.103100001811981201171875);\n    float3 _8426 = _8416 + float3(dot(_8416, _8416.yzx + float3(33.3300018310546875)));\n    return fract((_8426.x + _8426.y) * _8426.z);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vnoise(thread const float2& p, thread const float& period)\n{\n    float2 _8440 = floor(p);\n    float2 _8443 = fract(p);\n    float2 _8451 = (_8443 * _8443) * (float2(3.0) - (_8443 * 2.0));\n    float2 _8456 = mod(_8440, float2(period));\n    float2 _8463 = mod(_8440 + float2(1.0), float2(period));\n    float2 param = _8456;\n    float2 param_1 = float2(_8463.x, _8456.y);\n    float _8475 = _8451.x;\n    float2 param_2 = float2(_8456.x, _8463.y);\n    float2 param_3 = _8463;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8475), mix(fa_hash21(param_2), fa_hash21(param_3), _8475), _8451.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_ripples(thread const float2& xz, thread const float& rain, thread const float& footprint, constant fa_mesh_fs_params& _912)\n{\n    float _8518 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8518 <= 0.0)\n    {\n        return float2(0.0);\n    }\n    float2 _8526 = xz * 3.0;\n    float2 _8532 = mod(floor(_8526), float2(3840.0));\n    float2 param = _8532 + float2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return float2(0.0);\n    }\n    float2 _8550 = fract(_8526) - float2(0.5);\n    float2 param_1 = _8532 + float2(3.0);\n    float2 param_2 = _8532 + float2(29.0);\n    float2 _8568 = _8550 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - float2(0.5)) * 0.300000011920928955078125);\n    float2 param_3 = _8532 + float2(17.0);\n    float _8580 = fract((_912.fa_time.x * 0.75) + fa_hash21(param_3));\n    float _8583 = length(_8568);\n    float _8588 = _8583 - (_8580 * 0.3499999940395355224609375);\n    return (_8568 / float2(fast::max(_8583, 9.9999997473787516355514526367188e-05))) * ((sin(_8588 * 70.0) * (((1.0 - _8580) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8588)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - fast::max(abs(_8550.x), abs(_8550.y))))) * _8518);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_apply_weather(thread Surface& s, thread const float3& geo_n, thread float& fa_footprint, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float3& fa_world_pos)\n{\n    float _8842 = fast::clamp(_912.fa_weather.x, 0.0, 1.0);\n    float wet = _8842;\n    float _8846 = fast::clamp(_912.fa_weather.y, 0.0, 1.0);\n    float snow = _8846;\n    float _8850 = fast::clamp(_912.fa_weather.w, 0.0, 1.0);\n    float pud = _8850;\n    if (((_8842 <= 0.0) && (_8846 <= 0.0)) && (_8850 <= 0.0))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8868 = 1.0 - fa_shelter(param, fa_shadow_smp, _912, fa_light_tex, fa_world_pos);\n    float _8870 = wet;\n    float _8871 = _8870 * _8868;\n    wet = _8871;\n    float _8873 = snow;\n    float _8874 = _8873 * _8868;\n    snow = _8874;\n    float _8876 = pud;\n    float _8877 = _8876 * _8868;\n    pud = _8877;\n    if (((_8871 <= 0.0) && (_8874 <= 0.0)) && (_8877 <= 0.0))\n    {\n        return;\n    }\n    float3 _8892 = s.normal;\n    float _8896 = snow * smoothstep(0.3499999940395355224609375, 0.75, fast::normalize(_8892).y);\n    float _8899 = s.metallic;\n    float _8901 = 1.0 - fast::clamp(_8899, 0.0, 1.0);\n    float _8905 = 1.0 - _8896;\n    float _8906 = wet * _8905;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8906) * _8901));\n    s.roughness = mix(s.roughness, fast::min(s.roughness, 0.25), _8906);\n    float _8929 = (0.300000011920928955078125 * _8906) * _8901;\n    if (_8929 > s.clearcoat)\n    {\n        s.clearcoat = _8929;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8942;\n    if (pud > 0.0)\n    {\n        _8942 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8942 = 0.0;\n    }\n    if (_8942 > 0.0)\n    {\n        float2 _8960 = fa_world_pos.xz + fa_weather_origin(_912);\n        float2 param_1 = _8960 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        float2 param_3 = (_8960 * 1.2999999523162841796875) + float2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8993 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8942) * _8905;\n        if (_8993 > 0.0)\n        {\n            float3 n = mix(s.normal, float3(0.0, 1.0, 0.0), float3(_8993));\n            float _9008 = fast::clamp(_912.fa_weather2.x, 0.0, 1.0);\n            if (_9008 > 0.0)\n            {\n                float2 param_5 = _8960;\n                float param_6 = _9008;\n                float param_7 = fa_footprint;\n                float2 _9020 = fa_ripples(param_5, param_6, param_7, _912);\n                n += (float3(_9020.x, 0.0, _9020.y) * _8993);\n            }\n            s.normal = fast::normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8993));\n            s.metallic *= (1.0 - _8993);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8993);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8993);\n            s.clearcoat = fast::max(s.clearcoat, _8993);\n        }\n    }\n    s.albedo = mix(s.albedo, float3((_912.fa_retro.z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), float3(_8896 * 0.949999988079071044921875));\n    s.metallic *= _8905;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8896);\n    s.clearcoat *= _8905;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_pv_find(thread const int& base, thread const float3& rel, thread const float3& dims, thread const int& rootLevel, sampler fa_shadow_smp, texture2d<float> fa_light_tex)\n{\n    float _9109 = float(3 << rootLevel);\n    float span = _9109;\n    float3 _9115 = floor(rel / float3(_9109));\n    bool _9118 = any(_9115 < float3(0.0));\n    bool _9126;\n    if (!_9118)\n    {\n        _9126 = any(_9115 >= dims);\n    }\n    else\n    {\n        _9126 = _9118;\n    }\n    if (_9126)\n    {\n        return 0;\n    }\n    int _9146 = int((_9115.x + (dims.x * (_9115.y + (dims.y * _9115.z)))) + 0.5);\n    int param = base + (_9146 / 4);\n    int code = int(fa_light_texel(param, fa_shadow_smp, fa_light_tex)[_9146 & 3]);\n    float3 org = _9115 * span;\n    int _9164 = rootLevel + 2;\n    for (int k = 0; (k < _9164) && (code > 0); k++)\n    {\n        float _9177 = span;\n        float _9178 = _9177 * 0.5;\n        span = _9178;\n        float3 _9180 = org;\n        float3 _9185 = step(_9180 + float3(_9178), rel);\n        org = _9180 + (_9185 * _9178);\n        int _9203 = int(((_9185.x + (2.0 * _9185.y)) + (4.0 * _9185.z)) + 0.5);\n        int param_1 = (base + code) + (_9203 / 4);\n        code = int(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex)[_9203 & 3]);\n    }\n    int _9220;\n    if (code < 0)\n    {\n        _9220 = -code;\n    }\n    else\n    {\n        _9220 = 0;\n    }\n    return _9220;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_atlas_size(sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return float2(int2(fa_probe_atlas.get_width(), fa_probe_atlas.get_height()));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_gi_fetch(thread const float2& texel, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    return fa_probe_atlas.sample(fa_env_smp, (texel / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_oct_encode(thread const float3& d)\n{\n    float3 _5988 = d / float3(fast::max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5991 = _5988.x;\n    float _5993 = _5988.z;\n    float2 e = float2(_5991, _5993);\n    if (_5988.y < 0.0)\n    {\n        e = float2((1.0 - abs(_5993)) * ((_5991 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5991)) * ((_5993 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pv_volume(thread const int& region, thread const int& vol, thread const float3& n, thread const float3& v, thread float& spacing, thread float3& info, sampler fa_shadow_smp, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    spacing = 0.0;\n    info = float3(0.0);\n    int param = region + (5 * vol);\n    float4 _9235 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9243 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9251 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _9255 = fast::max(_9235.w, 9.9999997473787516355514526367188e-05);\n    float3 _9263 = (fa_world_pos - _9235.xyz) / float3(_9255);\n    int _9270 = region + int(_9251.x + 0.5);\n    int param_3 = _9270;\n    float3 param_4 = _9263;\n    float3 param_5 = _9243.xyz;\n    int param_6 = int(_9243.w + 0.5);\n    int _9284 = fa_pv_find(param_3, param_4, param_5, param_6, fa_shadow_smp, fa_light_tex);\n    if (_9284 == 0)\n    {\n        return float4(0.0);\n    }\n    float3 _9299 = _9263 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9303 = _9270 + _9284;\n    int param_7 = _9303;\n    float4 _9305 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex);\n    bool _9309 = _9305.x < 0.0;\n    int _9312;\n    if (_9309)\n    {\n        _9312 = min(int(_9305.y + 0.5), 8);\n    }\n    else\n    {\n        _9312 = 1;\n    }\n    float _9326 = 0.3257350027561187744140625 * n.y;\n    float _9330 = 0.3257350027561187744140625 * n.z;\n    float _9334 = 0.3257350027561187744140625 * n.x;\n    float _9341 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9348 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9357 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9364 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9377 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = float3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _9387 = 8 + int(_9251.w);\n    int _9399;\n    float _9556;\n    float _9569;\n    float _9583;\n    for (int i = 0; i < _9312; i++)\n    {\n        if (_9309)\n        {\n            int param_8 = (_9303 + 1) + (i / 4);\n            _9399 = int(fa_light_texel(param_8, fa_shadow_smp, fa_light_tex)[i & 3]);\n        }\n        else\n        {\n            _9399 = _9284;\n        }\n        float4 brick = _9305;\n        if (_9309)\n        {\n            int param_9 = _9270 + _9399;\n            brick = fa_light_texel(param_9, fa_shadow_smp, fa_light_tex);\n        }\n        int _9432 = int(brick.x + 0.5);\n        int _9435 = _9432 & 15;\n        float _9439 = float(1 << _9435);\n        bool _9442 = !_9309;\n        bool _9448;\n        if (_9442)\n        {\n            _9448 = (_9432 & 16) != 0;\n        }\n        else\n        {\n            _9448 = _9442;\n        }\n        bool _9452 = (_9432 & 32) != 0;\n        float3 spot = _9263;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9309)\n        {\n            float3 _9461 = spot;\n            float3 _9470 = fast::clamp(_9461, brick.yzw, brick.yzw + float3(3.0 * _9439));\n            float _9477 = 1.0 - (length(_9461 - _9470) / _9439);\n            within = _9477;\n            spot = _9470;\n            if (!(_9477 > 0.0))\n            {\n                continue;\n            }\n            float _9487 = 1.0 - within;\n            pull = within / fast::max(_9487 * _9487, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9255 * _9439;\n            info.x = float(_9435);\n        }\n        reach = fast::max(reach, within);\n        pulls += pull;\n        float3 _9514 = (spot - brick.yzw) / float3(_9439);\n        float3 _9517 = floor(_9514);\n        float3 _9519 = fast::clamp(_9517, float3(0.0), float3(2.0));\n        float3 _9524 = fast::clamp(_9514 - _9519, float3(0.0), float3(1.0));\n        float3 here = float3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        float4 blocks = float4(-1.0);\n        for (int k = 0; k < _9387; k++)\n        {\n            float _9542 = float(k & 1);\n            float _9546 = float((k >> 1) & 1);\n            float _9550 = float((k >> 2) & 1);\n            if (_9542 > 0.5)\n            {\n                _9556 = _9524.x;\n            }\n            else\n            {\n                _9556 = 1.0 - _9524.x;\n            }\n            if (_9546 > 0.5)\n            {\n                _9569 = _9524.y;\n            }\n            else\n            {\n                _9569 = 1.0 - _9524.y;\n            }\n            if (_9550 > 0.5)\n            {\n                _9583 = _9524.z;\n            }\n            else\n            {\n                _9583 = 1.0 - _9524.z;\n            }\n            float w = (_9556 * _9569) * _9583;\n            float3 _9597 = _9519 + float3(_9542, _9546, _9550);\n            int _9610 = int(((_9597.x + (4.0 * _9597.y)) + (16.0 * _9597.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9270 + _9399) + 1) + (_9610 / 4);\n                blocks = fa_light_texel(param_10, fa_shadow_smp, fa_light_tex);\n            }\n            int _9630 = int(blocks[_9610 & 3]);\n            if (_9630 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_9630 < 0))\n            {\n                continue;\n            }\n            float2 _9658 = float2(float(_9630 % 102) * 10.0, 1024.0 + (float(_9630 / 102) * 11.0));\n            float3 moved = float3(0.0);\n            if (!_9452)\n            {\n                float2 param_11 = _9658 + float2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11, fa_env_smp, fa_probe_atlas).xyz;\n            }\n            float3 _9684 = ((_9299 - (brick.yzw + (_9597 * _9439))) * _9255) - moved;\n            float _9687 = length(_9684);\n            if (_9687 > 9.9999997473787516355514526367188e-05)\n            {\n                float3 _9696 = _9684 / float3(_9687);\n                float _9703 = fast::max(9.9999997473787516355514526367188e-05, (1.0 - dot(_9696, n)) * 0.5);\n                w *= (_9703 * _9703);\n                if (!_9448)\n                {\n                    float3 param_12 = _9696;\n                    float2 param_13 = (_9658 + float2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + float2(0.5)) * 8.0);\n                    float4 _9725 = fa_gi_fetch(param_13, fa_env_smp, fa_probe_atlas);\n                    float _9732 = fast::min(_9687 / _9251.y, 1.0);\n                    float _9735 = _9725.x;\n                    if (_9732 > _9735)\n                    {\n                        float _9748 = fast::max(_9725.y - (_9735 * _9735), 0.0);\n                        float _9753 = _9732 - _9735;\n                        float _9762 = _9748 / fast::max(_9748 + (_9753 * _9753), 9.9999999600419720025001879548654e-13);\n                        w *= ((_9762 * _9762) * _9762);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            float2 param_14 = _9658 + float2(0.5, 10.5);\n            float4 _9783 = fa_gi_fetch(param_14, fa_env_smp, fa_probe_atlas);\n            float2 param_15 = _9658 + float2(1.5, 10.5);\n            float4 _9789 = fa_gi_fetch(param_15, fa_env_smp, fa_probe_atlas);\n            float2 param_16 = _9658 + float2(2.5, 10.5);\n            float4 _9795 = fa_gi_fetch(param_16, fa_env_smp, fa_probe_atlas);\n            float2 param_17 = _9658 + float2(3.5, 10.5);\n            float4 _9801 = fa_gi_fetch(param_17, fa_env_smp, fa_probe_atlas);\n            float2 param_18 = _9658 + float2(4.5, 10.5);\n            float4 _9807 = fa_gi_fetch(param_18, fa_env_smp, fa_probe_atlas);\n            float2 param_19 = _9658 + float2(5.5, 10.5);\n            float4 _9814 = fa_gi_fetch(param_19, fa_env_smp, fa_probe_atlas);\n            float2 param_20 = _9658 + float2(6.5, 10.5);\n            here += ((((((((((_9783.xyz * 0.2820948064327239990234375) + (float3(_9783.w, _9789.xy) * _9326)) + (float3(_9789.zw, _9795.x) * _9330)) + (_9795.yzw * _9334)) + (_9801.xyz * _9341)) + (float3(_9801.w, _9807.xy) * _9348)) + (float3(_9807.zw, _9814.x) * _9357)) + (_9814.yzw * _9364)) + (fa_gi_fetch(param_20, fa_env_smp, fa_probe_atlas).xyz * _9377)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _9907 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_9907 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_9907 / total));\n        weights += _9907;\n        if (_9442 || (_9907 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9517, float3(1.0)), 2.0);\n        }\n        if (_9309 && (_9907 > strongest))\n        {\n            strongest = _9907;\n            spacing = _9255 * _9439;\n            info.x = float(_9435);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return float4(0.0);\n    }\n    return float4(fast::max(acc / float3(weights), float3(0.0)) * _9251.z, reach * (weights / pulls));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_sift(thread float4& slot, thread float& slotSpacing, thread float4& one, thread float& spacing, thread bool& moving)\n{\n    bool _9981 = !moving;\n    bool _9988;\n    if (_9981)\n    {\n        _9988 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9988 = _9981;\n    }\n    if (_9988)\n    {\n        return;\n    }\n    float4 _9993 = slot;\n    float _9995 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9993;\n    spacing = _9995;\n    moving = true;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_over(thread const float4& layer, thread float3& acc, thread float& left)\n{\n    float _10004 = left * layer.w;\n    bool _10007 = !(left > 0.001000000047497451305389404296875);\n    bool _10014;\n    if (!_10007)\n    {\n        _10014 = !(_10004 > 0.0);\n    }\n    else\n    {\n        _10014 = _10007;\n    }\n    if (_10014)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10004);\n    left -= _10004;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_pv_apply(thread const float3& n, thread const float3& v, thread float3& fa_pv_light, thread float& fa_pv_cover, thread float3& fa_pv_info, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, sampler fa_env_smp, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas)\n{\n    int _10032 = int(_912.fa_pv.x + 0.5);\n    int _10037 = int(_912.fa_pv.y + 0.5);\n    float4 f0 = float4(0.0);\n    float4 f1 = float4(0.0);\n    float4 f2 = float4(0.0);\n    float4 f3 = float4(0.0);\n    float4 f4 = float4(0.0);\n    float4 f5 = float4(0.0);\n    float4 f6 = float4(0.0);\n    float4 f7 = float4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10037) && (i < 8); i++)\n    {\n        int param = _10032;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10080 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5, fa_shadow_smp, fa_light_tex, fa_env_smp, fa_world_pos, fa_probe_atlas);\n        float spacing = param_4;\n        float4 one = _10080;\n        if (!(_10080.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10037 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = float3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_param_color(thread const float3& c, constant fa_mesh_fs_params& _912)\n{\n    float3 _886 = fast::max(c, float3(0.0));\n    return select(c, mix(powr((_886 + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), _886 * float3(0.077399380505084991455078125), step(_886, float3(0.040449999272823333740234375))), bool3(_912.fa_retro.z > 0.5));\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_count(thread int& fa_cl_ndir, thread int& fa_cl_local)\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_no_light()\n{\n    return LightSample{ float3(0.0, 1.0, 0.0), float3(0.0), 0.0, 1.0, 0.0, 0 };\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cluster_index(thread const int& slot, thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex)\n{\n    int param = (int(_912.fa_cl_info.x) + int(_912.fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    return int(t[(slot + n) & 3]);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cl_light(thread const int& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread int& fa_cl_ndir, thread int& fa_cl_slot)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1, fa_shadow_smp, _912, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_light_base(thread const int& li, constant fa_mesh_fs_params& _912)\n{\n    return li * ((_912.fa_ambient.w > 4.5) ? 8 : 4);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_baked_keep(thread const int& li, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float3& fa_lm)\n{\n    float _6508;\n    if (fa_lm.z > 0.5)\n    {\n        _6508 = 0.0;\n    }\n    else\n    {\n        _6508 = (1.0 - fast::clamp(_912.fa_probe_sh[0].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _6524 = _912.fa_gi_px.y > 0.5;\n    if ((_6508 >= 1.0) && (!_6524))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param, _912) + 3;\n    float4 _6539 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    bool _6554;\n    if (_6524)\n    {\n        _6554 = (int(_6539.y + 0.5) & (int(_912.fa_gi_px.y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _6554 = _6524;\n    }\n    if (_6554)\n    {\n        return 0.0;\n    }\n    bool _6559 = _6508 < 1.0;\n    bool _6565;\n    if (_6559)\n    {\n        _6565 = _6539.w > 0.5;\n    }\n    else\n    {\n        _6565 = _6559;\n    }\n    return _6565 ? _6508 : 1.0;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_area_point(thread const float3& c, thread const float3& axis, thread const float3& ru, thread const float3& uu, thread const float& hx, thread const float& hy, thread const float& shape, thread const float3& p, thread const float3& r)\n{\n    bool _1285 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        float3 _1298 = (c - (ru * hx)) - p;\n        float3 _1304 = ru * (2.0 * hx);\n        float _1310 = fast::max(dot(_1304, _1304), 9.9999999392252902907785028219223e-09);\n        float _1314 = dot(_1298, _1304);\n        float t = fast::clamp((-_1314) / _1310, 0.0, 1.0);\n        if (_1285)\n        {\n            float _1329 = dot(r, _1304);\n            float _1335 = _1310 - (_1329 * _1329);\n            if (abs(_1335) > (9.9999997473787516355514526367188e-06 * _1310))\n            {\n                t = fast::clamp(((dot(r, _1298) * _1329) - _1314) / _1335, 0.0, 1.0);\n            }\n        }\n        return (p + _1298) + (_1304 * t);\n    }\n    float3 q = p;\n    float _1367 = dot(r, axis);\n    bool _1374;\n    if (_1285)\n    {\n        _1374 = abs(_1367) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1374 = _1285;\n    }\n    if (_1374)\n    {\n        float _1384 = dot(c - p, axis) / _1367;\n        if (_1384 > 0.0)\n        {\n            q = p + (r * _1384);\n        }\n    }\n    float3 _1397 = q - c;\n    float2 xy = float2(dot(_1397, ru), dot(_1397, uu));\n    if (shape > 0.5)\n    {\n        float _1412 = length(xy);\n        if (_1412 > hx)\n        {\n            xy *= (hx / _1412);\n        }\n    }\n    else\n    {\n        xy = fast::clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_atlas_fetch(thread const float2& texel, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    return fa_light_atlas.sample(fa_env_smp, (texel / float2(int2(fa_light_atlas.get_width(), fa_light_atlas.get_height()))), level(0.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cookie_sample(thread const float2& tile_origin, thread const float2& uv, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 param = (tile_origin + float2(1.0)) + (fast::clamp(uv, float2(0.0), float2(1.0)) * 254.0);\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).xyz;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_ies_sample(thread const float2& tile_origin, thread const float3& d, thread const float3& axis, thread const float3& right, thread const float3& up, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float _1205 = dot(d, right);\n    float _1209 = dot(d, up);\n    float _1220;\n    if (((_1205 * _1205) + (_1209 * _1209)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1220 = precise::atan2(_1209, _1205) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1220 = 0.0;\n    }\n    float2 param = tile_origin + float2(1.0 + ((_1220 - floor(_1220)) * 64.0), 1.0 + (acos(fast::clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param, fa_light_atlas, fa_env_smp).x;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_cube_face(thread const float3& d)\n{\n    float3 _927 = abs(d);\n    float _929 = _927.x;\n    float _931 = _927.y;\n    bool _932 = _929 >= _931;\n    bool _940;\n    if (_932)\n    {\n        _940 = _929 >= _927.z;\n    }\n    else\n    {\n        _940 = _932;\n    }\n    int _941;\n    if (_940)\n    {\n        _941 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _954;\n        if (_931 >= _927.z)\n        {\n            _954 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _954 = (d.z > 0.0) ? 4 : 5;\n        }\n        _941 = _954;\n    }\n    return _941;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_cube_face_basis(thread const int& f, thread float3& fwd, thread float3& up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0, 0.0, 0.0);\n        up = float3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0, 0.0, 0.0);\n            up = float3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0, 1.0, 0.0);\n                up = float3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0, -1.0, 0.0);\n                    up = float3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0, 0.0, 1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0, 0.0, -1.0);\n                        up = float3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_cloud_shadow(thread const float4& e, thread const float2& centre, thread const float3& p, thread const float3& l, texture2d<float> fa_light_atlas, sampler fa_env_smp)\n{\n    float2 _1131 = ((p.xz - ((l.xz / float2(fast::max(l.y, 0.07999999821186065673828125))) * p.y)) * float2(e.w, -e.w)) + float2(0.5);\n    float2 _1144 = abs(_1131 - ((centre * float2(e.w, -e.w)) + float2(0.5)));\n    float _1150 = floor(e.z * 0.000244140625);\n    float2 param = float2(e.z - (_1150 * 4096.0), _1150);\n    float2 param_1 = fract(_1131);\n    return mix(mix(fa_cookie_sample(param, param_1, fa_light_atlas, fa_env_smp), float3(e.x), float3(fast::clamp((fast::max(_1144.x, _1144.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), float3(1.0), float3(fast::clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_sample_n(thread const int& li, thread const float3& world_pos, thread const float3& n, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord)\n{\n    int param = li;\n    int _1450 = fa_light_base(param, _912);\n    bool _1454 = _912.fa_ambient.w > 4.5;\n    int param_1 = _1450;\n    float4 _1458 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _1450 + 1;\n    float4 _1463 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float _1466 = _1463.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = float3(1.0);\n    bool _1476 = _1454 && (_1466 > 2.5);\n    fa_light_is_area = _1476;\n    bool _1478 = _1466 < 0.5;\n    float3 l;\n    if (_1478)\n    {\n        l = fast::normalize(_1458.xyz);\n        if (_1454)\n        {\n            int param_3 = _1450 + 6;\n            float4 _1492 = fa_light_texel(param_3, fa_shadow_smp, fa_light_tex);\n            float _1494 = _1492.z;\n            if (_1494 > 0.5)\n            {\n                int param_4 = _1450 + 4;\n                float4 _1502 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n                int param_5 = _1450 + 5;\n                float4 _1507 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n                bool _1528 = _1494 < 1.5;\n                bool _1535;\n                if (!_1528)\n                {\n                    _1535 = _1494 > 2.5;\n                }\n                else\n                {\n                    _1535 = _1528;\n                }\n                if (_1535)\n                {\n                    float2 param_6 = _1492.xy;\n                    float2 param_7 = fract(float2(dot(world_pos, _1502.xyz) * _1502.w, (-dot(world_pos, _1507.xyz)) * _1507.w) + float2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7, fa_light_atlas, fa_env_smp);\n                }\n                if (_1494 > 1.5)\n                {\n                    int param_8 = _1450 + 7;\n                    int param_9 = _1450 + 2;\n                    float4 param_10 = fa_light_texel(param_8, fa_shadow_smp, fa_light_tex);\n                    float2 param_11 = float2(_1492.w, fa_light_texel(param_9, fa_shadow_smp, fa_light_tex).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13, fa_light_atlas, fa_env_smp);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1575 = _1458.xyz;\n        float3 _1577 = _1575 - world_pos;\n        float3 to_light = _1577;\n        float _1580 = length(_1577);\n        float reach = _1580;\n        bool front = true;\n        if (_1476)\n        {\n            int param_14 = _1450 + 7;\n            reach = fast::max(_1580 - fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).w, 0.0);\n            int param_15 = _1450 + 4;\n            float4 _1603 = fa_light_texel(param_15, fa_shadow_smp, fa_light_tex);\n            int param_16 = _1450 + 5;\n            float4 _1608 = fa_light_texel(param_16, fa_shadow_smp, fa_light_tex);\n            int param_17 = _1450 + 6;\n            float4 _1613 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n            float _1614 = _1613.w;\n            int param_18 = _1450 + 2;\n            float3 _1621 = fast::normalize(fa_light_texel(param_18, fa_shadow_smp, fa_light_tex).xyz);\n            bool _1623 = _1614 > 1.5;\n            bool _1631;\n            if (!_1623)\n            {\n                _1631 = dot(_1621, to_light) < 0.0;\n            }\n            else\n            {\n                _1631 = _1623;\n            }\n            front = _1631;\n            float3 r = float3(0.0);\n            bool _1637 = _912.fa_stereo_px.x > 0.0;\n            bool _1648;\n            if (_1637)\n            {\n                _1648 = gl_FragCoord.x >= _912.fa_stereo_px.x;\n            }\n            else\n            {\n                _1648 = _1637;\n            }\n            float4 _1649;\n            if (_1648)\n            {\n                _1649 = _912.fa_camera_pos_r;\n            }\n            else\n            {\n                _1649 = _912.fa_camera_pos;\n            }\n            float3 _1662 = _1649.xyz - world_pos;\n            bool _1666 = dot(n, n) > 0.5;\n            bool _1674;\n            if (_1666)\n            {\n                _1674 = dot(_1662, _1662) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1674 = _1666;\n            }\n            if (_1674)\n            {\n                r = reflect(-fast::normalize(_1662), fast::normalize(n));\n            }\n            float3 param_19 = _1575;\n            float3 param_20 = _1621;\n            float3 param_21 = _1603.xyz;\n            float3 param_22 = _1608.xyz;\n            float param_23 = _1603.w;\n            float param_24 = _1608.w;\n            float param_25 = _1614;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1710 = length(to_light);\n        dist = _1710;\n        l = to_light / float3(fast::max(_1710, 9.9999997473787516355514526367188e-05));\n        float _1724 = reach / fast::max(_1458.w, 0.001000000047497451305389404296875);\n        float _1730 = fast::clamp(1.0 - (_1724 * _1724), 0.0, 1.0);\n        float _1732;\n        if (front)\n        {\n            _1732 = _1730 * _1730;\n        }\n        else\n        {\n            _1732 = 0.0;\n        }\n        atten = _1732;\n        bool _1743 = _1466 < 2.5;\n        if ((_1466 > 1.5) && _1743)\n        {\n            int param_28 = _1450 + 2;\n            float4 _1751 = fa_light_texel(param_28, fa_shadow_smp, fa_light_tex);\n            float _1761 = _1751.w;\n            int param_29 = _1450 + 3;\n            float4 _1766 = fa_light_texel(param_29, fa_shadow_smp, fa_light_tex);\n            float _1767 = _1766.x;\n            float cos_inner = _1767;\n            if (_1767 > 1.5)\n            {\n                cos_inner = mix(_1761, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1761, cos_inner, dot(-l, fast::normalize(_1751.xyz)));\n        }\n        if (_1454 && (_1466 < 1.5))\n        {\n            int param_30 = _1450 + 6;\n            float4 _1791 = fa_light_texel(param_30, fa_shadow_smp, fa_light_tex);\n            if (_1791.z > 0.5)\n            {\n                float3 _1799 = -to_light;\n                int param_31 = _1450 + 4;\n                int param_32 = _1450 + 5;\n                float3 _1813 = fa_light_texel(param_31, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1817 = fa_light_texel(param_32, fa_shadow_smp, fa_light_tex).xyz;\n                float3 _1826 = float3(dot(_1799, _1813), dot(_1799, _1817), dot(_1799, cross(_1813, _1817)));\n                float3 param_33 = _1826;\n                int _1830 = fa_cube_face(param_33);\n                int param_34 = _1830;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _1857 = float2(dot(_1826, cross(param_35, param_36)), dot(_1826, param_36)) / float2(fast::max(dot(_1826, param_35), 9.9999997473787516355514526367188e-05));\n                int _1861 = _1830 / 3;\n                float2 param_37 = _1791.xy + (float2(float(_1830 - (_1861 * 3)), float(_1861)) * 256.0);\n                float2 param_38 = float2(0.5 + (0.5 * _1857.x), 0.5 - (0.5 * _1857.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38, fa_light_atlas, fa_env_smp);\n            }\n            int param_39 = _1450 + 7;\n            float4 _1891 = fa_light_texel(param_39, fa_shadow_smp, fa_light_tex);\n            if (_1891.z > 0.5)\n            {\n                int param_40 = _1450 + 2;\n                int param_41 = _1450 + 4;\n                int param_42 = _1450 + 5;\n                float2 param_43 = _1891.xy;\n                float3 param_44 = -l;\n                float3 param_45 = fast::normalize(fa_light_texel(param_40, fa_shadow_smp, fa_light_tex).xyz);\n                float3 param_46 = fa_light_texel(param_41, fa_shadow_smp, fa_light_tex).xyz;\n                float3 param_47 = fa_light_texel(param_42, fa_shadow_smp, fa_light_tex).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47, fa_light_atlas, fa_env_smp);\n            }\n        }\n        else\n        {\n            if (_1454 && _1743)\n            {\n                int param_48 = _1450 + 6;\n                float4 _1938 = fa_light_texel(param_48, fa_shadow_smp, fa_light_tex);\n                int param_49 = _1450 + 7;\n                float4 _1943 = fa_light_texel(param_49, fa_shadow_smp, fa_light_tex);\n                bool _1946 = _1938.z > 0.5;\n                bool _1953;\n                if (!_1946)\n                {\n                    _1953 = _1943.z > 0.5;\n                }\n                else\n                {\n                    _1953 = _1946;\n                }\n                if (_1953)\n                {\n                    int param_50 = _1450 + 2;\n                    float4 _1960 = fa_light_texel(param_50, fa_shadow_smp, fa_light_tex);\n                    float3 _1964 = fast::normalize(_1960.xyz);\n                    int param_51 = _1450 + 4;\n                    float4 _1969 = fa_light_texel(param_51, fa_shadow_smp, fa_light_tex);\n                    int param_52 = _1450 + 5;\n                    float4 _1974 = fa_light_texel(param_52, fa_shadow_smp, fa_light_tex);\n                    if (_1946)\n                    {\n                        float3 _1982 = -to_light;\n                        float _1989 = _1960.w;\n                        float _2005 = 0.5 / fast::max(dot(_1982, _1964) * (sqrt(fast::max(1.0 - (_1989 * _1989), 0.0)) / fast::max(_1989, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        float2 param_53 = _1938.xy;\n                        float2 param_54 = float2(0.5 + (dot(_1982, _1969.xyz) * _2005), 0.5 - (dot(_1982, _1974.xyz) * _2005));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54, fa_light_atlas, fa_env_smp);\n                    }\n                    if (_1943.z > 0.5)\n                    {\n                        float2 param_55 = _1943.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _1964;\n                        float3 param_58 = _1969.xyz;\n                        float3 param_59 = _1974.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59, fa_light_atlas, fa_env_smp);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11939 = _1463.xyz * atten;\n    if (_1454)\n    {\n        _11939 *= fa_light_tint;\n    }\n    int _2074;\n    if (_1478)\n    {\n        _2074 = 0;\n    }\n    else\n    {\n        _2074 = ((_1466 > 1.5) && (_1466 < 2.5)) ? 2 : 1;\n    }\n    return LightSample{ l, _11939, atten, 1.0, dist, _2074 };\n}\n\nstatic inline __attribute__((always_inline))\nLightSample fa_light_unshadowed(thread const int& n, thread const SurfaceInput& i, thread float& fa_pv_cover, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6635 = n < 0;\n    bool _6642;\n    if (!_6635)\n    {\n        _6642 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6642 = _6635;\n    }\n    if (_6642)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _6650 = fa_cl_light(param, fa_shadow_smp, _912, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n    int param_1 = _6650;\n    float _6654 = fa_baked_keep(param_1, fa_pv_cover, fa_shadow_smp, _912, fa_light_tex, fa_lm);\n    if (_6654 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _6650;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _6670 = fa_light_sample_n(param_2, param_3, param_4, fa_shadow_smp, _912, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord);\n    return LightSample{ _6670.direction, _6670.color * _6654, _6670.attenuation * _6654, _6670.shadow, _6670._distance, _6670.type };\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_rt_local_tap(thread const int2& p, thread const int2& size, thread const float& d, thread const float& tol, thread const float& div, thread float& best, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int2 _5458 = clamp(p, int2(0), size - int2(1));\n    float4 _5465 = fa_screen_tex.read(uint2(_5458), 0);\n    bool _5468 = _5465.w > 0.5;\n    bool _5478;\n    if (_5468)\n    {\n        _5478 = abs(d - _5465.x) <= tol;\n    }\n    else\n    {\n        _5478 = _5468;\n    }\n    if (_5478)\n    {\n        best = fast::min(best, mod(floor(_5465.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5458;\n    }\n    return best;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_rt_unpack(thread const float& v)\n{\n    return float3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_vsm_face_coords(thread const int& face, thread const float3& v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_light_lookup(thread const int& want, thread const float4& face, thread const float3& q, thread const float3& dq, thread const float4& biases, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2822)\n{\n    uv = float2(0.0);\n    rect = float4(0.0);\n    z = float4(0.0);\n    int _3656 = int(face.y + 0.5);\n    int _3667 = 32 >> _3656;\n    int _3670 = 32 >> ((want < _3656) ? _3656 : want);\n    int n = _3670;\n    float2 _3682 = (q.xy / float2((2.0 * face.z) * q.z)) + float2(0.5);\n    int2 _3694 = int2(fast::clamp(floor(_3682 * float(_3670)), float2(0.0), float2(float(_3670 - 1))));\n    int2 page = _3694;\n    int _3712 = (((((_3667 * _3667) - (_3670 * _3670)) * 4) / 3) + (_3694.y * _3670)) + _3694.x;\n    int param = int(face.x + 0.5) + (_3712 >> 2);\n    float4 _3722 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    int _3725 = _3712 & 3;\n    float _3729;\n    if (_3725 == 0)\n    {\n        _3729 = _3722.x;\n    }\n    else\n    {\n        float _3737;\n        if (_3725 == 1)\n        {\n            _3737 = _3722.y;\n        }\n        else\n        {\n            float _3745;\n            if (_3725 == 2)\n            {\n                _3745 = _3722.z;\n            }\n            else\n            {\n                _3745 = _3722.w;\n            }\n            _3737 = _3745;\n        }\n        _3729 = _3737;\n    }\n    if (_3729 < 0.5)\n    {\n        return -1;\n    }\n    int _3764 = int(_3729 + 0.5);\n    int _3768 = (_3764 >> 14) & 15;\n    int _3770 = 32 >> _3768;\n    n = _3770;\n    float _3773 = float(_3770);\n    page = int2(fast::clamp(floor(_3682 * _3773), float2(0.0), float2(float(_3770 - 1))));\n    int _3785 = (_3764 & 16383) - 1;\n    int _3790 = int(_2822.fa_vsm_az.w + 0.5);\n    float _3801 = ((2.0 * face.z) * q.z) / (_3773 * 128.0);\n    float _3806;\n    if (biases.y > 0.0)\n    {\n        _3806 = biases.y;\n    }\n    else\n    {\n        _3806 = 1.5 * _3801;\n    }\n    float3 _3820 = q + (dq * _3806);\n    float _3828 = _3820.z;\n    int _3848 = _3785 / _3790;\n    float2 _3858 = float2(float(_3785 - (_3848 * _3790)), float(_3848)) * 136.0;\n    uv = ((_3858 + float2(4.0)) + fast::clamp(((((_3820.xy / float2((2.0 * face.z) * fast::max(_3828, 9.9999997473787516355514526367188e-05))) + float2(0.5)) * float(n)) - float2(page)) * 128.0, float2(-4.0), float2(132.0))) / _2822.fa_vsm_atlas.xy;\n    rect = float4((_3858 + float2(0.5)) / _2822.fa_vsm_atlas.xy, (_3858 + float2(135.5)) / _2822.fa_vsm_atlas.xy);\n    float _3888;\n    if (biases.x > 0.0)\n    {\n        _3888 = biases.x;\n    }\n    else\n    {\n        _3888 = 1.5 * _3801;\n    }\n    z = float4(_3828 - (_3888 * (1.0 + (0.5 * biases.z))), _3801, (_3801 * fast::min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3764 >> 18);\n    return _3768;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_depth(thread float2& uv, thread const float4& rect, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    uv = fast::clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.sample(fa_shadow_smp, uv, level(0.0)).x;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_fetch(thread const float2& uv, thread const float4& rect, thread const float3& conv, sampler fa_shadow_smp, texture2d<float> fa_shadow_tex)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2869 = fa_shadow_depth(param, param_1, fa_shadow_smp, fa_shadow_tex);\n    float _2873;\n    if (conv.x < 0.5)\n    {\n        _2873 = _2869;\n    }\n    else\n    {\n        _2873 = (conv.y * conv.z) / (conv.z - (_2869 * (conv.z - conv.y)));\n    }\n    return _2873;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_noise(constant fa_mesh_fs_params& _912, thread float4& gl_FragCoord)\n{\n    float _2771;\n    if (gl_FragCoord.x >= _912.fa_stereo_px.x)\n    {\n        _2771 = _912.fa_stereo_px.x;\n    }\n    else\n    {\n        _2771 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - float2(_2771, 0.0), float2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_shadow_vogel_turn(thread const float2& d)\n{\n    return float2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_filter(thread const float2& uv, thread const float4& rect, thread const float& zr, thread const float& texel_m, thread const float& unit, thread const float& reach, thread const float& plane, thread const float3& conv, thread const int& mode, thread const float& k, thread const float& need, thread float& fa_shadow_rmax, thread float& fa_shadow_want, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, thread float4& gl_FragCoord, constant fa_shadows& _2822, texture2d<float> fa_shadow_tex)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2, fa_shadow_smp, fa_shadow_tex));\n    }\n    float _2919 = fa_shadow_noise(_912, gl_FragCoord) * 6.283185482025146484375;\n    float2 _2925 = float2(cos(_2919), sin(_2919));\n    float2 dir = _2925;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2934;\n        if (k < 0.0)\n        {\n            _2934 = (-k) / fast::max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2934 = k;\n        }\n        float _2957 = fast::clamp((_2934 * reach) / texel_m, fast::min(3.0, fa_shadow_rmax), fast::min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2975 = sqrt((float(i) + 0.5) * 0.0625) * _2957;\n            float2 param_3 = uv + (dir * (_2822.fa_shadow_bias.zw * _2975));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2989 = fa_shadow_fetch(param_3, param_4, param_5, fa_shadow_smp, fa_shadow_tex);\n            if (_2989 < (zr - (_2975 * plane)))\n            {\n                sum += _2989;\n                cnt += 1.0;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3017 = sum / cnt;\n        float _3027;\n        if (k < 0.0)\n        {\n            _3027 = (-k) / fast::max(_3017, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3027 = k;\n        }\n        fa_shadow_want = ((fast::max(zr - _3017, 0.0) * unit) * _3027) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = fast::clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2925;\n    }\n    float lit = 0.0;\n    int _3061 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3061; i_1++)\n    {\n        float _3080 = sqrt((float(i_1) + 0.5) / float(_3061)) * radius;\n        float2 param_7 = uv + (dir * (_2822.fa_shadow_bias.zw * _3080));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3080 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9, fa_shadow_smp, fa_shadow_tex));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3061);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2822, texture2d<float> fa_shadow_tex)\n{\n    bool _3922 = _912.fa_pbr.z < 0.5;\n    bool _3929;\n    if (!_3922)\n    {\n        _3929 = _2822.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _3929 = _3922;\n    }\n    if (_3929)\n    {\n        return 1.0;\n    }\n    int param = (int(_2822.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _3942 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _3943 = _3942.x;\n    if (_3943 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3952 = int(_3943 + 0.5);\n    int param_1 = _3952;\n    float4 _3956 = fa_light_texel(param_1, fa_shadow_smp, fa_light_tex);\n    int param_2 = _3952 + 1;\n    float4 _3961 = fa_light_texel(param_2, fa_shadow_smp, fa_light_tex);\n    float fade = 1.0;\n    float _3964 = _3956.y;\n    if (_3964 > 0.0)\n    {\n        float _3981 = 1.0 - smoothstep(0.75 * _3964, _3964, length(world - _2822.fa_shadow_eye.xyz));\n        fade = _3981;\n        if (_3981 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3989 = _3956.x;\n    bool _3990 = _3989 > 2.5;\n    int face = 0;\n    bool _3994 = _3989 > 3.5;\n    bool _4006;\n    if (!_3994)\n    {\n        bool _3999 = !_3990;\n        bool _4005;\n        if (_3999)\n        {\n            _4005 = _3989 > 1.5;\n        }\n        else\n        {\n            _4005 = _3999;\n        }\n        _4006 = _4005;\n    }\n    else\n    {\n        _4006 = _3994;\n    }\n    if (_4006)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4020 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _4026 = sqrt(1.0 - (_4020 * _4020));\n    int _4031 = int(_3956.z + 0.5);\n    float2 uv = float2(0.0);\n    float4 rect = float4(0.0);\n    float4 z = float4(0.0);\n    float2 planes = float2(0.0);\n    float4 page_face = float4(0.0);\n    float4 biases = float4(0.0);\n    float3 q = float3(0.0);\n    float3 dq = float3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3990)\n    {\n        int param_4 = _3952 + 2;\n        float4 _4050 = fa_light_texel(param_4, fa_shadow_smp, fa_light_tex);\n        int param_5 = (_3952 + 3) + face;\n        float4 _4057 = fa_light_texel(param_5, fa_shadow_smp, fa_light_tex);\n        if (_4057.y < (-0.5))\n        {\n            return 1.0;\n        }\n        float3 _4068 = world - lpos;\n        float3 axis;\n        if (_3994)\n        {\n            int param_6 = face;\n            float3 param_7 = _4068;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4026;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3952 + 4;\n            float3 _4098 = fa_light_texel(param_12, fa_shadow_smp, fa_light_tex).xyz;\n            int param_13 = _3952 + 5;\n            float3 _4104 = fa_light_texel(param_13, fa_shadow_smp, fa_light_tex).xyz;\n            int param_14 = _3952 + 6;\n            float3 _4110 = fa_light_texel(param_14, fa_shadow_smp, fa_light_tex).xyz;\n            q = float3(dot(_4068, _4098), dot(_4068, _4104), dot(_4068, _4110));\n            float3 _4130 = float3(dot(n, _4098), dot(n, _4104), dot(n, _4110));\n            axis = _4130;\n            dq = _4130 * _4026;\n        }\n        planes = _4050.xy;\n        bool _4140 = q.z < _4050.x;\n        bool _4149;\n        if (!_4140)\n        {\n            _4149 = q.z > planes.y;\n        }\n        else\n        {\n            _4149 = _4140;\n        }\n        bool _4162;\n        if (!_4149)\n        {\n            _4162 = abs(q.x) > (_4050.w * q.z);\n        }\n        else\n        {\n            _4162 = _4149;\n        }\n        bool _4175;\n        if (!_4162)\n        {\n            _4175 = abs(q.y) > (_4050.w * q.z);\n        }\n        else\n        {\n            _4175 = _4162;\n        }\n        if (_4175)\n        {\n            return 1.0;\n        }\n        float _4182 = fast::clamp(axis.z, -1.0, 1.0);\n        biases = float4(_3961.xy, fast::min(sqrt(1.0 - (_4182 * _4182)) / fast::max(abs(dot(n, _4068)) / fast::max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = float4(_4057.xy, _4050.w, 0.0);\n        int _4255 = clamp(int(floor(log2(fast::max(fast::max((_2822.fa_vsm_sel.x * dot(world - _2822.fa_shadow_eye.xyz, _2822.fa_shadow_fwd.xyz)) + _2822.fa_vsm_sel.y, 0.0) / fast::max(_4050.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3961.z)), int(_4057.z + 0.5), 5);\n        own = _4255;\n        bool _4260 = (_4031 == 2) && (_4255 < 5);\n        wide = _4260;\n        tries = _4260 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4269 = (_3952 + 2) + (face * 6);\n        int param_15 = _4269;\n        int param_16 = _4269 + 1;\n        int param_17 = _4269 + 3;\n        float4 _4283 = fa_light_texel(param_17, fa_shadow_smp, fa_light_tex);\n        int param_18 = _4269 + 4;\n        rect = fa_light_texel(param_18, fa_shadow_smp, fa_light_tex);\n        int param_19 = _4269 + 5;\n        float4 _4292 = fa_light_texel(param_19, fa_shadow_smp, fa_light_tex);\n        float _4304 = _4292.x * fast::max(dot(_4283, float4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4321 = fast::clamp(dot(n, _4283.xyz), -1.0, 1.0);\n        float _4340 = fast::min(sqrt(1.0 - (_4321 * _4321)) / fast::max(abs(dot(n, world - lpos)) / fast::max(dot(_4283, float4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4343 = _3961.y;\n        float _4345;\n        if (_4343 > 0.0)\n        {\n            _4345 = _4343;\n        }\n        else\n        {\n            _4345 = 1.5 * _4304;\n        }\n        float4 _4365 = float4(world + (n * (_4345 * _4026)), 1.0);\n        float _4369 = dot(_4283, _4365);\n        if (_4369 < _4292.y)\n        {\n            return 1.0;\n        }\n        float2 _4386 = float2(dot(fa_light_texel(param_15, fa_shadow_smp, fa_light_tex), _4365), dot(fa_light_texel(param_16, fa_shadow_smp, fa_light_tex), _4365)) / float2(_4369);\n        uv = _4386;\n        bool _4391 = _4386.x < rect.x;\n        bool _4400;\n        if (!_4391)\n        {\n            _4400 = uv.x > rect.z;\n        }\n        else\n        {\n            _4400 = _4391;\n        }\n        bool _4409;\n        if (!_4400)\n        {\n            _4409 = uv.y < rect.y;\n        }\n        else\n        {\n            _4409 = _4400;\n        }\n        bool _4418;\n        if (!_4409)\n        {\n            _4418 = uv.y > rect.w;\n        }\n        else\n        {\n            _4418 = _4409;\n        }\n        if (_4418)\n        {\n            return 1.0;\n        }\n        float _4424 = _3961.x;\n        float _4426;\n        if (_4424 > 0.0)\n        {\n            _4426 = _4424;\n        }\n        else\n        {\n            _4426 = 1.5 * _4304;\n        }\n        z = float4(_4369 - (_4426 * (1.0 + (0.5 * _4340))), _4304, (_4304 * fast::min(_4340, 3.0)) * 0.5, 0.0);\n        planes = _4292.yz;\n    }\n    float s = -1.0;\n    int _4466;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4498;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3990)\n        {\n            if (wide)\n            {\n                _4466 = min((own + 2), 5);\n            }\n            else\n            {\n                _4466 = own;\n            }\n            int param_20 = _4466;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4487 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27, fa_vsm_fresh, fa_shadow_smp, fa_light_tex, _2822);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4487;\n            if (_4487 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4498 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4498 = -1.0;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0, planes);\n        int param_36 = _4031;\n        float param_37 = _3956.w;\n        float param_38 = _4498;\n        float _4541 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _912, gl_FragCoord, _2822, fa_shadow_tex);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4541 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4541;\n        if (_3990)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4561;\n    if (s < 0.0)\n    {\n        _4561 = 1.0;\n    }\n    else\n    {\n        _4561 = mix(1.0, s, fade);\n    }\n    return _4561;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_local_rt(thread const int& li, thread const float3& lpos, thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2822, texture2d<float> fa_shadow_tex)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = float3(1.0);\n    bool _5498 = _912.fa_ct_b.w > 0.5;\n    bool _5504;\n    if (_5498)\n    {\n        _5504 = _912.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5504 = _5498;\n    }\n    bool _5510;\n    if (_5504)\n    {\n        _5510 = _2822.fa_shadow_lcfg.x > 0.5;\n    }\n    else\n    {\n        _5510 = _5504;\n    }\n    if (_5510)\n    {\n        int param = (int(_2822.fa_shadow_lcfg.x + 0.5) - 1) + li;\n        float4 _5522 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n        float _5523 = _5522.z;\n        if (_5523 > 0.5)\n        {\n            traced = true;\n            float _5536 = dot(_912.fa_ct_fwd.xyz, world) + _912.fa_ct_fwd.w;\n            float _5542 = ((0.00200000009499490261077880859375 * _5536) + 0.00999999977648258209228515625) + fa_rt_slope;\n            float4 _5548 = float4(world, 1.0);\n            float _5553 = dot(_912.fa_ct_vpw, _5548);\n            if (_5553 > 9.9999997473787516355514526367188e-05)\n            {\n                float2 _5570 = float2(dot(_912.fa_ct_vpx, _5548), dot(_912.fa_ct_vpy, _5548)) / float2(_5553);\n                float _5575 = (_5570.x * 0.5) + 0.5;\n                float _5579;\n                if (_912.fa_ct_a.y > 0.5)\n                {\n                    _5579 = (_5570.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5579 = 0.5 - (_5570.y * 0.5);\n                }\n                bool _5595 = _5575 >= 0.0;\n                bool _5601;\n                if (_5595)\n                {\n                    _5601 = _5575 < 1.0;\n                }\n                else\n                {\n                    _5601 = _5595;\n                }\n                bool _5607;\n                if (_5601)\n                {\n                    _5607 = _5579 >= 0.0;\n                }\n                else\n                {\n                    _5607 = _5601;\n                }\n                bool _5613;\n                if (_5607)\n                {\n                    _5613 = _5579 < 1.0;\n                }\n                else\n                {\n                    _5613 = _5607;\n                }\n                if (_5613)\n                {\n                    int2 _5620 = int2(_912.fa_ct_a.zw);\n                    int2 _5631 = clamp(int2(float2(_5575, _5579) * _912.fa_ct_a.zw), int2(0), _5620 - int2(1));\n                    bool _5634 = _5523 < 1.5;\n                    float _5635;\n                    if (_5634)\n                    {\n                        _5635 = 1.0;\n                    }\n                    else\n                    {\n                        _5635 = (_5523 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    float4 _5649 = fa_screen_tex.read(uint2(_5631), 0);\n                    bool _5652 = _5649.w > 0.5;\n                    bool _5662;\n                    if (_5652)\n                    {\n                        _5662 = abs(_5536 - _5649.x) <= _5542;\n                    }\n                    else\n                    {\n                        _5662 = _5652;\n                    }\n                    if (_5662)\n                    {\n                        best = mod(floor(_5649.z / _5635), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5631;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5631 + int2(-1);\n                        int2 param_2 = _5620;\n                        float param_3 = _5536;\n                        float param_4 = _5542;\n                        float param_5 = _5635;\n                        float param_6 = best;\n                        float _5687 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5687;\n                        int2 param_7 = _5631 + int2(0, -1);\n                        int2 param_8 = _5620;\n                        float param_9 = _5536;\n                        float param_10 = _5542;\n                        float param_11 = _5635;\n                        float param_12 = _5687;\n                        float _5702 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5702;\n                        int2 param_13 = _5631 + int2(1, -1);\n                        int2 param_14 = _5620;\n                        float param_15 = _5536;\n                        float param_16 = _5542;\n                        float param_17 = _5635;\n                        float param_18 = _5702;\n                        float _5717 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5717;\n                        int2 param_19 = _5631 + int2(-1, 0);\n                        int2 param_20 = _5620;\n                        float param_21 = _5536;\n                        float param_22 = _5542;\n                        float param_23 = _5635;\n                        float param_24 = _5717;\n                        float _5732 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5732;\n                        int2 param_25 = _5631 + int2(1, 0);\n                        int2 param_26 = _5620;\n                        float param_27 = _5536;\n                        float param_28 = _5542;\n                        float param_29 = _5635;\n                        float param_30 = _5732;\n                        float _5747 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5747;\n                        int2 param_31 = _5631 + int2(-1, 1);\n                        int2 param_32 = _5620;\n                        float param_33 = _5536;\n                        float param_34 = _5542;\n                        float param_35 = _5635;\n                        float param_36 = _5747;\n                        float _5762 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5762;\n                        int2 param_37 = _5631 + int2(0, 1);\n                        int2 param_38 = _5620;\n                        float param_39 = _5536;\n                        float param_40 = _5542;\n                        float param_41 = _5635;\n                        float param_42 = _5762;\n                        float _5777 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5777;\n                        int2 param_43 = _5631 + int2(1);\n                        int2 param_44 = _5620;\n                        float param_45 = _5536;\n                        float param_46 = _5542;\n                        float param_47 = _5635;\n                        float param_48 = _5777;\n                        float _5792 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp);\n                        best = _5792;\n                    }\n                    if ((_912.fa_ct_b.w > 1.5) && (best <= 1.0))\n                    {\n                        float4 _5811 = fa_screen_tex.read(uint2((fa_rt_tap_px + int2(_5620.x, 0))), 0);\n                        float _5815;\n                        if (_5634)\n                        {\n                            _5815 = _5811.y;\n                        }\n                        else\n                        {\n                            float _5823;\n                            if (_5523 < 2.5)\n                            {\n                                _5823 = _5811.z;\n                            }\n                            else\n                            {\n                                _5823 = _5811.w;\n                            }\n                            _5815 = _5823;\n                        }\n                        if (_5815 < 16777214.0)\n                        {\n                            float param_49 = _5815;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5842 = !traced;\n    bool _5849;\n    if (!_5842)\n    {\n        _5849 = _912.fa_ct_b.z > 0.5;\n    }\n    else\n    {\n        _5849 = _5842;\n    }\n    if (_5849)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5862 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _912, fa_light_tex, gl_FragCoord, _2822, fa_shadow_tex);\n        m = _5862;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return fast::min(best, m);\n    }\n    return m;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_split_at(thread const int& i, constant fa_shadows& _2822)\n{\n    float _2810;\n    if (i == 0)\n    {\n        _2810 = _2822.fa_shadow_split.x;\n    }\n    else\n    {\n        float _2828;\n        if (i == 1)\n        {\n            _2828 = _2822.fa_shadow_split.y;\n        }\n        else\n        {\n            float _2836;\n            if (i == 2)\n            {\n                _2836 = _2822.fa_shadow_split.z;\n            }\n            else\n            {\n                _2836 = _2822.fa_shadow_split.w;\n            }\n            _2828 = _2836;\n        }\n        _2810 = _2828;\n    }\n    return _2810;\n}\n\nstatic inline __attribute__((always_inline))\nbool fa_shadow_cascade_at(thread const int& ci, thread const float3& world, thread const float3& n, thread const float3& l, thread float2& uv, thread float4& rect, thread float4& z, constant fa_shadows& _2822)\n{\n    float _3126 = fast::max(_2822.fa_shadow_info[ci].y, 0.001000000047497451305389404296875);\n    float _3131 = fast::clamp(dot(n, l), 0.0, 1.0);\n    float _3137 = sqrt(1.0 - (_3131 * _3131));\n    float _3145 = fast::min(_3137 / fast::max(_3131, 0.20000000298023223876953125), 4.0);\n    float _3150;\n    if (_2822.fa_shadow_bias.y > 0.0)\n    {\n        _3150 = _2822.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3150 = 1.5 * _2822.fa_shadow_info[ci].x;\n    }\n    float4 _3175 = _2822.fa_shadow_mat[ci] * float4(world + (n * (_3150 * _3137)), 1.0);\n    rect = _2822.fa_shadow_rect[ci];\n    uv = _3175.xy;\n    z = float4(0.0);\n    float _3183 = _3175.x;\n    bool _3186 = _3183 < rect.x;\n    bool _3195;\n    if (!_3186)\n    {\n        _3195 = _3183 > rect.z;\n    }\n    else\n    {\n        _3195 = _3186;\n    }\n    bool _3204;\n    if (!_3195)\n    {\n        _3204 = _3175.y < rect.y;\n    }\n    else\n    {\n        _3204 = _3195;\n    }\n    bool _3213;\n    if (!_3204)\n    {\n        _3213 = _3175.y > rect.w;\n    }\n    else\n    {\n        _3213 = _3204;\n    }\n    bool _3220;\n    if (!_3213)\n    {\n        _3220 = _3175.z > 1.0;\n    }\n    else\n    {\n        _3220 = _3213;\n    }\n    if (_3220)\n    {\n        return false;\n    }\n    float _3229;\n    if (_2822.fa_shadow_bias.x > 0.0)\n    {\n        _3229 = _2822.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3229 = 1.5 * _2822.fa_shadow_info[ci].x;\n    }\n    z = float4(_3175.z - ((_3229 * (1.0 + (0.5 * _3145))) / _3126), _2822.fa_shadow_info[ci].x, _3126, ((_2822.fa_shadow_info[ci].x * fast::min(_3145, 3.0)) * 0.5) / _3126);\n    return true;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_texel(thread const int& i, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2822)\n{\n    int param = (int(_2822.fa_shadow_lcfg.y + 0.5) - 1) + i;\n    return fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_vsm_entry(thread const int& level0, thread const int& entry, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2822)\n{\n    int param = (1024 * level0) + (entry >> 2);\n    float4 _3279 = fa_vsm_texel(param, fa_shadow_smp, fa_light_tex, _2822);\n    int _3282 = entry & 3;\n    float _3285;\n    if (_3282 == 0)\n    {\n        _3285 = _3279.x;\n    }\n    else\n    {\n        float _3293;\n        if (_3282 == 1)\n        {\n            _3293 = _3279.y;\n        }\n        else\n        {\n            float _3301;\n            if (_3282 == 2)\n            {\n                _3301 = _3279.z;\n            }\n            else\n            {\n                _3301 = _3279.w;\n            }\n            _3293 = _3301;\n        }\n        _3285 = _3293;\n    }\n    return _3285;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_ancestor(thread const int& level0, thread const int& got, thread const float2& page, constant fa_shadows& _2822)\n{\n    float _3328 = 0.125 * exp2(float(level0));\n    float _3334 = exp2(float(got - level0));\n    float _3357 = _3328 * _3334;\n    return float4(_2822.fa_vsm_win[got].xy + (floor((page + floor(((_2822.fa_vsm_win[level0].xy - _2822.fa_vsm_win[got].xy) / float2(_3328)) + float2(0.5))) / float2(_3334)) * _3357), _3357, 0.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vsm_page_at(thread const int& level0, thread const float2& at, sampler fa_shadow_smp, texture2d<float> fa_light_tex, constant fa_shadows& _2822)\n{\n    float _3376 = 0.125 * exp2(float(level0));\n    float2 _3385 = floor((at - _2822.fa_vsm_win[level0].xy) / float2(_3376));\n    float _3387 = _3385.x;\n    bool _3388 = _3387 < 0.0;\n    bool _3395;\n    if (!_3388)\n    {\n        _3395 = _3385.y < 0.0;\n    }\n    else\n    {\n        _3395 = _3388;\n    }\n    bool _3402;\n    if (!_3395)\n    {\n        _3402 = _3387 >= 64.0;\n    }\n    else\n    {\n        _3402 = _3395;\n    }\n    bool _3409;\n    if (!_3402)\n    {\n        _3409 = _3385.y >= 64.0;\n    }\n    else\n    {\n        _3409 = _3402;\n    }\n    if (_3409)\n    {\n        return float4(0.0, 0.0, 1.0, -2.0);\n    }\n    int2 _3425 = (int2(_2822.fa_vsm_win[level0].zw + float2(0.5)) + int2(_3385)) & int2(63);\n    int param = level0;\n    int param_1 = (_3425.y * 64) + _3425.x;\n    float _3437 = fa_vsm_entry(param, param_1, fa_shadow_smp, fa_light_tex, _2822);\n    if (_3437 < 0.5)\n    {\n        return float4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3449 = (int(_3437 + 0.5) >> 14) & 15;\n    if (_3449 != level0)\n    {\n        int param_2 = level0;\n        int param_3 = _3449;\n        float2 param_4 = _3385;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4, _2822).xyz, _3437);\n    }\n    return float4(_2822.fa_vsm_win[level0].xy + (_3385 * _3376), _3376, _3437);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_vsm_lookup(thread const float4& found, thread const float4& a, thread const float4& b, thread float2& uv, thread float4& rect, thread float4& z, thread float& fa_vsm_fresh, constant fa_shadows& _2822)\n{\n    int _3486 = int(found.w + 0.5);\n    int _3494 = (_3486 & 16383) - 1;\n    int _3500 = int(_2822.fa_vsm_az.w + 0.5);\n    float _3504 = found.z * 0.0078125;\n    float _3509;\n    if (_2822.fa_shadow_bias.y > 0.0)\n    {\n        _3509 = _2822.fa_shadow_bias.y;\n    }\n    else\n    {\n        _3509 = found.z * 0.01171875;\n    }\n    float _3522 = _3509 * b.z;\n    int _3548 = _3494 / _3500;\n    float2 _3559 = float2(float(_3494 - (_3548 * _3500)), float(_3548)) * 136.0;\n    uv = ((_3559 + float2(4.0)) + fast::clamp((((a.xy + (a.zw * _3522)) - found.xy) / float2(found.z)) * 128.0, float2(-4.0), float2(132.0))) / _2822.fa_vsm_atlas.xy;\n    rect = float4((_3559 + float2(0.5)) / _2822.fa_vsm_atlas.xy, (_3559 + float2(135.5)) / _2822.fa_vsm_atlas.xy);\n    float _3593 = fast::max(_2822.fa_vsm_atlas.z, 0.001000000047497451305389404296875);\n    float _3598;\n    if (_2822.fa_shadow_bias.x > 0.0)\n    {\n        _3598 = _2822.fa_shadow_bias.x;\n    }\n    else\n    {\n        _3598 = found.z * 0.01171875;\n    }\n    z = float4(fast::clamp(((b.x + (b.y * _3522)) - _2822.fa_vsm_ax.w) * _2822.fa_vsm_ay.w, 0.0, 1.0) - ((_3598 * (1.0 + (0.5 * b.w))) / _3593), _3504, _3593, ((_3504 * fast::min(b.w, 3.0)) * 0.5) / _3593);\n    fa_vsm_fresh = float(_3486 >> 18);\n    return (_3486 >> 14) & 15;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_sun(thread const float3& world, thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2822, texture2d<float> fa_shadow_tex)\n{\n    if (_912.fa_pbr.z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4581 = int(_2822.fa_shadow_cfg.x + 0.5);\n    if (_4581 < 1)\n    {\n        return 1.0;\n    }\n    bool _4590 = _2822.fa_shadow_lcfg.y > 0.5;\n    float _4600 = dot(world - _2822.fa_shadow_eye.xyz, _2822.fa_shadow_fwd.xyz);\n    float _4603;\n    if (_4590)\n    {\n        _4603 = _2822.fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4581 - 1;\n        _4603 = fa_shadow_split_at(param, _2822);\n    }\n    if (_4600 > _4603)\n    {\n        return 1.0;\n    }\n    int _4625 = int(_2822.fa_shadow_cfg.z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4590)\n    {\n        int _4642 = int(_2822.fa_vsm_sel.w + 0.5);\n        float _4657 = log2(fast::max(((_2822.fa_vsm_sel.x * _4600) + _2822.fa_vsm_sel.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _2822.fa_vsm_sel.z;\n        int _4662 = clamp(int(floor(_4657)), 0, _4642);\n        own = _4662;\n        if (((_2822.fa_shadow_cfg.y > 0.0) && (_4657 > 0.0)) && (_4662 < _4642))\n        {\n            t = fast::clamp((fract(_4657) - (1.0 - _2822.fa_shadow_cfg.y)) / _2822.fa_shadow_cfg.y, 0.0, 1.0);\n        }\n        bool _4687 = (_4625 == 2) && (own < _4642);\n        wide = _4687;\n        int _4689;\n        if (_4687)\n        {\n            _4689 = min((own + 2), _4642);\n        }\n        else\n        {\n            _4689 = own;\n        }\n        m = _4689;\n        end = _4642 + 1;\n        tries = _4642 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4705 = _4581 > 1;\n        bool _4712;\n        if (_4705)\n        {\n            _4712 = _4600 > _2822.fa_shadow_split.x;\n        }\n        else\n        {\n            _4712 = _4705;\n        }\n        if (_4712)\n        {\n            m = 1;\n        }\n        bool _4716 = _4581 > 2;\n        bool _4723;\n        if (_4716)\n        {\n            _4723 = _4600 > _2822.fa_shadow_split.y;\n        }\n        else\n        {\n            _4723 = _4716;\n        }\n        if (_4723)\n        {\n            m = 2;\n        }\n        bool _4727 = _4581 > 3;\n        bool _4734;\n        if (_4727)\n        {\n            _4734 = _4600 > _2822.fa_shadow_split.z;\n        }\n        else\n        {\n            _4734 = _4727;\n        }\n        if (_4734)\n        {\n            m = 3;\n        }\n        int _4738 = min(_4581, 4);\n        end = _4738;\n        tries = _4738;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    float4 pa = float4(0.0);\n    float4 pb = float4(0.0);\n    if (_4590)\n    {\n        pa = float4(dot(world, _2822.fa_vsm_ax.xyz), dot(world, _2822.fa_vsm_ay.xyz), dot(n, _2822.fa_vsm_ax.xyz), dot(n, _2822.fa_vsm_ay.xyz));\n        float _4774 = fast::clamp(dot(n, l), 0.0, 1.0);\n        float _4780 = sqrt(1.0 - (_4774 * _4774));\n        pb = float4(dot(world, _2822.fa_vsm_az.xyz), dot(n, _2822.fa_vsm_az.xyz), _4780, fast::min(_4780 / fast::max(_4774, 0.20000000298023223876953125), 4.0));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4873;\n    int _4944;\n    float _4972;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = float2(0.0);\n        float4 rect = float4(0.0);\n        float4 z = float4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4590)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4827 = fa_vsm_page_at(param_1, param_2, fa_shadow_smp, fa_light_tex, _2822);\n            float _4829 = _4827.w;\n            bool _4830 = _4829 >= 0.0;\n            has = _4830;\n            none = (_4829 > (-1.5)) && (!_4830);\n            if (_4830)\n            {\n                float4 param_3 = _4827;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4850 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8, fa_vsm_fresh, _2822);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4850;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4866 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15, _2822);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4866;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4873 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4873 = -1.0;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            float3 param_23 = float3(0.0);\n            int param_24 = _4625;\n            float param_25 = _2822.fa_shadow_cfg.w;\n            float param_26 = _4873;\n            float _4915 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, fa_shadow_rmax, fa_shadow_want, fa_shadow_smp, _912, gl_FragCoord, _2822, fa_shadow_tex);\n            v = _4915;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4944 = end;\n            }\n            else\n            {\n                _4944 = m + 1;\n            }\n            m = _4944;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4590)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (_2822.fa_shadow_cfg.y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4972 = fa_shadow_split_at(param_27, _2822);\n                }\n                else\n                {\n                    _4972 = _2822.fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4991 = _2822.fa_shadow_cfg.y * fast::max(fa_shadow_split_at(param_28, _2822) - _4972, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = fast::clamp((_4600 - (fa_shadow_split_at(param_29, _2822) - _4991)) / _4991, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4590)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4590)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5040 = fast::max(_2822.fa_shadow_cfg.y, 0.0199999995529651641845703125) * _2822.fa_shadow_split.x;\n        return mix(s, 1.0, fast::clamp((_4600 - (_2822.fa_shadow_split.x - _5040)) / _5040, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5061;\n        if ((found + 1) < _4581)\n        {\n            _5061 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5061 = 1.0;\n        }\n        s = mix(s, _5061, t);\n    }\n    return s;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_shadow_factor(thread const float3& n, thread const float3& l, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2822, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = float3(1.0);\n    bool _5250 = _912.fa_ct_b.y > 0.5;\n    bool _5256;\n    if (_5250)\n    {\n        _5256 = _912.fa_pbr.z > 0.5;\n    }\n    else\n    {\n        _5256 = _5250;\n    }\n    if (_5256)\n    {\n        float _5270 = dot(_912.fa_ct_fwd.xyz, fa_world_pos) + _912.fa_ct_fwd.w;\n        float4 _5278 = float4(fa_world_pos, 1.0);\n        float _5284 = dot(_912.fa_ct_vpw, _5278);\n        if (_5284 > 9.9999997473787516355514526367188e-05)\n        {\n            float2 _5303 = float2(dot(_912.fa_ct_vpx, _5278), dot(_912.fa_ct_vpy, _5278)) / float2(_5284);\n            float _5308 = (_5303.x * 0.5) + 0.5;\n            float _5312;\n            if (_912.fa_ct_a.y > 0.5)\n            {\n                _5312 = (_5303.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5312 = 0.5 - (_5303.y * 0.5);\n            }\n            bool _5328 = _5308 >= 0.0;\n            bool _5334;\n            if (_5328)\n            {\n                _5334 = _5308 < 1.0;\n            }\n            else\n            {\n                _5334 = _5328;\n            }\n            bool _5340;\n            if (_5334)\n            {\n                _5340 = _5312 >= 0.0;\n            }\n            else\n            {\n                _5340 = _5334;\n            }\n            bool _5346;\n            if (_5340)\n            {\n                _5346 = _5312 < 1.0;\n            }\n            else\n            {\n                _5346 = _5340;\n            }\n            if (_5346)\n            {\n                int2 _5362 = clamp(int2(float2(_5308, _5312) * _912.fa_ct_a.zw), int2(0), int2(_912.fa_ct_a.zw) - int2(1));\n                float4 _5369 = fa_screen_tex.read(uint2(_5362), 0);\n                bool _5372 = _5369.w > 0.5;\n                bool _5388;\n                if (_5372)\n                {\n                    _5388 = abs(_5270 - _5369.x) <= (((0.00200000009499490261077880859375 * _5270) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5388 = _5372;\n                }\n                if (_5388)\n                {\n                    rt_hit = true;\n                    rt_vis = _5369.y;\n                    if (_912.fa_ct_b.y > 1.5)\n                    {\n                        float4 _5408 = fa_screen_tex.read(uint2((_5362 + int2(int(_912.fa_ct_a.z), 0))), 0);\n                        float _5409 = _5408.x;\n                        if (_5409 < 16777214.0)\n                        {\n                            float param = _5409;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5422 = _912.fa_ct_b.z > 0.5;\n    if ((!rt_hit) || _5422)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5435 = fa_shadow_sun(param_1, param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_shadow_smp, _912, fa_light_tex, gl_FragCoord, _2822, fa_shadow_tex);\n        sun = _5435;\n    }\n    if (rt_hit)\n    {\n        float _5440;\n        if (_5422)\n        {\n            _5440 = fast::min(rt_vis, sun);\n        }\n        else\n        {\n            _5440 = rt_vis;\n        }\n        return _5440;\n    }\n    return sun;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_contact_shadow(thread const int& li, thread const float3& world, thread const float3& gn, thread const float3& l, thread const float& dist, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2822)\n{\n    bool _6234 = _912.fa_ct_a.x < 0.5;\n    bool _6241;\n    if (!_6234)\n    {\n        _6241 = _2822.fa_shadow_lcfg.x < 0.5;\n    }\n    else\n    {\n        _6241 = _6234;\n    }\n    if (_6241)\n    {\n        return 1.0;\n    }\n    int param = (int(_2822.fa_shadow_lcfg.x + 0.5) - 1) + li;\n    float4 _6254 = fa_light_texel(param, fa_shadow_smp, fa_light_tex);\n    float _6255 = _6254.y;\n    float len = _6255;\n    if (_6255 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6265 = _912.fa_stereo_px.x > 0.0;\n    bool _6273;\n    if (_6265)\n    {\n        _6273 = gl_FragCoord.x >= _912.fa_stereo_px.x;\n    }\n    else\n    {\n        _6273 = _6265;\n    }\n    float4 _6274;\n    if (_6273)\n    {\n        _6274 = _912.fa_camera_pos_r;\n    }\n    else\n    {\n        _6274 = _912.fa_camera_pos;\n    }\n    float _6285 = length(world - _6274.xyz);\n    float _6294 = 1.0 - smoothstep(0.5 * _912.fa_ct_b.x, _912.fa_ct_b.x, _6285);\n    if (_6294 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6300 = len;\n    float _6303 = fast::min(_6300, 0.89999997615814208984375 * dist);\n    len = _6303;\n    float _6309 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6285);\n    float _6314 = _6309 + (0.5 * _6303);\n    float3 _6320 = world + (gn * _6309);\n    float _6322 = fa_shadow_noise(_912, gl_FragCoord);\n    float occ = 0.0;\n    float _6383;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6337 = (float(k) + _6322) * 0.083333335816860198974609375;\n        float3 _6345 = _6320 + (l * (_6337 * len));\n        float4 _6351 = float4(_6345, 1.0);\n        float _6356 = dot(_912.fa_ct_vpw, _6351);\n        if (_6356 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        float2 _6374 = float2(dot(_912.fa_ct_vpx, _6351), dot(_912.fa_ct_vpy, _6351)) / float2(_6356);\n        float _6378 = _6374.x * 0.5;\n        float _6379 = _6378 + 0.5;\n        if (_912.fa_ct_a.y > 0.5)\n        {\n            _6383 = (_6374.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6383 = 0.5 - (_6374.y * 0.5);\n        }\n        bool _6399 = _6379 < 0.0;\n        bool _6406;\n        if (!_6399)\n        {\n            _6406 = _6379 >= 1.0;\n        }\n        else\n        {\n            _6406 = _6399;\n        }\n        bool _6413;\n        if (!_6406)\n        {\n            _6413 = _6383 < 0.0;\n        }\n        else\n        {\n            _6413 = _6406;\n        }\n        bool _6420;\n        if (!_6413)\n        {\n            _6420 = _6383 >= 1.0;\n        }\n        else\n        {\n            _6420 = _6413;\n        }\n        if (_6420)\n        {\n            break;\n        }\n        float4 _6444 = fa_screen_tex.read(uint2(clamp(int2(float2(_6379, _6383) * _912.fa_ct_a.zw), int2(0), int2(_912.fa_ct_a.zw) - int2(1))), 0);\n        if (_6444.w < 0.5)\n        {\n            continue;\n        }\n        float _6462 = (dot(_912.fa_ct_fwd.xyz, _6345) + _912.fa_ct_fwd.w) - _6444.x;\n        if ((_6462 > _6309) && (_6462 < _6314))\n        {\n            occ = fast::max(occ, (1.0 - (_6337 * _6337)) * smoothstep(0.0, 0.0500000007450580596923828125, fast::min(fast::min(_6379, 0.5 - _6378), fast::min(_6383, 1.0 - _6383))));\n        }\n    }\n    return 1.0 - (occ * _6294);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_light_shadow(thread const int& n, thread const SurfaceInput& i, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, thread float4& gl_FragCoord, constant fa_shadows& _2822, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local)\n{\n    bool _6685 = n < 0;\n    bool _6692;\n    if (!_6685)\n    {\n        _6692 = n >= fa_light_count(fa_cl_ndir, fa_cl_local);\n    }\n    else\n    {\n        _6692 = _6685;\n    }\n    if (_6692)\n    {\n        return 1.0;\n    }\n    int param = n;\n    int _6699 = fa_cl_light(param, fa_shadow_smp, _912, fa_light_tex, fa_cl_ndir, fa_cl_slot);\n    float dist = 1000000000.0;\n    float sh = 1.0;\n    float3 l;\n    if ((n == 0) && (fa_cl_ndir >= 1))\n    {\n        int param_1 = 0;\n        float3 _6714 = fast::normalize(fa_light_texel(param_1, fa_shadow_smp, fa_light_tex).xyz);\n        l = _6714;\n        float3 param_2 = i.world_normal;\n        float3 param_3 = _6714;\n        float _6720 = fa_shadow_factor(param_2, param_3, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_screen_tex, fa_shadow_smp, _912, fa_light_tex, gl_FragCoord, _2822, fa_shadow_tex, fa_world_pos);\n        sh = _6720 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n    }\n    else\n    {\n        if (_6699 < fa_cl_ndir)\n        {\n            int param_4 = _6699;\n            int param_5 = fa_light_base(param_4, _912);\n            l = fast::normalize(fa_light_texel(param_5, fa_shadow_smp, fa_light_tex).xyz);\n        }\n        else\n        {\n            int param_6 = _6699;\n            int param_7 = fa_light_base(param_6, _912);\n            float3 _6749 = fa_light_texel(param_7, fa_shadow_smp, fa_light_tex).xyz;\n            float3 _6754 = _6749 - i.world_pos;\n            float _6756 = length(_6754);\n            dist = _6756;\n            float3 _6761 = _6754 / float3(fast::max(_6756, 9.9999997473787516355514526367188e-05));\n            l = _6761;\n            int param_8 = _6699;\n            float3 param_9 = _6749;\n            float3 param_10 = i.world_pos;\n            float3 param_11 = i.world_normal;\n            float3 param_12 = _6761;\n            float _6774 = fa_shadow_local_rt(param_8, param_9, param_10, param_11, param_12, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _912, fa_light_tex, gl_FragCoord, _2822, fa_shadow_tex);\n            sh = _6774 * dot(fa_rt_tint, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));\n        }\n    }\n    if (_912.fa_ct_a.x > 0.5)\n    {\n        int param_13 = _6699;\n        float3 param_14 = i.world_pos;\n        float3 param_15 = i.world_normal;\n        float3 param_16 = l;\n        float param_17 = dist;\n        sh *= fa_contact_shadow(param_13, param_14, param_15, param_16, param_17, fa_screen_tex, fa_shadow_smp, _912, fa_light_tex, gl_FragCoord, _2822);\n    }\n    return sh;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_probe_sh_coef(thread const float2& origin, thread const float& res, thread const int& k, constant fa_mesh_fs_params& _912, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float3 v = fa_probe_atlas.sample(fa_env_smp, ((origin + float2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(fa_env_smp, fa_probe_atlas)), level(0.0)).xyz;\n    if (_912.fa_atlas.y > 0.5)\n    {\n        v = ((v * 255.0) - float3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_sh_eval(thread const spvUnsafeArray<float3, 9>& c, thread const float3& n)\n{\n    float3 _5968 = fast::max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), float3(0.0));\n    return _5968;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_flash_gain(constant fa_mesh_fs_params& _912)\n{\n    return 1.0 + (3.0 * fast::clamp(_912.fa_weather.z, 0.0, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_ambient_light(thread const float3& n, constant fa_mesh_fs_params& _912, sampler fa_env_smp, texture2d<float> fa_probe_atlas)\n{\n    float _6084 = (1.0 - _912.fa_rpa_tile.w) - _912.fa_rpb_tile.w;\n    float3 amb = float3(0.0);\n    bool _6089 = _912.fa_env_sky.w > 0.5;\n    spvUnsafeArray<float3, 9> c;\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = float3(0.0);\n    }\n    if (_6084 > 0.0005000000237487256526947021484375)\n    {\n        if (_6089)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _912.fa_atlas.zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2, _912, fa_env_smp, fa_probe_atlas) * _6084;\n            }\n        }\n        else\n        {\n            amb = _912.fa_ambient.xyz * _6084;\n        }\n    }\n    bool _6140 = _912.fa_rpa_tile.w > 0.0;\n    if (_6140)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _912.fa_rpa_tile.xy;\n            float param_4 = _912.fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5, _912, fa_env_smp, fa_probe_atlas) * _912.fa_rpa_tile.w);\n        }\n    }\n    bool _6171 = _912.fa_rpb_tile.w > 0.0;\n    if (_6171)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _912.fa_rpb_tile.xy;\n            float param_7 = _912.fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8, _912, fa_env_smp, fa_probe_atlas) * _912.fa_rpb_tile.w);\n        }\n    }\n    if ((_6089 || _6140) || _6171)\n    {\n        spvUnsafeArray<float3, 9> param_9 = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain(_912);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 lighting(thread const SurfaceInput& i, thread const Surface& s, thread float& fa_pv_cover, thread float& fa_shadow_rmax, thread float& fa_shadow_want, thread int& fa_vsm_level, thread float& fa_vsm_fresh, thread float& fa_rt_slope, thread float3& fa_rt_tint, thread int2& fa_rt_tap_px, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, texture2d<float> fa_screen_tex, sampler fa_shadow_smp, constant fa_mesh_fs_params& _912, texture2d<float> fa_light_tex, texture2d<float> fa_light_atlas, sampler fa_env_smp, thread float3& fa_light_tint, thread bool& fa_light_is_area, thread float4& gl_FragCoord, constant fa_shadows& _2822, texture2d<float> fa_shadow_tex, thread float3& fa_world_pos, texture2d<float> fa_probe_atlas, thread float3& fa_lm, thread int& fa_cl_ndir, thread int& fa_cl_slot, thread int& fa_cl_local, constant fa_material& _6878)\n{\n    float3 _6871 = fast::normalize(s.normal);\n    float3 param = _6878.shadeColor.xyz;\n    float3 _6892 = (fa_param_color(param, _912) * toonShade) * mix(float3(1.0), s.albedo, float3(_6878.shadeFromBase));\n    float _6897 = fast::clamp(_6878.shadingToony, 0.0, 0.999000012874603271484375);\n    float3 lit = float3(0.0);\n    float3 direct = float3(0.0);\n    int _6901 = fa_light_count(fa_cl_ndir, fa_cl_local);\n    float3 _6953;\n    for (int k = 0; k < _6901; k++)\n    {\n        int param_1 = k;\n        SurfaceInput param_2 = i;\n        LightSample _6916 = fa_light_unshadowed(param_1, param_2, fa_pv_cover, fa_shadow_smp, _912, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n        float _6932 = fast::clamp((((dot(_6871, _6916.direction) + _6878.shadingShift) + 1.0) - _6897) / (2.0 - (2.0 * _6897)), 0.0, 1.0);\n        float band = _6932;\n        if (_6932 > 0.0)\n        {\n            int param_3 = k;\n            SurfaceInput param_4 = i;\n            float _6941 = fa_light_shadow(param_3, param_4, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, fa_screen_tex, fa_shadow_smp, _912, fa_light_tex, gl_FragCoord, _2822, fa_shadow_tex, fa_world_pos, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n            band *= _6941;\n        }\n        direct += (_6916.color * band);\n        if (_6916.type == 0)\n        {\n            _6953 = mix(_6892, s.albedo, float3(band));\n        }\n        else\n        {\n            _6953 = s.albedo * band;\n        }\n        lit += (_6953 * _6916.color);\n    }\n    float3 param_5 = _6871;\n    float3 param_6 = float3(0.0, 1.0, 0.0);\n    float3 param_7 = float3(0.0, -1.0, 0.0);\n    float3 _6993 = mix(fa_ambient_light(param_5, _912, fa_env_smp, fa_probe_atlas), (fa_ambient_light(param_6, _912, fa_env_smp, fa_probe_atlas) + fa_ambient_light(param_7, _912, fa_env_smp, fa_probe_atlas)) * 0.5, float3(_6878.ambientFlat)) * s.occlusion;\n    float3 param_8 = _6878.matcapColor.xyz;\n    float3 param_9 = _6878.rimColor.xyz;\n    return (lit + (_6993 * s.albedo)) + (((fa_param_color(param_8, _912) * toonMatcap) + (fa_param_color(param_9, _912) * powr(fast::clamp((1.0 - dot(_6871, i.view_dir)) + _6878.rimLift, 0.0, 1.0), fast::max(_6878.rimPower, 0.001000000047497451305389404296875)))) * (toonRim * mix(float3(1.0), direct + _6993, float3(_6878.rimLighting))));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_shadow_debug(thread const float3& color, thread const float3& world, thread int& fa_vsm_level, thread float& fa_vsm_fresh, constant fa_shadows& _2822)\n{\n    if (_2822.fa_shadow_eye.w < 0.5)\n    {\n        return color;\n    }\n    if ((_2822.fa_shadow_lcfg.y > 0.5) || (fa_vsm_level >= 0))\n    {\n        float3 paint = float3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5105 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5108;\n            if (_5105 == 0)\n            {\n                _5108 = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                float3 _5116;\n                if (_5105 == 1)\n                {\n                    _5116 = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    float3 _5124;\n                    if (_5105 == 2)\n                    {\n                        _5124 = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        float3 _5132;\n                        if (_5105 == 3)\n                        {\n                            _5132 = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            _5132 = select(float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375), float3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375), bool3(_5105 == 4));\n                        }\n                        _5124 = _5132;\n                    }\n                    _5116 = _5124;\n                }\n                _5108 = _5116;\n            }\n            paint = mix(_5108, float3(1.0), float3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, float3(0.550000011920928955078125));\n    }\n    int _5163 = int(_2822.fa_shadow_cfg.x + 0.5);\n    float _5173 = dot(world - _2822.fa_shadow_eye.xyz, _2822.fa_shadow_fwd.xyz);\n    float3 tint = float3(0.3499999940395355224609375);\n    bool _5176 = _5163 > 0;\n    bool _5185;\n    if (_5176)\n    {\n        int param = _5163 - 1;\n        _5185 = _5173 <= fa_shadow_split_at(param, _2822);\n    }\n    else\n    {\n        _5185 = _5176;\n    }\n    if (_5185)\n    {\n        tint = float3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5189 = _5163 > 1;\n        bool _5196;\n        if (_5189)\n        {\n            _5196 = _5173 > _2822.fa_shadow_split.x;\n        }\n        else\n        {\n            _5196 = _5189;\n        }\n        if (_5196)\n        {\n            tint = float3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5200 = _5163 > 2;\n        bool _5207;\n        if (_5200)\n        {\n            _5207 = _5173 > _2822.fa_shadow_split.y;\n        }\n        else\n        {\n            _5207 = _5200;\n        }\n        if (_5207)\n        {\n            tint = float3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5211 = _5163 > 3;\n        bool _5218;\n        if (_5211)\n        {\n            _5218 = _5173 > _2822.fa_shadow_split.z;\n        }\n        else\n        {\n            _5218 = _5211;\n        }\n        if (_5218)\n        {\n            tint = float3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, float3(0.550000011920928955078125));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_pv_debug(thread const float3& color, thread float& fa_pv_cover, thread float3& fa_pv_info, constant fa_mesh_fs_params& _912)\n{\n    if (_912.fa_pv.z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10329 = int(fa_pv_info.x + 0.5);\n    float3 _10333;\n    if (_10329 == 0)\n    {\n        _10333 = float3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        float3 _10340;\n        if (_10329 == 1)\n        {\n            _10340 = float3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _10340 = select(float3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625), float3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625), bool3(_10329 == 2));\n        }\n        _10333 = _10340;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(float3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10333 * (0.75 + (0.25 * fa_pv_info.z)), float3(fa_pv_info.y)), float3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_slice(thread const float4& g0, thread const float4& g1, thread const int& k, thread const float2& s, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    int _536 = int(g0.w);\n    float2 _550 = fast::clamp((s * g0.xy) - float2(0.5), float2(0.0), g0.xy - float2(1.0));\n    int2 _553 = int2(_550);\n    int2 _564 = min((_553 + int2(1)), (int2(g0.xy) - int2(1)));\n    float2 _569 = _550 - float2(_553);\n    int2 _595 = int2((k - ((k / _536) * _536)) * int(g0.x), ((k / _536) * int(g0.y)) + int(g1.w));\n    float4 _626 = float4(_569.x);\n    return mix(mix(fa_screen_tex.read(uint2((_595 + _553)), 0), fa_screen_tex.read(uint2((_595 + int2(_564.x, _553.y))), 0), _626), mix(fa_screen_tex.read(uint2((_595 + int2(_553.x, _564.y))), 0), fa_screen_tex.read(uint2((_595 + _564)), 0), _626), float4(_569.y));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_fog_read(thread const float4& g0, thread const float4& g1, thread const float2& s, thread const float& r, texture2d<float> fa_screen_tex, sampler fa_shadow_smp)\n{\n    float _672 = fast::clamp(r, 0.0, g1.y);\n    float _677;\n    if (_672 < g1.x)\n    {\n        _677 = _672 / g1.x;\n    }\n    else\n    {\n        _677 = 1.0 + (((g0.z - 1.0) * log(_672 / g1.x)) / fast::max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _702 = g0.z - 1.0;\n    int _704 = int(fast::clamp(floor(_677), 0.0, _702));\n    float _708;\n    if (_704 == 0)\n    {\n        _708 = 0.0;\n    }\n    else\n    {\n        _708 = g1.x * exp((g1.z * float(_704 - 1)) / _702);\n    }\n    float _746 = fast::clamp((_672 - _708) / fast::max((g1.x * exp((g1.z * float(_704)) / _702)) - _708, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    float4 lo = float4(0.0);\n    if (_704 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _704 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3, fa_screen_tex, fa_shadow_smp);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _704;\n    float2 param_7 = s;\n    float4 _772 = fa_fog_slice(param_4, param_5, param_6, param_7, fa_screen_tex, fa_shadow_smp);\n    float _775 = _772.w;\n    float _779 = fast::max(_775 - lo.w, 0.0);\n    float _783;\n    if (_779 > 9.9999997473787516355514526367188e-05)\n    {\n        float _787 = -_779;\n        _783 = (1.0 - exp(_787 * _746)) / (1.0 - exp(_787));\n    }\n    else\n    {\n        _783 = _746;\n    }\n    return float4(mix(lo.xyz, _772.xyz, float3(_783)), exp(-mix(lo.w, _775, _746)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_bayer4(thread const float2& frag)\n{\n    int2 _7498 = int2(frag) & int2(3);\n    int _7501 = _7498.x;\n    int _7504 = _7498.y;\n    int _7505 = _7504 & 1;\n    int _7518 = _7504 >> 1;\n    return (float((4 * ((2 * ((_7501 & 1) ^ _7505)) + _7505)) + ((2 * ((_7501 >> 1) ^ _7518)) + _7518)) + 0.5) * 0.0625;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_retro_depth(thread float3& c, constant fa_mesh_fs_params& _912, thread float4& gl_FragCoord)\n{\n    c = fast::clamp(c, float3(0.0), float3(1.0));\n    bool _7540 = _912.fa_retro.z > 0.5;\n    if (_7540)\n    {\n        float3 param = c;\n        float3 _7545 = fa_linear_to_srgb(param);\n        c = _7545;\n    }\n    float _7550 = exp2(_912.fa_retro.x) - 1.0;\n    float _7555;\n    if (_912.fa_retro.y > 0.5)\n    {\n        float _7565;\n        if (gl_FragCoord.x >= _912.fa_stereo_px.x)\n        {\n            _7565 = _912.fa_stereo_px.x;\n        }\n        else\n        {\n            _7565 = 0.0;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7565, 0.0);\n        _7555 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7555 = 0.5;\n    }\n    c = floor((c * _7550) + float3(_7555)) / float3(_7550);\n    if (_7540)\n    {\n        float3 param_2 = c;\n        float3 _7595 = fa_srgb_to_linear(param_2);\n        c = _7595;\n    }\n    return c;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _912 [[buffer(1)]], constant fa_material& _6878 [[buffer(5)]], constant fa_shadows& _2822 [[buffer(7)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_shadow_tex [[texture(1)]], texture2d<float> fa_normal_tex [[texture(2)]], texture2d<float> fa_mr_tex [[texture(3)]], texture2d<float> fa_occlusion_tex [[texture(4)]], texture2d<float> fa_emissive_tex [[texture(5)]], texture2d<float> matcapTex [[texture(6)]], texture2d<float> rimTex [[texture(7)]], texture2d<float> shadeTex [[texture(8)]], texture2d<float> fa_probe_atlas [[texture(9)]], texture2d<float> fa_light_tex [[texture(10)]], texture2d<float> fa_light_atlas [[texture(11)]], texture2d<float> fa_decal_tex [[texture(12)]], texture2d<float> fa_screen_tex [[texture(13)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], sampler fa_env_smp [[sampler(10)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float fa_shadow_rmax = 16.0;\n    float fa_shadow_want = 0.0;\n    int fa_vsm_level = -1;\n    float fa_vsm_fresh = 0.0;\n    float fa_rt_slope = 0.0;\n    float3 fa_rt_tint = float3(1.0);\n    int2 fa_rt_tap_px = int2(0);\n    int2 fa_rt_many_px = int2(-1);\n    float fa_rt_many_err = 100000002004087734272.0;\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _11669 = fast::normalize(in.fa_world_normal);\n    float3 fa_light_tint;\n    bool fa_light_is_area;\n    int fa_cl_ndir;\n    int fa_cl_slot;\n    int fa_cl_local;\n    if (!gl_FrontFacing)\n    {\n        _11669 = -_11669;\n    }\n    float2 param = in.fa_uv;\n    float2 _11060 = fa_retro_uv(param, _912, gl_FragCoord);\n    float4 _11672 = in.fa_vertex_color;\n    bool _11068 = in.fa_vertex_color.w < (-0.5);\n    if (_11068)\n    {\n        _11672 = float4(1.0);\n    }\n    bool _11075 = _912.fa_stereo_px.x > 0.0;\n    bool _11083;\n    if (_11075)\n    {\n        _11083 = gl_FragCoord.x >= _912.fa_stereo_px.x;\n    }\n    else\n    {\n        _11083 = _11075;\n    }\n    float4 _11084;\n    if (_11083)\n    {\n        _11084 = _912.fa_camera_pos_r;\n    }\n    else\n    {\n        _11084 = _912.fa_camera_pos;\n    }\n    float3 _11096 = fast::normalize(_11084.xyz - in.fa_world_pos);\n    float3 param_1 = in.fa_world_pos;\n    fa_cluster_begin(param_1, fa_rt_slope, fa_shadow_smp, _912, fa_light_tex, fa_cl_ndir, fa_cl_slot, fa_cl_local);\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _11669, in.fa_world_tangent, _11060, _11672, _11096, short(gl_FrontFacing) };\n    Surface _11104 = fa_standard_surface(param_2, fa_shadow_smp, _912, fa_light_tex, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    float3 _11700 = _11104.albedo;\n    float _11701 = _11104.alpha;\n    float3 _11702 = _11104.normal;\n    float _11703 = _11104.metallic;\n    float _11704 = _11104.roughness;\n    float _11705 = _11104.occlusion;\n    float3 _11706 = _11104.emission;\n    float _11707 = _11104.clearcoat;\n    float _11708 = _11104.clearcoat_roughness;\n    float3 _11709 = _11104.sheen_color;\n    float _11710 = _11104.sheen_roughness;\n    float _11711 = _11104.anisotropy;\n    float _11712 = _11104.anisotropy_rotation;\n    float _11713 = _11104.specular;\n    float _11714 = _11104.ior;\n    float3 _11715 = _11104.specular_color;\n    float _11716 = _11104.transmission;\n    float _11717 = _11104.thickness;\n    float3 _11718 = _11104.attenuation_color;\n    float _11719 = _11104.attenuation_distance;\n    float _11720 = _11104.hair;\n    float _11721 = _11104.hair_shift;\n    float _11722 = _11104.hair_secondary_shift;\n    float3 _11723 = _11104.hair_secondary_color;\n    float _11724 = _11104.hair_wrap;\n    float2 _11725 = _11104.hair_flow;\n    SurfaceInput param_3 = SurfaceInput{ in.fa_world_pos, _11669, in.fa_world_tangent, _11060, _11672, _11096, short(gl_FrontFacing) };\n    Surface param_4 = _11104;\n    surface(param_3, param_4, toonShade, toonMatcap, toonRim, _912, shadeTex, shadeTex_smp, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    _11700 = param_4.albedo;\n    _11701 = param_4.alpha;\n    _11702 = param_4.normal;\n    _11703 = param_4.metallic;\n    _11704 = param_4.roughness;\n    _11705 = param_4.occlusion;\n    _11706 = param_4.emission;\n    _11707 = param_4.clearcoat;\n    _11708 = param_4.clearcoat_roughness;\n    _11709 = param_4.sheen_color;\n    _11710 = param_4.sheen_roughness;\n    _11711 = param_4.anisotropy;\n    _11712 = param_4.anisotropy_rotation;\n    _11713 = param_4.specular;\n    _11714 = param_4.ior;\n    _11715 = param_4.specular_color;\n    _11716 = param_4.transmission;\n    _11717 = param_4.thickness;\n    _11718 = param_4.attenuation_color;\n    _11719 = param_4.attenuation_distance;\n    _11720 = param_4.hair;\n    _11721 = param_4.hair_shift;\n    _11722 = param_4.hair_secondary_shift;\n    _11723 = param_4.hair_secondary_color;\n    _11724 = param_4.hair_wrap;\n    _11725 = param_4.hair_flow;\n    if (_912.fa_retro_b.w > 0.0)\n    {\n        float3 param_5 = in.fa_world_pos;\n        Surface param_6 = Surface{ _11700, _11701, _11702, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725 };\n        fa_ground_blend(param_5, param_6, fa_shadow_smp, _912, fa_light_tex, fa_smp, fa_emissive_tex);\n        _11700 = param_6.albedo;\n        _11701 = param_6.alpha;\n        _11702 = param_6.normal;\n        _11703 = param_6.metallic;\n        _11704 = param_6.roughness;\n        _11705 = param_6.occlusion;\n        _11706 = param_6.emission;\n        _11707 = param_6.clearcoat;\n        _11708 = param_6.clearcoat_roughness;\n        _11709 = param_6.sheen_color;\n        _11710 = param_6.sheen_roughness;\n        _11711 = param_6.anisotropy;\n        _11712 = param_6.anisotropy_rotation;\n        _11713 = param_6.specular;\n        _11714 = param_6.ior;\n        _11715 = param_6.specular_color;\n        _11716 = param_6.transmission;\n        _11717 = param_6.thickness;\n        _11718 = param_6.attenuation_color;\n        _11719 = param_6.attenuation_distance;\n        _11720 = param_6.hair;\n        _11721 = param_6.hair_shift;\n        _11722 = param_6.hair_secondary_shift;\n        _11723 = param_6.hair_secondary_color;\n        _11724 = param_6.hair_wrap;\n        _11725 = param_6.hair_flow;\n    }\n    float3 param_7 = in.fa_world_pos;\n    float3 param_8 = _11669;\n    float3 param_9 = _11700;\n    float3 param_10 = _11702;\n    fa_apply_decals(param_7, param_8, param_9, param_10, fa_shadow_smp, _912, fa_light_tex, fa_env_smp, fa_decal_tex);\n    _11700 = param_9;\n    _11702 = param_10;\n    if (_912.fa_emissive.w < 0.5)\n    {\n        Surface param_11 = Surface{ _11700, _11701, _11702, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725 };\n        float3 param_12 = _11669;\n        fa_apply_weather(param_11, param_12, fa_footprint, fa_shadow_smp, _912, fa_light_tex, in.fa_world_pos);\n        _11700 = param_11.albedo;\n        _11701 = param_11.alpha;\n        _11702 = param_11.normal;\n        _11703 = param_11.metallic;\n        _11704 = param_11.roughness;\n        _11705 = param_11.occlusion;\n        _11706 = param_11.emission;\n        _11707 = param_11.clearcoat;\n        _11708 = param_11.clearcoat_roughness;\n        _11709 = param_11.sheen_color;\n        _11710 = param_11.sheen_roughness;\n        _11711 = param_11.anisotropy;\n        _11712 = param_11.anisotropy_rotation;\n        _11713 = param_11.specular;\n        _11714 = param_11.ior;\n        _11715 = param_11.specular_color;\n        _11716 = param_11.transmission;\n        _11717 = param_11.thickness;\n        _11718 = param_11.attenuation_color;\n        _11719 = param_11.attenuation_distance;\n        _11720 = param_11.hair;\n        _11721 = param_11.hair_shift;\n        _11722 = param_11.hair_secondary_shift;\n        _11723 = param_11.hair_secondary_color;\n        _11724 = param_11.hair_wrap;\n        _11725 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_11068)\n    {\n        float3 _11160;\n        if (_912.fa_retro.z > 0.5)\n        {\n            float3 param_13 = in.fa_vertex_color.xyz;\n            float3 _11166 = fa_srgb_to_linear(param_13);\n            _11160 = _11166;\n        }\n        else\n        {\n            _11160 = in.fa_vertex_color.xyz;\n        }\n        result = _11160;\n    }\n    else\n    {\n        if (_912.fa_emissive.w > 0.5)\n        {\n            result = _11700;\n        }\n        else\n        {\n            float3 _11185 = _11702;\n            float3 _11186 = fast::normalize(_11185);\n            bool _11192 = _912.fa_pv.y > 0.5;\n            bool _11198;\n            if (_11192)\n            {\n                _11198 = in.fa_lm.z <= 0.5;\n            }\n            else\n            {\n                _11198 = _11192;\n            }\n            if (_11198)\n            {\n                float3 param_14 = _11186;\n                float3 param_15 = _11096;\n                fa_pv_apply(param_14, param_15, fa_pv_light, fa_pv_cover, fa_pv_info, fa_shadow_smp, _912, fa_light_tex, fa_env_smp, in.fa_world_pos, fa_probe_atlas);\n            }\n            _11702 = _11186;\n            SurfaceInput param_16 = SurfaceInput{ in.fa_world_pos, _11669, in.fa_world_tangent, _11060, _11672, _11096, short(gl_FrontFacing) };\n            Surface param_17 = Surface{ _11700, _11701, _11186, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712, _11713, _11714, _11715, _11716, _11717, _11718, _11719, _11720, _11721, _11722, _11723, _11724, _11725 };\n            float3 _11213 = lighting(param_16, param_17, fa_pv_cover, fa_shadow_rmax, fa_shadow_want, fa_vsm_level, fa_vsm_fresh, fa_rt_slope, fa_rt_tint, fa_rt_tap_px, toonShade, toonMatcap, toonRim, fa_screen_tex, fa_shadow_smp, _912, fa_light_tex, fa_light_atlas, fa_env_smp, fa_light_tint, fa_light_is_area, gl_FragCoord, _2822, fa_shadow_tex, in.fa_world_pos, fa_probe_atlas, in.fa_lm, fa_cl_ndir, fa_cl_slot, fa_cl_local, _6878);\n            result = _11213;\n        }\n    }\n    if (!_11068)\n    {\n        result += _11706;\n    }\n    float3 param_18 = result;\n    float3 param_19 = in.fa_world_pos;\n    float3 _11228 = fa_shadow_debug(param_18, param_19, fa_vsm_level, fa_vsm_fresh, _2822);\n    result = _11228;\n    float3 param_20 = _11228;\n    result = fa_pv_debug(param_20, fa_pv_cover, fa_pv_info, _912);\n    bool _11234 = _912.fa_fog.w > 0.0;\n    bool _11241;\n    if (!_11234)\n    {\n        _11241 = _912.fa_fog_b.y > 0.0;\n    }\n    else\n    {\n        _11241 = _11234;\n    }\n    if (_11241)\n    {\n        bool _11257;\n        if (_11075)\n        {\n            _11257 = gl_FragCoord.x >= _912.fa_stereo_px.x;\n        }\n        else\n        {\n            _11257 = _11075;\n        }\n        float4 _11258;\n        if (_11257)\n        {\n            _11258 = _912.fa_camera_pos_r;\n        }\n        else\n        {\n            _11258 = _912.fa_camera_pos;\n        }\n        float3 _11268 = in.fa_world_pos - _11258.xyz;\n        float _11274 = dot(_11268, _912.fa_fog_c.xyz);\n        bool _11278 = _912.fa_fog_c.w > 0.5;\n        float _11279;\n        if (_11278)\n        {\n            _11279 = _11274;\n        }\n        else\n        {\n            _11279 = length(_11268);\n        }\n        float _11291 = _11279 - _912.fa_fog_b.x;\n        if (_11291 > 0.0)\n        {\n            float _11300 = _912.fa_fog.w * _11291;\n            float tau = _11300 * _11300;\n            if (_912.fa_fog_b.y > 0.0)\n            {\n                float _11316;\n                if (_11278)\n                {\n                    _11316 = in.fa_world_pos.y - (_912.fa_fog_c.y * _11274);\n                }\n                else\n                {\n                    bool _11336;\n                    if (_11075)\n                    {\n                        _11336 = gl_FragCoord.x >= _912.fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11336 = _11075;\n                    }\n                    float4 _11337;\n                    if (_11336)\n                    {\n                        _11337 = _912.fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11337 = _912.fa_camera_pos;\n                    }\n                    _11316 = _11337.y;\n                }\n                float _11356 = mix(_11316, in.fa_world_pos.y, fast::clamp(_912.fa_fog_b.x / _11279, 0.0, 1.0));\n                float _11360 = in.fa_world_pos.y - _11356;\n                float _11365 = _11356 - _912.fa_fog_b.z;\n                float _11370 = in.fa_world_pos.y - _912.fa_fog_b.z;\n                bool _11373 = _11365 <= 0.0;\n                bool _11374 = !_11373;\n                bool _11380;\n                if (_11374)\n                {\n                    _11380 = _912.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11380 = _11373;\n                }\n                float _11381;\n                if (_11380)\n                {\n                    _11381 = _912.fa_fog_b.y;\n                }\n                else\n                {\n                    _11381 = _912.fa_fog_b.y * exp(-fast::min(_912.fa_fog_b.w * _11365, 80.0));\n                }\n                bool _11408;\n                if (_11374)\n                {\n                    _11408 = _912.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11408 = _11373;\n                }\n                float _11409;\n                if (_11408)\n                {\n                    _11409 = _912.fa_fog_b.y * _11365;\n                }\n                else\n                {\n                    _11409 = (_912.fa_fog_b.y * (1.0 - exp(-fast::min(_912.fa_fog_b.w * _11365, 80.0)))) / _912.fa_fog_b.w;\n                }\n                bool _11434 = _11370 <= 0.0;\n                bool _11441;\n                if (!_11434)\n                {\n                    _11441 = _912.fa_fog_b.w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11441 = _11434;\n                }\n                float _11442;\n                if (_11441)\n                {\n                    _11442 = _912.fa_fog_b.y * _11370;\n                }\n                else\n                {\n                    _11442 = (_912.fa_fog_b.y * (1.0 - exp(-fast::min(_912.fa_fog_b.w * _11370, 80.0)))) / _912.fa_fog_b.w;\n                }\n                float _11469;\n                if (abs(_11360) < 0.001000000047497451305389404296875)\n                {\n                    _11469 = _11381;\n                }\n                else\n                {\n                    _11469 = (_11442 - _11409) / _11360;\n                }\n                tau += (_11291 * fast::max(_11469, 0.0));\n            }\n            float f = 1.0 - exp(-fast::clamp(tau, 0.0, 80.0));\n            if (_912.fa_retro.w > 0.5)\n            {\n                f = fast::clamp((_11279 - _912.fa_retro_b.x) / fast::max(_912.fa_retro_b.y - _912.fa_retro_b.x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, _912.fa_fog.xyz, float3(fast::clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (_912.fa_fg0.x > 0.0)\n    {\n        bool _11563;\n        if (_11075)\n        {\n            _11563 = gl_FragCoord.x >= _912.fa_stereo_px.x;\n        }\n        else\n        {\n            _11563 = _11075;\n        }\n        float4 _11564;\n        if (_11563)\n        {\n            _11564 = _912.fa_camera_pos_r;\n        }\n        else\n        {\n            _11564 = _912.fa_camera_pos;\n        }\n        float4 param_21 = _912.fa_fg0;\n        float4 param_22 = _912.fa_fg1;\n        float2 param_23 = (gl_FragCoord.xy - _912.fa_fg_rect.xy) * _912.fa_fg_rect.zw;\n        float param_24 = length(in.fa_world_pos - _11564.xyz);\n        float4 _11584 = fa_fog_read(param_21, param_22, param_23, param_24, fa_screen_tex, fa_shadow_smp);\n        result = (((result - fa_fog_behind) * _11584.w) + (_11584.xyz * fast::clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (_912.fa_retro.x > 0.0)\n    {\n        float3 param_25 = result;\n        float3 _11607 = fa_retro_depth(param_25, _912, gl_FragCoord);\n        result = _11607;\n    }\n    out.fa_frag_color = float4(result, _11701);\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _427;\n    if (h <= (-3))\n    {\n        _427 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _427 = h;\n    }\n    return _427;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _441)\n{\n    int param = int(_441.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    int _450 = fa_morph_header(fa_anim_header, _441);\n    if (_450 < 0)\n    {\n        return;\n    }\n    int param = _450;\n    float4 _459 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _465 = min(int(_459.x), 64);\n    int _469 = int(_459.y);\n    int _474 = max(int(_459.z), 1);\n    int _478 = int(_459.w);\n    int _481 = _478 & 1;\n    int _482 = 1 + _481;\n    int _486 = _482 + ((_478 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _469)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _525;\n    for (int i = 0; i < _465; i++)\n    {\n        int param_1 = (_450 + 1) + (i >> 1);\n        float4 _520 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _525 = _520.xy;\n        }\n        else\n        {\n            _525 = _520.zw;\n        }\n        int _543 = ((int(_525.x) * _469) + int(gl_VertexIndex)) * _486;\n        int param_2 = _543;\n        int param_3 = _474;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _525.y);\n        if (shading)\n        {\n            if (_481 != 0)\n            {\n                int param_4 = _543 + 1;\n                int param_5 = _474;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _525.y);\n            }\n            if ((_478 & 2) != 0)\n            {\n                int param_6 = _543 + _482;\n                int param_7 = _474;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _525.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _602 = tangent;\n    float3 _604 = _602.xyz + dt;\n    tangent.x = _604.x;\n    tangent.y = _604.y;\n    tangent.z = _604.z;\n    bool _618;\n    if (shading)\n    {\n        _618 = int(_441.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _618 = shading;\n    }\n    if (_618)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_478 & 2) != 0)\n        {\n            float4 _634 = tangent;\n            float4 _636 = tangent;\n            float4 _641 = tangent;\n            float3 _643 = _641.xyz * rsqrt(fast::max(dot(_634.xyz, _636.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _643.x;\n            tangent.y = _643.y;\n            tangent.z = _643.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _441, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _107)\n{\n    float3 _262 = cross(model[1].xyz, model[2].xyz);\n    float _266 = (dot(model[0].xyz, _262) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_262 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _266, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _266), texcoord0 * _107.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex)\n{\n    bool _115 = _107.fa_stereo.x > 0.5;\n    bool _125;\n    if (_115)\n    {\n        _125 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _107.fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _107.fa_view_proj;\n    }\n    return _127;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex, constant fa_material_vs& _341)\n{\n    float _345 = fast::max(_341.outlineWidth, 0.0);\n    float _349 = length(v.world_normal);\n    if ((_345 <= 0.0) || (_349 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_349)) * _345);\n    return fa_view_proj_eye(_107, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _107)\n{\n    bool _144 = _107.fa_retro.x > 0.0;\n    bool _151;\n    if (_144)\n    {\n        _151 = p.w > 0.0;\n    }\n    else\n    {\n        _151 = _144;\n    }\n    if (_151)\n    {\n        float2 _164 = float2(_107.fa_retro.x * _107.fa_retro.y, _107.fa_retro.x) * 0.5;\n        float4 _165 = p;\n        float _168 = p.w;\n        float _179 = p.w;\n        float2 _180 = (floor(((_165.xy / float2(_168)) * _164) + float2(0.5)) / _164) * _179;\n        p.x = _180.x;\n        p.y = _180.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _107)\n{\n    float2 _192;\n    if (_107.fa_retro.z > 0.5)\n    {\n        _192 = uv * p.w;\n    }\n    else\n    {\n        _192 = uv;\n    }\n    return _192;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _107, thread uint& gl_InstanceIndex, constant fa_material_vs& _341, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _675 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _107);\n    float3 _893 = _675.world_pos;\n    fa_world_pos = _893;\n    fa_world_normal = _675.world_normal;\n    fa_world_tangent = _675.world_tangent;\n    fa_vertex_color = _675.color;\n    float4 clip = fa_view_proj_eye(_107, gl_InstanceIndex) * float4(_893, 1.0);\n    if (_107.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _675;\n        float4 param_7 = clip;\n        float3 param_8 = _893;\n        float4 _716 = fa_outline_hull(param_6, param_7, param_8, _107, gl_InstanceIndex, _341);\n        clip = _716;\n        fa_vertex_color = float4(_341.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _727 = fa_retro_snap(param_9, _107);\n    clip = _727;\n    float2 param_10 = _675.uv;\n    float4 param_11 = _727;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _107);\n    float inside = 1.0;\n    if (_107.fa_stereo.x > 0.5)\n    {\n        float _746 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _914 = clip;\n        inside = _914.w + (_746 * _914.x);\n        _914.x = (0.5 * _914.x) + ((0.5 * _746) * _914.w);\n        clip = _914;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _107 [[buffer(0)]], constant fa_skin& _441 [[buffer(3)]], constant fa_material_vs& _341 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _441, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8, fa_inst_tint, _107, gl_InstanceIndex, _341, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_103",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_311",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_414",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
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
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float3 fa_lm [[user(locn5)]];\n    float4 gl_Position [[position]];\n    float gl_ClipDistance [[clip_distance]] [1];\n    float gl_ClipDistance_0 [[user(clip0)]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _229 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_229 >> 16) & 255), float((_229 >> 8) & 255), float(_229 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _689;\n    if (h <= (-3))\n    {\n        _689 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _689 = h;\n    }\n    return _689;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _457)\n{\n    int param = int(_457.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _709 = fa_morph_header(fa_anim_header, _457);\n    if (_709 < 0)\n    {\n        return;\n    }\n    int param = _709;\n    float4 _718 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _724 = min(int(_718.x), 64);\n    int _728 = int(_718.y);\n    int _733 = max(int(_718.z), 1);\n    int _737 = int(_718.w);\n    int _740 = _737 & 1;\n    int _741 = 1 + _740;\n    int _745 = _741 + ((_737 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _728)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _784;\n    for (int i = 0; i < _724; i++)\n    {\n        int param_1 = (_709 + 1) + (i >> 1);\n        float4 _779 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _784 = _779.xy;\n        }\n        else\n        {\n            _784 = _779.zw;\n        }\n        int _802 = ((int(_784.x) * _728) + int(gl_VertexIndex)) * _745;\n        int param_2 = _802;\n        int param_3 = _733;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _784.y);\n        if (shading)\n        {\n            if (_740 != 0)\n            {\n                int param_4 = _802 + 1;\n                int param_5 = _733;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _784.y);\n            }\n            if ((_737 & 2) != 0)\n            {\n                int param_6 = _802 + _741;\n                int param_7 = _733;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _784.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _861 = tangent;\n    float3 _863 = _861.xyz + dt;\n    tangent.x = _863.x;\n    tangent.y = _863.y;\n    tangent.z = _863.z;\n    bool _877;\n    if (shading)\n    {\n        _877 = int(_457.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _877 = shading;\n    }\n    if (_877)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_737 & 2) != 0)\n        {\n            float4 _893 = tangent;\n            float4 _895 = tangent;\n            float4 _900 = tangent;\n            float3 _902 = _900.xyz * rsqrt(fast::max(dot(_893.xyz, _895.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _902.x;\n            tangent.y = _902.y;\n            tangent.z = _902.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _423 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _423) & 65535u);\n    return float((weights[i >> 1] >> _423) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _457)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_457.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _470 = int(_457.fa_skin_layout.x);\n    if (_470 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _487 = as_type<float>(weights[i]);\n            int _500 = base + ((int(joints[i]) + ((_487 < 0.0) ? 256 : 0)) * 3);\n            float _503 = abs(_487);\n            int param = _500;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _503);\n            int param_1 = _500 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _503);\n            int param_2 = _500 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _503);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _470)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _554 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_554 == 0.0)\n            {\n                break;\n            }\n            int _565 = base + (param_6 * 3);\n            total += _554;\n            int param_7 = _565;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _554);\n            int param_8 = _565 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _554);\n            int param_9 = _565 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _554);\n        }\n        if ((_470 < 8) && (total > 0.0))\n        {\n            float4 _603 = float4(total);\n            r0 /= _603;\n            r1 /= _603;\n            r2 /= _603;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _123)\n{\n    float3 _277 = cross(model[1].xyz, model[2].xyz);\n    float _281 = (dot(model[0].xyz, _277) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_277 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _281, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _281), texcoord0 * _123.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex)\n{\n    bool _130 = _123.fa_stereo.x > 0.5;\n    bool _140;\n    if (_130)\n    {\n        _140 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _140 = _130;\n    }\n    float4x4 _142;\n    if (_140)\n    {\n        _142 = _123.fa_view_proj_r;\n    }\n    else\n    {\n        _142 = _123.fa_view_proj;\n    }\n    return _142;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex, constant fa_material_vs& _356)\n{\n    float _360 = fast::max(_356.outlineWidth, 0.0);\n    float _364 = length(v.world_normal);\n    if ((_360 <= 0.0) || (_364 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_364)) * _360);\n    return fa_view_proj_eye(_123, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _123)\n{\n    bool _159 = _123.fa_retro.x > 0.0;\n    bool _166;\n    if (_159)\n    {\n        _166 = p.w > 0.0;\n    }\n    else\n    {\n        _166 = _159;\n    }\n    if (_166)\n    {\n        float2 _179 = float2(_123.fa_retro.x * _123.fa_retro.y, _123.fa_retro.x) * 0.5;\n        float4 _180 = p;\n        float _183 = p.w;\n        float _194 = p.w;\n        float2 _195 = (floor(((_180.xy / float2(_183)) * _179) + float2(0.5)) / _179) * _194;\n        p.x = _195.x;\n        p.y = _195.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _123)\n{\n    float2 _207;\n    if (_123.fa_retro.z > 0.5)\n    {\n        _207 = uv * p.w;\n    }\n    else\n    {\n        _207 = uv;\n    }\n    return _207;\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_shade_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _123, thread uint& gl_InstanceIndex, constant fa_material_vs& _356, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float4& gl_Position, thread float (&gl_ClipDistance)[1])\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _934 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _123);\n    float3 _1165 = _934.world_pos;\n    fa_world_pos = _1165;\n    fa_world_normal = _934.world_normal;\n    fa_world_tangent = _934.world_tangent;\n    fa_vertex_color = _934.color;\n    float4 clip = fa_view_proj_eye(_123, gl_InstanceIndex) * float4(_1165, 1.0);\n    if (_123.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _934;\n        float4 param_7 = clip;\n        float3 param_8 = _1165;\n        float4 _975 = fa_outline_hull(param_6, param_7, param_8, _123, gl_InstanceIndex, _356);\n        clip = _975;\n        fa_vertex_color = float4(_356.outlineColor.xyz, -1.0);\n    }\n    float4 param_9 = clip;\n    float4 _986 = fa_retro_snap(param_9, _123);\n    clip = _986;\n    float2 param_10 = _934.uv;\n    float4 param_11 = _986;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _123);\n    float inside = 1.0;\n    if (_123.fa_stereo.x > 0.5)\n    {\n        float _1005 = ((int(gl_InstanceIndex) & 1) != 0) ? 1.0 : (-1.0);\n        float4 _1198 = clip;\n        inside = _1198.w + (_1005 * _1198.x);\n        _1198.x = (0.5 * _1198.x) + ((0.5 * _1005) * _1198.w);\n        clip = _1198;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _123 [[buffer(0)]], constant fa_skin& _457 [[buffer(3)]], constant fa_material_vs& _356 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1042 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1042;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _457, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1042;\n    float4x4 _1122 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _457);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1122;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11, fa_inst_tint, _123, gl_InstanceIndex, _356, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.gl_Position, out.gl_ClipDistance);\n    out.fa_lm = float3(0.0);\n    out.gl_ClipDistance_0 = out.gl_ClipDistance[0];\n    return out;\n}\n\n",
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
            "inst_name": "_119",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_326",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_430",
            "msl_buffer_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_912",
            "msl_buffer_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2822",
            "msl_buffer_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 192,
            "struct_name": "fa_material",
            "inst_name": "_6878",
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
      "fs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\n// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()\ntemplate<typename Tx, typename Ty>\ninline Tx mod(Tx x, Ty y)\n{\n    return x - y * floor(x / y);\n}\n\nstruct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    short front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct fa_mesh_fs_params\n{\n    float4 fa_camera_pos;\n    float4 fa_ambient;\n    float4 fa_base_color;\n    float4 fa_emissive;\n    float4 fa_model_emissive;\n    float4 fa_pbr;\n    float4 fa_maps;\n    float4 fa_fog;\n    float4 fa_fog_b;\n    float4 fa_fog_c;\n    float4 fa_counts;\n    float4 fa_env_sky;\n    float4 fa_env_horizon;\n    float4 fa_time;\n    float4 fa_cl_vpx;\n    float4 fa_cl_vpy;\n    float4 fa_cl_vpw;\n    float4 fa_cl_fwd;\n    float4 fa_cl_grid;\n    float4 fa_cl_info;\n    float4 fa_layers_a;\n    float4 fa_layers_b;\n    float4 fa_layers_c;\n    float4 fa_layers_d;\n    float4 fa_ct_a;\n    float4 fa_ct_b;\n    float4 fa_ct_vpx;\n    float4 fa_ct_vpy;\n    float4 fa_ct_vpw;\n    float4 fa_ct_fwd;\n    float4 fa_tr_a;\n    float4 fa_tr_b;\n    float4 fa_probe_sh[9];\n    float4 fa_atlas;\n    float4 fa_rpa_tile;\n    float4 fa_rpa_pos;\n    float4 fa_rpa_bx;\n    float4 fa_rpa_by;\n    float4 fa_rpa_bz;\n    float4 fa_rpb_tile;\n    float4 fa_rpb_pos;\n    float4 fa_rpb_bx;\n    float4 fa_rpb_by;\n    float4 fa_rpb_bz;\n    float4 fa_gi;\n    float4 fa_gi_px;\n    float4 fa_pv;\n    float4 fa_retro;\n    float4 fa_retro_b;\n    float4 fa_layers_e;\n    float4 fa_layers_f;\n    float4 fa_leaf_a;\n    float4 fa_leaf_b;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_vt[5];\n    float4 fa_weather3;\n    float4 fa_weather4;\n    float4 fa_camera_pos_r;\n    float4 fa_stereo_px;\n    float4 fa_fg0;\n    float4 fa_fg1;\n    float4 fa_fg_rect;\n};\n\nstruct main0_out\n{\n    float4 fa_frag_color [[color(0)]];\n    float2 fa_frag_velocity [[color(1)]];\n};\n\nstruct main0_in\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n};\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_load()\n{\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_world_footprint(thread float3& fa_world_pos)\n{\n    return fast::max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv(thread const float2& uv, constant fa_mesh_fs_params& _236, thread float4& gl_FragCoord)\n{\n    float2 _734;\n    if (_236.fa_retro_b.z > 0.5)\n    {\n        _734 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _734 = uv;\n    }\n    return _734;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_texel(thread const int& t, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    return fa_light_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_page(thread const float4& info, thread const float2& uv, thread const int& level0, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float _286;\n    if (info.x < 0.0)\n    {\n        _286 = (-1.0) - info.x;\n    }\n    else\n    {\n        _286 = info.x;\n    }\n    int _297 = int(_286);\n    int param = _297 + (level0 >> 1);\n    float4 _304 = fa_vt_texel(param, fa_light_tex, fa_shadow_smp);\n    float2 _309;\n    if ((level0 & 1) == 0)\n    {\n        _309 = _304.xy;\n    }\n    else\n    {\n        _309 = _304.zw;\n    }\n    float2 _328 = fast::max(floor(info.yz * exp2(-float(level0))), float2(1.0));\n    float2 _331 = fract(uv);\n    float2 _346 = fast::min(floor((_331 * _328) * float2(0.0078125)), ceil(_328 * float2(0.0078125)) - float2(1.0));\n    int _362 = (int(_309.x) + (int(_346.y) * int(_309.y))) + int(_346.x);\n    int param_1 = (_297 + 8) + (_362 >> 2);\n    float4 _371 = fa_vt_texel(param_1, fa_light_tex, fa_shadow_smp);\n    int _374 = _362 & 3;\n    float _378;\n    if (_374 == 0)\n    {\n        _378 = _371.x;\n    }\n    else\n    {\n        float _386;\n        if (_374 == 1)\n        {\n            _386 = _371.y;\n        }\n        else\n        {\n            float _394;\n            if (_374 == 2)\n            {\n                _394 = _371.z;\n            }\n            else\n            {\n                _394 = _371.w;\n            }\n            _386 = _394;\n        }\n        _378 = _386;\n    }\n    float _408 = fast::max(_378 - 1.0, 0.0);\n    float _413 = floor(_408 * 0.000244140625);\n    float _418 = _408 - (_413 * 4096.0);\n    float _423 = floor(_418 * 0.015625);\n    float2 _439 = fast::max(floor(info.yz * exp2(-_413)), float2(1.0));\n    return float4((((float2(_418 - (_423 * 64.0), _423) * 136.0) + float2(4.0)) + fast::clamp((_331 * _439) - (fast::min(floor(_346 * exp2(float(level0) - _413)), ceil(_439 * float2(0.0078125)) - float2(1.0)) * 128.0), float2(-3.5), float2(131.5))) / float2(info.w), _439 / float2(info.w));\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_vt_taps(thread const float4& info, thread const float2& uv, thread const float2& dx, thread const float2& dy, thread const float& bias0, thread float4& fine, thread float4& coarse, thread float& weight, texture2d<float> fa_light_tex, sampler fa_shadow_smp)\n{\n    float2 _496 = dx * info.yz;\n    float2 _501 = dy * info.yz;\n    float _505 = dot(_496, _496);\n    float _509 = dot(_501, _501);\n    float _531 = fast::max(floor(log2(fast::max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _541 = fast::clamp((0.5 * log2(fast::max(fast::max(fast::min(_505, _509), fast::max(_505, _509) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias0, 0.0, _531);\n    float _544 = floor(_541);\n    weight = _541 - _544;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_544);\n    fine = fa_vt_page(param, param_1, param_2, fa_light_tex, fa_shadow_smp);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(fast::min(_544 + 1.0, _531));\n    coarse = fa_vt_page(param_3, param_4, param_5, fa_light_tex, fa_shadow_smp);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_grad(thread const float2& dx, thread const float2& dy, thread const float4& tap, thread const float& side)\n{\n    float2 _571 = dx * tap.zw;\n    float2 _576 = dy * tap.zw;\n    float _584 = fast::max(length(_571), length(_576)) * side;\n    float _588;\n    if (_584 > 4.0)\n    {\n        _588 = 4.0 / _584;\n    }\n    else\n    {\n        _588 = 1.0;\n    }\n    return float4(_571 * _588, _576 * _588);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_vt_tint(thread const float4& info, thread const float4& tap, thread const float& alpha)\n{\n    float2 _630 = mod((tap.xy * info.w) - float2(4.0), float2(136.0));\n    float2 _636 = fast::min(_630, float2(128.0) - _630);\n    return float4(select(float3(0.5) + (cos((float3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + float3(floor(log2(info.y / fast::max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5), float3(0.0), bool3(fast::min(_636.x, _636.y) < 2.0)), alpha);\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_fix_of(thread const float& _packed, thread const float& scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_linear_to_srgb(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix((powr(c, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, float3(0.003130800090730190277099609375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_srgb_to_linear(thread float3& c)\n{\n    c = fast::max(c, float3(0.0));\n    return mix(powr((c + float3(0.054999999701976776123046875)) * float3(0.947867333889007568359375), float3(2.400000095367431640625)), c * float3(0.077399380505084991455078125), step(c, float3(0.040449999272823333740234375)));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tex_fix(thread float3& c, thread const float& mode)\n{\n    if (mode > 1.5)\n    {\n        float3 param = c;\n        float3 _718 = fa_linear_to_srgb(param);\n        c = _718;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            float3 param_1 = c;\n            float3 _726 = fa_srgb_to_linear(param_1);\n            c = _726;\n        }\n    }\n    return c;\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_tangent_normal(thread const SurfaceInput& i, thread const float3& m)\n{\n    float3 _115;\n    if (bool(i.front_facing))\n    {\n        _115 = i.world_normal;\n    }\n    else\n    {\n        _115 = -i.world_normal;\n    }\n    float3 _139 = fast::normalize(i.world_tangent.xyz - (_115 * dot(_115, i.world_tangent.xyz)));\n    float3 _167 = fast::normalize(((_139 * m.x) + ((cross(_115, _139) * i.world_tangent.w) * m.y)) + (_115 * m.z));\n    float3 _170;\n    if (bool(i.front_facing))\n    {\n        _170 = _167;\n    }\n    else\n    {\n        _170 = -_167;\n    }\n    return _170;\n}\n\nstatic inline __attribute__((always_inline))\nSurface fa_standard_surface(thread const SurfaceInput& i, constant fa_mesh_fs_params& _236, texture2d<float> fa_light_tex, sampler fa_shadow_smp, texture2d<float> fa_tex, sampler fa_smp, texture2d<float> fa_normal_tex, texture2d<float> fa_mr_tex, texture2d<float> fa_occlusion_tex, texture2d<float> fa_emissive_tex)\n{\n    float2 _761 = dfdx(i.uv);\n    float2 _765 = dfdy(i.uv);\n    float4 base_t;\n    if (_236.fa_vt[0].z > 0.5)\n    {\n        float4 param = _236.fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _761;\n        float2 param_3 = _765;\n        float param_4 = _236.fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, fa_light_tex, fa_shadow_smp);\n        float2 param_8 = _761;\n        float2 param_9 = _765;\n        float4 param_10 = param_5;\n        float param_11 = _236.fa_vt[0].w;\n        float4 _806 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _761;\n        float2 param_13 = _765;\n        float4 param_14 = param_6;\n        float param_15 = _236.fa_vt[0].w;\n        float4 _817 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(fa_tex.sample(fa_smp, param_5.xy, gradient2d(_806.xy, _806.zw)), fa_tex.sample(fa_smp, param_6.xy, gradient2d(_817.xy, _817.zw)), float4(param_7));\n        if (_236.fa_vt[0].x < 0.0)\n        {\n            float4 param_16 = _236.fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.sample(fa_smp, i.uv, bias(_236.fa_env_horizon.w));\n    }\n    float param_19 = _236.fa_maps.w;\n    float param_20 = 1.0;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _876 = fa_tex_fix(param_21, param_22);\n    float4 _2036 = base_t;\n    _2036.x = _876.x;\n    _2036.y = _876.y;\n    _2036.z = _876.z;\n    base_t = _2036;\n    float4 _891 = (_2036 * _236.fa_base_color) * i.vertex_color;\n    float3 _1966 = i.world_normal;\n    float2 _1989 = float2(0.0);\n    if (_236.fa_maps.z > 0.5)\n    {\n        float2 _913 = dfdx(i.uv);\n        float2 _917 = dfdy(i.uv);\n        float4 normal_t;\n        if (_236.fa_vt[1].z > 0.5)\n        {\n            float4 param_23 = _236.fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _913;\n            float2 param_26 = _917;\n            float param_27 = _236.fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, fa_light_tex, fa_shadow_smp);\n            float2 param_31 = _913;\n            float2 param_32 = _917;\n            float4 param_33 = param_28;\n            float param_34 = _236.fa_vt[1].w;\n            float4 _956 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _913;\n            float2 param_36 = _917;\n            float4 param_37 = param_29;\n            float param_38 = _236.fa_vt[1].w;\n            float4 _967 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(fa_normal_tex.sample(fa_smp, param_28.xy, gradient2d(_956.xy, _956.zw)), fa_normal_tex.sample(fa_smp, param_29.xy, gradient2d(_967.xy, _967.zw)), float4(param_30));\n            if (_236.fa_vt[1].x < 0.0)\n            {\n                float4 param_39 = _236.fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.sample(fa_smp, i.uv, bias(_236.fa_env_horizon.w));\n        }\n        float param_42 = _236.fa_maps.w;\n        float param_43 = 16.0;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _1026 = fa_tex_fix(param_44, param_45);\n        float3 m = (_1026 * 2.0) - float3(1.0);\n        bool _1033 = _236.fa_layers_f.w > 0.5;\n        bool _1040;\n        if (_1033)\n        {\n            _1040 = _236.fa_layers_e.x > 0.0;\n        }\n        else\n        {\n            _1040 = _1033;\n        }\n        if (_1040)\n        {\n            _1989 = m.xy;\n        }\n        else\n        {\n            float3 _1049 = m;\n            float2 _1051 = _1049.xy * _236.fa_maps.x;\n            float3 _2045 = _1049;\n            _2045.x = _1051.x;\n            _2045.y = _1051.y;\n            m = _2045;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _2045;\n            _1966 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1065 = dfdx(i.uv);\n    float2 _1069 = dfdy(i.uv);\n    float4 mrt;\n    if (_236.fa_vt[2].z > 0.5)\n    {\n        float4 param_48 = _236.fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1065;\n        float2 param_51 = _1069;\n        float param_52 = _236.fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, fa_light_tex, fa_shadow_smp);\n        float2 param_56 = _1065;\n        float2 param_57 = _1069;\n        float4 param_58 = param_53;\n        float param_59 = _236.fa_vt[2].w;\n        float4 _1108 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1065;\n        float2 param_61 = _1069;\n        float4 param_62 = param_54;\n        float param_63 = _236.fa_vt[2].w;\n        float4 _1119 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(fa_mr_tex.sample(fa_smp, param_53.xy, gradient2d(_1108.xy, _1108.zw)), fa_mr_tex.sample(fa_smp, param_54.xy, gradient2d(_1119.xy, _1119.zw)), float4(param_55));\n        if (_236.fa_vt[2].x < 0.0)\n        {\n            float4 param_64 = _236.fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.sample(fa_smp, i.uv, bias(_236.fa_env_horizon.w));\n    }\n    float param_67 = _236.fa_maps.w;\n    float param_68 = 64.0;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1177 = fa_tex_fix(param_69, param_70);\n    float4 _2049 = mrt;\n    _2049.x = _1177.x;\n    _2049.y = _1177.y;\n    _2049.z = _1177.z;\n    mrt = _2049;\n    float2 _1202 = dfdx(i.uv);\n    float2 _1206 = dfdy(i.uv);\n    float4 occ_t;\n    if (_236.fa_vt[3].z > 0.5)\n    {\n        float4 param_71 = _236.fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1202;\n        float2 param_74 = _1206;\n        float param_75 = _236.fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, fa_light_tex, fa_shadow_smp);\n        float2 param_79 = _1202;\n        float2 param_80 = _1206;\n        float4 param_81 = param_76;\n        float param_82 = _236.fa_vt[3].w;\n        float4 _1245 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1202;\n        float2 param_84 = _1206;\n        float4 param_85 = param_77;\n        float param_86 = _236.fa_vt[3].w;\n        float4 _1256 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(fa_occlusion_tex.sample(fa_smp, param_76.xy, gradient2d(_1245.xy, _1245.zw)), fa_occlusion_tex.sample(fa_smp, param_77.xy, gradient2d(_1256.xy, _1256.zw)), float4(param_78));\n        if (_236.fa_vt[3].x < 0.0)\n        {\n            float4 param_87 = _236.fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.sample(fa_smp, i.uv, bias(_236.fa_env_horizon.w));\n    }\n    float param_90 = _236.fa_maps.w;\n    float param_91 = 256.0;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1316 = fa_tex_fix(param_92, param_93);\n    float2 _1328 = dfdx(i.uv);\n    float2 _1332 = dfdy(i.uv);\n    float4 emissive_t;\n    if (_236.fa_vt[4].z > 0.5)\n    {\n        float4 param_94 = _236.fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1328;\n        float2 param_97 = _1332;\n        float param_98 = _236.fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101, fa_light_tex, fa_shadow_smp);\n        float2 param_102 = _1328;\n        float2 param_103 = _1332;\n        float4 param_104 = param_99;\n        float param_105 = _236.fa_vt[4].w;\n        float4 _1371 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1328;\n        float2 param_107 = _1332;\n        float4 param_108 = param_100;\n        float param_109 = _236.fa_vt[4].w;\n        float4 _1382 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(fa_emissive_tex.sample(fa_smp, param_99.xy, gradient2d(_1371.xy, _1371.zw)), fa_emissive_tex.sample(fa_smp, param_100.xy, gradient2d(_1382.xy, _1382.zw)), float4(param_101));\n        if (_236.fa_vt[4].x < 0.0)\n        {\n            float4 param_110 = _236.fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.sample(fa_smp, i.uv, bias(_236.fa_env_horizon.w));\n    }\n    if (_236.fa_retro_b.w > 0.0)\n    {\n        emissive_t = float4(1.0);\n    }\n    float param_113 = _236.fa_maps.w;\n    float param_114 = 4.0;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1452 = fa_tex_fix(param_115, param_116);\n    float _1971 = _236.fa_layers_a.x;\n    float _1972 = _236.fa_layers_a.y;\n    float _1975 = _236.fa_layers_a.z;\n    float _1974 = _236.fa_layers_b.w;\n    float _1977 = _236.fa_layers_c.x;\n    if (_236.fa_layers_c.z > 0.5)\n    {\n        if (mod(_236.fa_layers_c.z, 2.0) > 0.5)\n        {\n            _1971 *= _1316.y;\n            _1972 *= _1316.z;\n            _1974 *= occ_t.w;\n        }\n        if (_236.fa_layers_c.z > 1.5)\n        {\n            _1975 *= mrt.x;\n            _1977 *= mrt.w;\n        }\n    }\n    return Surface{ _891.xyz, _891.w, _1966, fast::clamp(_236.fa_pbr.x * _1177.z, 0.0, 1.0), fast::clamp(_236.fa_pbr.y * _1177.y, 0.0500000007450580596923828125, 1.0), 1.0 + (_236.fa_maps.y * (_1316.x - 1.0)), _236.fa_emissive.xyz + (_236.fa_model_emissive.xyz * _1452), _1971, _1972, _236.fa_layers_b.xyz, _1974, _1975, _236.fa_layers_a.w, _1977, _236.fa_layers_c.y, _236.fa_layers_d.xyz, _236.fa_tr_a.x, _236.fa_tr_a.y, _236.fa_tr_b.xyz, _236.fa_tr_a.z, _236.fa_layers_e.x, _236.fa_layers_e.y, _236.fa_layers_e.z, _236.fa_layers_f.xyz, _236.fa_layers_e.w, _1989 };\n}\n\nstatic inline __attribute__((always_inline))\nvoid surface(thread const SurfaceInput& i, thread const Surface& s, thread float3& toonShade, thread float3& toonMatcap, thread float3& toonRim, texture2d<float> shadeTex, sampler shadeTex_smp, constant fa_mesh_fs_params& _236, texture2d<float> matcapTex, sampler matcapTex_smp, texture2d<float> rimTex, sampler rimTex_smp)\n{\n    float3 _183 = fast::normalize(s.normal);\n    float3 _198 = fast::normalize(float3(i.view_dir.z, 0.0, -i.view_dir.x) + float3(9.9999997473787516355514526367188e-06, 0.0, 0.0));\n    toonShade = shadeTex.sample(shadeTex_smp, i.uv, bias(_236.fa_env_horizon.w)).xyz;\n    toonMatcap = matcapTex.sample(matcapTex_smp, ((float2(dot(_198, _183), -dot(cross(i.view_dir, _198), _183)) * 0.49500000476837158203125) + float2(0.5)), bias(_236.fa_env_horizon.w)).xyz;\n    toonRim = rimTex.sample(rimTex_smp, i.uv, bias(_236.fa_env_horizon.w)).xyz;\n}\n\nfragment main0_out main0(main0_in in [[stage_in]], constant fa_mesh_fs_params& _236 [[buffer(1)]], texture2d<float> fa_tex [[texture(0)]], texture2d<float> fa_normal_tex [[texture(1)]], texture2d<float> fa_mr_tex [[texture(2)]], texture2d<float> fa_occlusion_tex [[texture(3)]], texture2d<float> fa_emissive_tex [[texture(4)]], texture2d<float> matcapTex [[texture(5)]], texture2d<float> rimTex [[texture(6)]], texture2d<float> shadeTex [[texture(7)]], texture2d<float> fa_light_tex [[texture(8)]], sampler fa_smp [[sampler(0)]], sampler fa_shadow_smp [[sampler(1)]], sampler matcapTex_smp [[sampler(2)]], sampler rimTex_smp [[sampler(3)]], sampler shadeTex_smp [[sampler(4)]], float4 gl_FragCoord [[position]], bool gl_FrontFacing [[front_facing]])\n{\n    main0_out out = {};\n    float3 fa_fog_behind = float3(0.0);\n    float fa_fog_behind_k = 0.0;\n    float3 fa_pv_light = float3(0.0);\n    float fa_pv_cover = 0.0;\n    float3 fa_pv_info = float3(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    float fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint(in.fa_world_pos);\n    float3 _1837 = fast::normalize(in.fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1837 = -_1837;\n    }\n    float2 param = in.fa_uv;\n    float2 _1620 = fa_retro_uv(param, _236, gl_FragCoord);\n    bool _1628 = _236.fa_stereo_px.x > 0.0;\n    bool _1636;\n    if (_1628)\n    {\n        _1636 = gl_FragCoord.x >= _236.fa_stereo_px.x;\n    }\n    else\n    {\n        _1636 = _1628;\n    }\n    float4 _1637;\n    if (_1636)\n    {\n        _1637 = _236.fa_camera_pos_r;\n    }\n    else\n    {\n        _1637 = _236.fa_camera_pos;\n    }\n    float3 _1650 = fast::normalize(_1637.xyz - in.fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput{ in.fa_world_pos, _1837, in.fa_world_tangent, _1620, in.fa_vertex_color, _1650, short(gl_FrontFacing) };\n    SurfaceInput param_2 = SurfaceInput{ in.fa_world_pos, _1837, in.fa_world_tangent, _1620, in.fa_vertex_color, _1650, short(gl_FrontFacing) };\n    Surface param_3 = fa_standard_surface(param_1, _236, fa_light_tex, fa_shadow_smp, fa_tex, fa_smp, fa_normal_tex, fa_mr_tex, fa_occlusion_tex, fa_emissive_tex);\n    surface(param_2, param_3, toonShade, toonMatcap, toonRim, shadeTex, shadeTex_smp, _236, matcapTex, matcapTex_smp, rimTex, rimTex_smp);\n    float3 _1665 = fast::normalize(param_3.normal);\n    float3 _1680 = fast::normalize(float3(dot(in.fa_pre_r0, _1665), dot(in.fa_pre_r1, _1665), dot(in.fa_pre_r2, _1665)));\n    float _1692 = _1680.z;\n    float2 e = _1680.xy / float2((abs(_1680.x) + abs(_1680.y)) + abs(_1692));\n    if (_1692 < 0.0)\n    {\n        e = (float2(1.0) - abs(e.yx)) * float2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    out.fa_frag_color = float4(fast::min(in.fa_pre_depth, 60000.0), e, 1.0);\n    float2 motion = float2(1024.0);\n    bool _1734 = in.fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1741;\n    if (_1734)\n    {\n        _1741 = in.fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1741 = _1734;\n    }\n    if (_1741)\n    {\n        motion = fast::clamp(((float2(in.fa_vel_prev.x, -in.fa_vel_prev.y) / float2(in.fa_vel_prev.z)) * 0.5) - ((float2(in.fa_vel_cur.x, -in.fa_vel_cur.y) / float2(in.fa_vel_cur.z)) * 0.5), float2(-4.0), float2(4.0));\n    }\n    out.fa_frag_velocity = motion;\n    return out;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "msl_texture_n": 8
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    float4 fa_prev_r0 [[attribute(9)]];\n    float4 fa_prev_r1 [[attribute(10)]];\n    float4 fa_prev_r2 [[attribute(11)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _235 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_235 >> 16) & 255), float((_235 >> 8) & 255), float(_235 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _452;\n    if (h <= (-3))\n    {\n        _452 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _452 = h;\n    }\n    return _452;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _466)\n{\n    int param = int(_466.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex)\n{\n    int _475 = fa_morph_header(fa_anim_header, _466);\n    if (_475 < 0)\n    {\n        return;\n    }\n    int param = _475;\n    float4 _484 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _490 = min(int(_484.x), 64);\n    int _494 = int(_484.y);\n    int _499 = max(int(_484.z), 1);\n    int _503 = int(_484.w);\n    int _506 = _503 & 1;\n    int _507 = 1 + _506;\n    int _511 = _507 + ((_503 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _494)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _550;\n    for (int i = 0; i < _490; i++)\n    {\n        int param_1 = (_475 + 1) + (i >> 1);\n        float4 _545 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _550 = _545.xy;\n        }\n        else\n        {\n            _550 = _545.zw;\n        }\n        int _568 = ((int(_550.x) * _494) + int(gl_VertexIndex)) * _511;\n        int param_2 = _568;\n        int param_3 = _499;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _550.y);\n        if (shading)\n        {\n            if (_506 != 0)\n            {\n                int param_4 = _568 + 1;\n                int param_5 = _499;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _550.y);\n            }\n            if ((_503 & 2) != 0)\n            {\n                int param_6 = _568 + _507;\n                int param_7 = _499;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _550.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _627 = tangent;\n    float3 _629 = _627.xyz + dt;\n    tangent.x = _629.x;\n    tangent.y = _629.y;\n    tangent.z = _629.z;\n    bool _643;\n    if (shading)\n    {\n        _643 = int(_466.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _643 = shading;\n    }\n    if (_643)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_503 & 2) != 0)\n        {\n            float4 _659 = tangent;\n            float4 _661 = tangent;\n            float4 _666 = tangent;\n            float3 _668 = _666.xyz * rsqrt(fast::max(dot(_659.xyz, _661.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _668.x;\n            tangent.y = _668.y;\n            tangent.z = _668.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _129)\n{\n    return _129.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _129)\n{\n    float3 _289 = cross(model[1].xyz, model[2].xyz);\n    float _293 = (dot(model[0].xyz, _289) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_289 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _293, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _293), texcoord0 * _129.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _129, thread uint& gl_InstanceIndex)\n{\n    bool _137 = _129.fa_stereo.x > 0.5;\n    bool _147;\n    if (_137)\n    {\n        _147 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _147 = _137;\n    }\n    float4x4 _149;\n    if (_147)\n    {\n        _149 = _129.fa_view_proj_r;\n    }\n    else\n    {\n        _149 = _129.fa_view_proj;\n    }\n    return _149;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _129, thread uint& gl_InstanceIndex, constant fa_material_vs& _366)\n{\n    float _370 = fast::max(_366.outlineWidth, 0.0);\n    float _374 = length(v.world_normal);\n    if ((_370 <= 0.0) || (_374 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_374)) * _370);\n    return fa_view_proj_eye(_129, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _129)\n{\n    bool _165 = _129.fa_retro.x > 0.0;\n    bool _172;\n    if (_165)\n    {\n        _172 = p.w > 0.0;\n    }\n    else\n    {\n        _172 = _165;\n    }\n    if (_172)\n    {\n        float2 _185 = float2(_129.fa_retro.x * _129.fa_retro.y, _129.fa_retro.x) * 0.5;\n        float4 _186 = p;\n        float _189 = p.w;\n        float _200 = p.w;\n        float2 _201 = (floor(((_186.xy / float2(_189)) * _185) + float2(0.5)) / _185) * _200;\n        p.x = _201.x;\n        p.y = _201.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _129)\n{\n    float2 _213;\n    if (_129.fa_retro.z > 0.5)\n    {\n        _213 = uv * p.w;\n    }\n    else\n    {\n        _213 = uv;\n    }\n    return _213;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _695 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _700 = min(int(_695.x), 64);\n    int _704 = int(_695.y);\n    int _709 = max(int(_695.z), 1);\n    int _713 = int(_695.w);\n    int _721 = (1 + (_713 & 1)) + ((_713 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _704)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _752;\n    for (int i = 0; i < _700; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _747 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _752 = _747.xy;\n        }\n        else\n        {\n            _752 = _747.zw;\n        }\n        int param_2 = ((int(_752.x) * _704) + int(gl_VertexIndex)) * _721;\n        int param_3 = _709;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _752.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex)\n{\n    int _788 = int(_466.fa_skin_info.z);\n    int hp = _788;\n    int _791;\n    if (_788 == (-2))\n    {\n        _791 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _791 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _791;\n    if (_791 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _466);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _129, thread uint& gl_InstanceIndex, constant fa_material_vs& _366, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, constant fa_skin& _466, thread uint& gl_VertexIndex, constant fa_vel_params& _903, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2)\n{\n    bool _907;\n    if (has_prev)\n    {\n        _907 = _903.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _907 = has_prev;\n    }\n    fa_vtime = fa_time_now(_129);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _922 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _129);\n    float3 _1213 = _922.world_pos;\n    float4 _932 = float4(_1213, 1.0);\n    fa_world_pos = _1213;\n    fa_world_normal = _922.world_normal;\n    fa_world_tangent = _922.world_tangent;\n    fa_vertex_color = _922.color;\n    float4 clip = fa_view_proj_eye(_129, gl_InstanceIndex) * _932;\n    float3 seen = _1213;\n    if (_129.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _922;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _966 = fa_outline_hull(param_6, param_7, param_8, _129, gl_InstanceIndex, _366);\n        seen = param_8;\n        clip = _966;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _971 = fa_retro_snap(param_9, _129);\n    clip = _971;\n    float2 param_10 = _922.uv;\n    float4 param_11 = _971;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _129);\n    fa_pre_depth = -(_129.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_129.fa_light_vp[0].x, _129.fa_light_vp[1].x, _129.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_129.fa_light_vp[0].y, _129.fa_light_vp[1].y, _129.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_129.fa_light_vp[0].z, _129.fa_light_vp[1].z, _129.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_907)\n    {\n        float4 _1034 = float4(position, 1.0);\n        fa_vel_cur = float3((_903.fa_vel_vp * _932).xyw);\n        fa_vel_prev = float3((_903.fa_vel_prev_vp * float4((_1213 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2) * _1034).xyz) - (model * _1034).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _129 [[buffer(0)]], constant fa_vel_params& _903 [[buffer(2)]], constant fa_skin& _466 [[buffer(3)]], constant fa_material_vs& _366 [[buffer(4)]], texture2d<float> fa_pal_tex [[texture(0)]], texture2d<float> fa_morph_tex [[texture(1)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    fa_anim_header = int(in.fa_inst_m0.w);\n    fa_anim_prev = int(in.fa_inst_m1.w);\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex);\n    float4x4 param_3 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = in.fa_texcoord0;\n    float4 param_8 = in.fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _129, gl_InstanceIndex, _366, fa_pal_tex, fa_pal_smp, fa_morph_tex, _466, gl_VertexIndex, _903, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2);\n    return out;\n}\n\n",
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
            "inst_name": "_126",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_337",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_440",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_878",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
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
    },
    "prepass_skin_morph": {
      "vs": "#pragma clang diagnostic ignored \"-Wmissing-prototypes\"\n\n#include <metal_stdlib>\n#include <simd/simd.h>\n\nusing namespace metal;\n\nstruct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\nstruct fa_mesh_vs_params\n{\n    float4x4 fa_view_proj;\n    float4x4 fa_light_vp;\n    float4 fa_uv_scale;\n    float4 fa_time;\n    float4 fa_lm_so;\n    float4 fa_retro;\n    float4 fa_weather;\n    float4 fa_weather2;\n    float4 fa_wind_a;\n    float4 fa_wind_b;\n    float4x4 fa_view_proj_r;\n    float4 fa_stereo;\n};\n\nstruct fa_material_vs\n{\n    float ambientFlat;\n    float fa_pad0;\n    float fa_pad1;\n    float fa_pad2;\n    float4 matcapColor;\n    float4 outlineColor;\n    float outlineWidth;\n    float fa_pad3;\n    float fa_pad4;\n    float fa_pad5;\n    float4 rimColor;\n    float rimLift;\n    float fa_pad6;\n    float fa_pad7;\n    float fa_pad8;\n    float rimLighting;\n    float fa_pad9;\n    float fa_pad10;\n    float fa_pad11;\n    float rimPower;\n    float fa_pad12;\n    float fa_pad13;\n    float fa_pad14;\n    float4 shadeColor;\n    float shadeFromBase;\n    float fa_pad15;\n    float fa_pad16;\n    float fa_pad17;\n    float shadingShift;\n    float fa_pad18;\n    float fa_pad19;\n    float fa_pad20;\n    float shadingToony;\n    float fa_pad21;\n    float fa_pad22;\n    float fa_pad23;\n};\n\nstruct fa_skin\n{\n    float4 fa_skin_info;\n    float4 fa_skin_layout;\n};\n\nstruct fa_vel_params\n{\n    float4x4 fa_vel_vp;\n    float4x4 fa_vel_prev_vp;\n    float4 fa_vel_on;\n};\n\nstruct main0_out\n{\n    float3 fa_world_pos [[user(locn0)]];\n    float3 fa_world_normal [[user(locn1)]];\n    float4 fa_world_tangent [[user(locn2)]];\n    float2 fa_uv [[user(locn3)]];\n    float4 fa_vertex_color [[user(locn4)]];\n    float fa_pre_depth [[user(locn5)]];\n    float3 fa_pre_r0 [[user(locn6)]];\n    float3 fa_pre_r1 [[user(locn7)]];\n    float3 fa_pre_r2 [[user(locn8)]];\n    float3 fa_vel_cur [[user(locn9)]];\n    float3 fa_vel_prev [[user(locn10)]];\n    float4 gl_Position [[position]];\n};\n\nstruct main0_in\n{\n    float3 fa_position [[attribute(0)]];\n    float3 fa_normal [[attribute(1)]];\n    float2 fa_texcoord0 [[attribute(2)]];\n    float4 fa_tangent [[attribute(3)]];\n    float4 fa_color [[attribute(4)]];\n    float4 fa_inst_m0 [[attribute(5)]];\n    float4 fa_inst_m1 [[attribute(6)]];\n    float4 fa_inst_m2 [[attribute(7)]];\n    float4 fa_inst_m3 [[attribute(8)]];\n    uint4 fa_joints [[attribute(9)]];\n    uint4 fa_weights [[attribute(10)]];\n    float4 fa_prev_r0 [[attribute(11)]];\n    float4 fa_prev_r1 [[attribute(12)]];\n    float4 fa_prev_r2 [[attribute(13)]];\n};\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_decode_tint(thread const float& enc)\n{\n    if (enc < 0.5)\n    {\n        return float3(1.0);\n    }\n    int _258 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_258 >> 16) & 255), float((_258 >> 8) & 255), float(_258 & 255)) * float3(0.0039215688593685626983642578125);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_inst_begin(thread float3& fa_inst_tint, thread float4& fa_inst_m2)\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_at(thread const int& h, thread int& fa_anim_header)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _938;\n    if (h <= (-3))\n    {\n        _938 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _938 = h;\n    }\n    return _938;\n}\n\nstatic inline __attribute__((always_inline))\nint fa_morph_header(thread int& fa_anim_header, constant fa_skin& _490)\n{\n    int param = int(_490.fa_skin_info.y);\n    return fa_morph_at(param, fa_anim_header);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_pal_texel(thread const int& t, texture2d<float> fa_pal_tex, sampler fa_pal_smp)\n{\n    return fa_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_morph_texel(thread const int& t, thread const int& width, sampler fa_pal_smp, texture2d<float> fa_morph_tex)\n{\n    return fa_morph_tex.read(uint2(int2(t % width, t / width)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph_blend(thread float3& position, thread float3& normal, thread float4& tangent, thread const bool& shading, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _958 = fa_morph_header(fa_anim_header, _490);\n    if (_958 < 0)\n    {\n        return;\n    }\n    int param = _958;\n    float4 _967 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _973 = min(int(_967.x), 64);\n    int _977 = int(_967.y);\n    int _982 = max(int(_967.z), 1);\n    int _986 = int(_967.w);\n    int _989 = _986 & 1;\n    int _990 = 1 + _989;\n    int _994 = _990 + ((_986 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _977)\n    {\n        return;\n    }\n    float3 dp = float3(0.0);\n    float3 dn = float3(0.0);\n    float3 dt = float3(0.0);\n    float2 _1033;\n    for (int i = 0; i < _973; i++)\n    {\n        int param_1 = (_958 + 1) + (i >> 1);\n        float4 _1028 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1033 = _1028.xy;\n        }\n        else\n        {\n            _1033 = _1028.zw;\n        }\n        int _1051 = ((int(_1033.x) * _977) + int(gl_VertexIndex)) * _994;\n        int param_2 = _1051;\n        int param_3 = _982;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1033.y);\n        if (shading)\n        {\n            if (_989 != 0)\n            {\n                int param_4 = _1051 + 1;\n                int param_5 = _982;\n                dn += (fa_morph_texel(param_4, param_5, fa_pal_smp, fa_morph_tex).xyz * _1033.y);\n            }\n            if ((_986 & 2) != 0)\n            {\n                int param_6 = _1051 + _990;\n                int param_7 = _982;\n                dt += (fa_morph_texel(param_6, param_7, fa_pal_smp, fa_morph_tex).xyz * _1033.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1110 = tangent;\n    float3 _1112 = _1110.xyz + dt;\n    tangent.x = _1112.x;\n    tangent.y = _1112.y;\n    tangent.z = _1112.z;\n    bool _1126;\n    if (shading)\n    {\n        _1126 = int(_490.fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1126 = shading;\n    }\n    if (_1126)\n    {\n        normal *= rsqrt(fast::max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_986 & 2) != 0)\n        {\n            float4 _1142 = tangent;\n            float4 _1144 = tangent;\n            float4 _1149 = tangent;\n            float3 _1151 = _1149.xyz * rsqrt(fast::max(dot(_1142.xyz, _1144.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1151.x;\n            tangent.y = _1151.y;\n            tangent.z = _1151.z;\n        }\n    }\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_morph(thread float3& position, thread float3& normal, thread float4& tangent, thread int& fa_anim_header, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3, fa_anim_header, fa_pal_tex, fa_pal_smp, _490, fa_morph_tex, gl_VertexIndex);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nstatic inline __attribute__((always_inline))\nfloat fa_skin_wide(thread const uint4& joints, thread const uint4& weights, thread const int& i, thread int& joint)\n{\n    uint _456 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _456) & 65535u);\n    return float((weights[i >> 1] >> _456) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(_490.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _502 = int(_490.fa_skin_layout.x);\n    if (_502 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _519 = as_type<float>(weights[i]);\n            int _532 = base + ((int(joints[i]) + ((_519 < 0.0) ? 256 : 0)) * 3);\n            float _535 = abs(_519);\n            int param = _532;\n            r0 += (fa_pal_texel(param, fa_pal_tex, fa_pal_smp) * _535);\n            int param_1 = _532 + 1;\n            r1 += (fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp) * _535);\n            int param_2 = _532 + 2;\n            r2 += (fa_pal_texel(param_2, fa_pal_tex, fa_pal_smp) * _535);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _502)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _586 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_586 == 0.0)\n            {\n                break;\n            }\n            int _597 = base + (param_6 * 3);\n            total += _586;\n            int param_7 = _597;\n            r0 += (fa_pal_texel(param_7, fa_pal_tex, fa_pal_smp) * _586);\n            int param_8 = _597 + 1;\n            r1 += (fa_pal_texel(param_8, fa_pal_tex, fa_pal_smp) * _586);\n            int param_9 = _597 + 2;\n            r2 += (fa_pal_texel(param_9, fa_pal_tex, fa_pal_smp) * _586);\n        }\n        if ((_502 < 8) && (total > 0.0))\n        {\n            float4 _635 = float4(total);\n            r0 /= _635;\n            r1 /= _635;\n            r2 /= _635;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_time_now(constant fa_mesh_vs_params& _153)\n{\n    return _153.fa_time;\n}\n\nstatic inline __attribute__((always_inline))\nVertexData fa_vertex_data(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread float3& fa_inst_tint, constant fa_mesh_vs_params& _153)\n{\n    float3 _312 = cross(model[1].xyz, model[2].xyz);\n    float _316 = (dot(model[0].xyz, _312) < 0.0) ? (-1.0) : 1.0;\n    return VertexData{ (model * float4(position, 1.0)).xyz, (((_312 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _316, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _316), texcoord0 * _153.fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_view_proj_eye(constant fa_mesh_vs_params& _153, thread uint& gl_InstanceIndex)\n{\n    bool _160 = _153.fa_stereo.x > 0.5;\n    bool _170;\n    if (_160)\n    {\n        _170 = (int(gl_InstanceIndex) & 1) != 0;\n    }\n    else\n    {\n        _170 = _160;\n    }\n    float4x4 _172;\n    if (_170)\n    {\n        _172 = _153.fa_view_proj_r;\n    }\n    else\n    {\n        _172 = _153.fa_view_proj;\n    }\n    return _172;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_outline_hull(thread const VertexData& v, thread const float4& clip, thread float3& world, constant fa_mesh_vs_params& _153, thread uint& gl_InstanceIndex, constant fa_material_vs& _389)\n{\n    float _393 = fast::max(_389.outlineWidth, 0.0);\n    float _397 = length(v.world_normal);\n    if ((_393 <= 0.0) || (_397 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / float3(_397)) * _393);\n    return fa_view_proj_eye(_153, gl_InstanceIndex) * float4(world, 1.0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_retro_snap(thread float4& p, constant fa_mesh_vs_params& _153)\n{\n    bool _188 = _153.fa_retro.x > 0.0;\n    bool _195;\n    if (_188)\n    {\n        _195 = p.w > 0.0;\n    }\n    else\n    {\n        _195 = _188;\n    }\n    if (_195)\n    {\n        float2 _208 = float2(_153.fa_retro.x * _153.fa_retro.y, _153.fa_retro.x) * 0.5;\n        float4 _209 = p;\n        float _212 = p.w;\n        float _223 = p.w;\n        float2 _224 = (floor(((_209.xy / float2(_212)) * _208) + float2(0.5)) / _208) * _223;\n        p.x = _224.x;\n        p.y = _224.y;\n    }\n    return p;\n}\n\nstatic inline __attribute__((always_inline))\nfloat2 fa_retro_uv_out(thread const float2& uv, thread const float4& p, constant fa_mesh_vs_params& _153)\n{\n    float2 _236;\n    if (_153.fa_retro.z > 0.5)\n    {\n        _236 = uv * p.w;\n    }\n    else\n    {\n        _236 = uv;\n    }\n    return _236;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_rows_to_mat4(thread const float4& r0, thread const float4& r1, thread const float4& r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4 fa_prev_pal_texel(thread const int& t, sampler fa_pal_smp, texture2d<float> fa_prev_pal_tex)\n{\n    return fa_prev_pal_tex.read(uint2(int2(t & 1023, t >> 10)), 0);\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_skin_matrix(thread const uint4& joints, thread const uint4& weights, thread int& base, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_prev_pal_tex)\n{\n    base += int(_490.fa_skin_info.x);\n    float4 r0 = float4(0.0);\n    float4 r1 = float4(0.0);\n    float4 r2 = float4(0.0);\n    int _720 = int(_490.fa_skin_layout.x);\n    if (_720 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _737 = as_type<float>(weights[i]);\n            int _749 = base + ((int(joints[i]) + ((_737 < 0.0) ? 256 : 0)) * 3);\n            float _752 = abs(_737);\n            int param = _749;\n            r0 += (fa_prev_pal_texel(param, fa_pal_smp, fa_prev_pal_tex) * _752);\n            int param_1 = _749 + 1;\n            r1 += (fa_prev_pal_texel(param_1, fa_pal_smp, fa_prev_pal_tex) * _752);\n            int param_2 = _749 + 2;\n            r2 += (fa_prev_pal_texel(param_2, fa_pal_smp, fa_prev_pal_tex) * _752);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _720)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _803 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_803 == 0.0)\n            {\n                break;\n            }\n            int _814 = base + (param_6 * 3);\n            total += _803;\n            int param_7 = _814;\n            r0 += (fa_prev_pal_texel(param_7, fa_pal_smp, fa_prev_pal_tex) * _803);\n            int param_8 = _814 + 1;\n            r1 += (fa_prev_pal_texel(param_8, fa_pal_smp, fa_prev_pal_tex) * _803);\n            int param_9 = _814 + 2;\n            r2 += (fa_prev_pal_texel(param_9, fa_pal_smp, fa_prev_pal_tex) * _803);\n        }\n        if ((_720 < 8) && (total > 0.0))\n        {\n            float4 _852 = float4(total);\n            r0 /= _852;\n            r1 /= _852;\n            r2 /= _852;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0), float4(r0.y, r1.y, r2.y, 0.0), float4(r0.z, r1.z, r2.z, 0.0), float4(r0.w, r1.w, r2.w, 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat3 fa_morph_offset(thread const int& h, texture2d<float> fa_pal_tex, sampler fa_pal_smp, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    if (h < 0)\n    {\n        return float3(0.0);\n    }\n    int param = h;\n    float4 _1178 = fa_pal_texel(param, fa_pal_tex, fa_pal_smp);\n    int _1183 = min(int(_1178.x), 64);\n    int _1187 = int(_1178.y);\n    int _1192 = max(int(_1178.z), 1);\n    int _1196 = int(_1178.w);\n    int _1204 = (1 + (_1196 & 1)) + ((_1196 >> 1) & 1);\n    if (int(gl_VertexIndex) >= _1187)\n    {\n        return float3(0.0);\n    }\n    float3 dp = float3(0.0);\n    float2 _1235;\n    for (int i = 0; i < _1183; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1230 = fa_pal_texel(param_1, fa_pal_tex, fa_pal_smp);\n        if ((i & 1) == 0)\n        {\n            _1235 = _1230.xy;\n        }\n        else\n        {\n            _1235 = _1230.zw;\n        }\n        int param_2 = ((int(_1235.x) * _1187) + int(gl_VertexIndex)) * _1204;\n        int param_3 = _1192;\n        dp += (fa_morph_texel(param_2, param_3, fa_pal_smp, fa_morph_tex).xyz * _1235.y);\n    }\n    return dp;\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_morph_prev_shift(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex)\n{\n    int _1271 = int(_490.fa_skin_info.z);\n    int hp = _1271;\n    int _1274;\n    if (_1271 == (-2))\n    {\n        _1274 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1274 = fa_morph_at(param, fa_anim_header);\n    }\n    hp = _1274;\n    if (_1274 < 0)\n    {\n        return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header(fa_anim_header, _490);\n    return float4x4(float4(1.0, 0.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 0.0, 1.0, 0.0), float4(fa_morph_offset(param_1, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex) - fa_morph_offset(param_2, fa_pal_tex, fa_pal_smp, fa_morph_tex, gl_VertexIndex), 1.0));\n}\n\nstatic inline __attribute__((always_inline))\nfloat4x4 fa_prev_model(thread int& fa_anim_header, thread int& fa_anim_prev, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1583 = fa_prev_skin_matrix(param_3, param_4, param_5, fa_pal_smp, _490, fa_prev_pal_tex);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1583) * fa_morph_prev_shift(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _490, fa_morph_tex, gl_VertexIndex);\n}\n\nstatic inline __attribute__((always_inline))\nvoid fa_prepass_vertex(thread const float4x4& model, thread const float3& position, thread const float3& normal, thread const float4& tangent, thread const float2& texcoord0, thread const float4& color, thread const bool& has_prev, thread float3& fa_inst_tint, thread float4& fa_vtime, thread int& fa_anim_header, thread int& fa_anim_prev, constant fa_mesh_vs_params& _153, thread uint& gl_InstanceIndex, constant fa_material_vs& _389, texture2d<float> fa_pal_tex, sampler fa_pal_smp, constant fa_skin& _490, texture2d<float> fa_prev_pal_tex, texture2d<float> fa_morph_tex, thread uint& gl_VertexIndex, constant fa_vel_params& _1381, thread float3& fa_world_pos, thread float3& fa_world_normal, thread float4& fa_world_tangent, thread float4& fa_vertex_color, thread float2& fa_uv, thread float& fa_pre_depth, thread float3& fa_pre_r0, thread float3& fa_pre_r1, thread float3& fa_pre_r2, thread float4& gl_Position, thread float3& fa_vel_cur, thread float3& fa_vel_prev, thread float4& fa_prev_r0, thread float4& fa_prev_r1, thread float4& fa_prev_r2, thread uint4& fa_joints, thread uint4& fa_weights, thread float4& fa_inst_m1)\n{\n    bool _1385;\n    if (has_prev)\n    {\n        _1385 = _1381.fa_vel_on.x > 0.5;\n    }\n    else\n    {\n        _1385 = has_prev;\n    }\n    fa_vtime = fa_time_now(_153);\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1400 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5, fa_inst_tint, _153);\n    float3 _1715 = _1400.world_pos;\n    float4 _1410 = float4(_1715, 1.0);\n    fa_world_pos = _1715;\n    fa_world_normal = _1400.world_normal;\n    fa_world_tangent = _1400.world_tangent;\n    fa_vertex_color = _1400.color;\n    float4 clip = fa_view_proj_eye(_153, gl_InstanceIndex) * _1410;\n    float3 seen = _1715;\n    if (_153.fa_wind_b.z > 0.5)\n    {\n        VertexData param_6 = _1400;\n        float4 param_7 = clip;\n        float3 param_8 = seen;\n        float4 _1444 = fa_outline_hull(param_6, param_7, param_8, _153, gl_InstanceIndex, _389);\n        seen = param_8;\n        clip = _1444;\n        fa_vertex_color = float4(1.0);\n    }\n    float4 param_9 = clip;\n    float4 _1449 = fa_retro_snap(param_9, _153);\n    clip = _1449;\n    float2 param_10 = _1400.uv;\n    float4 param_11 = _1449;\n    fa_uv = fa_retro_uv_out(param_10, param_11, _153);\n    fa_pre_depth = -(_153.fa_light_vp * float4(seen, 1.0)).z;\n    fa_pre_r0 = float3(_153.fa_light_vp[0].x, _153.fa_light_vp[1].x, _153.fa_light_vp[2].x);\n    fa_pre_r1 = float3(_153.fa_light_vp[0].y, _153.fa_light_vp[1].y, _153.fa_light_vp[2].y);\n    fa_pre_r2 = float3(_153.fa_light_vp[0].z, _153.fa_light_vp[1].z, _153.fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0, 0.0, 1.0);\n    fa_vel_prev = float3(0.0);\n    if (_1385)\n    {\n        float4 _1512 = float4(position, 1.0);\n        fa_vel_cur = float3((_1381.fa_vel_vp * _1410).xyw);\n        fa_vel_prev = float3((_1381.fa_vel_prev_vp * float4((_1715 + (fa_prev_model(fa_anim_header, fa_anim_prev, fa_pal_tex, fa_pal_smp, _490, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, fa_prev_r0, fa_prev_r1, fa_prev_r2, fa_joints, fa_weights, fa_inst_m1) * _1512).xyz) - (model * _1512).xyz, 1.0)).xyw);\n    }\n}\n\nvertex main0_out main0(main0_in in [[stage_in]], constant fa_mesh_vs_params& _153 [[buffer(0)]], constant fa_vel_params& _1381 [[buffer(2)]], constant fa_skin& _490 [[buffer(3)]], constant fa_material_vs& _389 [[buffer(4)]], texture2d<float> fa_prev_pal_tex [[texture(0)]], texture2d<float> fa_pal_tex [[texture(1)]], texture2d<float> fa_morph_tex [[texture(2)]], sampler fa_pal_smp [[sampler(11)]], uint gl_InstanceIndex [[instance_id]], uint gl_VertexIndex [[vertex_id]])\n{\n    main0_out out = {};\n    float3 fa_inst_tint = float3(1.0);\n    float4 fa_vtime = float4(0.0);\n    float3 toonShade = float3(1.0);\n    float3 toonMatcap = float3(1.0);\n    float3 toonRim = float3(1.0);\n    int fa_anim_header = -1;\n    int fa_anim_prev = -1;\n    int _1592 = int(in.fa_inst_m0.w);\n    fa_anim_header = _1592;\n    fa_inst_begin(fa_inst_tint, in.fa_inst_m2);\n    float3 p = in.fa_position;\n    float3 n = in.fa_normal;\n    float4 t = in.fa_tangent;\n    float3 param = in.fa_position;\n    float3 param_1 = in.fa_normal;\n    float4 param_2 = in.fa_tangent;\n    fa_morph(param, param_1, param_2, fa_anim_header, fa_pal_tex, fa_pal_smp, _490, fa_morph_tex, gl_VertexIndex);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = in.fa_joints;\n    uint4 param_4 = in.fa_weights;\n    int param_5 = _1592;\n    float4x4 _1668 = fa_skin_matrix(param_3, param_4, param_5, fa_pal_tex, fa_pal_smp, _490);\n    float4x4 param_6 = float4x4(float4(in.fa_inst_m0.xyz, 0.0), float4(in.fa_inst_m1.xyz, 0.0), float4(in.fa_inst_m2.xyz, 0.0), float4(in.fa_inst_m3.xyz, 1.0)) * _1668;\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = in.fa_texcoord0;\n    float4 param_11 = in.fa_color;\n    bool param_12 = int(in.fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12, fa_inst_tint, fa_vtime, fa_anim_header, fa_anim_prev, _153, gl_InstanceIndex, _389, fa_pal_tex, fa_pal_smp, _490, fa_prev_pal_tex, fa_morph_tex, gl_VertexIndex, _1381, out.fa_world_pos, out.fa_world_normal, out.fa_world_tangent, out.fa_vertex_color, out.fa_uv, out.fa_pre_depth, out.fa_pre_r0, out.fa_pre_r1, out.fa_pre_r2, out.gl_Position, out.fa_vel_cur, out.fa_vel_prev, in.fa_prev_r0, in.fa_prev_r1, in.fa_prev_r2, in.fa_joints, in.fa_weights, in.fa_inst_m1);\n    return out;\n}\n\n",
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
            "inst_name": "_150",
            "msl_buffer_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 192,
            "struct_name": "fa_material_vs",
            "inst_name": "_360",
            "msl_buffer_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_464",
            "msl_buffer_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1356",
            "msl_buffer_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_236",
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "shadeTex_shadeTex_smp",
            "view_name": "shadeTex",
            "sampler_name": "shadeTex_smp",
            "view_slot": 8,
            "sampler_slot": 4
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "matcapTex_matcapTex_smp",
            "view_name": "matcapTex",
            "sampler_name": "matcapTex_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 11,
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
