{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _723_fa_camera_pos : packoffset(c0);\n    float4 _723_fa_ambient : packoffset(c1);\n    float4 _723_fa_base_color : packoffset(c2);\n    float4 _723_fa_emissive : packoffset(c3);\n    float4 _723_fa_model_emissive : packoffset(c4);\n    float4 _723_fa_pbr : packoffset(c5);\n    float4 _723_fa_maps : packoffset(c6);\n    float4 _723_fa_fog : packoffset(c7);\n    float4 _723_fa_fog_b : packoffset(c8);\n    float4 _723_fa_fog_c : packoffset(c9);\n    float4 _723_fa_counts : packoffset(c10);\n    float4 _723_fa_env_sky : packoffset(c11);\n    float4 _723_fa_env_horizon : packoffset(c12);\n    float4 _723_fa_time : packoffset(c13);\n    float4 _723_fa_cl_vpx : packoffset(c14);\n    float4 _723_fa_cl_vpy : packoffset(c15);\n    float4 _723_fa_cl_vpw : packoffset(c16);\n    float4 _723_fa_cl_fwd : packoffset(c17);\n    float4 _723_fa_cl_grid : packoffset(c18);\n    float4 _723_fa_cl_info : packoffset(c19);\n    float4 _723_fa_layers_a : packoffset(c20);\n    float4 _723_fa_layers_b : packoffset(c21);\n    float4 _723_fa_layers_c : packoffset(c22);\n    float4 _723_fa_layers_d : packoffset(c23);\n    float4 _723_fa_ct_a : packoffset(c24);\n    float4 _723_fa_ct_b : packoffset(c25);\n    float4 _723_fa_ct_vpx : packoffset(c26);\n    float4 _723_fa_ct_vpy : packoffset(c27);\n    float4 _723_fa_ct_vpw : packoffset(c28);\n    float4 _723_fa_ct_fwd : packoffset(c29);\n    float4 _723_fa_tr_a : packoffset(c30);\n    float4 _723_fa_tr_b : packoffset(c31);\n    float4 _723_fa_probe_sh[9] : packoffset(c32);\n    float4 _723_fa_atlas : packoffset(c41);\n    float4 _723_fa_rpa_tile : packoffset(c42);\n    float4 _723_fa_rpa_pos : packoffset(c43);\n    float4 _723_fa_rpa_bx : packoffset(c44);\n    float4 _723_fa_rpa_by : packoffset(c45);\n    float4 _723_fa_rpa_bz : packoffset(c46);\n    float4 _723_fa_rpb_tile : packoffset(c47);\n    float4 _723_fa_rpb_pos : packoffset(c48);\n    float4 _723_fa_rpb_bx : packoffset(c49);\n    float4 _723_fa_rpb_by : packoffset(c50);\n    float4 _723_fa_rpb_bz : packoffset(c51);\n    float4 _723_fa_gi : packoffset(c52);\n    float4 _723_fa_gi_px : packoffset(c53);\n    float4 _723_fa_pv : packoffset(c54);\n    float4 _723_fa_retro : packoffset(c55);\n    float4 _723_fa_retro_b : packoffset(c56);\n    float4 _723_fa_layers_e : packoffset(c57);\n    float4 _723_fa_layers_f : packoffset(c58);\n    float4 _723_fa_leaf_a : packoffset(c59);\n    float4 _723_fa_leaf_b : packoffset(c60);\n    float4 _723_fa_weather : packoffset(c61);\n    float4 _723_fa_weather2 : packoffset(c62);\n    float4 _723_fa_vt[5] : packoffset(c63);\n    float4 _723_fa_weather3 : packoffset(c68);\n    float4 _723_fa_weather4 : packoffset(c69);\n    float4 _723_fa_camera_pos_r : packoffset(c70);\n    float4 _723_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2398_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2398_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2398_fa_shadow_info[4] : packoffset(c20);\n    float4 _2398_fa_shadow_split : packoffset(c24);\n    float4 _2398_fa_shadow_cfg : packoffset(c25);\n    float4 _2398_fa_shadow_bias : packoffset(c26);\n    float4 _2398_fa_shadow_eye : packoffset(c27);\n    float4 _2398_fa_shadow_fwd : packoffset(c28);\n    float4 _2398_fa_shadow_lcfg : packoffset(c29);\n    float4 _2398_fa_vsm_win[12] : packoffset(c30);\n    float4 _2398_fa_vsm_ax : packoffset(c42);\n    float4 _2398_fa_vsm_ay : packoffset(c43);\n    float4 _2398_fa_vsm_az : packoffset(c44);\n    float4 _2398_fa_vsm_sel : packoffset(c45);\n    float4 _2398_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6836;\n    if (_723_fa_retro_b.z > 0.5f)\n    {\n        _6836 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6836 = uv;\n    }\n    return _6836;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1660 = _723_fa_cl_info.x < 0.0f;\n    bool _1667;\n    if (!_1660)\n    {\n        _1667 = _723_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1667 = _1660;\n    }\n    bool _1675;\n    if (!_1667)\n    {\n        _1675 = _723_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1675 = _1667;\n    }\n    bool _1682;\n    if (!_1675)\n    {\n        _1682 = _723_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    bool _1689;\n    if (!_1682)\n    {\n        _1689 = _723_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1689 = _1682;\n    }\n    if (_1689)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1699 = float4(world_pos, 1.0f);\n    float _1705 = dot(_723_fa_cl_vpw, _1699);\n    if (!(_1705 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1727 = float2(dot(_723_fa_cl_vpx, _1699), dot(_723_fa_cl_vpy, _1699)) / _1705.xx;\n    int _1731 = int(_723_fa_cl_grid.x);\n    int _1735 = int(_723_fa_cl_grid.y);\n    int param = (int(_723_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_723_fa_cl_fwd.xyz, world_pos) + _723_fa_cl_fwd.w, _723_fa_cl_grid.w) / _723_fa_cl_grid.w) * _723_fa_cl_grid.z)), 0, int(_723_fa_cl_info.y) - 1) * _1735) + clamp(int(floor(((_1727.y * 0.5f) + 0.5f) * _723_fa_cl_grid.y)), 0, _1735 - 1)) * _1731)) + clamp(int(floor(((_1727.x * 0.5f) + 0.5f) * _723_fa_cl_grid.x)), 0, _1731 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1811 = fa_cluster_texel(param);\n    return int2(int(_1811.x), int(_1811.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6147 = dot(_723_fa_ct_fwd.xyz, world_pos) + _723_fa_ct_fwd.w;\n    float _6150 = fwidth(_6147);\n    bool _6153 = _723_fa_ct_b.y > 0.5f;\n    bool _6160;\n    if (!_6153)\n    {\n        _6160 = _723_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6160 = _6153;\n    }\n    if (_6160)\n    {\n        fa_rt_slope = min(1.5f * _6150, 0.100000001490116119384765625f * _6147);\n    }\n    fa_cl_ndir = int(_723_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6175 = fa_cluster_lookup(param);\n    fa_cl_slot = _6175.x;\n    fa_cl_local = _6175.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6413;\n    if (info.x < 0.0f)\n    {\n        _6413 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6413 = info.x;\n    }\n    int _6424 = int(_6413);\n    int param = _6424 + (level >> 1);\n    float4 _6431 = fa_vt_texel(param);\n    float2 _6436;\n    if ((level & 1) == 0)\n    {\n        _6436 = _6431.xy;\n    }\n    else\n    {\n        _6436 = _6431.zw;\n    }\n    float2 _6454 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6457 = frac(uv);\n    float2 _6471 = min(floor((_6457 * _6454) * 0.0078125f.xx), ceil(_6454 * 0.0078125f.xx) - 1.0f.xx);\n    int _6487 = (int(_6436.x) + (int(_6471.y) * int(_6436.y))) + int(_6471.x);\n    int param_1 = (_6424 + 8) + (_6487 >> 2);\n    float4 _6495 = fa_vt_texel(param_1);\n    int _6498 = _6487 & 3;\n    float _6502;\n    if (_6498 == 0)\n    {\n        _6502 = _6495.x;\n    }\n    else\n    {\n        float _6510;\n        if (_6498 == 1)\n        {\n            _6510 = _6495.y;\n        }\n        else\n        {\n            float _6518;\n            if (_6498 == 2)\n            {\n                _6518 = _6495.z;\n            }\n            else\n            {\n                _6518 = _6495.w;\n            }\n            _6510 = _6518;\n        }\n        _6502 = _6510;\n    }\n    float _6532 = max(_6502 - 1.0f, 0.0f);\n    float _6537 = floor(_6532 * 0.000244140625f);\n    float _6542 = _6532 - (_6537 * 4096.0f);\n    float _6546 = floor(_6542 * 0.015625f);\n    float2 _6562 = max(floor(info.yz * exp2(-_6537)), 1.0f.xx);\n    return float4((((float2(_6542 - (_6546 * 64.0f), _6546) * 136.0f) + 4.0f.xx) + clamp((_6457 * _6562) - (min(floor(_6471 * exp2(float(level) - _6537)), ceil(_6562 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6562 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6615 = dx * info.yz;\n    float2 _6620 = dy * info.yz;\n    float _6624 = dot(_6615, _6615);\n    float _6628 = dot(_6620, _6620);\n    float _6649 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6658 = clamp((0.5f * log2(max(max(min(_6624, _6628), max(_6624, _6628) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6649);\n    float _6661 = floor(_6658);\n    weight = _6658 - _6661;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6661);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6661 + 1.0f, _6649));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6688 = dx * tap.zw;\n    float2 _6693 = dy * tap.zw;\n    float _6701 = max(length(_6688), length(_6693)) * side;\n    float _6705;\n    if (_6701 > 4.0f)\n    {\n        _6705 = 4.0f / _6701;\n    }\n    else\n    {\n        _6705 = 1.0f;\n    }\n    return float4(_6688 * _6705, _6693 * _6705);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6747 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6753 = min(_6747, 128.0f.xx - _6747);\n    float3 _6767 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6775 = (min(_6753.x, _6753.y) < 2.0f).xxx;\n    return float4(float3(_6775.x ? 0.0f.xxx.x : _6767.x, _6775.y ? 0.0f.xxx.y : _6767.y, _6775.z ? 0.0f.xxx.z : _6767.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6820 = fa_linear_to_srgb(param);\n        c = _6820;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6828 = fa_srgb_to_linear(param_1);\n            c = _6828;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _530;\n    if (i.front_facing)\n    {\n        _530 = i.world_normal;\n    }\n    else\n    {\n        _530 = -i.world_normal;\n    }\n    float3 _554 = normalize(i.world_tangent.xyz - (_530 * dot(_530, i.world_tangent.xyz)));\n    float3 _581 = normalize(((_554 * m.x) + ((cross(_530, _554) * i.world_tangent.w) * m.y)) + (_530 * m.z));\n    float3 _584;\n    if (i.front_facing)\n    {\n        _584 = _581;\n    }\n    else\n    {\n        _584 = -_581;\n    }\n    return _584;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _6965 = ddx(i.uv);\n    float2 _6969 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_723_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _723_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6965;\n        float2 param_3 = _6969;\n        float param_4 = _723_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _6965;\n        float2 param_9 = _6969;\n        float4 param_10 = param_5;\n        float param_11 = _723_fa_vt[0].w;\n        float4 _7009 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6965;\n        float2 param_13 = _6969;\n        float4 param_14 = param_6;\n        float param_15 = _723_fa_vt[0].w;\n        float4 _7020 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _7009.xy, _7009.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7020.xy, _7020.zw), param_7.xxxx);\n        if (_723_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _723_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _723_fa_env_horizon.w);\n    }\n    float param_19 = _723_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7079 = fa_tex_fix(param_21, param_22);\n    float4 _12405 = base_t;\n    _12405.x = _7079.x;\n    _12405.y = _7079.y;\n    _12405.z = _7079.z;\n    base_t = _12405;\n    float4 _7093 = (_12405 * _723_fa_base_color) * i.vertex_color;\n    float3 _12130 = i.world_normal;\n    float2 _12153 = 0.0f.xx;\n    if (_723_fa_maps.z > 0.5f)\n    {\n        float2 _7113 = ddx(i.uv);\n        float2 _7117 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_723_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _723_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7113;\n            float2 param_26 = _7117;\n            float param_27 = _723_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7113;\n            float2 param_32 = _7117;\n            float4 param_33 = param_28;\n            float param_34 = _723_fa_vt[1].w;\n            float4 _7156 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7113;\n            float2 param_36 = _7117;\n            float4 param_37 = param_29;\n            float param_38 = _723_fa_vt[1].w;\n            float4 _7167 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7156.xy, _7156.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7167.xy, _7167.zw), param_30.xxxx);\n            if (_723_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _723_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _723_fa_env_horizon.w);\n        }\n        float param_42 = _723_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7226 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7226 * 2.0f) - 1.0f.xxx;\n        bool _7233 = _723_fa_layers_f.w > 0.5f;\n        bool _7240;\n        if (_7233)\n        {\n            _7240 = _723_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7240 = _7233;\n        }\n        if (_7240)\n        {\n            _12153 = m.xy;\n        }\n        else\n        {\n            float3 _7249 = m;\n            float2 _7251 = _7249.xy * _723_fa_maps.x;\n            float3 _12414 = _7249;\n            _12414.x = _7251.x;\n            _12414.y = _7251.y;\n            m = _12414;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12414;\n            _12130 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7265 = ddx(i.uv);\n    float2 _7269 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_723_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _723_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7265;\n        float2 param_51 = _7269;\n        float param_52 = _723_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7265;\n        float2 param_57 = _7269;\n        float4 param_58 = param_53;\n        float param_59 = _723_fa_vt[2].w;\n        float4 _7308 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7265;\n        float2 param_61 = _7269;\n        float4 param_62 = param_54;\n        float param_63 = _723_fa_vt[2].w;\n        float4 _7319 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7308.xy, _7308.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7319.xy, _7319.zw), param_55.xxxx);\n        if (_723_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _723_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _723_fa_env_horizon.w);\n    }\n    float param_67 = _723_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7377 = fa_tex_fix(param_69, param_70);\n    float4 _12418 = mrt;\n    _12418.x = _7377.x;\n    _12418.y = _7377.y;\n    _12418.z = _7377.z;\n    mrt = _12418;\n    float2 _7401 = ddx(i.uv);\n    float2 _7405 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_723_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _723_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7401;\n        float2 param_74 = _7405;\n        float param_75 = _723_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7401;\n        float2 param_80 = _7405;\n        float4 param_81 = param_76;\n        float param_82 = _723_fa_vt[3].w;\n        float4 _7444 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7401;\n        float2 param_84 = _7405;\n        float4 param_85 = param_77;\n        float param_86 = _723_fa_vt[3].w;\n        float4 _7455 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7444.xy, _7444.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7455.xy, _7455.zw), param_78.xxxx);\n        if (_723_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _723_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _723_fa_env_horizon.w);\n    }\n    float param_90 = _723_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7514 = fa_tex_fix(param_92, param_93);\n    float2 _7526 = ddx(i.uv);\n    float2 _7530 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_723_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _723_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7526;\n        float2 param_97 = _7530;\n        float param_98 = _723_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7526;\n        float2 param_103 = _7530;\n        float4 param_104 = param_99;\n        float param_105 = _723_fa_vt[4].w;\n        float4 _7569 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7526;\n        float2 param_107 = _7530;\n        float4 param_108 = param_100;\n        float param_109 = _723_fa_vt[4].w;\n        float4 _7580 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7569.xy, _7569.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7580.xy, _7580.zw), param_101.xxxx);\n        if (_723_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _723_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _723_fa_env_horizon.w);\n    }\n    if (_723_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _723_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7650 = fa_tex_fix(param_115, param_116);\n    float _12135 = _723_fa_layers_a.x;\n    float _12136 = _723_fa_layers_a.y;\n    float _12139 = _723_fa_layers_a.z;\n    float _12138 = _723_fa_layers_b.w;\n    float _12141 = _723_fa_layers_c.x;\n    if (_723_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_723_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12135 *= _7514.y;\n            _12136 *= _7514.z;\n            _12138 *= occ_t.w;\n        }\n        if (_723_fa_layers_c.z > 1.5f)\n        {\n            _12139 *= mrt.x;\n            _12141 *= mrt.w;\n        }\n    }\n    Surface _12180 = { _7093.xyz, _7093.w, _12130, clamp(_723_fa_pbr.x * _7377.z, 0.0f, 1.0f), clamp(_723_fa_pbr.y * _7377.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_723_fa_maps.y * (_7514.x - 1.0f)), _723_fa_emissive.xyz + (_723_fa_model_emissive.xyz * _7650), _12135, _12136, _723_fa_layers_b.xyz, _12138, _12139, _723_fa_layers_a.w, _12141, _723_fa_layers_c.y, _723_fa_layers_d.xyz, _723_fa_tr_a.x, _723_fa_tr_a.y, _723_fa_tr_b.xyz, _723_fa_tr_a.z, _723_fa_layers_e.x, _723_fa_layers_e.y, _723_fa_layers_e.z, _723_fa_layers_f.xyz, _723_fa_layers_e.w, _12153 };\n    return _12180;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _10522 = fa_light_texel(param);\n    float2 _10527;\n    if ((level & 1) == 0)\n    {\n        _10527 = _10522.xy;\n    }\n    else\n    {\n        _10527 = _10522.zw;\n    }\n    float2 _10545 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10559 = min(floor((uv * _10545) * 0.0078125f.xx), ceil(_10545 * 0.0078125f.xx) - 1.0f.xx);\n    int _10575 = (int(_10527.x) + (int(_10559.y) * int(_10527.y))) + int(_10559.x);\n    int param_1 = (base_levels + 8) + (_10575 >> 2);\n    float4 _10583 = fa_light_texel(param_1);\n    int _10586 = _10575 & 3;\n    float _10590;\n    if (_10586 == 0)\n    {\n        _10590 = _10583.x;\n    }\n    else\n    {\n        float _10598;\n        if (_10586 == 1)\n        {\n            _10598 = _10583.y;\n        }\n        else\n        {\n            float _10606;\n            if (_10586 == 2)\n            {\n                _10606 = _10583.z;\n            }\n            else\n            {\n                _10606 = _10583.w;\n            }\n            _10598 = _10606;\n        }\n        _10590 = _10598;\n    }\n    float _10620 = max(_10590 - 1.0f, 0.0f);\n    float _10624 = floor(_10620 * 0.000244140625f);\n    float _10629 = _10620 - (_10624 * 4096.0f);\n    float _10633 = floor(_10629 * 0.015625f);\n    float2 _10649 = max(floor(g0.yz * exp2(-_10624)), 1.0f.xx);\n    return float4(((float2(_10629 - (_10633 * 64.0f), _10633) * 136.0f) + 4.0f.xx) + clamp((uv * _10649) - (min(floor(_10559 * exp2(float(level) - _10624)), ceil(_10649 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _10649);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _10696 = int(_723_fa_retro_b.w + 0.5f);\n    int param = _10696 - 1;\n    float4 _10701 = fa_light_texel(param);\n    int param_1 = _10696;\n    float4 _10706 = fa_light_texel(param_1);\n    int param_2 = _10696 + 1;\n    float4 _10711 = fa_light_texel(param_2);\n    int param_3 = _10696 + 2;\n    float4 _10716 = fa_light_texel(param_3);\n    int param_4 = _10696 + 3;\n    float4 _10721 = fa_light_texel(param_4);\n    int param_5 = _10696 + 4;\n    float4 _10726 = fa_light_texel(param_5);\n    float4 _10732 = float4(world, 1.0f);\n    float _10739 = dot(_10706, _10732);\n    float3 _10746 = ddx(world);\n    float3 _10749 = ddy(world);\n    float2 _10754 = _10721.xy;\n    float2 _10757 = (float3(dot(_10701, _10732), _10739, dot(_10711, _10732)).xz * _10754) + 0.5f.xx;\n    bool _10761 = any(bool2(_10757.x < 0.0f.xx.x, _10757.y < 0.0f.xx.y));\n    bool _10768;\n    if (!_10761)\n    {\n        _10768 = any(bool2(_10757.x > 1.0f.xx.x, _10757.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _10768 = _10761;\n    }\n    if (_10768)\n    {\n        return;\n    }\n    float3 _10774 = _10701.xyz;\n    float3 _10778 = _10711.xyz;\n    float2 _10786 = _10716.yz;\n    float2 _10787 = (float2(dot(_10774, _10746), dot(_10778, _10746)) * _10754) * _10786;\n    float2 _10803 = (float2(dot(_10774, _10749), dot(_10778, _10749)) * _10754) * _10786;\n    float _10807 = dot(_10787, _10787);\n    float _10811 = dot(_10803, _10803);\n    float4 param_6 = _10716;\n    int param_7 = int(_10716.x + 0.5f);\n    float2 param_8 = _10757;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_10807, _10811), max(_10807, _10811) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _10721.z - 1.0f));\n    float4 _10844 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _10849 = _10844.xy - 0.5f.xx;\n    float2 _10852 = floor(_10849);\n    int2 _10853 = int2(_10852);\n    float2 _10864 = _10849 - _10852;\n    float4 _10871 = fa_emissive_tex.Load(int3(_10853, 0));\n    float4 _10879 = fa_emissive_tex.Load(int3(_10853 + int2(1, 0), 0));\n    float4 _10887 = fa_emissive_tex.Load(int3(_10853 + int2(0, 1), 0));\n    float4 _10895 = fa_emissive_tex.Load(int3(_10853 + int2(1, 1), 0));\n    int2 _10902 = _10853 + int2(int(_10716.w + 0.5f), 0);\n    float4 _10904 = fa_emissive_tex.Load(int3(_10902, 0));\n    float4 _10914 = fa_emissive_tex.Load(int3(_10902 + int2(1, 0), 0));\n    float4 _10924 = fa_emissive_tex.Load(int3(_10902 + int2(0, 1), 0));\n    float4 _10934 = fa_emissive_tex.Load(int3(_10902 + int2(1, 1), 0));\n    float _10945 = ((_10871.w * 65280.0f) + (_10904.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10954 = ((_10879.w * 65280.0f) + (_10914.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10963 = ((_10887.w * 65280.0f) + (_10924.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10972 = ((_10895.w * 65280.0f) + (_10934.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10979 = _10864.x;\n    float _10987 = _10864.y;\n    float _10990 = _10726.y;\n    float _11005 = 1.0f - smoothstep(0.0f, _723_fa_leaf_b.w, (_10739 - (_10726.x + (lerp(lerp(_10945, _10954, _10979), lerp(_10963, _10972, _10979), _10987) * _10990))) * _10726.z);\n    if (_11005 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11016 = _10979.xxxx;\n    float4 _11026 = _10987.xxxx;\n    float4 _11027 = lerp(lerp(_10871, _10879, _11016), lerp(_10887, _10895, _11016), _11026);\n    float4 _11044 = lerp(lerp(_10904, _10914, _11016), lerp(_10924, _10934, _11016), _11026);\n    float2 _11054 = 1.0f.xx / max(_10754 * _10844.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11092 = (_11044.xy * 2.0f) - 1.0f.xx;\n    float3 _11112 = (normalize(float3(-((lerp(_10954 - _10945, _10972 - _10963, _10987) * _10990) / _11054.x), 1.0f, -((lerp(_10963 - _10945, _10972 - _10954, _10979) * _10990) / _11054.y))) * sqrt(max(1.0f - dot(_11092, _11092), 0.0f))) + float3(_11092.x, 0.0f, _11092.y);\n    float3 _11137;\n    if (_10721.w > 0.5f)\n    {\n        float3 param_10 = _11027.xyz;\n        float param_11 = 1.0f;\n        float3 _11144 = fa_tex_fix(param_10, param_11);\n        _11137 = _11144;\n    }\n    else\n    {\n        _11137 = _11027.xyz;\n    }\n    float3 _11150 = _11005.xxx;\n    s.albedo = lerp(s.albedo, _11137, _11150);\n    s.normal = normalize(lerp(s.normal, normalize(((_10774 * _11112.x) + (_10706.xyz * _11112.y)) + (_10778 * _11112.z)), _11150));\n    s.roughness = lerp(s.roughness, _11044.z, _11005);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1891 = rect.zw - rect.xy;\n    float2 _1895 = _1891 * atlas;\n    float2 _1899 = ddx * _1895;\n    float2 _1903 = ddy * _1895;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1891), clamp(0.5f * log2(max(max(dot(_1899, _1899), dot(_1903, _1903)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1936 = _723_fa_counts.y < 0.5f;\n    bool _1943;\n    if (!_1936)\n    {\n        _1943 = _723_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1943 = _1936;\n    }\n    if (_1943)\n    {\n        return;\n    }\n    float3 _1949 = ddx(world_pos);\n    float3 _1952 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1956 = fa_cluster_texel(param);\n    int _1960 = int(_1956.w);\n    if (_1960 < 1)\n    {\n        return;\n    }\n    int _1970 = int(_723_fa_counts.y + 0.5f);\n    int param_1 = _1970;\n    float4 _1974 = fa_light_texel(param_1);\n    float2 _1977 = _1974.yz;\n    int _1981 = int(_1974.w);\n    int param_2 = _1970 + 1;\n    float4 _1986 = fa_light_texel(param_2);\n    float _1987 = _1986.x;\n    int _1993 = int(_723_fa_counts.w + 0.5f) - 1;\n    int _1997 = int(_1956.z);\n    float3 _2262;\n    for (int k = 0; k < _1960; k++)\n    {\n        int _2010 = _1997 + k;\n        int param_3 = _1981 + (_2010 >> 2);\n        int _2027 = (_1970 + 2) + (int(fa_light_texel(param_3)[_2010 & 3]) * 7);\n        int param_4 = _2027 + 6;\n        float4 _2032 = fa_light_texel(param_4);\n        if (((int(_2032.w + 0.5f) >> _1993) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2027;\n        float4 _2047 = fa_light_texel(param_5);\n        int param_6 = _2027 + 1;\n        float4 _2052 = fa_light_texel(param_6);\n        int param_7 = _2027 + 2;\n        float4 _2057 = fa_light_texel(param_7);\n        float3 _2060 = _2047.xyz;\n        float _2065 = dot(_2060, world_pos) + _2047.w;\n        float3 _2067 = _2052.xyz;\n        float _2072 = dot(_2067, world_pos) + _2052.w;\n        float3 _2074 = _2057.xyz;\n        float _2079 = dot(_2074, world_pos) + _2057.w;\n        bool _2084 = abs(_2065) > 0.5f;\n        bool _2092;\n        if (!_2084)\n        {\n            _2092 = abs(_2072) > 0.5f;\n        }\n        else\n        {\n            _2092 = _2084;\n        }\n        bool _2100;\n        if (!_2092)\n        {\n            _2100 = abs(_2079) > 0.5f;\n        }\n        else\n        {\n            _2100 = _2092;\n        }\n        if (_2100)\n        {\n            continue;\n        }\n        float _2115 = clamp(dot(geo_normal, normalize(_2074)) * _2032.z, 0.0f, 1.0f);\n        if (_2115 <= 0.0f)\n        {\n            continue;\n        }\n        float _2135 = (clamp((0.5f - abs(_2079)) * 10.0f, 0.0f, 1.0f) * _2115) * _2032.x;\n        float2 _2143 = float2(_2065 + 0.5f, 0.5f - _2072);\n        float2 _2153 = float2(dot(_2060, _1949), dot(_2067, _1949));\n        float2 _2163 = float2(dot(_2060, _1952), dot(_2067, _1952));\n        int param_8 = _2027 + 5;\n        float4 _2168 = fa_light_texel(param_8);\n        int param_9 = _2027 + 3;\n        float4 _2173 = fa_light_texel(param_9);\n        int param_10 = _2027 + 4;\n        float4 _2178 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2168.xyz;\n        bool _2188 = _2173.z > _2173.x;\n        if (_2188)\n        {\n            float4 param_11 = _2173;\n            float2 param_12 = _2143;\n            float2 param_13 = _1977;\n            float2 param_14 = _2153;\n            float2 param_15 = _2163;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1987 > 0.5f) && (_1987 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2214 = fa_dc_to_linear(param_16);\n                float4 _12231 = tx;\n                _12231.x = _2214.x;\n                _12231.y = _2214.y;\n                _12231.z = _2214.z;\n                tx = _12231;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2135 * tex_a) * _2168.w, 0.0f, 1.0f).xxx);\n        if (_2178.z > _2178.x)\n        {\n            float4 param_17 = _2178;\n            float2 param_18 = _2143;\n            float2 param_19 = _1977;\n            float2 param_20 = _2153;\n            float2 param_21 = _2163;\n            float4 _2258 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1987 > 1.5f)\n            {\n                float3 param_22 = _2258.xyz;\n                float3 _2268 = fa_dc_to_srgb(param_22);\n                _2262 = _2268;\n            }\n            else\n            {\n                _2262 = _2258.xyz;\n            }\n            float3 _2277 = (_2262 * 2.0f) - 1.0f.xxx;\n            float2 _2282 = _2277.xy * _2032.y;\n            float3 _2304 = (normalize(_2060) * _2282.x) + (normalize(_2067) * _2282.y);\n            float3 _2307 = normalize(normal);\n            normal = normalize(lerp(_2307, normalize((_2307 * max(_2277.z, 0.0500000007450580596923828125f)) + (_2304 - (_2307 * dot(_2307, _2304)))), clamp(_2135 * (_2188 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7985 = ix < org.x;\n    bool _7994;\n    if (!_7985)\n    {\n        _7994 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7994 = _7985;\n    }\n    bool _8002;\n    if (!_7994)\n    {\n        _8002 = iz < org.y;\n    }\n    else\n    {\n        _8002 = _7994;\n    }\n    bool _8011;\n    if (!_8002)\n    {\n        _8011 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8011 = _8002;\n    }\n    if (_8011)\n    {\n        return 0.0f;\n    }\n    int _8021 = ((ix & 31) * 32) + (iz & 31);\n    int _8026 = base + (_8021 >> 2);\n    float4 _8037 = fa_light_tex.Load(int3(int2(_8026 & 1023, _8026 >> 10), 0));\n    int _8040 = _8021 & 3;\n    float _8044;\n    if (_8040 == 0)\n    {\n        _8044 = _8037.x;\n    }\n    else\n    {\n        float _8052;\n        if (_8040 == 1)\n        {\n            _8052 = _8037.y;\n        }\n        else\n        {\n            float _8060;\n            if (_8040 == 2)\n            {\n                _8060 = _8037.z;\n            }\n            else\n            {\n                _8060 = _8037.w;\n            }\n            _8052 = _8060;\n        }\n        _8044 = _8052;\n    }\n    return float(y < (_8044 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_723_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8090 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8095 = _8090.xz - 0.5f.xx;\n    float2 _8098 = floor(_8095);\n    float2 _8102 = _8095 - _8098;\n    int _8106 = int(_8098.x);\n    int _8110 = int(_8098.y);\n    int _8114 = int(_723_fa_weather3.x);\n    int2 _8122 = int2(int(_723_fa_weather3.y), int(_723_fa_weather3.z));\n    int param = _8106;\n    int param_1 = _8110;\n    float _8130 = _8090.y;\n    float param_2 = _8130;\n    int param_3 = _8114;\n    int2 param_4 = _8122;\n    int _8138 = _8106 + 1;\n    int param_5 = _8138;\n    int param_6 = _8110;\n    float param_7 = _8130;\n    int param_8 = _8114;\n    int2 param_9 = _8122;\n    int _8152 = _8110 + 1;\n    int param_10 = _8106;\n    int param_11 = _8152;\n    float param_12 = _8130;\n    int param_13 = _8114;\n    int2 param_14 = _8122;\n    int param_15 = _8138;\n    int param_16 = _8152;\n    float param_17 = _8130;\n    int param_18 = _8114;\n    int2 param_19 = _8122;\n    float _8182 = _8102.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8182), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8182), _8102.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _723_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7772 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7782 = _7772 + dot(_7772, _7772.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7782.x + _7782.y) * _7782.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7796 = floor(p);\n    float2 _7799 = frac(p);\n    float2 _7807 = (_7799 * _7799) * (3.0f.xx - (_7799 * 2.0f));\n    float2 _7812 = mod(_7796, period.xx);\n    float2 _7819 = mod(_7796 + 1.0f.xx, period.xx);\n    float2 param = _7812;\n    float2 param_1 = float2(_7819.x, _7812.y);\n    float _7831 = _7807.x;\n    float2 param_2 = float2(_7812.x, _7819.y);\n    float2 param_3 = _7819;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7831), lerp(fa_hash21(param_2), fa_hash21(param_3), _7831), _7807.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7874 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7874 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7882 = xz * 3.0f;\n    float2 _7888 = mod(floor(_7882), 3840.0f.xx);\n    float2 param = _7888 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7906 = frac(_7882) - 0.5f.xx;\n    float2 param_1 = _7888 + 3.0f.xx;\n    float2 param_2 = _7888 + 29.0f.xx;\n    float2 _7924 = _7906 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7888 + 17.0f.xx;\n    float _7936 = frac((_723_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7939 = length(_7924);\n    float _7944 = _7939 - (_7936 * 0.3499999940395355224609375f);\n    return (_7924 / max(_7939, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7944 * 70.0f) * (((1.0f - _7936) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7944)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7906.x), abs(_7906.y))))) * _7874);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8198 = clamp(_723_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8198;\n    float _8202 = clamp(_723_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8202;\n    float _8206 = clamp(_723_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8206;\n    if (((_8198 <= 0.0f) && (_8202 <= 0.0f)) && (_8206 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8224 = 1.0f - fa_shelter(param);\n    float _8226 = wet;\n    float _8227 = _8226 * _8224;\n    wet = _8227;\n    float _8229 = snow;\n    float _8230 = _8229 * _8224;\n    snow = _8230;\n    float _8232 = pud;\n    float _8233 = _8232 * _8224;\n    pud = _8233;\n    if (((_8227 <= 0.0f) && (_8230 <= 0.0f)) && (_8233 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8248 = s.normal;\n    float _8252 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8248).y);\n    float _8255 = s.metallic;\n    float _8257 = 1.0f - clamp(_8255, 0.0f, 1.0f);\n    float _8261 = 1.0f - _8252;\n    float _8262 = wet * _8261;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8262) * _8257));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8262);\n    float _8285 = (0.300000011920928955078125f * _8262) * _8257;\n    if (_8285 > s.clearcoat)\n    {\n        s.clearcoat = _8285;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8298;\n    if (pud > 0.0f)\n    {\n        _8298 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8298 = 0.0f;\n    }\n    if (_8298 > 0.0f)\n    {\n        float2 _8316 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8316 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8316 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8350 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8298) * _8261;\n        if (_8350 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8350.xxx);\n            float _8365 = clamp(_723_fa_weather2.x, 0.0f, 1.0f);\n            if (_8365 > 0.0f)\n            {\n                float2 param_5 = _8316;\n                float param_6 = _8365;\n                float param_7 = fa_footprint;\n                float2 _8377 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8377.x, 0.0f, _8377.y) * _8350);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8350));\n            s.metallic *= (1.0f - _8350);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8350);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8350);\n            s.clearcoat = max(s.clearcoat, _8350);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_723_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8252 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8261;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8252);\n    s.clearcoat *= _8261;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9085 = float(3 << rootLevel);\n    float span = _9085;\n    float3 _9091 = floor(rel / _9085.xxx);\n    bool _9094 = any(bool3(_9091.x < 0.0f.xxx.x, _9091.y < 0.0f.xxx.y, _9091.z < 0.0f.xxx.z));\n    bool _9102;\n    if (!_9094)\n    {\n        _9102 = any(bool3(_9091.x >= dims.x, _9091.y >= dims.y, _9091.z >= dims.z));\n    }\n    else\n    {\n        _9102 = _9094;\n    }\n    if (_9102)\n    {\n        return 0;\n    }\n    int _9122 = int((_9091.x + (dims.x * (_9091.y + (dims.y * _9091.z)))) + 0.5f);\n    int param = base + (_9122 / 4);\n    int code = int(fa_light_texel(param)[_9122 & 3]);\n    float3 org = _9091 * span;\n    int _9140 = rootLevel + 2;\n    for (int k = 0; (k < _9140) && (code > 0); k++)\n    {\n        float _9153 = span;\n        float _9154 = _9153 * 0.5f;\n        span = _9154;\n        float3 _9156 = org;\n        float3 _9161 = step(_9156 + _9154.xxx, rel);\n        org = _9156 + (_9161 * _9154);\n        int _9179 = int(((_9161.x + (2.0f * _9161.y)) + (4.0f * _9161.z)) + 0.5f);\n        int param_1 = (base + code) + (_9179 / 4);\n        code = int(fa_light_texel(param_1)[_9179 & 3]);\n    }\n    int _9196;\n    if (code < 0)\n    {\n        _9196 = -code;\n    }\n    else\n    {\n        _9196 = 0;\n    }\n    return _9196;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5606_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5606_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5567 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5570 = _5567.x;\n    float _5572 = _5567.z;\n    float2 e = float2(_5570, _5572);\n    if (_5567.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5572)) * ((_5570 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5570)) * ((_5572 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9211 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9219 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9227 = fa_light_texel(param_2);\n    float _9231 = max(_9211.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9239 = (fa_world_pos - _9211.xyz) / _9231.xxx;\n    int _9246 = region + int(_9227.x + 0.5f);\n    int param_3 = _9246;\n    float3 param_4 = _9239;\n    float3 param_5 = _9219.xyz;\n    int param_6 = int(_9219.w + 0.5f);\n    int _9260 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9260 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9274 = _9239 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9278 = _9246 + _9260;\n    int param_7 = _9278;\n    float4 _9280 = fa_light_texel(param_7);\n    bool _9284 = _9280.x < 0.0f;\n    int _9287;\n    if (_9284)\n    {\n        _9287 = min(int(_9280.y + 0.5f), 8);\n    }\n    else\n    {\n        _9287 = 1;\n    }\n    float _9301 = 0.3257350027561187744140625f * n.y;\n    float _9305 = 0.3257350027561187744140625f * n.z;\n    float _9309 = 0.3257350027561187744140625f * n.x;\n    float _9316 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9323 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9332 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9339 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9352 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9362 = 8 + int(_9227.w);\n    int _9374;\n    float _9530;\n    float _9543;\n    float _9557;\n    for (int i = 0; i < _9287; i++)\n    {\n        if (_9284)\n        {\n            int param_8 = (_9278 + 1) + (i / 4);\n            _9374 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9374 = _9260;\n        }\n        float4 brick = _9280;\n        if (_9284)\n        {\n            int param_9 = _9246 + _9374;\n            brick = fa_light_texel(param_9);\n        }\n        int _9407 = int(brick.x + 0.5f);\n        int _9410 = _9407 & 15;\n        float _9414 = float(1 << _9410);\n        bool _9417 = !_9284;\n        bool _9423;\n        if (_9417)\n        {\n            _9423 = (_9407 & 16) != 0;\n        }\n        else\n        {\n            _9423 = _9417;\n        }\n        bool _9427 = (_9407 & 32) != 0;\n        float3 spot = _9239;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9284)\n        {\n            float3 _9436 = spot;\n            float3 _9445 = clamp(_9436, brick.yzw, brick.yzw + (3.0f * _9414).xxx);\n            float _9452 = 1.0f - (length(_9436 - _9445) / _9414);\n            within = _9452;\n            spot = _9445;\n            if (!(_9452 > 0.0f))\n            {\n                continue;\n            }\n            float _9462 = 1.0f - within;\n            pull = within / max(_9462 * _9462, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9231 * _9414;\n            info.x = float(_9410);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9489 = (spot - brick.yzw) / _9414.xxx;\n        float3 _9492 = floor(_9489);\n        float3 _9493 = clamp(_9492, 0.0f.xxx, 2.0f.xxx);\n        float3 _9498 = clamp(_9489 - _9493, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9362; k++)\n        {\n            float _9516 = float(k & 1);\n            float _9520 = float((k >> 1) & 1);\n            float _9524 = float((k >> 2) & 1);\n            if (_9516 > 0.5f)\n            {\n                _9530 = _9498.x;\n            }\n            else\n            {\n                _9530 = 1.0f - _9498.x;\n            }\n            if (_9520 > 0.5f)\n            {\n                _9543 = _9498.y;\n            }\n            else\n            {\n                _9543 = 1.0f - _9498.y;\n            }\n            if (_9524 > 0.5f)\n            {\n                _9557 = _9498.z;\n            }\n            else\n            {\n                _9557 = 1.0f - _9498.z;\n            }\n            float w = (_9530 * _9543) * _9557;\n            float3 _9571 = _9493 + float3(_9516, _9520, _9524);\n            int _9584 = int(((_9571.x + (4.0f * _9571.y)) + (16.0f * _9571.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9246 + _9374) + 1) + (_9584 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9604 = int(blocks[_9584 & 3]);\n            if (_9604 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9604 < 0))\n            {\n                continue;\n            }\n            float2 _9631 = float2(float(_9604 % 102) * 10.0f, 1024.0f + (float(_9604 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9427)\n            {\n                float2 param_11 = _9631 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9654 = ((_9274 - (brick.yzw + (_9571 * _9414))) * _9231) - moved;\n            float _9657 = length(_9654);\n            if (_9657 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9666 = _9654 / _9657.xxx;\n                float _9673 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9666, n)) * 0.5f);\n                w *= (_9673 * _9673);\n                if (!_9423)\n                {\n                    float3 param_12 = _9666;\n                    float2 param_13 = (_9631 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9694 = fa_gi_fetch(param_13);\n                    float _9701 = min(_9657 / _9227.y, 1.0f);\n                    float _9704 = _9694.x;\n                    if (_9701 > _9704)\n                    {\n                        float _9717 = max(_9694.y - (_9704 * _9704), 0.0f);\n                        float _9722 = _9701 - _9704;\n                        float _9731 = _9717 / max(_9717 + (_9722 * _9722), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9731 * _9731) * _9731);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9631 + float2(0.5f, 10.5f);\n            float4 _9751 = fa_gi_fetch(param_14);\n            float2 param_15 = _9631 + float2(1.5f, 10.5f);\n            float4 _9756 = fa_gi_fetch(param_15);\n            float2 param_16 = _9631 + float2(2.5f, 10.5f);\n            float4 _9761 = fa_gi_fetch(param_16);\n            float2 param_17 = _9631 + float2(3.5f, 10.5f);\n            float4 _9766 = fa_gi_fetch(param_17);\n            float2 param_18 = _9631 + float2(4.5f, 10.5f);\n            float4 _9771 = fa_gi_fetch(param_18);\n            float2 param_19 = _9631 + float2(5.5f, 10.5f);\n            float4 _9776 = fa_gi_fetch(param_19);\n            float2 param_20 = _9631 + float2(6.5f, 10.5f);\n            here += ((((((((((_9751.xyz * 0.2820948064327239990234375f) + (float3(_9751.w, _9756.xy) * _9301)) + (float3(_9756.zw, _9761.x) * _9305)) + (_9761.yzw * _9309)) + (_9766.xyz * _9316)) + (float3(_9766.w, _9771.xy) * _9323)) + (float3(_9771.zw, _9776.x) * _9332)) + (_9776.yzw * _9339)) + (fa_gi_fetch(param_20).xyz * _9352)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9867 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9867 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9867 / total));\n        weights += _9867;\n        if (_9417 || (_9867 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9492, 1.0f.xxx), 2.0f);\n        }\n        if (_9284 && (_9867 > strongest))\n        {\n            strongest = _9867;\n            spacing = _9231 * _9414;\n            info.x = float(_9410);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9227.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9941 = !moving;\n    bool _9948;\n    if (_9941)\n    {\n        _9948 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9948 = _9941;\n    }\n    if (_9948)\n    {\n        return;\n    }\n    float4 _9953 = slot;\n    float _9955 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9953;\n    spacing = _9955;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9964 = left * layer.w;\n    bool _9967 = !(left > 0.001000000047497451305389404296875f);\n    bool _9974;\n    if (!_9967)\n    {\n        _9974 = !(_9964 > 0.0f);\n    }\n    else\n    {\n        _9974 = _9967;\n    }\n    if (_9974)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9964);\n    left -= _9964;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _9992 = int(_723_fa_pv.x + 0.5f);\n    int _9997 = int(_723_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9997) && (i < 8); i++)\n    {\n        int param = _9992;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10040 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10040;\n        if (!(_10040.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9997 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_723_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5547 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5547;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_723_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5663 = (1.0f - _723_fa_rpa_tile.w) - _723_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5668 = _723_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5663 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5668)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _723_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5663;\n            }\n        }\n        else\n        {\n            amb = _723_fa_ambient.xyz * _5663;\n        }\n    }\n    bool _5719 = _723_fa_rpa_tile.w > 0.0f;\n    if (_5719)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _723_fa_rpa_tile.xy;\n            float param_4 = _723_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _723_fa_rpa_tile.w);\n        }\n    }\n    bool _5750 = _723_fa_rpb_tile.w > 0.0f;\n    if (_5750)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _723_fa_rpb_tile.xy;\n            float param_7 = _723_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _723_fa_rpb_tile.w);\n        }\n    }\n    if ((_5668 || _5719) || _5750)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8466 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8471 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8476 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8481 = fa_light_texel(param_3);\n    bool _8484 = _8481.z < 0.5f;\n    bool _8492;\n    if (!_8484)\n    {\n        _8492 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8492 = _8484;\n    }\n    if (_8492)\n    {\n        return 0.0f.xxx;\n    }\n    float _8499 = max(_8466.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8502 = _8471.xyz;\n    float3 _8506 = _8466.xyz;\n    float3 _8510 = (fa_world_pos - _8506) / _8499.xxx;\n    float3 _8519 = min(_8510 + 0.5f.xxx, (_8502 - 0.5f.xxx) - _8510);\n    float _8528 = min(_8519.x, min(_8519.y, _8519.z));\n    if (!(_8528 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8543 = _8502 - 1.0f.xxx;\n    float3 _8544 = clamp(_8510, 0.0f.xxx, _8543);\n    float3 _8552 = min(floor(_8544), max(_8502 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8556 = _8544 - _8552;\n    float3 _8568 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8499));\n    int _8573 = int(_8476.y + 0.5f);\n    float _8578 = 0.3257350027561187744140625f * n.y;\n    float _8582 = 0.3257350027561187744140625f * n.z;\n    float _8586 = 0.3257350027561187744140625f * n.x;\n    float _8593 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8600 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8609 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8616 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8629 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8636 = 8 + int(_8481.w);\n    float _8663;\n    float _8676;\n    float _8690;\n    for (int k = 0; k < _8636; k++)\n    {\n        float _8649 = float(k & 1);\n        float _8653 = float((k >> 1) & 1);\n        float _8657 = float((k >> 2) & 1);\n        if (_8649 > 0.5f)\n        {\n            _8663 = _8556.x;\n        }\n        else\n        {\n            _8663 = 1.0f - _8556.x;\n        }\n        if (_8653 > 0.5f)\n        {\n            _8676 = _8556.y;\n        }\n        else\n        {\n            _8676 = 1.0f - _8556.y;\n        }\n        if (_8657 > 0.5f)\n        {\n            _8690 = _8556.z;\n        }\n        else\n        {\n            _8690 = 1.0f - _8556.z;\n        }\n        float _8700 = (_8663 * _8676) * _8690;\n        if (!(_8700 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8713 = min(_8552 + float3(_8649, _8653, _8657), _8543);\n        int _8733 = int(((_8476.x + _8713.x) + (_8471.x * (_8713.y + (_8471.y * _8713.z)))) + 0.5f);\n        float2 _8747 = float2(float(_8733 % _8573) * 10.0f, 1024.0f + (float(_8733 / _8573) * 11.0f));\n        float2 param_4 = _8747 + float2(9.5f, 10.5f);\n        float4 _8755 = fa_gi_fetch(param_4);\n        bool _8758 = _8755.y < 0.5f;\n        bool _8767;\n        if (!_8758)\n        {\n            _8767 = _8755.x > _8481.y;\n        }\n        else\n        {\n            _8767 = _8758;\n        }\n        if (_8767)\n        {\n            continue;\n        }\n        float3 _8779 = _8568 - (_8506 + (_8713 * _8499));\n        float _8782 = length(_8779);\n        float3 _8788 = _8779 / max(_8782, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8798 = max(9.9999997473787516355514526367188e-05f, (dot(-_8788, n) + 1.0f) * 0.5f);\n        float w = _8700 * (_8798 * _8798);\n        float3 param_5 = _8788;\n        float2 param_6 = (_8747 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8818 = fa_gi_fetch(param_6);\n        float _8825 = _8782 / max(_8476.z, 9.9999997473787516355514526367188e-05f);\n        float _8828 = _8818.x;\n        if (_8825 > _8828)\n        {\n            float _8841 = max(_8818.y - (_8828 * _8828), 0.0f);\n            float _8846 = _8825 - _8828;\n            float _8855 = _8841 / max(_8841 + (_8846 * _8846), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8855 * _8855) * _8855);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8747 + float2(0.5f, 10.5f);\n        float2 param_8 = _8747 + float2(1.5f, 10.5f);\n        float2 param_9 = _8747 + float2(2.5f, 10.5f);\n        float2 param_10 = _8747 + float2(3.5f, 10.5f);\n        float2 param_11 = _8747 + float2(4.5f, 10.5f);\n        float2 param_12 = _8747 + float2(5.5f, 10.5f);\n        float2 param_13 = _8747 + float2(6.5f, 10.5f);\n        float2 param_14 = _8747 + float2(7.5f, 10.5f);\n        float2 param_15 = _8747 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8578)) + (fa_gi_fetch(param_9).xyz * _8582)) + (fa_gi_fetch(param_10).xyz * _8586)) + (fa_gi_fetch(param_11).xyz * _8593)) + (fa_gi_fetch(param_12).xyz * _8600)) + (fa_gi_fetch(param_13).xyz * _8609)) + (fa_gi_fetch(param_14).xyz * _8616)) + (fa_gi_fetch(param_15).xyz * _8629)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8528 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8982;\n    if (_723_fa_gi.z > 0.5f)\n    {\n        _8982 = _8481.x;\n    }\n    else\n    {\n        _8982 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8476.w * _8982);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _9002 = _723_fa_stereo_px.x > 0.0f;\n    bool _9010;\n    if (_9002)\n    {\n        _9010 = gl_FragCoord.x >= _723_fa_stereo_px.x;\n    }\n    else\n    {\n        _9010 = _9002;\n    }\n    float4 _9011;\n    if (_9010)\n    {\n        _9011 = _723_fa_camera_pos_r;\n    }\n    else\n    {\n        _9011 = _723_fa_camera_pos;\n    }\n    float3 _9023 = normalize(_9011.xyz - fa_world_pos);\n    int _9028 = int(_723_fa_gi.x + 0.5f);\n    int _9033 = int(_723_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9033) && (k < 8); k++)\n    {\n        int param = _9028 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9023;\n        float3 _9058 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9063 = param_3 * left;\n        acc += (_9058 * _9063);\n        left -= _9063;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10341 = 1.0f - fa_pv_cover;\n    float left = _10341;\n    if ((_723_fa_gi.y > 0.5f) && (_10341 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10356 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10356;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_723_fa_gi_px.x > 0.5f)\n    {\n        float4 _10397 = float4(fa_world_pos, 1.0f);\n        float2 _10416 = float2(dot(_723_fa_ct_vpx, _10397), dot(_723_fa_ct_vpy, _10397)) / max(dot(_723_fa_ct_vpw, _10397), 9.9999997473787516355514526367188e-05f).xx;\n        float _10425;\n        if (_723_fa_ct_a.y > 0.5f)\n        {\n            _10425 = (_10416.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10425 = 0.5f - (_10416.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10416.x * 0.5f) + 0.5f, _10425) * _723_fa_ct_a.zw), int2(0, 0), int2(_723_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_723_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _723_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_723_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    return float3(0.0f, ambientColor.y, 0.0f);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_723_fa_cl_info.x) + int(_723_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_723_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6077;\n    if (fa_lm.z > 0.5f)\n    {\n        _6077 = 0.0f;\n    }\n    else\n    {\n        _6077 = (1.0f - clamp(_723_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6093 = _723_fa_gi_px.y > 0.5f;\n    if ((_6077 >= 1.0f) && (!_6093))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6108 = fa_light_texel(param_1);\n    bool _6123;\n    if (_6093)\n    {\n        _6123 = (int(_6108.y + 0.5f) & (int(_723_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6123 = _6093;\n    }\n    if (_6123)\n    {\n        return 0.0f;\n    }\n    bool _6128 = _6077 < 1.0f;\n    bool _6134;\n    if (_6128)\n    {\n        _6134 = _6108.w > 0.5f;\n    }\n    else\n    {\n        _6134 = _6128;\n    }\n    return _6134 ? _6077 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _890 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _903 = (c - (ru * hx)) - p;\n        float3 _909 = ru * (2.0f * hx);\n        float _915 = max(dot(_909, _909), 9.9999999392252902907785028219223e-09f);\n        float _919 = dot(_903, _909);\n        float t = clamp((-_919) / _915, 0.0f, 1.0f);\n        if (_890)\n        {\n            float _934 = dot(r, _909);\n            float _940 = _915 - (_934 * _934);\n            if (abs(_940) > (9.9999997473787516355514526367188e-06f * _915))\n            {\n                t = clamp(((dot(r, _903) * _934) - _919) / _940, 0.0f, 1.0f);\n            }\n        }\n        return (p + _903) + (_909 * t);\n    }\n    float3 q = p;\n    float _972 = dot(r, axis);\n    bool _980;\n    if (_890)\n    {\n        _980 = abs(_972) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _980 = _890;\n    }\n    if (_980)\n    {\n        float _990 = dot(c - p, axis) / _972;\n        if (_990 > 0.0f)\n        {\n            q = p + (r * _990);\n        }\n    }\n    float3 _1003 = q - c;\n    float2 xy = float2(dot(_1003, ru), dot(_1003, uu));\n    if (shape > 0.5f)\n    {\n        float _1018 = length(xy);\n        if (_1018 > hx)\n        {\n            xy *= (hx / _1018);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _771_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _771_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _809 = dot(d, right);\n    float _813 = dot(d, up);\n    float _824;\n    if (((_809 * _809) + (_813 * _813)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _824 = atan2(_813, _809) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _824 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_824 - floor(_824)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _596 = abs(d);\n    float _598 = _596.x;\n    float _600 = _596.y;\n    bool _601 = _598 >= _600;\n    bool _609;\n    if (_601)\n    {\n        _609 = _598 >= _596.z;\n    }\n    else\n    {\n        _609 = _601;\n    }\n    int _610;\n    if (_609)\n    {\n        _610 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _623;\n        if (_600 >= _596.z)\n        {\n            _623 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _623 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _610 = _623;\n    }\n    return _610;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1056 = fa_light_base(param);\n    bool _1060 = _723_fa_ambient.w > 4.5f;\n    int param_1 = _1056;\n    float4 _1064 = fa_light_texel(param_1);\n    int param_2 = _1056 + 1;\n    float4 _1069 = fa_light_texel(param_2);\n    float _1072 = _1069.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1082 = _1060 && (_1072 > 2.5f);\n    fa_light_is_area = _1082;\n    bool _1084 = _1072 < 0.5f;\n    float3 l;\n    if (_1084)\n    {\n        l = normalize(_1064.xyz);\n        if (_1060)\n        {\n            int param_3 = _1056 + 6;\n            float4 _1098 = fa_light_texel(param_3);\n            if (_1098.z > 0.5f)\n            {\n                int param_4 = _1056 + 4;\n                float4 _1108 = fa_light_texel(param_4);\n                int param_5 = _1056 + 5;\n                float4 _1113 = fa_light_texel(param_5);\n                float2 param_6 = _1098.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1108.xyz) * _1108.w, (-dot(world_pos, _1113.xyz)) * _1113.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1143 = _1064.xyz;\n        float3 _1145 = _1143 - world_pos;\n        float3 to_light = _1145;\n        float _1148 = length(_1145);\n        float reach = _1148;\n        bool front = true;\n        if (_1082)\n        {\n            int param_8 = _1056 + 7;\n            reach = max(_1148 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1056 + 4;\n            float4 _1172 = fa_light_texel(param_9);\n            int param_10 = _1056 + 5;\n            float4 _1177 = fa_light_texel(param_10);\n            int param_11 = _1056 + 6;\n            float4 _1182 = fa_light_texel(param_11);\n            float _1183 = _1182.w;\n            int param_12 = _1056 + 2;\n            float3 _1190 = normalize(fa_light_texel(param_12).xyz);\n            bool _1192 = _1183 > 1.5f;\n            bool _1200;\n            if (!_1192)\n            {\n                _1200 = dot(_1190, to_light) < 0.0f;\n            }\n            else\n            {\n                _1200 = _1192;\n            }\n            front = _1200;\n            float3 r = 0.0f.xxx;\n            bool _1206 = _723_fa_stereo_px.x > 0.0f;\n            bool _1217;\n            if (_1206)\n            {\n                _1217 = gl_FragCoord.x >= _723_fa_stereo_px.x;\n            }\n            else\n            {\n                _1217 = _1206;\n            }\n            float4 _1218;\n            if (_1217)\n            {\n                _1218 = _723_fa_camera_pos_r;\n            }\n            else\n            {\n                _1218 = _723_fa_camera_pos;\n            }\n            float3 _1231 = _1218.xyz - world_pos;\n            bool _1235 = dot(n, n) > 0.5f;\n            bool _1243;\n            if (_1235)\n            {\n                _1243 = dot(_1231, _1231) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1243 = _1235;\n            }\n            if (_1243)\n            {\n                r = reflect(-normalize(_1231), normalize(n));\n            }\n            float3 param_13 = _1143;\n            float3 param_14 = _1190;\n            float3 param_15 = _1172.xyz;\n            float3 param_16 = _1177.xyz;\n            float param_17 = _1172.w;\n            float param_18 = _1177.w;\n            float param_19 = _1183;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1279 = length(to_light);\n        dist = _1279;\n        l = to_light / max(_1279, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1293 = reach / max(_1064.w, 0.001000000047497451305389404296875f);\n        float _1299 = clamp(1.0f - (_1293 * _1293), 0.0f, 1.0f);\n        float _1301;\n        if (front)\n        {\n            _1301 = _1299 * _1299;\n        }\n        else\n        {\n            _1301 = 0.0f;\n        }\n        atten = _1301;\n        bool _1312 = _1072 < 2.5f;\n        if ((_1072 > 1.5f) && _1312)\n        {\n            int param_22 = _1056 + 2;\n            float4 _1320 = fa_light_texel(param_22);\n            float _1330 = _1320.w;\n            int param_23 = _1056 + 3;\n            float4 _1335 = fa_light_texel(param_23);\n            float _1336 = _1335.x;\n            float cos_inner = _1336;\n            if (_1336 > 1.5f)\n            {\n                cos_inner = lerp(_1330, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1330, cos_inner, dot(-l, normalize(_1320.xyz)));\n        }\n        if (_1060 && (_1072 < 1.5f))\n        {\n            int param_24 = _1056 + 6;\n            float4 _1360 = fa_light_texel(param_24);\n            if (_1360.z > 0.5f)\n            {\n                float3 _1368 = -to_light;\n                int param_25 = _1056 + 4;\n                int param_26 = _1056 + 5;\n                float3 _1382 = fa_light_texel(param_25).xyz;\n                float3 _1386 = fa_light_texel(param_26).xyz;\n                float3 _1395 = float3(dot(_1368, _1382), dot(_1368, _1386), dot(_1368, cross(_1382, _1386)));\n                float3 param_27 = _1395;\n                int _1399 = fa_cube_face(param_27);\n                int param_28 = _1399;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1426 = float2(dot(_1395, cross(param_29, param_30)), dot(_1395, param_30)) / max(dot(_1395, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1430 = _1399 / 3;\n                float2 param_31 = _1360.xy + (float2(float(_1399 - (_1430 * 3)), float(_1430)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1426.x), 0.5f - (0.5f * _1426.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1056 + 7;\n            float4 _1460 = fa_light_texel(param_33);\n            if (_1460.z > 0.5f)\n            {\n                int param_34 = _1056 + 2;\n                int param_35 = _1056 + 4;\n                int param_36 = _1056 + 5;\n                float2 param_37 = _1460.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1060 && _1312)\n            {\n                int param_42 = _1056 + 6;\n                float4 _1507 = fa_light_texel(param_42);\n                int param_43 = _1056 + 7;\n                float4 _1512 = fa_light_texel(param_43);\n                bool _1515 = _1507.z > 0.5f;\n                bool _1522;\n                if (!_1515)\n                {\n                    _1522 = _1512.z > 0.5f;\n                }\n                else\n                {\n                    _1522 = _1515;\n                }\n                if (_1522)\n                {\n                    int param_44 = _1056 + 2;\n                    float4 _1529 = fa_light_texel(param_44);\n                    float3 _1533 = normalize(_1529.xyz);\n                    int param_45 = _1056 + 4;\n                    float4 _1538 = fa_light_texel(param_45);\n                    int param_46 = _1056 + 5;\n                    float4 _1543 = fa_light_texel(param_46);\n                    if (_1515)\n                    {\n                        float3 _1551 = -to_light;\n                        float _1558 = _1529.w;\n                        float _1574 = 0.5f / max(dot(_1551, _1533) * (sqrt(max(1.0f - (_1558 * _1558), 0.0f)) / max(_1558, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1507.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1551, _1538.xyz) * _1574), 0.5f - (dot(_1551, _1543.xyz) * _1574));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1512.z > 0.5f)\n                    {\n                        float2 param_49 = _1512.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1533;\n                        float3 param_52 = _1538.xyz;\n                        float3 param_53 = _1543.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12084 = _1069.xyz * atten;\n    if (_1060)\n    {\n        _12084 *= fa_light_tint;\n    }\n    int _1642;\n    if (_1084)\n    {\n        _1642 = 0;\n    }\n    else\n    {\n        _1642 = ((_1072 > 1.5f) && (_1072 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12095 = { l, _12084, atten, 1.0f, dist, _1642 };\n    return _12095;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5037 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5044 = fa_screen_tex.Load(int3(_5037, 0));\n    bool _5047 = _5044.w > 0.5f;\n    bool _5057;\n    if (_5047)\n    {\n        _5057 = abs(d - _5044.x) <= tol;\n    }\n    else\n    {\n        _5057 = _5047;\n    }\n    if (_5057)\n    {\n        best = min(best, mod(floor(_5044.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5037;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3233 = int(face.y + 0.5f);\n    int _3244 = 32 >> _3233;\n    int _3247 = 32 >> ((want < _3233) ? _3233 : want);\n    int n = _3247;\n    float2 _3259 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3271 = int2(clamp(floor(_3259 * float(_3247)), 0.0f.xx, float(_3247 - 1).xx));\n    int2 page = _3271;\n    int _3289 = (((((_3244 * _3244) - (_3247 * _3247)) * 4) / 3) + (_3271.y * _3247)) + _3271.x;\n    int param = int(face.x + 0.5f) + (_3289 >> 2);\n    float4 _3299 = fa_light_texel(param);\n    int _3302 = _3289 & 3;\n    float _3306;\n    if (_3302 == 0)\n    {\n        _3306 = _3299.x;\n    }\n    else\n    {\n        float _3314;\n        if (_3302 == 1)\n        {\n            _3314 = _3299.y;\n        }\n        else\n        {\n            float _3322;\n            if (_3302 == 2)\n            {\n                _3322 = _3299.z;\n            }\n            else\n            {\n                _3322 = _3299.w;\n            }\n            _3314 = _3322;\n        }\n        _3306 = _3314;\n    }\n    if (_3306 < 0.5f)\n    {\n        return -1;\n    }\n    int _3341 = int(_3306 + 0.5f);\n    int _3345 = (_3341 >> 14) & 15;\n    int _3347 = 32 >> _3345;\n    n = _3347;\n    float _3350 = float(_3347);\n    page = int2(clamp(floor(_3259 * _3350), 0.0f.xx, float(_3347 - 1).xx));\n    int _3362 = (_3341 & 16383) - 1;\n    int _3367 = int(_2398_fa_vsm_az.w + 0.5f);\n    float _3378 = ((2.0f * face.z) * q.z) / (_3350 * 128.0f);\n    float _3383;\n    if (biases.y > 0.0f)\n    {\n        _3383 = biases.y;\n    }\n    else\n    {\n        _3383 = 1.5f * _3378;\n    }\n    float3 _3397 = q + (dq * _3383);\n    float _3405 = _3397.z;\n    int _3425 = _3362 / _3367;\n    float2 _3435 = float2(float(_3362 - (_3425 * _3367)), float(_3425)) * 136.0f;\n    uv = ((_3435 + 4.0f.xx) + clamp(((((_3397.xy / ((2.0f * face.z) * max(_3405, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2398_fa_vsm_atlas.xy;\n    rect = float4((_3435 + 0.5f.xx) / _2398_fa_vsm_atlas.xy, (_3435 + 135.5f.xx) / _2398_fa_vsm_atlas.xy);\n    float _3465;\n    if (biases.x > 0.0f)\n    {\n        _3465 = biases.x;\n    }\n    else\n    {\n        _3465 = 1.5f * _3378;\n    }\n    z = float4(_3405 - (_3465 * (1.0f + (0.5f * biases.z))), _3378, (_3378 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3341 >> 18);\n    return _3345;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2445 = fa_shadow_depth(param, param_1);\n    float _2449;\n    if (conv.x < 0.5f)\n    {\n        _2449 = _2445;\n    }\n    else\n    {\n        _2449 = (conv.y * conv.z) / (conv.z - (_2445 * (conv.z - conv.y)));\n    }\n    return _2449;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2347;\n    if (gl_FragCoord.x >= _723_fa_stereo_px.x)\n    {\n        _2347 = _723_fa_stereo_px.x;\n    }\n    else\n    {\n        _2347 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2347, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2495 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2501 = float2(cos(_2495), sin(_2495));\n    float2 dir = _2501;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2510;\n        if (k < 0.0f)\n        {\n            _2510 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2510 = k;\n        }\n        float _2533 = clamp((_2510 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2551 = sqrt((float(i) + 0.5f) * 0.0625f) * _2533;\n            float2 param_3 = uv + (dir * (_2398_fa_shadow_bias.zw * _2551));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2565 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2565 < (zr - (_2551 * plane)))\n            {\n                sum += _2565;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2593 = sum / cnt;\n        float _2603;\n        if (k < 0.0f)\n        {\n            _2603 = (-k) / max(_2593, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2603 = k;\n        }\n        fa_shadow_want = ((max(zr - _2593, 0.0f) * unit) * _2603) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2501;\n    }\n    float lit = 0.0f;\n    int _2637 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2637; i_1++)\n    {\n        float _2656 = sqrt((float(i_1) + 0.5f) / float(_2637)) * radius;\n        float2 param_7 = uv + (dir * (_2398_fa_shadow_bias.zw * _2656));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2656 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2637);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3499 = _723_fa_pbr.z < 0.5f;\n    bool _3506;\n    if (!_3499)\n    {\n        _3506 = _2398_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3506 = _3499;\n    }\n    if (_3506)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2398_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3519 = fa_light_texel(param);\n    float _3520 = _3519.x;\n    if (_3520 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3529 = int(_3520 + 0.5f);\n    int param_1 = _3529;\n    float4 _3533 = fa_light_texel(param_1);\n    int param_2 = _3529 + 1;\n    float4 _3538 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3541 = _3533.y;\n    if (_3541 > 0.0f)\n    {\n        float _3558 = 1.0f - smoothstep(0.75f * _3541, _3541, length(world - _2398_fa_shadow_eye.xyz));\n        fade = _3558;\n        if (_3558 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3566 = _3533.x;\n    bool _3567 = _3566 > 2.5f;\n    int face = 0;\n    bool _3571 = _3566 > 3.5f;\n    bool _3583;\n    if (!_3571)\n    {\n        bool _3576 = !_3567;\n        bool _3582;\n        if (_3576)\n        {\n            _3582 = _3566 > 1.5f;\n        }\n        else\n        {\n            _3582 = _3576;\n        }\n        _3583 = _3582;\n    }\n    else\n    {\n        _3583 = _3571;\n    }\n    if (_3583)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3597 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3603 = sqrt(1.0f - (_3597 * _3597));\n    int _3608 = int(_3533.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3567)\n    {\n        int param_4 = _3529 + 2;\n        float4 _3627 = fa_light_texel(param_4);\n        int param_5 = (_3529 + 3) + face;\n        float4 _3634 = fa_light_texel(param_5);\n        if (_3634.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3645 = world - lpos;\n        float3 axis;\n        if (_3571)\n        {\n            int param_6 = face;\n            float3 param_7 = _3645;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3603;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3529 + 4;\n            float3 _3675 = fa_light_texel(param_12).xyz;\n            int param_13 = _3529 + 5;\n            float3 _3681 = fa_light_texel(param_13).xyz;\n            int param_14 = _3529 + 6;\n            float3 _3687 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3645, _3675), dot(_3645, _3681), dot(_3645, _3687));\n            float3 _3707 = float3(dot(n, _3675), dot(n, _3681), dot(n, _3687));\n            axis = _3707;\n            dq = _3707 * _3603;\n        }\n        planes = _3627.xy;\n        bool _3717 = q.z < _3627.x;\n        bool _3726;\n        if (!_3717)\n        {\n            _3726 = q.z > planes.y;\n        }\n        else\n        {\n            _3726 = _3717;\n        }\n        bool _3739;\n        if (!_3726)\n        {\n            _3739 = abs(q.x) > (_3627.w * q.z);\n        }\n        else\n        {\n            _3739 = _3726;\n        }\n        bool _3752;\n        if (!_3739)\n        {\n            _3752 = abs(q.y) > (_3627.w * q.z);\n        }\n        else\n        {\n            _3752 = _3739;\n        }\n        if (_3752)\n        {\n            return 1.0f;\n        }\n        float _3759 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3538.xy, min(sqrt(1.0f - (_3759 * _3759)) / max(abs(dot(n, _3645)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3634.xy, _3627.w, 0.0f);\n        int _3832 = clamp(int(floor(log2(max(max((_2398_fa_vsm_sel.x * dot(world - _2398_fa_shadow_eye.xyz, _2398_fa_shadow_fwd.xyz)) + _2398_fa_vsm_sel.y, 0.0f) / max(_3627.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3538.z)), int(_3634.z + 0.5f), 5);\n        own = _3832;\n        bool _3837 = (_3608 == 2) && (_3832 < 5);\n        wide = _3837;\n        tries = _3837 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3846 = (_3529 + 2) + (face * 6);\n        int param_15 = _3846;\n        int param_16 = _3846 + 1;\n        int param_17 = _3846 + 3;\n        float4 _3860 = fa_light_texel(param_17);\n        int param_18 = _3846 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3846 + 5;\n        float4 _3869 = fa_light_texel(param_19);\n        float _3881 = _3869.x * max(dot(_3860, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3898 = clamp(dot(n, _3860.xyz), -1.0f, 1.0f);\n        float _3917 = min(sqrt(1.0f - (_3898 * _3898)) / max(abs(dot(n, world - lpos)) / max(dot(_3860, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3920 = _3538.y;\n        float _3922;\n        if (_3920 > 0.0f)\n        {\n            _3922 = _3920;\n        }\n        else\n        {\n            _3922 = 1.5f * _3881;\n        }\n        float4 _3942 = float4(world + (n * (_3922 * _3603)), 1.0f);\n        float _3946 = dot(_3860, _3942);\n        if (_3946 < _3869.y)\n        {\n            return 1.0f;\n        }\n        float2 _3963 = float2(dot(fa_light_texel(param_15), _3942), dot(fa_light_texel(param_16), _3942)) / _3946.xx;\n        uv = _3963;\n        bool _3968 = _3963.x < rect.x;\n        bool _3977;\n        if (!_3968)\n        {\n            _3977 = uv.x > rect.z;\n        }\n        else\n        {\n            _3977 = _3968;\n        }\n        bool _3986;\n        if (!_3977)\n        {\n            _3986 = uv.y < rect.y;\n        }\n        else\n        {\n            _3986 = _3977;\n        }\n        bool _3995;\n        if (!_3986)\n        {\n            _3995 = uv.y > rect.w;\n        }\n        else\n        {\n            _3995 = _3986;\n        }\n        if (_3995)\n        {\n            return 1.0f;\n        }\n        float _4001 = _3538.x;\n        float _4003;\n        if (_4001 > 0.0f)\n        {\n            _4003 = _4001;\n        }\n        else\n        {\n            _4003 = 1.5f * _3881;\n        }\n        z = float4(_3946 - (_4003 * (1.0f + (0.5f * _3917))), _3881, (_3881 * min(_3917, 3.0f)) * 0.5f, 0.0f);\n        planes = _3869.yz;\n    }\n    float s = -1.0f;\n    int _4043;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4075;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3567)\n        {\n            if (wide)\n            {\n                _4043 = min((own + 2), 5);\n            }\n            else\n            {\n                _4043 = own;\n            }\n            int param_20 = _4043;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4064 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4064;\n            if (_4064 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4075 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4075 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3608;\n        float param_37 = _3533.w;\n        float param_38 = _4075;\n        float _4118 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4118 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4118;\n        if (_3567)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4138;\n    if (s < 0.0f)\n    {\n        _4138 = 1.0f;\n    }\n    else\n    {\n        _4138 = lerp(1.0f, s, fade);\n    }\n    return _4138;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5077 = _723_fa_ct_b.w > 0.5f;\n    bool _5083;\n    if (_5077)\n    {\n        _5083 = _723_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5083 = _5077;\n    }\n    bool _5089;\n    if (_5083)\n    {\n        _5089 = _2398_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5089 = _5083;\n    }\n    if (_5089)\n    {\n        int param = (int(_2398_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5101 = fa_light_texel(param);\n        float _5102 = _5101.z;\n        if (_5102 > 0.5f)\n        {\n            traced = true;\n            float _5115 = dot(_723_fa_ct_fwd.xyz, world) + _723_fa_ct_fwd.w;\n            float _5120 = fa_rt_slope;\n            float _5121 = ((0.00200000009499490261077880859375f * _5115) + 0.00999999977648258209228515625f) + _5120;\n            float4 _5127 = float4(world, 1.0f);\n            float _5132 = dot(_723_fa_ct_vpw, _5127);\n            if (_5132 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5149 = float2(dot(_723_fa_ct_vpx, _5127), dot(_723_fa_ct_vpy, _5127)) / _5132.xx;\n                float _5154 = (_5149.x * 0.5f) + 0.5f;\n                float _5158;\n                if (_723_fa_ct_a.y > 0.5f)\n                {\n                    _5158 = (_5149.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5158 = 0.5f - (_5149.y * 0.5f);\n                }\n                bool _5174 = _5154 >= 0.0f;\n                bool _5180;\n                if (_5174)\n                {\n                    _5180 = _5154 < 1.0f;\n                }\n                else\n                {\n                    _5180 = _5174;\n                }\n                bool _5186;\n                if (_5180)\n                {\n                    _5186 = _5158 >= 0.0f;\n                }\n                else\n                {\n                    _5186 = _5180;\n                }\n                bool _5192;\n                if (_5186)\n                {\n                    _5192 = _5158 < 1.0f;\n                }\n                else\n                {\n                    _5192 = _5186;\n                }\n                if (_5192)\n                {\n                    int2 _5199 = int2(_723_fa_ct_a.zw);\n                    int2 _5210 = clamp(int2(float2(_5154, _5158) * _723_fa_ct_a.zw), int2(0, 0), _5199 - int2(1, 1));\n                    bool _5213 = _5102 < 1.5f;\n                    float _5214;\n                    if (_5213)\n                    {\n                        _5214 = 1.0f;\n                    }\n                    else\n                    {\n                        _5214 = (_5102 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5228 = fa_screen_tex.Load(int3(_5210, 0));\n                    bool _5231 = _5228.w > 0.5f;\n                    bool _5241;\n                    if (_5231)\n                    {\n                        _5241 = abs(_5115 - _5228.x) <= _5121;\n                    }\n                    else\n                    {\n                        _5241 = _5231;\n                    }\n                    if (_5241)\n                    {\n                        best = mod(floor(_5228.z / _5214), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5210;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5210 + int2(-1, -1);\n                        int2 param_2 = _5199;\n                        float param_3 = _5115;\n                        float param_4 = _5121;\n                        float param_5 = _5214;\n                        float param_6 = best;\n                        float _5266 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5266;\n                        int2 param_7 = _5210 + int2(0, -1);\n                        int2 param_8 = _5199;\n                        float param_9 = _5115;\n                        float param_10 = _5121;\n                        float param_11 = _5214;\n                        float param_12 = _5266;\n                        float _5281 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5281;\n                        int2 param_13 = _5210 + int2(1, -1);\n                        int2 param_14 = _5199;\n                        float param_15 = _5115;\n                        float param_16 = _5121;\n                        float param_17 = _5214;\n                        float param_18 = _5281;\n                        float _5296 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5296;\n                        int2 param_19 = _5210 + int2(-1, 0);\n                        int2 param_20 = _5199;\n                        float param_21 = _5115;\n                        float param_22 = _5121;\n                        float param_23 = _5214;\n                        float param_24 = _5296;\n                        float _5311 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5311;\n                        int2 param_25 = _5210 + int2(1, 0);\n                        int2 param_26 = _5199;\n                        float param_27 = _5115;\n                        float param_28 = _5121;\n                        float param_29 = _5214;\n                        float param_30 = _5311;\n                        float _5326 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5326;\n                        int2 param_31 = _5210 + int2(-1, 1);\n                        int2 param_32 = _5199;\n                        float param_33 = _5115;\n                        float param_34 = _5121;\n                        float param_35 = _5214;\n                        float param_36 = _5326;\n                        float _5341 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5341;\n                        int2 param_37 = _5210 + int2(0, 1);\n                        int2 param_38 = _5199;\n                        float param_39 = _5115;\n                        float param_40 = _5121;\n                        float param_41 = _5214;\n                        float param_42 = _5341;\n                        float _5356 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5356;\n                        int2 param_43 = _5210 + int2(1, 1);\n                        int2 param_44 = _5199;\n                        float param_45 = _5115;\n                        float param_46 = _5121;\n                        float param_47 = _5214;\n                        float param_48 = _5356;\n                        float _5371 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5371;\n                    }\n                    if ((_723_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5390 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5199.x, 0), 0));\n                        float _5394;\n                        if (_5213)\n                        {\n                            _5394 = _5390.y;\n                        }\n                        else\n                        {\n                            float _5402;\n                            if (_5102 < 2.5f)\n                            {\n                                _5402 = _5390.z;\n                            }\n                            else\n                            {\n                                _5402 = _5390.w;\n                            }\n                            _5394 = _5402;\n                        }\n                        if (_5394 < 16777214.0f)\n                        {\n                            float param_49 = _5394;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5421 = !traced;\n    bool _5428;\n    if (!_5421)\n    {\n        _5428 = _723_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5428 = _5421;\n    }\n    if (_5428)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5441 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5441;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2386;\n    if (i == 0)\n    {\n        _2386 = _2398_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2404;\n        if (i == 1)\n        {\n            _2404 = _2398_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2412;\n            if (i == 2)\n            {\n                _2412 = _2398_fa_shadow_split.z;\n            }\n            else\n            {\n                _2412 = _2398_fa_shadow_split.w;\n            }\n            _2404 = _2412;\n        }\n        _2386 = _2404;\n    }\n    return _2386;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2702 = max(_2398_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2707 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2713 = sqrt(1.0f - (_2707 * _2707));\n    float _2721 = min(_2713 / max(_2707, 0.20000000298023223876953125f), 4.0f);\n    float _2726;\n    if (_2398_fa_shadow_bias.y > 0.0f)\n    {\n        _2726 = _2398_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2726 = 1.5f * _2398_fa_shadow_info[ci].x;\n    }\n    float4 _2751 = mul(float4(world + (n * (_2726 * _2713)), 1.0f), _2398_fa_shadow_mat[ci]);\n    rect = _2398_fa_shadow_rect[ci];\n    uv = _2751.xy;\n    z = 0.0f.xxxx;\n    float _2759 = _2751.x;\n    bool _2762 = _2759 < rect.x;\n    bool _2771;\n    if (!_2762)\n    {\n        _2771 = _2759 > rect.z;\n    }\n    else\n    {\n        _2771 = _2762;\n    }\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2751.y < rect.y;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2751.y > rect.w;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2796;\n    if (!_2789)\n    {\n        _2796 = _2751.z > 1.0f;\n    }\n    else\n    {\n        _2796 = _2789;\n    }\n    if (_2796)\n    {\n        return false;\n    }\n    float _2805;\n    if (_2398_fa_shadow_bias.x > 0.0f)\n    {\n        _2805 = _2398_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2805 = 1.5f * _2398_fa_shadow_info[ci].x;\n    }\n    z = float4(_2751.z - ((_2805 * (1.0f + (0.5f * _2721))) / _2702), _2398_fa_shadow_info[ci].x, _2702, ((_2398_fa_shadow_info[ci].x * min(_2721, 3.0f)) * 0.5f) / _2702);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2398_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2855 = fa_vsm_texel(param);\n    int _2858 = entry & 3;\n    float _2861;\n    if (_2858 == 0)\n    {\n        _2861 = _2855.x;\n    }\n    else\n    {\n        float _2869;\n        if (_2858 == 1)\n        {\n            _2869 = _2855.y;\n        }\n        else\n        {\n            float _2877;\n            if (_2858 == 2)\n            {\n                _2877 = _2855.z;\n            }\n            else\n            {\n                _2877 = _2855.w;\n            }\n            _2869 = _2877;\n        }\n        _2861 = _2869;\n    }\n    return _2861;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2904 = 0.125f * exp2(float(level));\n    float _2910 = exp2(float(got - level));\n    float _2933 = _2904 * _2910;\n    return float4(_2398_fa_vsm_win[got].xy + (floor((page + floor(((_2398_fa_vsm_win[level].xy - _2398_fa_vsm_win[got].xy) / _2904.xx) + 0.5f.xx)) / _2910.xx) * _2933), _2933, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2952 = 0.125f * exp2(float(level));\n    float2 _2961 = floor((at - _2398_fa_vsm_win[level].xy) / _2952.xx);\n    float _2963 = _2961.x;\n    bool _2964 = _2963 < 0.0f;\n    bool _2971;\n    if (!_2964)\n    {\n        _2971 = _2961.y < 0.0f;\n    }\n    else\n    {\n        _2971 = _2964;\n    }\n    bool _2978;\n    if (!_2971)\n    {\n        _2978 = _2963 >= 64.0f;\n    }\n    else\n    {\n        _2978 = _2971;\n    }\n    bool _2985;\n    if (!_2978)\n    {\n        _2985 = _2961.y >= 64.0f;\n    }\n    else\n    {\n        _2985 = _2978;\n    }\n    if (_2985)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3001 = (int2(_2398_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2961)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3001.y * 64) + _3001.x;\n    float _3013 = fa_vsm_entry(param, param_1);\n    if (_3013 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3025 = (int(_3013 + 0.5f) >> 14) & 15;\n    if (_3025 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3025;\n        float2 param_4 = _2961;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3013);\n    }\n    return float4(_2398_fa_vsm_win[level].xy + (_2961 * _2952), _2952, _3013);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3062 = int(found.w + 0.5f);\n    int _3070 = (_3062 & 16383) - 1;\n    int _3076 = int(_2398_fa_vsm_az.w + 0.5f);\n    float _3080 = found.z * 0.0078125f;\n    float _3085;\n    if (_2398_fa_shadow_bias.y > 0.0f)\n    {\n        _3085 = _2398_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3085 = found.z * 0.01171875f;\n    }\n    float _3098 = _3085 * b.z;\n    int _3124 = _3070 / _3076;\n    float2 _3135 = float2(float(_3070 - (_3124 * _3076)), float(_3124)) * 136.0f;\n    uv = ((_3135 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3098)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2398_fa_vsm_atlas.xy;\n    rect = float4((_3135 + 0.5f.xx) / _2398_fa_vsm_atlas.xy, (_3135 + 135.5f.xx) / _2398_fa_vsm_atlas.xy);\n    float _3169 = max(_2398_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3174;\n    if (_2398_fa_shadow_bias.x > 0.0f)\n    {\n        _3174 = _2398_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3174 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3098)) - _2398_fa_vsm_ax.w) * _2398_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3174 * (1.0f + (0.5f * b.w))) / _3169), _3080, _3169, ((_3080 * min(b.w, 3.0f)) * 0.5f) / _3169);\n    fa_vsm_fresh = float(_3062 >> 18);\n    return (_3062 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_723_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4158 = int(_2398_fa_shadow_cfg.x + 0.5f);\n    if (_4158 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4167 = _2398_fa_shadow_lcfg.y > 0.5f;\n    float _4177 = dot(world - _2398_fa_shadow_eye.xyz, _2398_fa_shadow_fwd.xyz);\n    float _4180;\n    if (_4167)\n    {\n        _4180 = _2398_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4158 - 1;\n        _4180 = fa_shadow_split_at(param);\n    }\n    if (_4177 > _4180)\n    {\n        return 1.0f;\n    }\n    int _4202 = int(_2398_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4167)\n    {\n        int _4219 = int(_2398_fa_vsm_sel.w + 0.5f);\n        float _4234 = log2(max(((_2398_fa_vsm_sel.x * _4177) + _2398_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2398_fa_vsm_sel.z;\n        int _4239 = clamp(int(floor(_4234)), 0, _4219);\n        own = _4239;\n        if (((_2398_fa_shadow_cfg.y > 0.0f) && (_4234 > 0.0f)) && (_4239 < _4219))\n        {\n            t = clamp((frac(_4234) - (1.0f - _2398_fa_shadow_cfg.y)) / _2398_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4264 = (_4202 == 2) && (own < _4219);\n        wide = _4264;\n        int _4266;\n        if (_4264)\n        {\n            _4266 = min((own + 2), _4219);\n        }\n        else\n        {\n            _4266 = own;\n        }\n        m = _4266;\n        end = _4219 + 1;\n        tries = _4219 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4282 = _4158 > 1;\n        bool _4289;\n        if (_4282)\n        {\n            _4289 = _4177 > _2398_fa_shadow_split.x;\n        }\n        else\n        {\n            _4289 = _4282;\n        }\n        if (_4289)\n        {\n            m = 1;\n        }\n        bool _4293 = _4158 > 2;\n        bool _4300;\n        if (_4293)\n        {\n            _4300 = _4177 > _2398_fa_shadow_split.y;\n        }\n        else\n        {\n            _4300 = _4293;\n        }\n        if (_4300)\n        {\n            m = 2;\n        }\n        bool _4304 = _4158 > 3;\n        bool _4311;\n        if (_4304)\n        {\n            _4311 = _4177 > _2398_fa_shadow_split.z;\n        }\n        else\n        {\n            _4311 = _4304;\n        }\n        if (_4311)\n        {\n            m = 3;\n        }\n        int _4315 = min(_4158, 4);\n        end = _4315;\n        tries = _4315;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4167)\n    {\n        pa = float4(dot(world, _2398_fa_vsm_ax.xyz), dot(world, _2398_fa_vsm_ay.xyz), dot(n, _2398_fa_vsm_ax.xyz), dot(n, _2398_fa_vsm_ay.xyz));\n        float _4351 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4357 = sqrt(1.0f - (_4351 * _4351));\n        pb = float4(dot(world, _2398_fa_vsm_az.xyz), dot(n, _2398_fa_vsm_az.xyz), _4357, min(_4357 / max(_4351, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4450;\n    int _4521;\n    float _4549;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4167)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4404 = fa_vsm_page_at(param_1, param_2);\n            float _4406 = _4404.w;\n            bool _4407 = _4406 >= 0.0f;\n            has = _4407;\n            none = (_4406 > (-1.5f)) && (!_4407);\n            if (_4407)\n            {\n                float4 param_3 = _4404;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4427 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4427;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4443 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4443;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4450 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4450 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4202;\n            float param_25 = _2398_fa_shadow_cfg.w;\n            float param_26 = _4450;\n            float _4492 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4492;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4521 = end;\n            }\n            else\n            {\n                _4521 = m + 1;\n            }\n            m = _4521;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4167)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2398_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4549 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4549 = _2398_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4568 = _2398_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4549, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4177 - (fa_shadow_split_at(param_29) - _4568)) / _4568, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4167)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4167)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4617 = max(_2398_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2398_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4177 - (_2398_fa_shadow_split.x - _4617)) / _4617, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4638;\n        if ((found + 1) < _4158)\n        {\n            _4638 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4638 = 1.0f;\n        }\n        s = lerp(s, _4638, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4828 = _723_fa_ct_b.y > 0.5f;\n    bool _4834;\n    if (_4828)\n    {\n        _4834 = _723_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4834 = _4828;\n    }\n    if (_4834)\n    {\n        float _4848 = dot(_723_fa_ct_fwd.xyz, fa_world_pos) + _723_fa_ct_fwd.w;\n        float4 _4856 = float4(fa_world_pos, 1.0f);\n        float _4862 = dot(_723_fa_ct_vpw, _4856);\n        if (_4862 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4881 = float2(dot(_723_fa_ct_vpx, _4856), dot(_723_fa_ct_vpy, _4856)) / _4862.xx;\n            float _4886 = (_4881.x * 0.5f) + 0.5f;\n            float _4890;\n            if (_723_fa_ct_a.y > 0.5f)\n            {\n                _4890 = (_4881.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4890 = 0.5f - (_4881.y * 0.5f);\n            }\n            bool _4906 = _4886 >= 0.0f;\n            bool _4912;\n            if (_4906)\n            {\n                _4912 = _4886 < 1.0f;\n            }\n            else\n            {\n                _4912 = _4906;\n            }\n            bool _4918;\n            if (_4912)\n            {\n                _4918 = _4890 >= 0.0f;\n            }\n            else\n            {\n                _4918 = _4912;\n            }\n            bool _4924;\n            if (_4918)\n            {\n                _4924 = _4890 < 1.0f;\n            }\n            else\n            {\n                _4924 = _4918;\n            }\n            if (_4924)\n            {\n                int2 _4940 = clamp(int2(float2(_4886, _4890) * _723_fa_ct_a.zw), int2(0, 0), int2(_723_fa_ct_a.zw) - int2(1, 1));\n                float4 _4948 = fa_screen_tex.Load(int3(_4940, 0));\n                bool _4951 = _4948.w > 0.5f;\n                bool _4967;\n                if (_4951)\n                {\n                    _4967 = abs(_4848 - _4948.x) <= (((0.00200000009499490261077880859375f * _4848) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4967 = _4951;\n                }\n                if (_4967)\n                {\n                    rt_hit = true;\n                    rt_vis = _4948.y;\n                    if (_723_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4987 = fa_screen_tex.Load(int3(_4940 + int2(int(_723_fa_ct_a.z), 0), 0));\n                        float _4988 = _4987.x;\n                        if (_4988 < 16777214.0f)\n                        {\n                            float param = _4988;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5001 = _723_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5001)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5014 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5014;\n    }\n    if (rt_hit)\n    {\n        float _5019;\n        if (_5001)\n        {\n            _5019 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5019 = rt_vis;\n        }\n        return _5019;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5803 = _723_fa_ct_a.x < 0.5f;\n    bool _5810;\n    if (!_5803)\n    {\n        _5810 = _2398_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5810 = _5803;\n    }\n    if (_5810)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2398_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5823 = fa_light_texel(param);\n    float _5824 = _5823.y;\n    float len = _5824;\n    if (_5824 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5834 = _723_fa_stereo_px.x > 0.0f;\n    bool _5842;\n    if (_5834)\n    {\n        _5842 = gl_FragCoord.x >= _723_fa_stereo_px.x;\n    }\n    else\n    {\n        _5842 = _5834;\n    }\n    float4 _5843;\n    if (_5842)\n    {\n        _5843 = _723_fa_camera_pos_r;\n    }\n    else\n    {\n        _5843 = _723_fa_camera_pos;\n    }\n    float _5854 = length(world - _5843.xyz);\n    float _5863 = 1.0f - smoothstep(0.5f * _723_fa_ct_b.x, _723_fa_ct_b.x, _5854);\n    if (_5863 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5869 = len;\n    float _5872 = min(_5869, 0.89999997615814208984375f * dist);\n    len = _5872;\n    float _5878 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5854);\n    float _5883 = _5878 + (0.5f * _5872);\n    float3 _5889 = world + (gn * _5878);\n    float _5891 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5952;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5906 = (float(k) + _5891) * 0.083333335816860198974609375f;\n        float3 _5914 = _5889 + (l * (_5906 * len));\n        float4 _5920 = float4(_5914, 1.0f);\n        float _5925 = dot(_723_fa_ct_vpw, _5920);\n        if (_5925 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5943 = float2(dot(_723_fa_ct_vpx, _5920), dot(_723_fa_ct_vpy, _5920)) / _5925.xx;\n        float _5947 = _5943.x * 0.5f;\n        float _5948 = _5947 + 0.5f;\n        if (_723_fa_ct_a.y > 0.5f)\n        {\n            _5952 = (_5943.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5952 = 0.5f - (_5943.y * 0.5f);\n        }\n        bool _5968 = _5948 < 0.0f;\n        bool _5975;\n        if (!_5968)\n        {\n            _5975 = _5948 >= 1.0f;\n        }\n        else\n        {\n            _5975 = _5968;\n        }\n        bool _5982;\n        if (!_5975)\n        {\n            _5982 = _5952 < 0.0f;\n        }\n        else\n        {\n            _5982 = _5975;\n        }\n        bool _5989;\n        if (!_5982)\n        {\n            _5989 = _5952 >= 1.0f;\n        }\n        else\n        {\n            _5989 = _5982;\n        }\n        if (_5989)\n        {\n            break;\n        }\n        float4 _6013 = fa_screen_tex.Load(int3(clamp(int2(float2(_5948, _5952) * _723_fa_ct_a.zw), int2(0, 0), int2(_723_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6013.w < 0.5f)\n        {\n            continue;\n        }\n        float _6031 = (dot(_723_fa_ct_fwd.xyz, _5914) + _723_fa_ct_fwd.w) - _6013.x;\n        if ((_6031 > _5878) && (_6031 < _5883))\n        {\n            occ = max(occ, (1.0f - (_5906 * _5906)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5948, 0.5f - _5947), min(_5952, 1.0f - _5952))));\n        }\n    }\n    return 1.0f - (occ * _5863);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6201 = fa_baked_keep(param);\n    if (_6201 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12108 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12108;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6227 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12110 = _6227.color;\n    float _12111 = _6227.attenuation;\n    float _12112 = _6227.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6231 = shadow_always || fa_light_is_area;\n    bool _6238;\n    if (!_6231)\n    {\n        _6238 = _2398_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6238 = _6231;\n    }\n    bool _6247;\n    if (!_6238)\n    {\n        _6247 = dot(seen, _6227.direction) > 0.0f;\n    }\n    else\n    {\n        _6247 = _6238;\n    }\n    bool _6256;\n    if (!_6247)\n    {\n        _6256 = dot(coat, _6227.direction) > 0.0f;\n    }\n    else\n    {\n        _6256 = _6247;\n    }\n    bool _6263;\n    if (_6256)\n    {\n        _6263 = _6227.type == 0;\n    }\n    else\n    {\n        _6263 = _6256;\n    }\n    if (_6263 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6227.direction;\n        float _6274 = fa_shadow_factor(param_5, param_6);\n        _12112 = _6274;\n        _12110 = (_12110 * _6274) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6291;\n        if (_6256)\n        {\n            _6291 = _6227.type != 0;\n        }\n        else\n        {\n            _6291 = _6256;\n        }\n        bool _6297;\n        if (_6291)\n        {\n            _6297 = _12111 > 0.0f;\n        }\n        else\n        {\n            _6297 = _6291;\n        }\n        if (_6297)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6227.direction;\n            float _6316 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12112 = _6316;\n            _12110 = (_12110 * _6316) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6335;\n    if (_6256)\n    {\n        _6335 = _723_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6335 = _6256;\n    }\n    bool _6341;\n    if (_6335)\n    {\n        _6341 = _12111 > 0.0f;\n    }\n    else\n    {\n        _6341 = _6335;\n    }\n    if (_6341)\n    {\n        float _6348;\n        if (_6227.type == 0)\n        {\n            _6348 = 1000000000.0f;\n        }\n        else\n        {\n            _6348 = _6227._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6227.direction;\n        float param_18 = _6348;\n        float _6366 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12112 *= _6366;\n        _12110 *= _6366;\n    }\n    float _6379 = _12111;\n    float _6380 = _6379 * _6201;\n    _12111 = _6380;\n    float3 _6384 = _12110;\n    float3 _6385 = _6384 * _6201;\n    _12110 = _6385;\n    LightSample _12127 = { _6227.direction, _6385, _6380, _12112, _6227._distance, _6227.type };\n    return _12127;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2398_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2398_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4682 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4685;\n            if (_4682 == 0)\n            {\n                _4685 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4693;\n                if (_4682 == 1)\n                {\n                    _4693 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4701;\n                    if (_4682 == 2)\n                    {\n                        _4701 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4709;\n                        if (_4682 == 3)\n                        {\n                            _4709 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4719 = (_4682 == 4).xxx;\n                            _4709 = float3(_4719.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4719.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4719.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4701 = _4709;\n                    }\n                    _4693 = _4701;\n                }\n                _4685 = _4693;\n            }\n            paint = lerp(_4685, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4741 = int(_2398_fa_shadow_cfg.x + 0.5f);\n    float _4751 = dot(world - _2398_fa_shadow_eye.xyz, _2398_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4754 = _4741 > 0;\n    bool _4763;\n    if (_4754)\n    {\n        int param = _4741 - 1;\n        _4763 = _4751 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4763 = _4754;\n    }\n    if (_4763)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4767 = _4741 > 1;\n        bool _4774;\n        if (_4767)\n        {\n            _4774 = _4751 > _2398_fa_shadow_split.x;\n        }\n        else\n        {\n            _4774 = _4767;\n        }\n        if (_4774)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4778 = _4741 > 2;\n        bool _4785;\n        if (_4778)\n        {\n            _4785 = _4751 > _2398_fa_shadow_split.y;\n        }\n        else\n        {\n            _4785 = _4778;\n        }\n        if (_4785)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4789 = _4741 > 3;\n        bool _4796;\n        if (_4789)\n        {\n            _4796 = _4751 > _2398_fa_shadow_split.z;\n        }\n        else\n        {\n            _4796 = _4789;\n        }\n        if (_4796)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_723_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10289 = int(fa_pv_info.x + 0.5f);\n    float3 _10293;\n    if (_10289 == 0)\n    {\n        _10293 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10300;\n        if (_10289 == 1)\n        {\n            _10300 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10310 = (_10289 == 2).xxx;\n            _10300 = float3(_10310.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10310.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10310.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10293 = _10300;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10293 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6852 = int2(frag) & int2(3, 3);\n    int _6855 = _6852.x;\n    int _6858 = _6852.y;\n    int _6859 = _6858 & 1;\n    int _6872 = _6858 >> 1;\n    return (float((4 * ((2 * ((_6855 & 1) ^ _6859)) + _6859)) + ((2 * ((_6855 >> 1) ^ _6872)) + _6872)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6895 = _723_fa_retro.z > 0.5f;\n    if (_6895)\n    {\n        float3 param = c;\n        float3 _6900 = fa_linear_to_srgb(param);\n        c = _6900;\n    }\n    float _6905 = exp2(_723_fa_retro.x) - 1.0f;\n    float _6910;\n    if (_723_fa_retro.y > 0.5f)\n    {\n        float _6920;\n        if (gl_FragCoord.x >= _723_fa_stereo_px.x)\n        {\n            _6920 = _723_fa_stereo_px.x;\n        }\n        else\n        {\n            _6920 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6920, 0.0f);\n        _6910 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6910 = 0.5f;\n    }\n    c = floor((c * _6905) + _6910.xxx) / _6905.xxx;\n    if (_6895)\n    {\n        float3 param_2 = c;\n        float3 _6950 = fa_srgb_to_linear(param_2);\n        c = _6950;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11760 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11760 = -_11760;\n    }\n    float2 param = fa_uv;\n    float2 _11197 = fa_retro_uv(param);\n    bool _11204 = _723_fa_stereo_px.x > 0.0f;\n    bool _11212;\n    if (_11204)\n    {\n        _11212 = gl_FragCoord.x >= _723_fa_stereo_px.x;\n    }\n    else\n    {\n        _11212 = _11204;\n    }\n    float4 _11213;\n    if (_11212)\n    {\n        _11213 = _723_fa_camera_pos_r;\n    }\n    else\n    {\n        _11213 = _723_fa_camera_pos;\n    }\n    float3 _11225 = normalize(_11213.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11773 = { fa_world_pos, _11760, fa_world_tangent, _11197, fa_vertex_color, _11225, gl_FrontFacing };\n    SurfaceInput param_2 = _11773;\n    Surface _11233 = fa_standard_surface(param_2);\n    float3 _11799 = _11233.albedo;\n    float _11800 = _11233.alpha;\n    float3 _11801 = _11233.normal;\n    float _11802 = _11233.metallic;\n    float _11803 = _11233.roughness;\n    float _11804 = _11233.occlusion;\n    float3 _11805 = _11233.emission;\n    float _11806 = _11233.clearcoat;\n    float _11807 = _11233.clearcoat_roughness;\n    float3 _11808 = _11233.sheen_color;\n    float _11809 = _11233.sheen_roughness;\n    float _11810 = _11233.anisotropy;\n    float _11811 = _11233.anisotropy_rotation;\n    float _11812 = _11233.specular;\n    float _11813 = _11233.ior;\n    float3 _11814 = _11233.specular_color;\n    float _11815 = _11233.transmission;\n    float _11816 = _11233.thickness;\n    float3 _11817 = _11233.attenuation_color;\n    float _11818 = _11233.attenuation_distance;\n    float _11819 = _11233.hair;\n    float _11820 = _11233.hair_shift;\n    float _11821 = _11233.hair_secondary_shift;\n    float3 _11822 = _11233.hair_secondary_color;\n    float _11823 = _11233.hair_wrap;\n    float2 _11824 = _11233.hair_flow;\n    SurfaceInput _11781 = { fa_world_pos, _11760, fa_world_tangent, _11197, fa_vertex_color, _11225, gl_FrontFacing };\n    SurfaceInput param_3 = _11781;\n    Surface param_4 = _11233;\n    surface(param_3, param_4);\n    _11799 = param_4.albedo;\n    _11800 = param_4.alpha;\n    _11801 = param_4.normal;\n    _11802 = param_4.metallic;\n    _11803 = param_4.roughness;\n    _11804 = param_4.occlusion;\n    _11805 = param_4.emission;\n    _11806 = param_4.clearcoat;\n    _11807 = param_4.clearcoat_roughness;\n    _11808 = param_4.sheen_color;\n    _11809 = param_4.sheen_roughness;\n    _11810 = param_4.anisotropy;\n    _11811 = param_4.anisotropy_rotation;\n    _11812 = param_4.specular;\n    _11813 = param_4.ior;\n    _11814 = param_4.specular_color;\n    _11815 = param_4.transmission;\n    _11816 = param_4.thickness;\n    _11817 = param_4.attenuation_color;\n    _11818 = param_4.attenuation_distance;\n    _11819 = param_4.hair;\n    _11820 = param_4.hair_shift;\n    _11821 = param_4.hair_secondary_shift;\n    _11822 = param_4.hair_secondary_color;\n    _11823 = param_4.hair_wrap;\n    _11824 = param_4.hair_flow;\n    if (_723_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _11930 = { _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824 };\n        Surface param_6 = _11930;\n        fa_ground_blend(param_5, param_6);\n        _11799 = param_6.albedo;\n        _11800 = param_6.alpha;\n        _11801 = param_6.normal;\n        _11802 = param_6.metallic;\n        _11803 = param_6.roughness;\n        _11804 = param_6.occlusion;\n        _11805 = param_6.emission;\n        _11806 = param_6.clearcoat;\n        _11807 = param_6.clearcoat_roughness;\n        _11808 = param_6.sheen_color;\n        _11809 = param_6.sheen_roughness;\n        _11810 = param_6.anisotropy;\n        _11811 = param_6.anisotropy_rotation;\n        _11812 = param_6.specular;\n        _11813 = param_6.ior;\n        _11814 = param_6.specular_color;\n        _11815 = param_6.transmission;\n        _11816 = param_6.thickness;\n        _11817 = param_6.attenuation_color;\n        _11818 = param_6.attenuation_distance;\n        _11819 = param_6.hair;\n        _11820 = param_6.hair_shift;\n        _11821 = param_6.hair_secondary_shift;\n        _11822 = param_6.hair_secondary_color;\n        _11823 = param_6.hair_wrap;\n        _11824 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _11760;\n    float3 param_9 = _11799;\n    float3 param_10 = _11801;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11799 = param_9;\n    _11801 = param_10;\n    if (_723_fa_emissive.w < 0.5f)\n    {\n        Surface _11983 = { _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824 };\n        Surface param_11 = _11983;\n        float3 param_12 = _11760;\n        fa_apply_weather(param_11, param_12);\n        _11799 = param_11.albedo;\n        _11800 = param_11.alpha;\n        _11801 = param_11.normal;\n        _11802 = param_11.metallic;\n        _11803 = param_11.roughness;\n        _11804 = param_11.occlusion;\n        _11805 = param_11.emission;\n        _11806 = param_11.clearcoat;\n        _11807 = param_11.clearcoat_roughness;\n        _11808 = param_11.sheen_color;\n        _11809 = param_11.sheen_roughness;\n        _11810 = param_11.anisotropy;\n        _11811 = param_11.anisotropy_rotation;\n        _11812 = param_11.specular;\n        _11813 = param_11.ior;\n        _11814 = param_11.specular_color;\n        _11815 = param_11.transmission;\n        _11816 = param_11.thickness;\n        _11817 = param_11.attenuation_color;\n        _11818 = param_11.attenuation_distance;\n        _11819 = param_11.hair;\n        _11820 = param_11.hair_shift;\n        _11821 = param_11.hair_secondary_shift;\n        _11822 = param_11.hair_secondary_color;\n        _11823 = param_11.hair_wrap;\n        _11824 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_723_fa_emissive.w > 0.5f)\n    {\n        result = _11799;\n    }\n    else\n    {\n        float3 _11296 = _11801;\n        float3 _11297 = normalize(_11296);\n        bool _11303 = _723_fa_pv.y > 0.5f;\n        bool _11309;\n        if (_11303)\n        {\n            _11309 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11309 = _11303;\n        }\n        if (_11309)\n        {\n            float3 param_13 = _11297;\n            float3 param_14 = _11225;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11801 = _11297;\n        float3 param_15 = _11297;\n        SurfaceInput _11789 = { fa_world_pos, _11760, fa_world_tangent, _11197, fa_vertex_color, _11225, gl_FrontFacing };\n        SurfaceInput param_16 = _11789;\n        Surface _12036 = { _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824 };\n        Surface param_17 = _12036;\n        float3 param_18 = fa_indirect_diffuse(param_15);\n        float3 lit = ambient(param_16, param_17, param_18);\n        int _11332 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11332; ln++)\n        {\n            int param_19 = ln;\n            int _11345 = fa_cl_light(param_19);\n            int param_20 = _11345;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _11345;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _11760;\n            float3 param_24 = _11760;\n            float3 param_25 = _11760;\n            bool param_26 = true;\n            LightSample _11366 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput _11797 = { fa_world_pos, _11760, fa_world_tangent, _11197, fa_vertex_color, _11225, gl_FrontFacing };\n            SurfaceInput param_27 = _11797;\n            Surface _12063 = { _11799, _11800, _11801, _11802, _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824 };\n            Surface param_28 = _12063;\n            LightSample param_29 = _11366;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _11381 = result;\n    float3 _11382 = _11381 + _11805;\n    result = _11382;\n    float3 param_30 = _11382;\n    float3 param_31 = fa_world_pos;\n    float3 _11388 = fa_shadow_debug(param_30, param_31);\n    result = _11388;\n    float3 param_32 = _11388;\n    result = fa_pv_debug(param_32);\n    bool _11394 = _723_fa_fog.w > 0.0f;\n    bool _11401;\n    if (!_11394)\n    {\n        _11401 = _723_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11401 = _11394;\n    }\n    if (_11401)\n    {\n        bool _11417;\n        if (_11204)\n        {\n            _11417 = gl_FragCoord.x >= _723_fa_stereo_px.x;\n        }\n        else\n        {\n            _11417 = _11204;\n        }\n        float4 _11418;\n        if (_11417)\n        {\n            _11418 = _723_fa_camera_pos_r;\n        }\n        else\n        {\n            _11418 = _723_fa_camera_pos;\n        }\n        float3 _11428 = fa_world_pos - _11418.xyz;\n        float _11434 = dot(_11428, _723_fa_fog_c.xyz);\n        bool _11438 = _723_fa_fog_c.w > 0.5f;\n        float _11439;\n        if (_11438)\n        {\n            _11439 = _11434;\n        }\n        else\n        {\n            _11439 = length(_11428);\n        }\n        float _11451 = _11439 - _723_fa_fog_b.x;\n        if (_11451 > 0.0f)\n        {\n            float _11460 = _723_fa_fog.w * _11451;\n            float tau = _11460 * _11460;\n            if (_723_fa_fog_b.y > 0.0f)\n            {\n                float _11476;\n                if (_11438)\n                {\n                    _11476 = fa_world_pos.y - (_723_fa_fog_c.y * _11434);\n                }\n                else\n                {\n                    bool _11496;\n                    if (_11204)\n                    {\n                        _11496 = gl_FragCoord.x >= _723_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11496 = _11204;\n                    }\n                    float4 _11497;\n                    if (_11496)\n                    {\n                        _11497 = _723_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11497 = _723_fa_camera_pos;\n                    }\n                    _11476 = _11497.y;\n                }\n                float _11516 = lerp(_11476, fa_world_pos.y, clamp(_723_fa_fog_b.x / _11439, 0.0f, 1.0f));\n                float _11520 = fa_world_pos.y - _11516;\n                float _11525 = _11516 - _723_fa_fog_b.z;\n                float _11530 = fa_world_pos.y - _723_fa_fog_b.z;\n                bool _11533 = _11525 <= 0.0f;\n                bool _11534 = !_11533;\n                bool _11540;\n                if (_11534)\n                {\n                    _11540 = _723_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11540 = _11533;\n                }\n                float _11541;\n                if (_11540)\n                {\n                    _11541 = _723_fa_fog_b.y;\n                }\n                else\n                {\n                    _11541 = _723_fa_fog_b.y * exp(-min(_723_fa_fog_b.w * _11525, 80.0f));\n                }\n                bool _11568;\n                if (_11534)\n                {\n                    _11568 = _723_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11568 = _11533;\n                }\n                float _11569;\n                if (_11568)\n                {\n                    _11569 = _723_fa_fog_b.y * _11525;\n                }\n                else\n                {\n                    _11569 = (_723_fa_fog_b.y * (1.0f - exp(-min(_723_fa_fog_b.w * _11525, 80.0f)))) / _723_fa_fog_b.w;\n                }\n                bool _11594 = _11530 <= 0.0f;\n                bool _11601;\n                if (!_11594)\n                {\n                    _11601 = _723_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11601 = _11594;\n                }\n                float _11602;\n                if (_11601)\n                {\n                    _11602 = _723_fa_fog_b.y * _11530;\n                }\n                else\n                {\n                    _11602 = (_723_fa_fog_b.y * (1.0f - exp(-min(_723_fa_fog_b.w * _11530, 80.0f)))) / _723_fa_fog_b.w;\n                }\n                float _11629;\n                if (abs(_11520) < 0.001000000047497451305389404296875f)\n                {\n                    _11629 = _11541;\n                }\n                else\n                {\n                    _11629 = (_11602 - _11569) / _11520;\n                }\n                tau += (_11451 * max(_11629, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_723_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11439 - _723_fa_retro_b.x) / max(_723_fa_retro_b.y - _723_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _723_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_723_fa_retro.x > 0.0f)\n    {\n        float3 param_33 = result;\n        float3 _11699 = fa_retro_depth(param_33);\n        result = _11699;\n    }\n    fa_frag_color = float4(result, _11800);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_723",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2398",
            "hlsl_register_b_n": 7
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _97_fa_view_proj : packoffset(c0);\n    row_major float4x4 _97_fa_light_vp : packoffset(c4);\n    float4 _97_fa_uv_scale : packoffset(c8);\n    float4 _97_fa_time : packoffset(c9);\n    float4 _97_fa_lm_so : packoffset(c10);\n    float4 _97_fa_retro : packoffset(c11);\n    float4 _97_fa_weather : packoffset(c12);\n    float4 _97_fa_weather2 : packoffset(c13);\n    float4 _97_fa_wind_a : packoffset(c14);\n    float4 _97_fa_wind_b : packoffset(c15);\n    row_major float4x4 _97_fa_view_proj_r : packoffset(c16);\n    float4 _97_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nint fa_morph_header()\n{\n    int param = int(_389_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _398 = fa_morph_header();\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (gl_VertexIndex >= _417)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + gl_VertexIndex) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _804 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _804;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _105 = _97_fa_stereo.x > 0.5f;\n    bool _115;\n    if (_105)\n    {\n        _115 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97_fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97_fa_view_proj;\n    }\n    return _117;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _134 = _97_fa_retro.x > 0.0f;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0f;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97_fa_retro.x * _97_fa_retro.y, _97_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_97_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _811 = _623.world_pos;\n    fa_world_pos = _811;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = mul(float4(_811, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_97_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _824 = clip;\n        inside = _824.w + (_670 * _824.x);\n        _824.x = (0.5f * _824.x) + ((0.5f * _670) * _824.w);\n        clip = _824;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_93",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_360",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_723",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2398",
            "hlsl_register_b_n": 7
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _772 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _772;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _779 = _596.world_pos;\n    fa_world_pos = _779;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_779, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _796 = clip;\n        inside = _796.w + (_643 * _796.x);\n        _796.x = (0.5f * _796.x) + ((0.5f * _643) * _796.w);\n        clip = _796;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_346",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_723",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2398",
            "hlsl_register_b_n": 7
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _405_fa_skin_info : packoffset(c0);\n    float4 _405_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nint fa_morph_header()\n{\n    int param = int(_405_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _657 = fa_morph_header();\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (gl_VertexIndex >= _676)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + gl_VertexIndex) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_405_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_405_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0f)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _551 = total.xxxx;\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1076 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1076;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _149 = _113_fa_retro.x > 0.0f;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0f;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / _173.xx) * _169) + 0.5f.xx) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _197;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1083 = _882.world_pos;\n    fa_world_pos = _1083;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = mul(float4(_1083, 1.0f), fa_view_proj_eye());\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_113_fa_stereo.x > 0.5f)\n    {\n        float _929 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1108 = clip;\n        inside = _1108.w + (_929 * _1108.x);\n        _1108.x = (0.5f * _1108.x) + ((0.5f * _929) * _1108.w);\n        clip = _1108;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _966 = int(fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1046, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_109",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_376",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_723",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2398",
            "hlsl_register_b_n": 7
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 6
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_env_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 10
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _632 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _632;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _639 = _391.world_pos;\n    float4 _401 = float4(_639, 1.0f);\n    fa_world_pos = _639;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_639 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _653_fa_camera_pos : packoffset(c0);\n    float4 _653_fa_ambient : packoffset(c1);\n    float4 _653_fa_base_color : packoffset(c2);\n    float4 _653_fa_emissive : packoffset(c3);\n    float4 _653_fa_model_emissive : packoffset(c4);\n    float4 _653_fa_pbr : packoffset(c5);\n    float4 _653_fa_maps : packoffset(c6);\n    float4 _653_fa_fog : packoffset(c7);\n    float4 _653_fa_fog_b : packoffset(c8);\n    float4 _653_fa_fog_c : packoffset(c9);\n    float4 _653_fa_counts : packoffset(c10);\n    float4 _653_fa_env_sky : packoffset(c11);\n    float4 _653_fa_env_horizon : packoffset(c12);\n    float4 _653_fa_time : packoffset(c13);\n    float4 _653_fa_cl_vpx : packoffset(c14);\n    float4 _653_fa_cl_vpy : packoffset(c15);\n    float4 _653_fa_cl_vpw : packoffset(c16);\n    float4 _653_fa_cl_fwd : packoffset(c17);\n    float4 _653_fa_cl_grid : packoffset(c18);\n    float4 _653_fa_cl_info : packoffset(c19);\n    float4 _653_fa_layers_a : packoffset(c20);\n    float4 _653_fa_layers_b : packoffset(c21);\n    float4 _653_fa_layers_c : packoffset(c22);\n    float4 _653_fa_layers_d : packoffset(c23);\n    float4 _653_fa_ct_a : packoffset(c24);\n    float4 _653_fa_ct_b : packoffset(c25);\n    float4 _653_fa_ct_vpx : packoffset(c26);\n    float4 _653_fa_ct_vpy : packoffset(c27);\n    float4 _653_fa_ct_vpw : packoffset(c28);\n    float4 _653_fa_ct_fwd : packoffset(c29);\n    float4 _653_fa_tr_a : packoffset(c30);\n    float4 _653_fa_tr_b : packoffset(c31);\n    float4 _653_fa_probe_sh[9] : packoffset(c32);\n    float4 _653_fa_atlas : packoffset(c41);\n    float4 _653_fa_rpa_tile : packoffset(c42);\n    float4 _653_fa_rpa_pos : packoffset(c43);\n    float4 _653_fa_rpa_bx : packoffset(c44);\n    float4 _653_fa_rpa_by : packoffset(c45);\n    float4 _653_fa_rpa_bz : packoffset(c46);\n    float4 _653_fa_rpb_tile : packoffset(c47);\n    float4 _653_fa_rpb_pos : packoffset(c48);\n    float4 _653_fa_rpb_bx : packoffset(c49);\n    float4 _653_fa_rpb_by : packoffset(c50);\n    float4 _653_fa_rpb_bz : packoffset(c51);\n    float4 _653_fa_gi : packoffset(c52);\n    float4 _653_fa_gi_px : packoffset(c53);\n    float4 _653_fa_pv : packoffset(c54);\n    float4 _653_fa_retro : packoffset(c55);\n    float4 _653_fa_retro_b : packoffset(c56);\n    float4 _653_fa_layers_e : packoffset(c57);\n    float4 _653_fa_layers_f : packoffset(c58);\n    float4 _653_fa_leaf_a : packoffset(c59);\n    float4 _653_fa_leaf_b : packoffset(c60);\n    float4 _653_fa_weather : packoffset(c61);\n    float4 _653_fa_weather2 : packoffset(c62);\n    float4 _653_fa_vt[5] : packoffset(c63);\n    float4 _653_fa_weather3 : packoffset(c68);\n    float4 _653_fa_weather4 : packoffset(c69);\n    float4 _653_fa_camera_pos_r : packoffset(c70);\n    float4 _653_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _659;\n    if (_653_fa_retro_b.z > 0.5f)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0f)\n    {\n        _200 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    float4 _219 = fa_vt_texel(param);\n    float2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    float2 _243 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _246 = frac(uv);\n    float2 _261 = min(floor((_246 * _243) * 0.0078125f.xx), ceil(_243 * 0.0078125f.xx) - 1.0f.xx);\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    float4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0f, 0.0f);\n    float _329 = floor(_324 * 0.000244140625f);\n    float _334 = _324 - (_329 * 4096.0f);\n    float _339 = floor(_334 * 0.015625f);\n    float2 _355 = max(floor(info.yz * exp2(-_329)), 1.0f.xx);\n    return float4((((float2(_334 - (_339 * 64.0f), _339) * 136.0f) + 4.0f.xx) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _355 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _412 = dx * info.yz;\n    float2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _458 = clamp((0.5f * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0f, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _488 = dx * tap.zw;\n    float2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0f)\n    {\n        _505 = 4.0f / _501;\n    }\n    else\n    {\n        _505 = 1.0f;\n    }\n    return float4(_488 * _505, _493 * _505);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _547 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _553 = min(_547, 128.0f.xx - _547);\n    float3 _568 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _578 = (min(_553.x, _553.y) < 2.0f).xxx;\n    return float4(float3(_578.x ? 0.0f.xxx.x : _568.x, _578.y ? 0.0f.xxx.y : _568.y, _578.z ? 0.0f.xxx.z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _686 = ddx(i.uv);\n    float2 _690 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_653_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _653_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _686;\n        float2 param_3 = _690;\n        float param_4 = _653_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _686;\n        float2 param_9 = _690;\n        float4 param_10 = param_5;\n        float param_11 = _653_fa_vt[0].w;\n        float4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _686;\n        float2 param_13 = _690;\n        float4 param_14 = param_6;\n        float param_15 = _653_fa_vt[0].w;\n        float4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _732.xy, _732.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _743.xy, _743.zw), param_7.xxxx);\n        if (_653_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _653_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_19 = _653_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _802 = fa_tex_fix(param_21, param_22);\n    float4 _1959 = base_t;\n    _1959.x = _802.x;\n    _1959.y = _802.y;\n    _1959.z = _802.z;\n    base_t = _1959;\n    float4 _817 = (_1959 * _653_fa_base_color) * i.vertex_color;\n    float3 _1891 = i.world_normal;\n    float2 _1914 = 0.0f.xx;\n    if (_653_fa_maps.z > 0.5f)\n    {\n        float2 _839 = ddx(i.uv);\n        float2 _843 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_653_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _653_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _839;\n            float2 param_26 = _843;\n            float param_27 = _653_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _839;\n            float2 param_32 = _843;\n            float4 param_33 = param_28;\n            float param_34 = _653_fa_vt[1].w;\n            float4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _839;\n            float2 param_36 = _843;\n            float4 param_37 = param_29;\n            float param_38 = _653_fa_vt[1].w;\n            float4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _882.xy, _882.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _893.xy, _893.zw), param_30.xxxx);\n            if (_653_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _653_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n        }\n        float param_42 = _653_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _952 = fa_tex_fix(param_44, param_45);\n        float3 m = (_952 * 2.0f) - 1.0f.xxx;\n        bool _959 = _653_fa_layers_f.w > 0.5f;\n        bool _966;\n        if (_959)\n        {\n            _966 = _653_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1914 = m.xy;\n        }\n        else\n        {\n            float3 _975 = m;\n            float2 _977 = _975.xy * _653_fa_maps.x;\n            float3 _1968 = _975;\n            _1968.x = _977.x;\n            _1968.y = _977.y;\n            m = _1968;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1968;\n            _1891 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _991 = ddx(i.uv);\n    float2 _995 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_653_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _653_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _991;\n        float2 param_51 = _995;\n        float param_52 = _653_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _991;\n        float2 param_57 = _995;\n        float4 param_58 = param_53;\n        float param_59 = _653_fa_vt[2].w;\n        float4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _991;\n        float2 param_61 = _995;\n        float4 param_62 = param_54;\n        float param_63 = _653_fa_vt[2].w;\n        float4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1034.xy, _1034.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1045.xy, _1045.zw), param_55.xxxx);\n        if (_653_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _653_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_67 = _653_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1103 = fa_tex_fix(param_69, param_70);\n    float4 _1972 = mrt;\n    _1972.x = _1103.x;\n    _1972.y = _1103.y;\n    _1972.z = _1103.z;\n    mrt = _1972;\n    float2 _1129 = ddx(i.uv);\n    float2 _1133 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_653_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _653_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1129;\n        float2 param_74 = _1133;\n        float param_75 = _653_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1129;\n        float2 param_80 = _1133;\n        float4 param_81 = param_76;\n        float param_82 = _653_fa_vt[3].w;\n        float4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1129;\n        float2 param_84 = _1133;\n        float4 param_85 = param_77;\n        float param_86 = _653_fa_vt[3].w;\n        float4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1172.xy, _1172.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1183.xy, _1183.zw), param_78.xxxx);\n        if (_653_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _653_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_90 = _653_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1243 = fa_tex_fix(param_92, param_93);\n    float2 _1255 = ddx(i.uv);\n    float2 _1259 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_653_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _653_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1255;\n        float2 param_97 = _1259;\n        float param_98 = _653_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1255;\n        float2 param_103 = _1259;\n        float4 param_104 = param_99;\n        float param_105 = _653_fa_vt[4].w;\n        float4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1255;\n        float2 param_107 = _1259;\n        float4 param_108 = param_100;\n        float param_109 = _653_fa_vt[4].w;\n        float4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1298.xy, _1298.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1309.xy, _1309.zw), param_101.xxxx);\n        if (_653_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _653_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    if (_653_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _653_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1379 = fa_tex_fix(param_115, param_116);\n    float _1896 = _653_fa_layers_a.x;\n    float _1897 = _653_fa_layers_a.y;\n    float _1900 = _653_fa_layers_a.z;\n    float _1899 = _653_fa_layers_b.w;\n    float _1902 = _653_fa_layers_c.x;\n    if (_653_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_653_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1896 *= _1243.y;\n            _1897 *= _1243.z;\n            _1899 *= occ_t.w;\n        }\n        if (_653_fa_layers_c.z > 1.5f)\n        {\n            _1900 *= mrt.x;\n            _1902 *= mrt.w;\n        }\n    }\n    Surface _1941 = { _817.xyz, _817.w, _1891, clamp(_653_fa_pbr.x * _1103.z, 0.0f, 1.0f), clamp(_653_fa_pbr.y * _1103.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_653_fa_maps.y * (_1243.x - 1.0f)), _653_fa_emissive.xyz + (_653_fa_model_emissive.xyz * _1379), _1896, _1897, _653_fa_layers_b.xyz, _1899, _1900, _653_fa_layers_a.w, _1902, _653_fa_layers_c.y, _653_fa_layers_d.xyz, _653_fa_tr_a.x, _653_fa_tr_a.y, _653_fa_tr_b.xyz, _653_fa_tr_a.z, _653_fa_layers_e.x, _653_fa_layers_e.y, _653_fa_layers_e.z, _653_fa_layers_f.xyz, _653_fa_layers_e.w, _1914 };\n    return _1941;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1762 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1762 = -_1762;\n    }\n    float2 param = fa_uv;\n    float2 _1547 = fa_retro_uv(param);\n    bool _1555 = _653_fa_stereo_px.x > 0.0f;\n    bool _1563;\n    if (_1555)\n    {\n        _1563 = gl_FragCoord.x >= _653_fa_stereo_px.x;\n    }\n    else\n    {\n        _1563 = _1555;\n    }\n    float4 _1564;\n    if (_1563)\n    {\n        _1564 = _653_fa_camera_pos_r;\n    }\n    else\n    {\n        _1564 = _653_fa_camera_pos;\n    }\n    float3 _1577 = normalize(_1564.xyz - fa_world_pos);\n    SurfaceInput _1775 = { fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing };\n    SurfaceInput param_1 = _1775;\n    SurfaceInput _1783 = { fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing };\n    SurfaceInput param_2 = _1783;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1592 = normalize(param_3.normal);\n    float3 _1607 = normalize(float3(dot(fa_pre_r0, _1592), dot(fa_pre_r1, _1592), dot(fa_pre_r2, _1592)));\n    float _1619 = _1607.z;\n    float2 e = _1607.xy / ((abs(_1607.x) + abs(_1607.y)) + abs(_1619)).xx;\n    if (_1619 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1662 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1669;\n    if (_1662)\n    {\n        _1669 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 11
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_75",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_343",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "hlsl_register_b_n": 1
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(_414_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexIndex >= _442)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + gl_VertexIndex) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1133 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1133;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _127 = _119_fa_stereo.x > 0.5f;\n    bool _137;\n    if (_127)\n    {\n        _137 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119_fa_view_proj;\n    }\n    return _139;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _155 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (gl_VertexIndex >= _652)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + gl_VertexIndex) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _700.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _736 = int(_414_fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1140 = _870.world_pos;\n    float4 _880 = float4(_1140, 1.0f);\n    fa_world_pos = _1140;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = mul(_880, fa_view_proj_eye());\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_880, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1140 + mul(_967, fa_prev_model()).xyz) - mul(_967, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          },
          {
            "slot": 9,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 11
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_116",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_386",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_824",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "hlsl_register_b_n": 1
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1169 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1169;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1176 = _902.world_pos;\n    float4 _912 = float4(_1176, 1.0f);\n    fa_world_pos = _1176;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1176 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 11
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 12
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 13
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_375",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_855",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "hlsl_register_b_n": 1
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _143_fa_view_proj : packoffset(c0);\n    row_major float4x4 _143_fa_light_vp : packoffset(c4);\n    float4 _143_fa_uv_scale : packoffset(c8);\n    float4 _143_fa_time : packoffset(c9);\n    float4 _143_fa_lm_so : packoffset(c10);\n    float4 _143_fa_retro : packoffset(c11);\n    float4 _143_fa_weather : packoffset(c12);\n    float4 _143_fa_weather2 : packoffset(c13);\n    float4 _143_fa_wind_a : packoffset(c14);\n    float4 _143_fa_wind_b : packoffset(c15);\n    row_major float4x4 _143_fa_view_proj_r : packoffset(c16);\n    float4 _143_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _438_fa_skin_info : packoffset(c0);\n    float4 _438_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nint fa_morph_header()\n{\n    int param = int(_438_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _906 = fa_morph_header();\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (gl_VertexIndex >= _925)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + gl_VertexIndex) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _450 = int(_438_fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = asfloat(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0f) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0f)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0f))\n        {\n            float4 _583 = total.xxxx;\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _143_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1635 = { mul(float4(position, 1.0f), model).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _150 = _143_fa_stereo.x > 0.5f;\n    bool _160;\n    if (_150)\n    {\n        _160 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143_fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143_fa_view_proj;\n    }\n    return _162;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _178 = _143_fa_retro.x > 0.0f;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0f;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143_fa_retro.x * _143_fa_retro.y, _143_fa_retro.x) * 0.5f;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / _202.xx) * _198) + 0.5f.xx) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _226;\n    if (_143_fa_retro.z > 0.5f)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _668 = int(_438_fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = asfloat(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0f) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0f)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0f))\n        {\n            float4 _800 = total.xxxx;\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (gl_VertexIndex >= _1135)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + gl_VertexIndex) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1183.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1219 = int(_438_fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1516, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1642 = _1348.world_pos;\n    float4 _1358 = float4(_1642, 1.0f);\n    fa_world_pos = _1642;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = mul(_1358, fa_view_proj_eye());\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1358, _143_fa_light_vp).z;\n    fa_pre_r0 = float3(_143_fa_light_vp[0].x, _143_fa_light_vp[1].x, _143_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143_fa_light_vp[0].y, _143_fa_light_vp[1].y, _143_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143_fa_light_vp[0].z, _143_fa_light_vp[1].z, _143_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1642 + mul(_1445, fa_prev_model()).xyz) - mul(_1445, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1525 = int(fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1601, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "reflection": {
        "vertex_func": {
          "entry_point": "main",
          "d3d11_target": "vs_5_0"
        },
        "fragment_func": {
          "entry_point": "main",
          "d3d11_target": "ps_5_0"
        },
        "attrs": [
          {
            "slot": 0,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 0
          },
          {
            "slot": 1,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec2",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 2
          },
          {
            "slot": 3,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 3
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 4
          },
          {
            "slot": 5,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 8
          },
          {
            "slot": 9,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 9
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 10
          },
          {
            "slot": 11,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 11
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 12
          },
          {
            "slot": 13,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 13
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_140",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_410",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1302",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_653",
            "hlsl_register_b_n": 1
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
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
              "hlsl_register_t_n": 4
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
              "hlsl_register_t_n": 5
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
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 1
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 0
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
