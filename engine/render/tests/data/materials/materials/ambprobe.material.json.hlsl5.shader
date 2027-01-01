{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "25d57d17909e43ba030597c2dd2fe8fbe938a6d646e5b6356b4a837676b9a541",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _724_fa_camera_pos : packoffset(c0);\n    float4 _724_fa_ambient : packoffset(c1);\n    float4 _724_fa_base_color : packoffset(c2);\n    float4 _724_fa_emissive : packoffset(c3);\n    float4 _724_fa_model_emissive : packoffset(c4);\n    float4 _724_fa_pbr : packoffset(c5);\n    float4 _724_fa_maps : packoffset(c6);\n    float4 _724_fa_fog : packoffset(c7);\n    float4 _724_fa_fog_b : packoffset(c8);\n    float4 _724_fa_fog_c : packoffset(c9);\n    float4 _724_fa_counts : packoffset(c10);\n    float4 _724_fa_env_sky : packoffset(c11);\n    float4 _724_fa_env_horizon : packoffset(c12);\n    float4 _724_fa_time : packoffset(c13);\n    float4 _724_fa_cl_vpx : packoffset(c14);\n    float4 _724_fa_cl_vpy : packoffset(c15);\n    float4 _724_fa_cl_vpw : packoffset(c16);\n    float4 _724_fa_cl_fwd : packoffset(c17);\n    float4 _724_fa_cl_grid : packoffset(c18);\n    float4 _724_fa_cl_info : packoffset(c19);\n    float4 _724_fa_layers_a : packoffset(c20);\n    float4 _724_fa_layers_b : packoffset(c21);\n    float4 _724_fa_layers_c : packoffset(c22);\n    float4 _724_fa_layers_d : packoffset(c23);\n    float4 _724_fa_ct_a : packoffset(c24);\n    float4 _724_fa_ct_b : packoffset(c25);\n    float4 _724_fa_ct_vpx : packoffset(c26);\n    float4 _724_fa_ct_vpy : packoffset(c27);\n    float4 _724_fa_ct_vpw : packoffset(c28);\n    float4 _724_fa_ct_fwd : packoffset(c29);\n    float4 _724_fa_tr_a : packoffset(c30);\n    float4 _724_fa_tr_b : packoffset(c31);\n    float4 _724_fa_probe_sh[9] : packoffset(c32);\n    float4 _724_fa_atlas : packoffset(c41);\n    float4 _724_fa_rpa_tile : packoffset(c42);\n    float4 _724_fa_rpa_pos : packoffset(c43);\n    float4 _724_fa_rpa_bx : packoffset(c44);\n    float4 _724_fa_rpa_by : packoffset(c45);\n    float4 _724_fa_rpa_bz : packoffset(c46);\n    float4 _724_fa_rpb_tile : packoffset(c47);\n    float4 _724_fa_rpb_pos : packoffset(c48);\n    float4 _724_fa_rpb_bx : packoffset(c49);\n    float4 _724_fa_rpb_by : packoffset(c50);\n    float4 _724_fa_rpb_bz : packoffset(c51);\n    float4 _724_fa_gi : packoffset(c52);\n    float4 _724_fa_gi_px : packoffset(c53);\n    float4 _724_fa_pv : packoffset(c54);\n    float4 _724_fa_retro : packoffset(c55);\n    float4 _724_fa_retro_b : packoffset(c56);\n    float4 _724_fa_layers_e : packoffset(c57);\n    float4 _724_fa_layers_f : packoffset(c58);\n    float4 _724_fa_leaf_a : packoffset(c59);\n    float4 _724_fa_leaf_b : packoffset(c60);\n    float4 _724_fa_weather : packoffset(c61);\n    float4 _724_fa_weather2 : packoffset(c62);\n    float4 _724_fa_vt[5] : packoffset(c63);\n    float4 _724_fa_weather3 : packoffset(c68);\n    float4 _724_fa_weather4 : packoffset(c69);\n    float4 _724_fa_camera_pos_r : packoffset(c70);\n    float4 _724_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2399_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2399_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2399_fa_shadow_info[4] : packoffset(c20);\n    float4 _2399_fa_shadow_split : packoffset(c24);\n    float4 _2399_fa_shadow_cfg : packoffset(c25);\n    float4 _2399_fa_shadow_bias : packoffset(c26);\n    float4 _2399_fa_shadow_eye : packoffset(c27);\n    float4 _2399_fa_shadow_fwd : packoffset(c28);\n    float4 _2399_fa_shadow_lcfg : packoffset(c29);\n    float4 _2399_fa_vsm_win[12] : packoffset(c30);\n    float4 _2399_fa_vsm_ax : packoffset(c42);\n    float4 _2399_fa_vsm_ay : packoffset(c43);\n    float4 _2399_fa_vsm_az : packoffset(c44);\n    float4 _2399_fa_vsm_sel : packoffset(c45);\n    float4 _2399_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6835;\n    if (_724_fa_retro_b.z > 0.5f)\n    {\n        _6835 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6835 = uv;\n    }\n    return _6835;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1661 = _724_fa_cl_info.x < 0.0f;\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = _724_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1676;\n    if (!_1668)\n    {\n        _1676 = _724_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1676 = _1668;\n    }\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = _724_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = _724_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    if (_1690)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1700 = float4(world_pos, 1.0f);\n    float _1706 = dot(_724_fa_cl_vpw, _1700);\n    if (!(_1706 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1728 = float2(dot(_724_fa_cl_vpx, _1700), dot(_724_fa_cl_vpy, _1700)) / _1706.xx;\n    int _1732 = int(_724_fa_cl_grid.x);\n    int _1736 = int(_724_fa_cl_grid.y);\n    int param = (int(_724_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_724_fa_cl_fwd.xyz, world_pos) + _724_fa_cl_fwd.w, _724_fa_cl_grid.w) / _724_fa_cl_grid.w) * _724_fa_cl_grid.z)), 0, int(_724_fa_cl_info.y) - 1) * _1736) + clamp(int(floor(((_1728.y * 0.5f) + 0.5f) * _724_fa_cl_grid.y)), 0, _1736 - 1)) * _1732)) + clamp(int(floor(((_1728.x * 0.5f) + 0.5f) * _724_fa_cl_grid.x)), 0, _1732 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1812 = fa_cluster_texel(param);\n    return int2(int(_1812.x), int(_1812.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6148 = dot(_724_fa_ct_fwd.xyz, world_pos) + _724_fa_ct_fwd.w;\n    float _6151 = fwidth(_6148);\n    bool _6154 = _724_fa_ct_b.y > 0.5f;\n    bool _6161;\n    if (!_6154)\n    {\n        _6161 = _724_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6161 = _6154;\n    }\n    if (_6161)\n    {\n        fa_rt_slope = min(1.5f * _6151, 0.100000001490116119384765625f * _6148);\n    }\n    fa_cl_ndir = int(_724_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6176 = fa_cluster_lookup(param);\n    fa_cl_slot = _6176.x;\n    fa_cl_local = _6176.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6412;\n    if (info.x < 0.0f)\n    {\n        _6412 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6412 = info.x;\n    }\n    int _6423 = int(_6412);\n    int param = _6423 + (level >> 1);\n    float4 _6430 = fa_vt_texel(param);\n    float2 _6435;\n    if ((level & 1) == 0)\n    {\n        _6435 = _6430.xy;\n    }\n    else\n    {\n        _6435 = _6430.zw;\n    }\n    float2 _6453 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6456 = frac(uv);\n    float2 _6470 = min(floor((_6456 * _6453) * 0.0078125f.xx), ceil(_6453 * 0.0078125f.xx) - 1.0f.xx);\n    int _6486 = (int(_6435.x) + (int(_6470.y) * int(_6435.y))) + int(_6470.x);\n    int param_1 = (_6423 + 8) + (_6486 >> 2);\n    float4 _6494 = fa_vt_texel(param_1);\n    int _6497 = _6486 & 3;\n    float _6501;\n    if (_6497 == 0)\n    {\n        _6501 = _6494.x;\n    }\n    else\n    {\n        float _6509;\n        if (_6497 == 1)\n        {\n            _6509 = _6494.y;\n        }\n        else\n        {\n            float _6517;\n            if (_6497 == 2)\n            {\n                _6517 = _6494.z;\n            }\n            else\n            {\n                _6517 = _6494.w;\n            }\n            _6509 = _6517;\n        }\n        _6501 = _6509;\n    }\n    float _6531 = max(_6501 - 1.0f, 0.0f);\n    float _6536 = floor(_6531 * 0.000244140625f);\n    float _6541 = _6531 - (_6536 * 4096.0f);\n    float _6545 = floor(_6541 * 0.015625f);\n    float2 _6561 = max(floor(info.yz * exp2(-_6536)), 1.0f.xx);\n    return float4((((float2(_6541 - (_6545 * 64.0f), _6545) * 136.0f) + 4.0f.xx) + clamp((_6456 * _6561) - (min(floor(_6470 * exp2(float(level) - _6536)), ceil(_6561 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6561 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6614 = dx * info.yz;\n    float2 _6619 = dy * info.yz;\n    float _6623 = dot(_6614, _6614);\n    float _6627 = dot(_6619, _6619);\n    float _6648 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6657 = clamp((0.5f * log2(max(max(min(_6623, _6627), max(_6623, _6627) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6648);\n    float _6660 = floor(_6657);\n    weight = _6657 - _6660;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6660);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6660 + 1.0f, _6648));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6687 = dx * tap.zw;\n    float2 _6692 = dy * tap.zw;\n    float _6700 = max(length(_6687), length(_6692)) * side;\n    float _6704;\n    if (_6700 > 4.0f)\n    {\n        _6704 = 4.0f / _6700;\n    }\n    else\n    {\n        _6704 = 1.0f;\n    }\n    return float4(_6687 * _6704, _6692 * _6704);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6746 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6752 = min(_6746, 128.0f.xx - _6746);\n    float3 _6766 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6774 = (min(_6752.x, _6752.y) < 2.0f).xxx;\n    return float4(float3(_6774.x ? 0.0f.xxx.x : _6766.x, _6774.y ? 0.0f.xxx.y : _6766.y, _6774.z ? 0.0f.xxx.z : _6766.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6819 = fa_linear_to_srgb(param);\n        c = _6819;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6827 = fa_srgb_to_linear(param_1);\n            c = _6827;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _531;\n    if (i.front_facing)\n    {\n        _531 = i.world_normal;\n    }\n    else\n    {\n        _531 = -i.world_normal;\n    }\n    float3 _555 = normalize(i.world_tangent.xyz - (_531 * dot(_531, i.world_tangent.xyz)));\n    float3 _582 = normalize(((_555 * m.x) + ((cross(_531, _555) * i.world_tangent.w) * m.y)) + (_531 * m.z));\n    float3 _585;\n    if (i.front_facing)\n    {\n        _585 = _582;\n    }\n    else\n    {\n        _585 = -_582;\n    }\n    return _585;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _6964 = ddx(i.uv);\n    float2 _6968 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_724_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _724_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6964;\n        float2 param_3 = _6968;\n        float param_4 = _724_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _6964;\n        float2 param_9 = _6968;\n        float4 param_10 = param_5;\n        float param_11 = _724_fa_vt[0].w;\n        float4 _7008 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6964;\n        float2 param_13 = _6968;\n        float4 param_14 = param_6;\n        float param_15 = _724_fa_vt[0].w;\n        float4 _7019 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _7008.xy, _7008.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7019.xy, _7019.zw), param_7.xxxx);\n        if (_724_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _724_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _724_fa_env_horizon.w);\n    }\n    float param_19 = _724_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7078 = fa_tex_fix(param_21, param_22);\n    float4 _12409 = base_t;\n    _12409.x = _7078.x;\n    _12409.y = _7078.y;\n    _12409.z = _7078.z;\n    base_t = _12409;\n    float4 _7092 = (_12409 * _724_fa_base_color) * i.vertex_color;\n    float3 _12134 = i.world_normal;\n    float2 _12157 = 0.0f.xx;\n    if (_724_fa_maps.z > 0.5f)\n    {\n        float2 _7112 = ddx(i.uv);\n        float2 _7116 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_724_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _724_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7112;\n            float2 param_26 = _7116;\n            float param_27 = _724_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7112;\n            float2 param_32 = _7116;\n            float4 param_33 = param_28;\n            float param_34 = _724_fa_vt[1].w;\n            float4 _7155 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7112;\n            float2 param_36 = _7116;\n            float4 param_37 = param_29;\n            float param_38 = _724_fa_vt[1].w;\n            float4 _7166 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7155.xy, _7155.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7166.xy, _7166.zw), param_30.xxxx);\n            if (_724_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _724_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _724_fa_env_horizon.w);\n        }\n        float param_42 = _724_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7225 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7225 * 2.0f) - 1.0f.xxx;\n        bool _7232 = _724_fa_layers_f.w > 0.5f;\n        bool _7239;\n        if (_7232)\n        {\n            _7239 = _724_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7239 = _7232;\n        }\n        if (_7239)\n        {\n            _12157 = m.xy;\n        }\n        else\n        {\n            float3 _7248 = m;\n            float2 _7250 = _7248.xy * _724_fa_maps.x;\n            float3 _12418 = _7248;\n            _12418.x = _7250.x;\n            _12418.y = _7250.y;\n            m = _12418;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12418;\n            _12134 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7264 = ddx(i.uv);\n    float2 _7268 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_724_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _724_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7264;\n        float2 param_51 = _7268;\n        float param_52 = _724_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7264;\n        float2 param_57 = _7268;\n        float4 param_58 = param_53;\n        float param_59 = _724_fa_vt[2].w;\n        float4 _7307 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7264;\n        float2 param_61 = _7268;\n        float4 param_62 = param_54;\n        float param_63 = _724_fa_vt[2].w;\n        float4 _7318 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7307.xy, _7307.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7318.xy, _7318.zw), param_55.xxxx);\n        if (_724_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _724_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _724_fa_env_horizon.w);\n    }\n    float param_67 = _724_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7376 = fa_tex_fix(param_69, param_70);\n    float4 _12422 = mrt;\n    _12422.x = _7376.x;\n    _12422.y = _7376.y;\n    _12422.z = _7376.z;\n    mrt = _12422;\n    float2 _7400 = ddx(i.uv);\n    float2 _7404 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_724_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _724_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7400;\n        float2 param_74 = _7404;\n        float param_75 = _724_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7400;\n        float2 param_80 = _7404;\n        float4 param_81 = param_76;\n        float param_82 = _724_fa_vt[3].w;\n        float4 _7443 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7400;\n        float2 param_84 = _7404;\n        float4 param_85 = param_77;\n        float param_86 = _724_fa_vt[3].w;\n        float4 _7454 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7443.xy, _7443.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7454.xy, _7454.zw), param_78.xxxx);\n        if (_724_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _724_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _724_fa_env_horizon.w);\n    }\n    float param_90 = _724_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7513 = fa_tex_fix(param_92, param_93);\n    float2 _7525 = ddx(i.uv);\n    float2 _7529 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_724_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _724_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7525;\n        float2 param_97 = _7529;\n        float param_98 = _724_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7525;\n        float2 param_103 = _7529;\n        float4 param_104 = param_99;\n        float param_105 = _724_fa_vt[4].w;\n        float4 _7568 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7525;\n        float2 param_107 = _7529;\n        float4 param_108 = param_100;\n        float param_109 = _724_fa_vt[4].w;\n        float4 _7579 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7568.xy, _7568.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7579.xy, _7579.zw), param_101.xxxx);\n        if (_724_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _724_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _724_fa_env_horizon.w);\n    }\n    if (_724_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _724_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7649 = fa_tex_fix(param_115, param_116);\n    float _12139 = _724_fa_layers_a.x;\n    float _12140 = _724_fa_layers_a.y;\n    float _12143 = _724_fa_layers_a.z;\n    float _12142 = _724_fa_layers_b.w;\n    float _12145 = _724_fa_layers_c.x;\n    if (_724_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_724_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12139 *= _7513.y;\n            _12140 *= _7513.z;\n            _12142 *= occ_t.w;\n        }\n        if (_724_fa_layers_c.z > 1.5f)\n        {\n            _12143 *= mrt.x;\n            _12145 *= mrt.w;\n        }\n    }\n    Surface _12184 = { _7092.xyz, _7092.w, _12134, clamp(_724_fa_pbr.x * _7376.z, 0.0f, 1.0f), clamp(_724_fa_pbr.y * _7376.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_724_fa_maps.y * (_7513.x - 1.0f)), _724_fa_emissive.xyz + (_724_fa_model_emissive.xyz * _7649), _12139, _12140, _724_fa_layers_b.xyz, _12142, _12143, _724_fa_layers_a.w, _12145, _724_fa_layers_c.y, _724_fa_layers_d.xyz, _724_fa_tr_a.x, _724_fa_tr_a.y, _724_fa_tr_b.xyz, _724_fa_tr_a.z, _724_fa_layers_e.x, _724_fa_layers_e.y, _724_fa_layers_e.z, _724_fa_layers_f.xyz, _724_fa_layers_e.w, _12157 };\n    return _12184;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _10521 = fa_light_texel(param);\n    float2 _10526;\n    if ((level & 1) == 0)\n    {\n        _10526 = _10521.xy;\n    }\n    else\n    {\n        _10526 = _10521.zw;\n    }\n    float2 _10544 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10558 = min(floor((uv * _10544) * 0.0078125f.xx), ceil(_10544 * 0.0078125f.xx) - 1.0f.xx);\n    int _10574 = (int(_10526.x) + (int(_10558.y) * int(_10526.y))) + int(_10558.x);\n    int param_1 = (base_levels + 8) + (_10574 >> 2);\n    float4 _10582 = fa_light_texel(param_1);\n    int _10585 = _10574 & 3;\n    float _10589;\n    if (_10585 == 0)\n    {\n        _10589 = _10582.x;\n    }\n    else\n    {\n        float _10597;\n        if (_10585 == 1)\n        {\n            _10597 = _10582.y;\n        }\n        else\n        {\n            float _10605;\n            if (_10585 == 2)\n            {\n                _10605 = _10582.z;\n            }\n            else\n            {\n                _10605 = _10582.w;\n            }\n            _10597 = _10605;\n        }\n        _10589 = _10597;\n    }\n    float _10619 = max(_10589 - 1.0f, 0.0f);\n    float _10623 = floor(_10619 * 0.000244140625f);\n    float _10628 = _10619 - (_10623 * 4096.0f);\n    float _10632 = floor(_10628 * 0.015625f);\n    float2 _10648 = max(floor(g0.yz * exp2(-_10623)), 1.0f.xx);\n    return float4(((float2(_10628 - (_10632 * 64.0f), _10632) * 136.0f) + 4.0f.xx) + clamp((uv * _10648) - (min(floor(_10558 * exp2(float(level) - _10623)), ceil(_10648 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _10648);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _10695 = int(_724_fa_retro_b.w + 0.5f);\n    int param = _10695 - 1;\n    float4 _10700 = fa_light_texel(param);\n    int param_1 = _10695;\n    float4 _10705 = fa_light_texel(param_1);\n    int param_2 = _10695 + 1;\n    float4 _10710 = fa_light_texel(param_2);\n    int param_3 = _10695 + 2;\n    float4 _10715 = fa_light_texel(param_3);\n    int param_4 = _10695 + 3;\n    float4 _10720 = fa_light_texel(param_4);\n    int param_5 = _10695 + 4;\n    float4 _10725 = fa_light_texel(param_5);\n    float4 _10731 = float4(world, 1.0f);\n    float _10738 = dot(_10705, _10731);\n    float3 _10745 = ddx(world);\n    float3 _10748 = ddy(world);\n    float2 _10753 = _10720.xy;\n    float2 _10756 = (float3(dot(_10700, _10731), _10738, dot(_10710, _10731)).xz * _10753) + 0.5f.xx;\n    bool _10760 = any(bool2(_10756.x < 0.0f.xx.x, _10756.y < 0.0f.xx.y));\n    bool _10767;\n    if (!_10760)\n    {\n        _10767 = any(bool2(_10756.x > 1.0f.xx.x, _10756.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _10767 = _10760;\n    }\n    if (_10767)\n    {\n        return;\n    }\n    float3 _10773 = _10700.xyz;\n    float3 _10777 = _10710.xyz;\n    float2 _10785 = _10715.yz;\n    float2 _10786 = (float2(dot(_10773, _10745), dot(_10777, _10745)) * _10753) * _10785;\n    float2 _10802 = (float2(dot(_10773, _10748), dot(_10777, _10748)) * _10753) * _10785;\n    float _10806 = dot(_10786, _10786);\n    float _10810 = dot(_10802, _10802);\n    float4 param_6 = _10715;\n    int param_7 = int(_10715.x + 0.5f);\n    float2 param_8 = _10756;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_10806, _10810), max(_10806, _10810) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _10720.z - 1.0f));\n    float4 _10843 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _10848 = _10843.xy - 0.5f.xx;\n    float2 _10851 = floor(_10848);\n    int2 _10852 = int2(_10851);\n    float2 _10863 = _10848 - _10851;\n    float4 _10870 = fa_emissive_tex.Load(int3(_10852, 0));\n    float4 _10878 = fa_emissive_tex.Load(int3(_10852 + int2(1, 0), 0));\n    float4 _10886 = fa_emissive_tex.Load(int3(_10852 + int2(0, 1), 0));\n    float4 _10894 = fa_emissive_tex.Load(int3(_10852 + int2(1, 1), 0));\n    int2 _10901 = _10852 + int2(int(_10715.w + 0.5f), 0);\n    float4 _10903 = fa_emissive_tex.Load(int3(_10901, 0));\n    float4 _10913 = fa_emissive_tex.Load(int3(_10901 + int2(1, 0), 0));\n    float4 _10923 = fa_emissive_tex.Load(int3(_10901 + int2(0, 1), 0));\n    float4 _10933 = fa_emissive_tex.Load(int3(_10901 + int2(1, 1), 0));\n    float _10944 = ((_10870.w * 65280.0f) + (_10903.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10953 = ((_10878.w * 65280.0f) + (_10913.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10962 = ((_10886.w * 65280.0f) + (_10923.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10971 = ((_10894.w * 65280.0f) + (_10933.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10978 = _10863.x;\n    float _10986 = _10863.y;\n    float _10989 = _10725.y;\n    float _11004 = 1.0f - smoothstep(0.0f, _724_fa_leaf_b.w, (_10738 - (_10725.x + (lerp(lerp(_10944, _10953, _10978), lerp(_10962, _10971, _10978), _10986) * _10989))) * _10725.z);\n    if (_11004 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11015 = _10978.xxxx;\n    float4 _11025 = _10986.xxxx;\n    float4 _11026 = lerp(lerp(_10870, _10878, _11015), lerp(_10886, _10894, _11015), _11025);\n    float4 _11043 = lerp(lerp(_10903, _10913, _11015), lerp(_10923, _10933, _11015), _11025);\n    float2 _11053 = 1.0f.xx / max(_10753 * _10843.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11091 = (_11043.xy * 2.0f) - 1.0f.xx;\n    float3 _11111 = (normalize(float3(-((lerp(_10953 - _10944, _10971 - _10962, _10986) * _10989) / _11053.x), 1.0f, -((lerp(_10962 - _10944, _10971 - _10953, _10978) * _10989) / _11053.y))) * sqrt(max(1.0f - dot(_11091, _11091), 0.0f))) + float3(_11091.x, 0.0f, _11091.y);\n    float3 _11136;\n    if (_10720.w > 0.5f)\n    {\n        float3 param_10 = _11026.xyz;\n        float param_11 = 1.0f;\n        float3 _11143 = fa_tex_fix(param_10, param_11);\n        _11136 = _11143;\n    }\n    else\n    {\n        _11136 = _11026.xyz;\n    }\n    float3 _11149 = _11004.xxx;\n    s.albedo = lerp(s.albedo, _11136, _11149);\n    s.normal = normalize(lerp(s.normal, normalize(((_10773 * _11111.x) + (_10705.xyz * _11111.y)) + (_10777 * _11111.z)), _11149));\n    s.roughness = lerp(s.roughness, _11043.z, _11004);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1892 = rect.zw - rect.xy;\n    float2 _1896 = _1892 * atlas;\n    float2 _1900 = ddx * _1896;\n    float2 _1904 = ddy * _1896;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1892), clamp(0.5f * log2(max(max(dot(_1900, _1900), dot(_1904, _1904)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1937 = _724_fa_counts.y < 0.5f;\n    bool _1944;\n    if (!_1937)\n    {\n        _1944 = _724_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1944 = _1937;\n    }\n    if (_1944)\n    {\n        return;\n    }\n    float3 _1950 = ddx(world_pos);\n    float3 _1953 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1957 = fa_cluster_texel(param);\n    int _1961 = int(_1957.w);\n    if (_1961 < 1)\n    {\n        return;\n    }\n    int _1971 = int(_724_fa_counts.y + 0.5f);\n    int param_1 = _1971;\n    float4 _1975 = fa_light_texel(param_1);\n    float2 _1978 = _1975.yz;\n    int _1982 = int(_1975.w);\n    int param_2 = _1971 + 1;\n    float4 _1987 = fa_light_texel(param_2);\n    float _1988 = _1987.x;\n    int _1994 = int(_724_fa_counts.w + 0.5f) - 1;\n    int _1998 = int(_1957.z);\n    float3 _2263;\n    for (int k = 0; k < _1961; k++)\n    {\n        int _2011 = _1998 + k;\n        int param_3 = _1982 + (_2011 >> 2);\n        int _2028 = (_1971 + 2) + (int(fa_light_texel(param_3)[_2011 & 3]) * 7);\n        int param_4 = _2028 + 6;\n        float4 _2033 = fa_light_texel(param_4);\n        if (((int(_2033.w + 0.5f) >> _1994) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2028;\n        float4 _2048 = fa_light_texel(param_5);\n        int param_6 = _2028 + 1;\n        float4 _2053 = fa_light_texel(param_6);\n        int param_7 = _2028 + 2;\n        float4 _2058 = fa_light_texel(param_7);\n        float3 _2061 = _2048.xyz;\n        float _2066 = dot(_2061, world_pos) + _2048.w;\n        float3 _2068 = _2053.xyz;\n        float _2073 = dot(_2068, world_pos) + _2053.w;\n        float3 _2075 = _2058.xyz;\n        float _2080 = dot(_2075, world_pos) + _2058.w;\n        bool _2085 = abs(_2066) > 0.5f;\n        bool _2093;\n        if (!_2085)\n        {\n            _2093 = abs(_2073) > 0.5f;\n        }\n        else\n        {\n            _2093 = _2085;\n        }\n        bool _2101;\n        if (!_2093)\n        {\n            _2101 = abs(_2080) > 0.5f;\n        }\n        else\n        {\n            _2101 = _2093;\n        }\n        if (_2101)\n        {\n            continue;\n        }\n        float _2116 = clamp(dot(geo_normal, normalize(_2075)) * _2033.z, 0.0f, 1.0f);\n        if (_2116 <= 0.0f)\n        {\n            continue;\n        }\n        float _2136 = (clamp((0.5f - abs(_2080)) * 10.0f, 0.0f, 1.0f) * _2116) * _2033.x;\n        float2 _2144 = float2(_2066 + 0.5f, 0.5f - _2073);\n        float2 _2154 = float2(dot(_2061, _1950), dot(_2068, _1950));\n        float2 _2164 = float2(dot(_2061, _1953), dot(_2068, _1953));\n        int param_8 = _2028 + 5;\n        float4 _2169 = fa_light_texel(param_8);\n        int param_9 = _2028 + 3;\n        float4 _2174 = fa_light_texel(param_9);\n        int param_10 = _2028 + 4;\n        float4 _2179 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2169.xyz;\n        bool _2189 = _2174.z > _2174.x;\n        if (_2189)\n        {\n            float4 param_11 = _2174;\n            float2 param_12 = _2144;\n            float2 param_13 = _1978;\n            float2 param_14 = _2154;\n            float2 param_15 = _2164;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1988 > 0.5f) && (_1988 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2215 = fa_dc_to_linear(param_16);\n                float4 _12235 = tx;\n                _12235.x = _2215.x;\n                _12235.y = _2215.y;\n                _12235.z = _2215.z;\n                tx = _12235;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2136 * tex_a) * _2169.w, 0.0f, 1.0f).xxx);\n        if (_2179.z > _2179.x)\n        {\n            float4 param_17 = _2179;\n            float2 param_18 = _2144;\n            float2 param_19 = _1978;\n            float2 param_20 = _2154;\n            float2 param_21 = _2164;\n            float4 _2259 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1988 > 1.5f)\n            {\n                float3 param_22 = _2259.xyz;\n                float3 _2269 = fa_dc_to_srgb(param_22);\n                _2263 = _2269;\n            }\n            else\n            {\n                _2263 = _2259.xyz;\n            }\n            float3 _2278 = (_2263 * 2.0f) - 1.0f.xxx;\n            float2 _2283 = _2278.xy * _2033.y;\n            float3 _2305 = (normalize(_2061) * _2283.x) + (normalize(_2068) * _2283.y);\n            float3 _2308 = normalize(normal);\n            normal = normalize(lerp(_2308, normalize((_2308 * max(_2278.z, 0.0500000007450580596923828125f)) + (_2305 - (_2308 * dot(_2308, _2305)))), clamp(_2136 * (_2189 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7984 = ix < org.x;\n    bool _7993;\n    if (!_7984)\n    {\n        _7993 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7993 = _7984;\n    }\n    bool _8001;\n    if (!_7993)\n    {\n        _8001 = iz < org.y;\n    }\n    else\n    {\n        _8001 = _7993;\n    }\n    bool _8010;\n    if (!_8001)\n    {\n        _8010 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8010 = _8001;\n    }\n    if (_8010)\n    {\n        return 0.0f;\n    }\n    int _8020 = ((ix & 31) * 32) + (iz & 31);\n    int _8025 = base + (_8020 >> 2);\n    float4 _8036 = fa_light_tex.Load(int3(int2(_8025 & 1023, _8025 >> 10), 0));\n    int _8039 = _8020 & 3;\n    float _8043;\n    if (_8039 == 0)\n    {\n        _8043 = _8036.x;\n    }\n    else\n    {\n        float _8051;\n        if (_8039 == 1)\n        {\n            _8051 = _8036.y;\n        }\n        else\n        {\n            float _8059;\n            if (_8039 == 2)\n            {\n                _8059 = _8036.z;\n            }\n            else\n            {\n                _8059 = _8036.w;\n            }\n            _8051 = _8059;\n        }\n        _8043 = _8051;\n    }\n    return float(y < (_8043 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_724_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8089 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8094 = _8089.xz - 0.5f.xx;\n    float2 _8097 = floor(_8094);\n    float2 _8101 = _8094 - _8097;\n    int _8105 = int(_8097.x);\n    int _8109 = int(_8097.y);\n    int _8113 = int(_724_fa_weather3.x);\n    int2 _8121 = int2(int(_724_fa_weather3.y), int(_724_fa_weather3.z));\n    int param = _8105;\n    int param_1 = _8109;\n    float _8129 = _8089.y;\n    float param_2 = _8129;\n    int param_3 = _8113;\n    int2 param_4 = _8121;\n    int _8137 = _8105 + 1;\n    int param_5 = _8137;\n    int param_6 = _8109;\n    float param_7 = _8129;\n    int param_8 = _8113;\n    int2 param_9 = _8121;\n    int _8151 = _8109 + 1;\n    int param_10 = _8105;\n    int param_11 = _8151;\n    float param_12 = _8129;\n    int param_13 = _8113;\n    int2 param_14 = _8121;\n    int param_15 = _8137;\n    int param_16 = _8151;\n    float param_17 = _8129;\n    int param_18 = _8113;\n    int2 param_19 = _8121;\n    float _8181 = _8101.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8181), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8181), _8101.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _724_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7771 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7781 = _7771 + dot(_7771, _7771.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7781.x + _7781.y) * _7781.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7795 = floor(p);\n    float2 _7798 = frac(p);\n    float2 _7806 = (_7798 * _7798) * (3.0f.xx - (_7798 * 2.0f));\n    float2 _7811 = mod(_7795, period.xx);\n    float2 _7818 = mod(_7795 + 1.0f.xx, period.xx);\n    float2 param = _7811;\n    float2 param_1 = float2(_7818.x, _7811.y);\n    float _7830 = _7806.x;\n    float2 param_2 = float2(_7811.x, _7818.y);\n    float2 param_3 = _7818;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7830), lerp(fa_hash21(param_2), fa_hash21(param_3), _7830), _7806.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7873 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7873 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7881 = xz * 3.0f;\n    float2 _7887 = mod(floor(_7881), 3840.0f.xx);\n    float2 param = _7887 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7905 = frac(_7881) - 0.5f.xx;\n    float2 param_1 = _7887 + 3.0f.xx;\n    float2 param_2 = _7887 + 29.0f.xx;\n    float2 _7923 = _7905 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7887 + 17.0f.xx;\n    float _7935 = frac((_724_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7938 = length(_7923);\n    float _7943 = _7938 - (_7935 * 0.3499999940395355224609375f);\n    return (_7923 / max(_7938, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7943 * 70.0f) * (((1.0f - _7935) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7943)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7905.x), abs(_7905.y))))) * _7873);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8197 = clamp(_724_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8197;\n    float _8201 = clamp(_724_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8201;\n    float _8205 = clamp(_724_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8205;\n    if (((_8197 <= 0.0f) && (_8201 <= 0.0f)) && (_8205 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8223 = 1.0f - fa_shelter(param);\n    float _8225 = wet;\n    float _8226 = _8225 * _8223;\n    wet = _8226;\n    float _8228 = snow;\n    float _8229 = _8228 * _8223;\n    snow = _8229;\n    float _8231 = pud;\n    float _8232 = _8231 * _8223;\n    pud = _8232;\n    if (((_8226 <= 0.0f) && (_8229 <= 0.0f)) && (_8232 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8247 = s.normal;\n    float _8251 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8247).y);\n    float _8254 = s.metallic;\n    float _8256 = 1.0f - clamp(_8254, 0.0f, 1.0f);\n    float _8260 = 1.0f - _8251;\n    float _8261 = wet * _8260;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8261) * _8256));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8261);\n    float _8284 = (0.300000011920928955078125f * _8261) * _8256;\n    if (_8284 > s.clearcoat)\n    {\n        s.clearcoat = _8284;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8297;\n    if (pud > 0.0f)\n    {\n        _8297 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8297 = 0.0f;\n    }\n    if (_8297 > 0.0f)\n    {\n        float2 _8315 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8315 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8315 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8349 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8297) * _8260;\n        if (_8349 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8349.xxx);\n            float _8364 = clamp(_724_fa_weather2.x, 0.0f, 1.0f);\n            if (_8364 > 0.0f)\n            {\n                float2 param_5 = _8315;\n                float param_6 = _8364;\n                float param_7 = fa_footprint;\n                float2 _8376 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8376.x, 0.0f, _8376.y) * _8349);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8349));\n            s.metallic *= (1.0f - _8349);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8349);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8349);\n            s.clearcoat = max(s.clearcoat, _8349);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_724_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8251 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8260;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8251);\n    s.clearcoat *= _8260;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9084 = float(3 << rootLevel);\n    float span = _9084;\n    float3 _9090 = floor(rel / _9084.xxx);\n    bool _9093 = any(bool3(_9090.x < 0.0f.xxx.x, _9090.y < 0.0f.xxx.y, _9090.z < 0.0f.xxx.z));\n    bool _9101;\n    if (!_9093)\n    {\n        _9101 = any(bool3(_9090.x >= dims.x, _9090.y >= dims.y, _9090.z >= dims.z));\n    }\n    else\n    {\n        _9101 = _9093;\n    }\n    if (_9101)\n    {\n        return 0;\n    }\n    int _9121 = int((_9090.x + (dims.x * (_9090.y + (dims.y * _9090.z)))) + 0.5f);\n    int param = base + (_9121 / 4);\n    int code = int(fa_light_texel(param)[_9121 & 3]);\n    float3 org = _9090 * span;\n    int _9139 = rootLevel + 2;\n    for (int k = 0; (k < _9139) && (code > 0); k++)\n    {\n        float _9152 = span;\n        float _9153 = _9152 * 0.5f;\n        span = _9153;\n        float3 _9155 = org;\n        float3 _9160 = step(_9155 + _9153.xxx, rel);\n        org = _9155 + (_9160 * _9153);\n        int _9178 = int(((_9160.x + (2.0f * _9160.y)) + (4.0f * _9160.z)) + 0.5f);\n        int param_1 = (base + code) + (_9178 / 4);\n        code = int(fa_light_texel(param_1)[_9178 & 3]);\n    }\n    int _9195;\n    if (code < 0)\n    {\n        _9195 = -code;\n    }\n    else\n    {\n        _9195 = 0;\n    }\n    return _9195;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5607_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5607_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5568 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5571 = _5568.x;\n    float _5573 = _5568.z;\n    float2 e = float2(_5571, _5573);\n    if (_5568.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5573)) * ((_5571 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5571)) * ((_5573 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9210 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9218 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9226 = fa_light_texel(param_2);\n    float _9230 = max(_9210.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9238 = (fa_world_pos - _9210.xyz) / _9230.xxx;\n    int _9245 = region + int(_9226.x + 0.5f);\n    int param_3 = _9245;\n    float3 param_4 = _9238;\n    float3 param_5 = _9218.xyz;\n    int param_6 = int(_9218.w + 0.5f);\n    int _9259 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9259 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9273 = _9238 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9277 = _9245 + _9259;\n    int param_7 = _9277;\n    float4 _9279 = fa_light_texel(param_7);\n    bool _9283 = _9279.x < 0.0f;\n    int _9286;\n    if (_9283)\n    {\n        _9286 = min(int(_9279.y + 0.5f), 8);\n    }\n    else\n    {\n        _9286 = 1;\n    }\n    float _9300 = 0.3257350027561187744140625f * n.y;\n    float _9304 = 0.3257350027561187744140625f * n.z;\n    float _9308 = 0.3257350027561187744140625f * n.x;\n    float _9315 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9322 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9331 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9338 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9351 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9361 = 8 + int(_9226.w);\n    int _9373;\n    float _9529;\n    float _9542;\n    float _9556;\n    for (int i = 0; i < _9286; i++)\n    {\n        if (_9283)\n        {\n            int param_8 = (_9277 + 1) + (i / 4);\n            _9373 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9373 = _9259;\n        }\n        float4 brick = _9279;\n        if (_9283)\n        {\n            int param_9 = _9245 + _9373;\n            brick = fa_light_texel(param_9);\n        }\n        int _9406 = int(brick.x + 0.5f);\n        int _9409 = _9406 & 15;\n        float _9413 = float(1 << _9409);\n        bool _9416 = !_9283;\n        bool _9422;\n        if (_9416)\n        {\n            _9422 = (_9406 & 16) != 0;\n        }\n        else\n        {\n            _9422 = _9416;\n        }\n        bool _9426 = (_9406 & 32) != 0;\n        float3 spot = _9238;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9283)\n        {\n            float3 _9435 = spot;\n            float3 _9444 = clamp(_9435, brick.yzw, brick.yzw + (3.0f * _9413).xxx);\n            float _9451 = 1.0f - (length(_9435 - _9444) / _9413);\n            within = _9451;\n            spot = _9444;\n            if (!(_9451 > 0.0f))\n            {\n                continue;\n            }\n            float _9461 = 1.0f - within;\n            pull = within / max(_9461 * _9461, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9230 * _9413;\n            info.x = float(_9409);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9488 = (spot - brick.yzw) / _9413.xxx;\n        float3 _9491 = floor(_9488);\n        float3 _9492 = clamp(_9491, 0.0f.xxx, 2.0f.xxx);\n        float3 _9497 = clamp(_9488 - _9492, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9361; k++)\n        {\n            float _9515 = float(k & 1);\n            float _9519 = float((k >> 1) & 1);\n            float _9523 = float((k >> 2) & 1);\n            if (_9515 > 0.5f)\n            {\n                _9529 = _9497.x;\n            }\n            else\n            {\n                _9529 = 1.0f - _9497.x;\n            }\n            if (_9519 > 0.5f)\n            {\n                _9542 = _9497.y;\n            }\n            else\n            {\n                _9542 = 1.0f - _9497.y;\n            }\n            if (_9523 > 0.5f)\n            {\n                _9556 = _9497.z;\n            }\n            else\n            {\n                _9556 = 1.0f - _9497.z;\n            }\n            float w = (_9529 * _9542) * _9556;\n            float3 _9570 = _9492 + float3(_9515, _9519, _9523);\n            int _9583 = int(((_9570.x + (4.0f * _9570.y)) + (16.0f * _9570.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9245 + _9373) + 1) + (_9583 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9603 = int(blocks[_9583 & 3]);\n            if (_9603 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9603 < 0))\n            {\n                continue;\n            }\n            float2 _9630 = float2(float(_9603 % 102) * 10.0f, 1024.0f + (float(_9603 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9426)\n            {\n                float2 param_11 = _9630 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9653 = ((_9273 - (brick.yzw + (_9570 * _9413))) * _9230) - moved;\n            float _9656 = length(_9653);\n            if (_9656 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9665 = _9653 / _9656.xxx;\n                float _9672 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9665, n)) * 0.5f);\n                w *= (_9672 * _9672);\n                if (!_9422)\n                {\n                    float3 param_12 = _9665;\n                    float2 param_13 = (_9630 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9693 = fa_gi_fetch(param_13);\n                    float _9700 = min(_9656 / _9226.y, 1.0f);\n                    float _9703 = _9693.x;\n                    if (_9700 > _9703)\n                    {\n                        float _9716 = max(_9693.y - (_9703 * _9703), 0.0f);\n                        float _9721 = _9700 - _9703;\n                        float _9730 = _9716 / max(_9716 + (_9721 * _9721), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9730 * _9730) * _9730);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9630 + float2(0.5f, 10.5f);\n            float4 _9750 = fa_gi_fetch(param_14);\n            float2 param_15 = _9630 + float2(1.5f, 10.5f);\n            float4 _9755 = fa_gi_fetch(param_15);\n            float2 param_16 = _9630 + float2(2.5f, 10.5f);\n            float4 _9760 = fa_gi_fetch(param_16);\n            float2 param_17 = _9630 + float2(3.5f, 10.5f);\n            float4 _9765 = fa_gi_fetch(param_17);\n            float2 param_18 = _9630 + float2(4.5f, 10.5f);\n            float4 _9770 = fa_gi_fetch(param_18);\n            float2 param_19 = _9630 + float2(5.5f, 10.5f);\n            float4 _9775 = fa_gi_fetch(param_19);\n            float2 param_20 = _9630 + float2(6.5f, 10.5f);\n            here += ((((((((((_9750.xyz * 0.2820948064327239990234375f) + (float3(_9750.w, _9755.xy) * _9300)) + (float3(_9755.zw, _9760.x) * _9304)) + (_9760.yzw * _9308)) + (_9765.xyz * _9315)) + (float3(_9765.w, _9770.xy) * _9322)) + (float3(_9770.zw, _9775.x) * _9331)) + (_9775.yzw * _9338)) + (fa_gi_fetch(param_20).xyz * _9351)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9866 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9866 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9866 / total));\n        weights += _9866;\n        if (_9416 || (_9866 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9491, 1.0f.xxx), 2.0f);\n        }\n        if (_9283 && (_9866 > strongest))\n        {\n            strongest = _9866;\n            spacing = _9230 * _9413;\n            info.x = float(_9409);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9226.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9940 = !moving;\n    bool _9947;\n    if (_9940)\n    {\n        _9947 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9947 = _9940;\n    }\n    if (_9947)\n    {\n        return;\n    }\n    float4 _9952 = slot;\n    float _9954 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9952;\n    spacing = _9954;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9963 = left * layer.w;\n    bool _9966 = !(left > 0.001000000047497451305389404296875f);\n    bool _9973;\n    if (!_9966)\n    {\n        _9973 = !(_9963 > 0.0f);\n    }\n    else\n    {\n        _9973 = _9966;\n    }\n    if (_9973)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9963);\n    left -= _9963;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _9991 = int(_724_fa_pv.x + 0.5f);\n    int _9996 = int(_724_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _9996) && (i < 8); i++)\n    {\n        int param = _9991;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10039 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10039;\n        if (!(_10039.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_9996 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_724_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5548 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5548;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_724_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5664 = (1.0f - _724_fa_rpa_tile.w) - _724_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5669 = _724_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5664 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5669)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _724_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5664;\n            }\n        }\n        else\n        {\n            amb = _724_fa_ambient.xyz * _5664;\n        }\n    }\n    bool _5720 = _724_fa_rpa_tile.w > 0.0f;\n    if (_5720)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _724_fa_rpa_tile.xy;\n            float param_4 = _724_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _724_fa_rpa_tile.w);\n        }\n    }\n    bool _5751 = _724_fa_rpb_tile.w > 0.0f;\n    if (_5751)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _724_fa_rpb_tile.xy;\n            float param_7 = _724_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _724_fa_rpb_tile.w);\n        }\n    }\n    if ((_5669 || _5720) || _5751)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8465 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8470 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8475 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8480 = fa_light_texel(param_3);\n    bool _8483 = _8480.z < 0.5f;\n    bool _8491;\n    if (!_8483)\n    {\n        _8491 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8491 = _8483;\n    }\n    if (_8491)\n    {\n        return 0.0f.xxx;\n    }\n    float _8498 = max(_8465.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8501 = _8470.xyz;\n    float3 _8505 = _8465.xyz;\n    float3 _8509 = (fa_world_pos - _8505) / _8498.xxx;\n    float3 _8518 = min(_8509 + 0.5f.xxx, (_8501 - 0.5f.xxx) - _8509);\n    float _8527 = min(_8518.x, min(_8518.y, _8518.z));\n    if (!(_8527 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8542 = _8501 - 1.0f.xxx;\n    float3 _8543 = clamp(_8509, 0.0f.xxx, _8542);\n    float3 _8551 = min(floor(_8543), max(_8501 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8555 = _8543 - _8551;\n    float3 _8567 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8498));\n    int _8572 = int(_8475.y + 0.5f);\n    float _8577 = 0.3257350027561187744140625f * n.y;\n    float _8581 = 0.3257350027561187744140625f * n.z;\n    float _8585 = 0.3257350027561187744140625f * n.x;\n    float _8592 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8599 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8608 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8615 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8628 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8635 = 8 + int(_8480.w);\n    float _8662;\n    float _8675;\n    float _8689;\n    for (int k = 0; k < _8635; k++)\n    {\n        float _8648 = float(k & 1);\n        float _8652 = float((k >> 1) & 1);\n        float _8656 = float((k >> 2) & 1);\n        if (_8648 > 0.5f)\n        {\n            _8662 = _8555.x;\n        }\n        else\n        {\n            _8662 = 1.0f - _8555.x;\n        }\n        if (_8652 > 0.5f)\n        {\n            _8675 = _8555.y;\n        }\n        else\n        {\n            _8675 = 1.0f - _8555.y;\n        }\n        if (_8656 > 0.5f)\n        {\n            _8689 = _8555.z;\n        }\n        else\n        {\n            _8689 = 1.0f - _8555.z;\n        }\n        float _8699 = (_8662 * _8675) * _8689;\n        if (!(_8699 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8712 = min(_8551 + float3(_8648, _8652, _8656), _8542);\n        int _8732 = int(((_8475.x + _8712.x) + (_8470.x * (_8712.y + (_8470.y * _8712.z)))) + 0.5f);\n        float2 _8746 = float2(float(_8732 % _8572) * 10.0f, 1024.0f + (float(_8732 / _8572) * 11.0f));\n        float2 param_4 = _8746 + float2(9.5f, 10.5f);\n        float4 _8754 = fa_gi_fetch(param_4);\n        bool _8757 = _8754.y < 0.5f;\n        bool _8766;\n        if (!_8757)\n        {\n            _8766 = _8754.x > _8480.y;\n        }\n        else\n        {\n            _8766 = _8757;\n        }\n        if (_8766)\n        {\n            continue;\n        }\n        float3 _8778 = _8567 - (_8505 + (_8712 * _8498));\n        float _8781 = length(_8778);\n        float3 _8787 = _8778 / max(_8781, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8797 = max(9.9999997473787516355514526367188e-05f, (dot(-_8787, n) + 1.0f) * 0.5f);\n        float w = _8699 * (_8797 * _8797);\n        float3 param_5 = _8787;\n        float2 param_6 = (_8746 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8817 = fa_gi_fetch(param_6);\n        float _8824 = _8781 / max(_8475.z, 9.9999997473787516355514526367188e-05f);\n        float _8827 = _8817.x;\n        if (_8824 > _8827)\n        {\n            float _8840 = max(_8817.y - (_8827 * _8827), 0.0f);\n            float _8845 = _8824 - _8827;\n            float _8854 = _8840 / max(_8840 + (_8845 * _8845), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8854 * _8854) * _8854);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8746 + float2(0.5f, 10.5f);\n        float2 param_8 = _8746 + float2(1.5f, 10.5f);\n        float2 param_9 = _8746 + float2(2.5f, 10.5f);\n        float2 param_10 = _8746 + float2(3.5f, 10.5f);\n        float2 param_11 = _8746 + float2(4.5f, 10.5f);\n        float2 param_12 = _8746 + float2(5.5f, 10.5f);\n        float2 param_13 = _8746 + float2(6.5f, 10.5f);\n        float2 param_14 = _8746 + float2(7.5f, 10.5f);\n        float2 param_15 = _8746 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8577)) + (fa_gi_fetch(param_9).xyz * _8581)) + (fa_gi_fetch(param_10).xyz * _8585)) + (fa_gi_fetch(param_11).xyz * _8592)) + (fa_gi_fetch(param_12).xyz * _8599)) + (fa_gi_fetch(param_13).xyz * _8608)) + (fa_gi_fetch(param_14).xyz * _8615)) + (fa_gi_fetch(param_15).xyz * _8628)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8527 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8981;\n    if (_724_fa_gi.z > 0.5f)\n    {\n        _8981 = _8480.x;\n    }\n    else\n    {\n        _8981 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8475.w * _8981);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _9001 = _724_fa_stereo_px.x > 0.0f;\n    bool _9009;\n    if (_9001)\n    {\n        _9009 = gl_FragCoord.x >= _724_fa_stereo_px.x;\n    }\n    else\n    {\n        _9009 = _9001;\n    }\n    float4 _9010;\n    if (_9009)\n    {\n        _9010 = _724_fa_camera_pos_r;\n    }\n    else\n    {\n        _9010 = _724_fa_camera_pos;\n    }\n    float3 _9022 = normalize(_9010.xyz - fa_world_pos);\n    int _9027 = int(_724_fa_gi.x + 0.5f);\n    int _9032 = int(_724_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9032) && (k < 8); k++)\n    {\n        int param = _9027 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9022;\n        float3 _9057 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9062 = param_3 * left;\n        acc += (_9057 * _9062);\n        left -= _9062;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10340 = 1.0f - fa_pv_cover;\n    float left = _10340;\n    if ((_724_fa_gi.y > 0.5f) && (_10340 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10355 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10355;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_724_fa_gi_px.x > 0.5f)\n    {\n        float4 _10396 = float4(fa_world_pos, 1.0f);\n        float2 _10415 = float2(dot(_724_fa_ct_vpx, _10396), dot(_724_fa_ct_vpy, _10396)) / max(dot(_724_fa_ct_vpw, _10396), 9.9999997473787516355514526367188e-05f).xx;\n        float _10424;\n        if (_724_fa_ct_a.y > 0.5f)\n        {\n            _10424 = (_10415.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10424 = 0.5f - (_10415.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10415.x * 0.5f) + 0.5f, _10424) * _724_fa_ct_a.zw), int2(0, 0), int2(_724_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_724_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _724_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_724_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    return ambientColor;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_724_fa_cl_info.x) + int(_724_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_724_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6078;\n    if (fa_lm.z > 0.5f)\n    {\n        _6078 = 0.0f;\n    }\n    else\n    {\n        _6078 = (1.0f - clamp(_724_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6094 = _724_fa_gi_px.y > 0.5f;\n    if ((_6078 >= 1.0f) && (!_6094))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6109 = fa_light_texel(param_1);\n    bool _6124;\n    if (_6094)\n    {\n        _6124 = (int(_6109.y + 0.5f) & (int(_724_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6124 = _6094;\n    }\n    if (_6124)\n    {\n        return 0.0f;\n    }\n    bool _6129 = _6078 < 1.0f;\n    bool _6135;\n    if (_6129)\n    {\n        _6135 = _6109.w > 0.5f;\n    }\n    else\n    {\n        _6135 = _6129;\n    }\n    return _6135 ? _6078 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _772_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _772_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _891 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _904 = (c - (ru * hx)) - p;\n        float3 _910 = ru * (2.0f * hx);\n        float _916 = max(dot(_910, _910), 9.9999999392252902907785028219223e-09f);\n        float _920 = dot(_904, _910);\n        float t = clamp((-_920) / _916, 0.0f, 1.0f);\n        if (_891)\n        {\n            float _935 = dot(r, _910);\n            float _941 = _916 - (_935 * _935);\n            if (abs(_941) > (9.9999997473787516355514526367188e-06f * _916))\n            {\n                t = clamp(((dot(r, _904) * _935) - _920) / _941, 0.0f, 1.0f);\n            }\n        }\n        return (p + _904) + (_910 * t);\n    }\n    float3 q = p;\n    float _973 = dot(r, axis);\n    bool _981;\n    if (_891)\n    {\n        _981 = abs(_973) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _981 = _891;\n    }\n    if (_981)\n    {\n        float _991 = dot(c - p, axis) / _973;\n        if (_991 > 0.0f)\n        {\n            q = p + (r * _991);\n        }\n    }\n    float3 _1004 = q - c;\n    float2 xy = float2(dot(_1004, ru), dot(_1004, uu));\n    if (shape > 0.5f)\n    {\n        float _1019 = length(xy);\n        if (_1019 > hx)\n        {\n            xy *= (hx / _1019);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _597 = abs(d);\n    float _599 = _597.x;\n    float _601 = _597.y;\n    bool _602 = _599 >= _601;\n    bool _610;\n    if (_602)\n    {\n        _610 = _599 >= _597.z;\n    }\n    else\n    {\n        _610 = _602;\n    }\n    int _611;\n    if (_610)\n    {\n        _611 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _624;\n        if (_601 >= _597.z)\n        {\n            _624 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _624 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _611 = _624;\n    }\n    return _611;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _810 = dot(d, right);\n    float _814 = dot(d, up);\n    float _825;\n    if (((_810 * _810) + (_814 * _814)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _825 = atan2(_814, _810) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _825 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_825 - floor(_825)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1057 = fa_light_base(param);\n    bool _1061 = _724_fa_ambient.w > 4.5f;\n    int param_1 = _1057;\n    float4 _1065 = fa_light_texel(param_1);\n    int param_2 = _1057 + 1;\n    float4 _1070 = fa_light_texel(param_2);\n    float _1073 = _1070.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1083 = _1061 && (_1073 > 2.5f);\n    fa_light_is_area = _1083;\n    bool _1085 = _1073 < 0.5f;\n    float3 l;\n    if (_1085)\n    {\n        l = normalize(_1065.xyz);\n        if (_1061)\n        {\n            int param_3 = _1057 + 6;\n            float4 _1099 = fa_light_texel(param_3);\n            if (_1099.z > 0.5f)\n            {\n                int param_4 = _1057 + 4;\n                float4 _1109 = fa_light_texel(param_4);\n                int param_5 = _1057 + 5;\n                float4 _1114 = fa_light_texel(param_5);\n                float2 param_6 = _1099.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1109.xyz) * _1109.w, (-dot(world_pos, _1114.xyz)) * _1114.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1144 = _1065.xyz;\n        float3 _1146 = _1144 - world_pos;\n        float3 to_light = _1146;\n        float _1149 = length(_1146);\n        float reach = _1149;\n        bool front = true;\n        if (_1083)\n        {\n            int param_8 = _1057 + 7;\n            reach = max(_1149 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1057 + 4;\n            float4 _1173 = fa_light_texel(param_9);\n            int param_10 = _1057 + 5;\n            float4 _1178 = fa_light_texel(param_10);\n            int param_11 = _1057 + 6;\n            float4 _1183 = fa_light_texel(param_11);\n            float _1184 = _1183.w;\n            int param_12 = _1057 + 2;\n            float3 _1191 = normalize(fa_light_texel(param_12).xyz);\n            bool _1193 = _1184 > 1.5f;\n            bool _1201;\n            if (!_1193)\n            {\n                _1201 = dot(_1191, to_light) < 0.0f;\n            }\n            else\n            {\n                _1201 = _1193;\n            }\n            front = _1201;\n            float3 r = 0.0f.xxx;\n            bool _1207 = _724_fa_stereo_px.x > 0.0f;\n            bool _1218;\n            if (_1207)\n            {\n                _1218 = gl_FragCoord.x >= _724_fa_stereo_px.x;\n            }\n            else\n            {\n                _1218 = _1207;\n            }\n            float4 _1219;\n            if (_1218)\n            {\n                _1219 = _724_fa_camera_pos_r;\n            }\n            else\n            {\n                _1219 = _724_fa_camera_pos;\n            }\n            float3 _1232 = _1219.xyz - world_pos;\n            bool _1236 = dot(n, n) > 0.5f;\n            bool _1244;\n            if (_1236)\n            {\n                _1244 = dot(_1232, _1232) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1244 = _1236;\n            }\n            if (_1244)\n            {\n                r = reflect(-normalize(_1232), normalize(n));\n            }\n            float3 param_13 = _1144;\n            float3 param_14 = _1191;\n            float3 param_15 = _1173.xyz;\n            float3 param_16 = _1178.xyz;\n            float param_17 = _1173.w;\n            float param_18 = _1178.w;\n            float param_19 = _1184;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1280 = length(to_light);\n        dist = _1280;\n        l = to_light / max(_1280, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1294 = reach / max(_1065.w, 0.001000000047497451305389404296875f);\n        float _1300 = clamp(1.0f - (_1294 * _1294), 0.0f, 1.0f);\n        float _1302;\n        if (front)\n        {\n            _1302 = _1300 * _1300;\n        }\n        else\n        {\n            _1302 = 0.0f;\n        }\n        atten = _1302;\n        bool _1313 = _1073 < 2.5f;\n        if ((_1073 > 1.5f) && _1313)\n        {\n            int param_22 = _1057 + 2;\n            float4 _1321 = fa_light_texel(param_22);\n            float _1331 = _1321.w;\n            int param_23 = _1057 + 3;\n            float4 _1336 = fa_light_texel(param_23);\n            float _1337 = _1336.x;\n            float cos_inner = _1337;\n            if (_1337 > 1.5f)\n            {\n                cos_inner = lerp(_1331, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1331, cos_inner, dot(-l, normalize(_1321.xyz)));\n        }\n        if (_1061 && (_1073 < 1.5f))\n        {\n            int param_24 = _1057 + 6;\n            float4 _1361 = fa_light_texel(param_24);\n            if (_1361.z > 0.5f)\n            {\n                float3 _1369 = -to_light;\n                int param_25 = _1057 + 4;\n                int param_26 = _1057 + 5;\n                float3 _1383 = fa_light_texel(param_25).xyz;\n                float3 _1387 = fa_light_texel(param_26).xyz;\n                float3 _1396 = float3(dot(_1369, _1383), dot(_1369, _1387), dot(_1369, cross(_1383, _1387)));\n                float3 param_27 = _1396;\n                int _1400 = fa_cube_face(param_27);\n                int param_28 = _1400;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1427 = float2(dot(_1396, cross(param_29, param_30)), dot(_1396, param_30)) / max(dot(_1396, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1431 = _1400 / 3;\n                float2 param_31 = _1361.xy + (float2(float(_1400 - (_1431 * 3)), float(_1431)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1427.x), 0.5f - (0.5f * _1427.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1057 + 7;\n            float4 _1461 = fa_light_texel(param_33);\n            if (_1461.z > 0.5f)\n            {\n                int param_34 = _1057 + 2;\n                int param_35 = _1057 + 4;\n                int param_36 = _1057 + 5;\n                float2 param_37 = _1461.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1061 && _1313)\n            {\n                int param_42 = _1057 + 6;\n                float4 _1508 = fa_light_texel(param_42);\n                int param_43 = _1057 + 7;\n                float4 _1513 = fa_light_texel(param_43);\n                bool _1516 = _1508.z > 0.5f;\n                bool _1523;\n                if (!_1516)\n                {\n                    _1523 = _1513.z > 0.5f;\n                }\n                else\n                {\n                    _1523 = _1516;\n                }\n                if (_1523)\n                {\n                    int param_44 = _1057 + 2;\n                    float4 _1530 = fa_light_texel(param_44);\n                    float3 _1534 = normalize(_1530.xyz);\n                    int param_45 = _1057 + 4;\n                    float4 _1539 = fa_light_texel(param_45);\n                    int param_46 = _1057 + 5;\n                    float4 _1544 = fa_light_texel(param_46);\n                    if (_1516)\n                    {\n                        float3 _1552 = -to_light;\n                        float _1559 = _1530.w;\n                        float _1575 = 0.5f / max(dot(_1552, _1534) * (sqrt(max(1.0f - (_1559 * _1559), 0.0f)) / max(_1559, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1508.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1552, _1539.xyz) * _1575), 0.5f - (dot(_1552, _1544.xyz) * _1575));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1513.z > 0.5f)\n                    {\n                        float2 param_49 = _1513.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1534;\n                        float3 param_52 = _1539.xyz;\n                        float3 param_53 = _1544.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12088 = _1070.xyz * atten;\n    if (_1061)\n    {\n        _12088 *= fa_light_tint;\n    }\n    int _1643;\n    if (_1085)\n    {\n        _1643 = 0;\n    }\n    else\n    {\n        _1643 = ((_1073 > 1.5f) && (_1073 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12099 = { l, _12088, atten, 1.0f, dist, _1643 };\n    return _12099;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2387;\n    if (i == 0)\n    {\n        _2387 = _2399_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2405;\n        if (i == 1)\n        {\n            _2405 = _2399_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2413;\n            if (i == 2)\n            {\n                _2413 = _2399_fa_shadow_split.z;\n            }\n            else\n            {\n                _2413 = _2399_fa_shadow_split.w;\n            }\n            _2405 = _2413;\n        }\n        _2387 = _2405;\n    }\n    return _2387;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2399_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2856 = fa_vsm_texel(param);\n    int _2859 = entry & 3;\n    float _2862;\n    if (_2859 == 0)\n    {\n        _2862 = _2856.x;\n    }\n    else\n    {\n        float _2870;\n        if (_2859 == 1)\n        {\n            _2870 = _2856.y;\n        }\n        else\n        {\n            float _2878;\n            if (_2859 == 2)\n            {\n                _2878 = _2856.z;\n            }\n            else\n            {\n                _2878 = _2856.w;\n            }\n            _2870 = _2878;\n        }\n        _2862 = _2870;\n    }\n    return _2862;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2905 = 0.125f * exp2(float(level));\n    float _2911 = exp2(float(got - level));\n    float _2934 = _2905 * _2911;\n    return float4(_2399_fa_vsm_win[got].xy + (floor((page + floor(((_2399_fa_vsm_win[level].xy - _2399_fa_vsm_win[got].xy) / _2905.xx) + 0.5f.xx)) / _2911.xx) * _2934), _2934, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2953 = 0.125f * exp2(float(level));\n    float2 _2962 = floor((at - _2399_fa_vsm_win[level].xy) / _2953.xx);\n    float _2964 = _2962.x;\n    bool _2965 = _2964 < 0.0f;\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2962.y < 0.0f;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2964 >= 64.0f;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    bool _2986;\n    if (!_2979)\n    {\n        _2986 = _2962.y >= 64.0f;\n    }\n    else\n    {\n        _2986 = _2979;\n    }\n    if (_2986)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3002 = (int2(_2399_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2962)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3002.y * 64) + _3002.x;\n    float _3014 = fa_vsm_entry(param, param_1);\n    if (_3014 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3026 = (int(_3014 + 0.5f) >> 14) & 15;\n    if (_3026 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3026;\n        float2 param_4 = _2962;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3014);\n    }\n    return float4(_2399_fa_vsm_win[level].xy + (_2962 * _2953), _2953, _3014);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3063 = int(found.w + 0.5f);\n    int _3071 = (_3063 & 16383) - 1;\n    int _3077 = int(_2399_fa_vsm_az.w + 0.5f);\n    float _3081 = found.z * 0.0078125f;\n    float _3086;\n    if (_2399_fa_shadow_bias.y > 0.0f)\n    {\n        _3086 = _2399_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3086 = found.z * 0.01171875f;\n    }\n    float _3099 = _3086 * b.z;\n    int _3125 = _3071 / _3077;\n    float2 _3136 = float2(float(_3071 - (_3125 * _3077)), float(_3125)) * 136.0f;\n    uv = ((_3136 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3099)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2399_fa_vsm_atlas.xy;\n    rect = float4((_3136 + 0.5f.xx) / _2399_fa_vsm_atlas.xy, (_3136 + 135.5f.xx) / _2399_fa_vsm_atlas.xy);\n    float _3170 = max(_2399_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3175;\n    if (_2399_fa_shadow_bias.x > 0.0f)\n    {\n        _3175 = _2399_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3175 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3099)) - _2399_fa_vsm_ax.w) * _2399_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3175 * (1.0f + (0.5f * b.w))) / _3170), _3081, _3170, ((_3081 * min(b.w, 3.0f)) * 0.5f) / _3170);\n    fa_vsm_fresh = float(_3063 >> 18);\n    return (_3063 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2703 = max(_2399_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2708 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2714 = sqrt(1.0f - (_2708 * _2708));\n    float _2722 = min(_2714 / max(_2708, 0.20000000298023223876953125f), 4.0f);\n    float _2727;\n    if (_2399_fa_shadow_bias.y > 0.0f)\n    {\n        _2727 = _2399_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2727 = 1.5f * _2399_fa_shadow_info[ci].x;\n    }\n    float4 _2752 = mul(float4(world + (n * (_2727 * _2714)), 1.0f), _2399_fa_shadow_mat[ci]);\n    rect = _2399_fa_shadow_rect[ci];\n    uv = _2752.xy;\n    z = 0.0f.xxxx;\n    float _2760 = _2752.x;\n    bool _2763 = _2760 < rect.x;\n    bool _2772;\n    if (!_2763)\n    {\n        _2772 = _2760 > rect.z;\n    }\n    else\n    {\n        _2772 = _2763;\n    }\n    bool _2781;\n    if (!_2772)\n    {\n        _2781 = _2752.y < rect.y;\n    }\n    else\n    {\n        _2781 = _2772;\n    }\n    bool _2790;\n    if (!_2781)\n    {\n        _2790 = _2752.y > rect.w;\n    }\n    else\n    {\n        _2790 = _2781;\n    }\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = _2752.z > 1.0f;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return false;\n    }\n    float _2806;\n    if (_2399_fa_shadow_bias.x > 0.0f)\n    {\n        _2806 = _2399_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2806 = 1.5f * _2399_fa_shadow_info[ci].x;\n    }\n    z = float4(_2752.z - ((_2806 * (1.0f + (0.5f * _2722))) / _2703), _2399_fa_shadow_info[ci].x, _2703, ((_2399_fa_shadow_info[ci].x * min(_2722, 3.0f)) * 0.5f) / _2703);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2446 = fa_shadow_depth(param, param_1);\n    float _2450;\n    if (conv.x < 0.5f)\n    {\n        _2450 = _2446;\n    }\n    else\n    {\n        _2450 = (conv.y * conv.z) / (conv.z - (_2446 * (conv.z - conv.y)));\n    }\n    return _2450;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2348;\n    if (gl_FragCoord.x >= _724_fa_stereo_px.x)\n    {\n        _2348 = _724_fa_stereo_px.x;\n    }\n    else\n    {\n        _2348 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2348, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2496 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2502 = float2(cos(_2496), sin(_2496));\n    float2 dir = _2502;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2511;\n        if (k < 0.0f)\n        {\n            _2511 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2511 = k;\n        }\n        float _2534 = clamp((_2511 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2552 = sqrt((float(i) + 0.5f) * 0.0625f) * _2534;\n            float2 param_3 = uv + (dir * (_2399_fa_shadow_bias.zw * _2552));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2566 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2566 < (zr - (_2552 * plane)))\n            {\n                sum += _2566;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2594 = sum / cnt;\n        float _2604;\n        if (k < 0.0f)\n        {\n            _2604 = (-k) / max(_2594, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2604 = k;\n        }\n        fa_shadow_want = ((max(zr - _2594, 0.0f) * unit) * _2604) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2502;\n    }\n    float lit = 0.0f;\n    int _2638 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2638; i_1++)\n    {\n        float _2657 = sqrt((float(i_1) + 0.5f) / float(_2638)) * radius;\n        float2 param_7 = uv + (dir * (_2399_fa_shadow_bias.zw * _2657));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2657 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2638);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_724_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4159 = int(_2399_fa_shadow_cfg.x + 0.5f);\n    if (_4159 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4168 = _2399_fa_shadow_lcfg.y > 0.5f;\n    float _4178 = dot(world - _2399_fa_shadow_eye.xyz, _2399_fa_shadow_fwd.xyz);\n    float _4181;\n    if (_4168)\n    {\n        _4181 = _2399_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4159 - 1;\n        _4181 = fa_shadow_split_at(param);\n    }\n    if (_4178 > _4181)\n    {\n        return 1.0f;\n    }\n    int _4203 = int(_2399_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4168)\n    {\n        int _4220 = int(_2399_fa_vsm_sel.w + 0.5f);\n        float _4235 = log2(max(((_2399_fa_vsm_sel.x * _4178) + _2399_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2399_fa_vsm_sel.z;\n        int _4240 = clamp(int(floor(_4235)), 0, _4220);\n        own = _4240;\n        if (((_2399_fa_shadow_cfg.y > 0.0f) && (_4235 > 0.0f)) && (_4240 < _4220))\n        {\n            t = clamp((frac(_4235) - (1.0f - _2399_fa_shadow_cfg.y)) / _2399_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4265 = (_4203 == 2) && (own < _4220);\n        wide = _4265;\n        int _4267;\n        if (_4265)\n        {\n            _4267 = min((own + 2), _4220);\n        }\n        else\n        {\n            _4267 = own;\n        }\n        m = _4267;\n        end = _4220 + 1;\n        tries = _4220 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4283 = _4159 > 1;\n        bool _4290;\n        if (_4283)\n        {\n            _4290 = _4178 > _2399_fa_shadow_split.x;\n        }\n        else\n        {\n            _4290 = _4283;\n        }\n        if (_4290)\n        {\n            m = 1;\n        }\n        bool _4294 = _4159 > 2;\n        bool _4301;\n        if (_4294)\n        {\n            _4301 = _4178 > _2399_fa_shadow_split.y;\n        }\n        else\n        {\n            _4301 = _4294;\n        }\n        if (_4301)\n        {\n            m = 2;\n        }\n        bool _4305 = _4159 > 3;\n        bool _4312;\n        if (_4305)\n        {\n            _4312 = _4178 > _2399_fa_shadow_split.z;\n        }\n        else\n        {\n            _4312 = _4305;\n        }\n        if (_4312)\n        {\n            m = 3;\n        }\n        int _4316 = min(_4159, 4);\n        end = _4316;\n        tries = _4316;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4168)\n    {\n        pa = float4(dot(world, _2399_fa_vsm_ax.xyz), dot(world, _2399_fa_vsm_ay.xyz), dot(n, _2399_fa_vsm_ax.xyz), dot(n, _2399_fa_vsm_ay.xyz));\n        float _4352 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4358 = sqrt(1.0f - (_4352 * _4352));\n        pb = float4(dot(world, _2399_fa_vsm_az.xyz), dot(n, _2399_fa_vsm_az.xyz), _4358, min(_4358 / max(_4352, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4451;\n    int _4522;\n    float _4550;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4168)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4405 = fa_vsm_page_at(param_1, param_2);\n            float _4407 = _4405.w;\n            bool _4408 = _4407 >= 0.0f;\n            has = _4408;\n            none = (_4407 > (-1.5f)) && (!_4408);\n            if (_4408)\n            {\n                float4 param_3 = _4405;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4428 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4428;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4444 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4444;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4451 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4451 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4203;\n            float param_25 = _2399_fa_shadow_cfg.w;\n            float param_26 = _4451;\n            float _4493 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4493;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4522 = end;\n            }\n            else\n            {\n                _4522 = m + 1;\n            }\n            m = _4522;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4168)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2399_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4550 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4550 = _2399_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4569 = _2399_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4550, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4178 - (fa_shadow_split_at(param_29) - _4569)) / _4569, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4168)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4168)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4618 = max(_2399_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2399_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4178 - (_2399_fa_shadow_split.x - _4618)) / _4618, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4639;\n        if ((found + 1) < _4159)\n        {\n            _4639 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4639 = 1.0f;\n        }\n        s = lerp(s, _4639, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4829 = _724_fa_ct_b.y > 0.5f;\n    bool _4835;\n    if (_4829)\n    {\n        _4835 = _724_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4835 = _4829;\n    }\n    if (_4835)\n    {\n        float _4849 = dot(_724_fa_ct_fwd.xyz, fa_world_pos) + _724_fa_ct_fwd.w;\n        float4 _4857 = float4(fa_world_pos, 1.0f);\n        float _4863 = dot(_724_fa_ct_vpw, _4857);\n        if (_4863 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4882 = float2(dot(_724_fa_ct_vpx, _4857), dot(_724_fa_ct_vpy, _4857)) / _4863.xx;\n            float _4887 = (_4882.x * 0.5f) + 0.5f;\n            float _4891;\n            if (_724_fa_ct_a.y > 0.5f)\n            {\n                _4891 = (_4882.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4891 = 0.5f - (_4882.y * 0.5f);\n            }\n            bool _4907 = _4887 >= 0.0f;\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4887 < 1.0f;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            bool _4919;\n            if (_4913)\n            {\n                _4919 = _4891 >= 0.0f;\n            }\n            else\n            {\n                _4919 = _4913;\n            }\n            bool _4925;\n            if (_4919)\n            {\n                _4925 = _4891 < 1.0f;\n            }\n            else\n            {\n                _4925 = _4919;\n            }\n            if (_4925)\n            {\n                int2 _4941 = clamp(int2(float2(_4887, _4891) * _724_fa_ct_a.zw), int2(0, 0), int2(_724_fa_ct_a.zw) - int2(1, 1));\n                float4 _4949 = fa_screen_tex.Load(int3(_4941, 0));\n                bool _4952 = _4949.w > 0.5f;\n                bool _4968;\n                if (_4952)\n                {\n                    _4968 = abs(_4849 - _4949.x) <= (((0.00200000009499490261077880859375f * _4849) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4968 = _4952;\n                }\n                if (_4968)\n                {\n                    rt_hit = true;\n                    rt_vis = _4949.y;\n                    if (_724_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4988 = fa_screen_tex.Load(int3(_4941 + int2(int(_724_fa_ct_a.z), 0), 0));\n                        float _4989 = _4988.x;\n                        if (_4989 < 16777214.0f)\n                        {\n                            float param = _4989;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5002 = _724_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5002)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5015 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5015;\n    }\n    if (rt_hit)\n    {\n        float _5020;\n        if (_5002)\n        {\n            _5020 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5020 = rt_vis;\n        }\n        return _5020;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5038 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5045 = fa_screen_tex.Load(int3(_5038, 0));\n    bool _5048 = _5045.w > 0.5f;\n    bool _5058;\n    if (_5048)\n    {\n        _5058 = abs(d - _5045.x) <= tol;\n    }\n    else\n    {\n        _5058 = _5048;\n    }\n    if (_5058)\n    {\n        best = min(best, mod(floor(_5045.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5038;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3234 = int(face.y + 0.5f);\n    int _3245 = 32 >> _3234;\n    int _3248 = 32 >> ((want < _3234) ? _3234 : want);\n    int n = _3248;\n    float2 _3260 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3272 = int2(clamp(floor(_3260 * float(_3248)), 0.0f.xx, float(_3248 - 1).xx));\n    int2 page = _3272;\n    int _3290 = (((((_3245 * _3245) - (_3248 * _3248)) * 4) / 3) + (_3272.y * _3248)) + _3272.x;\n    int param = int(face.x + 0.5f) + (_3290 >> 2);\n    float4 _3300 = fa_light_texel(param);\n    int _3303 = _3290 & 3;\n    float _3307;\n    if (_3303 == 0)\n    {\n        _3307 = _3300.x;\n    }\n    else\n    {\n        float _3315;\n        if (_3303 == 1)\n        {\n            _3315 = _3300.y;\n        }\n        else\n        {\n            float _3323;\n            if (_3303 == 2)\n            {\n                _3323 = _3300.z;\n            }\n            else\n            {\n                _3323 = _3300.w;\n            }\n            _3315 = _3323;\n        }\n        _3307 = _3315;\n    }\n    if (_3307 < 0.5f)\n    {\n        return -1;\n    }\n    int _3342 = int(_3307 + 0.5f);\n    int _3346 = (_3342 >> 14) & 15;\n    int _3348 = 32 >> _3346;\n    n = _3348;\n    float _3351 = float(_3348);\n    page = int2(clamp(floor(_3260 * _3351), 0.0f.xx, float(_3348 - 1).xx));\n    int _3363 = (_3342 & 16383) - 1;\n    int _3368 = int(_2399_fa_vsm_az.w + 0.5f);\n    float _3379 = ((2.0f * face.z) * q.z) / (_3351 * 128.0f);\n    float _3384;\n    if (biases.y > 0.0f)\n    {\n        _3384 = biases.y;\n    }\n    else\n    {\n        _3384 = 1.5f * _3379;\n    }\n    float3 _3398 = q + (dq * _3384);\n    float _3406 = _3398.z;\n    int _3426 = _3363 / _3368;\n    float2 _3436 = float2(float(_3363 - (_3426 * _3368)), float(_3426)) * 136.0f;\n    uv = ((_3436 + 4.0f.xx) + clamp(((((_3398.xy / ((2.0f * face.z) * max(_3406, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2399_fa_vsm_atlas.xy;\n    rect = float4((_3436 + 0.5f.xx) / _2399_fa_vsm_atlas.xy, (_3436 + 135.5f.xx) / _2399_fa_vsm_atlas.xy);\n    float _3466;\n    if (biases.x > 0.0f)\n    {\n        _3466 = biases.x;\n    }\n    else\n    {\n        _3466 = 1.5f * _3379;\n    }\n    z = float4(_3406 - (_3466 * (1.0f + (0.5f * biases.z))), _3379, (_3379 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3342 >> 18);\n    return _3346;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3500 = _724_fa_pbr.z < 0.5f;\n    bool _3507;\n    if (!_3500)\n    {\n        _3507 = _2399_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3507 = _3500;\n    }\n    if (_3507)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2399_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3520 = fa_light_texel(param);\n    float _3521 = _3520.x;\n    if (_3521 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3530 = int(_3521 + 0.5f);\n    int param_1 = _3530;\n    float4 _3534 = fa_light_texel(param_1);\n    int param_2 = _3530 + 1;\n    float4 _3539 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3542 = _3534.y;\n    if (_3542 > 0.0f)\n    {\n        float _3559 = 1.0f - smoothstep(0.75f * _3542, _3542, length(world - _2399_fa_shadow_eye.xyz));\n        fade = _3559;\n        if (_3559 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3567 = _3534.x;\n    bool _3568 = _3567 > 2.5f;\n    int face = 0;\n    bool _3572 = _3567 > 3.5f;\n    bool _3584;\n    if (!_3572)\n    {\n        bool _3577 = !_3568;\n        bool _3583;\n        if (_3577)\n        {\n            _3583 = _3567 > 1.5f;\n        }\n        else\n        {\n            _3583 = _3577;\n        }\n        _3584 = _3583;\n    }\n    else\n    {\n        _3584 = _3572;\n    }\n    if (_3584)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3598 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3604 = sqrt(1.0f - (_3598 * _3598));\n    int _3609 = int(_3534.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3568)\n    {\n        int param_4 = _3530 + 2;\n        float4 _3628 = fa_light_texel(param_4);\n        int param_5 = (_3530 + 3) + face;\n        float4 _3635 = fa_light_texel(param_5);\n        if (_3635.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3646 = world - lpos;\n        float3 axis;\n        if (_3572)\n        {\n            int param_6 = face;\n            float3 param_7 = _3646;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3604;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3530 + 4;\n            float3 _3676 = fa_light_texel(param_12).xyz;\n            int param_13 = _3530 + 5;\n            float3 _3682 = fa_light_texel(param_13).xyz;\n            int param_14 = _3530 + 6;\n            float3 _3688 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3646, _3676), dot(_3646, _3682), dot(_3646, _3688));\n            float3 _3708 = float3(dot(n, _3676), dot(n, _3682), dot(n, _3688));\n            axis = _3708;\n            dq = _3708 * _3604;\n        }\n        planes = _3628.xy;\n        bool _3718 = q.z < _3628.x;\n        bool _3727;\n        if (!_3718)\n        {\n            _3727 = q.z > planes.y;\n        }\n        else\n        {\n            _3727 = _3718;\n        }\n        bool _3740;\n        if (!_3727)\n        {\n            _3740 = abs(q.x) > (_3628.w * q.z);\n        }\n        else\n        {\n            _3740 = _3727;\n        }\n        bool _3753;\n        if (!_3740)\n        {\n            _3753 = abs(q.y) > (_3628.w * q.z);\n        }\n        else\n        {\n            _3753 = _3740;\n        }\n        if (_3753)\n        {\n            return 1.0f;\n        }\n        float _3760 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3539.xy, min(sqrt(1.0f - (_3760 * _3760)) / max(abs(dot(n, _3646)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3635.xy, _3628.w, 0.0f);\n        int _3833 = clamp(int(floor(log2(max(max((_2399_fa_vsm_sel.x * dot(world - _2399_fa_shadow_eye.xyz, _2399_fa_shadow_fwd.xyz)) + _2399_fa_vsm_sel.y, 0.0f) / max(_3628.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3539.z)), int(_3635.z + 0.5f), 5);\n        own = _3833;\n        bool _3838 = (_3609 == 2) && (_3833 < 5);\n        wide = _3838;\n        tries = _3838 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3847 = (_3530 + 2) + (face * 6);\n        int param_15 = _3847;\n        int param_16 = _3847 + 1;\n        int param_17 = _3847 + 3;\n        float4 _3861 = fa_light_texel(param_17);\n        int param_18 = _3847 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3847 + 5;\n        float4 _3870 = fa_light_texel(param_19);\n        float _3882 = _3870.x * max(dot(_3861, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3899 = clamp(dot(n, _3861.xyz), -1.0f, 1.0f);\n        float _3918 = min(sqrt(1.0f - (_3899 * _3899)) / max(abs(dot(n, world - lpos)) / max(dot(_3861, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3921 = _3539.y;\n        float _3923;\n        if (_3921 > 0.0f)\n        {\n            _3923 = _3921;\n        }\n        else\n        {\n            _3923 = 1.5f * _3882;\n        }\n        float4 _3943 = float4(world + (n * (_3923 * _3604)), 1.0f);\n        float _3947 = dot(_3861, _3943);\n        if (_3947 < _3870.y)\n        {\n            return 1.0f;\n        }\n        float2 _3964 = float2(dot(fa_light_texel(param_15), _3943), dot(fa_light_texel(param_16), _3943)) / _3947.xx;\n        uv = _3964;\n        bool _3969 = _3964.x < rect.x;\n        bool _3978;\n        if (!_3969)\n        {\n            _3978 = uv.x > rect.z;\n        }\n        else\n        {\n            _3978 = _3969;\n        }\n        bool _3987;\n        if (!_3978)\n        {\n            _3987 = uv.y < rect.y;\n        }\n        else\n        {\n            _3987 = _3978;\n        }\n        bool _3996;\n        if (!_3987)\n        {\n            _3996 = uv.y > rect.w;\n        }\n        else\n        {\n            _3996 = _3987;\n        }\n        if (_3996)\n        {\n            return 1.0f;\n        }\n        float _4002 = _3539.x;\n        float _4004;\n        if (_4002 > 0.0f)\n        {\n            _4004 = _4002;\n        }\n        else\n        {\n            _4004 = 1.5f * _3882;\n        }\n        z = float4(_3947 - (_4004 * (1.0f + (0.5f * _3918))), _3882, (_3882 * min(_3918, 3.0f)) * 0.5f, 0.0f);\n        planes = _3870.yz;\n    }\n    float s = -1.0f;\n    int _4044;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4076;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3568)\n        {\n            if (wide)\n            {\n                _4044 = min((own + 2), 5);\n            }\n            else\n            {\n                _4044 = own;\n            }\n            int param_20 = _4044;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4065 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4065;\n            if (_4065 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4076 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4076 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3609;\n        float param_37 = _3534.w;\n        float param_38 = _4076;\n        float _4119 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4119 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4119;\n        if (_3568)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4139;\n    if (s < 0.0f)\n    {\n        _4139 = 1.0f;\n    }\n    else\n    {\n        _4139 = lerp(1.0f, s, fade);\n    }\n    return _4139;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5078 = _724_fa_ct_b.w > 0.5f;\n    bool _5084;\n    if (_5078)\n    {\n        _5084 = _724_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5084 = _5078;\n    }\n    bool _5090;\n    if (_5084)\n    {\n        _5090 = _2399_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5090 = _5084;\n    }\n    if (_5090)\n    {\n        int param = (int(_2399_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5102 = fa_light_texel(param);\n        float _5103 = _5102.z;\n        if (_5103 > 0.5f)\n        {\n            traced = true;\n            float _5116 = dot(_724_fa_ct_fwd.xyz, world) + _724_fa_ct_fwd.w;\n            float _5121 = fa_rt_slope;\n            float _5122 = ((0.00200000009499490261077880859375f * _5116) + 0.00999999977648258209228515625f) + _5121;\n            float4 _5128 = float4(world, 1.0f);\n            float _5133 = dot(_724_fa_ct_vpw, _5128);\n            if (_5133 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5150 = float2(dot(_724_fa_ct_vpx, _5128), dot(_724_fa_ct_vpy, _5128)) / _5133.xx;\n                float _5155 = (_5150.x * 0.5f) + 0.5f;\n                float _5159;\n                if (_724_fa_ct_a.y > 0.5f)\n                {\n                    _5159 = (_5150.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5159 = 0.5f - (_5150.y * 0.5f);\n                }\n                bool _5175 = _5155 >= 0.0f;\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5155 < 1.0f;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                bool _5187;\n                if (_5181)\n                {\n                    _5187 = _5159 >= 0.0f;\n                }\n                else\n                {\n                    _5187 = _5181;\n                }\n                bool _5193;\n                if (_5187)\n                {\n                    _5193 = _5159 < 1.0f;\n                }\n                else\n                {\n                    _5193 = _5187;\n                }\n                if (_5193)\n                {\n                    int2 _5200 = int2(_724_fa_ct_a.zw);\n                    int2 _5211 = clamp(int2(float2(_5155, _5159) * _724_fa_ct_a.zw), int2(0, 0), _5200 - int2(1, 1));\n                    bool _5214 = _5103 < 1.5f;\n                    float _5215;\n                    if (_5214)\n                    {\n                        _5215 = 1.0f;\n                    }\n                    else\n                    {\n                        _5215 = (_5103 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5229 = fa_screen_tex.Load(int3(_5211, 0));\n                    bool _5232 = _5229.w > 0.5f;\n                    bool _5242;\n                    if (_5232)\n                    {\n                        _5242 = abs(_5116 - _5229.x) <= _5122;\n                    }\n                    else\n                    {\n                        _5242 = _5232;\n                    }\n                    if (_5242)\n                    {\n                        best = mod(floor(_5229.z / _5215), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5211;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5211 + int2(-1, -1);\n                        int2 param_2 = _5200;\n                        float param_3 = _5116;\n                        float param_4 = _5122;\n                        float param_5 = _5215;\n                        float param_6 = best;\n                        float _5267 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5267;\n                        int2 param_7 = _5211 + int2(0, -1);\n                        int2 param_8 = _5200;\n                        float param_9 = _5116;\n                        float param_10 = _5122;\n                        float param_11 = _5215;\n                        float param_12 = _5267;\n                        float _5282 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5282;\n                        int2 param_13 = _5211 + int2(1, -1);\n                        int2 param_14 = _5200;\n                        float param_15 = _5116;\n                        float param_16 = _5122;\n                        float param_17 = _5215;\n                        float param_18 = _5282;\n                        float _5297 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5297;\n                        int2 param_19 = _5211 + int2(-1, 0);\n                        int2 param_20 = _5200;\n                        float param_21 = _5116;\n                        float param_22 = _5122;\n                        float param_23 = _5215;\n                        float param_24 = _5297;\n                        float _5312 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5312;\n                        int2 param_25 = _5211 + int2(1, 0);\n                        int2 param_26 = _5200;\n                        float param_27 = _5116;\n                        float param_28 = _5122;\n                        float param_29 = _5215;\n                        float param_30 = _5312;\n                        float _5327 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5327;\n                        int2 param_31 = _5211 + int2(-1, 1);\n                        int2 param_32 = _5200;\n                        float param_33 = _5116;\n                        float param_34 = _5122;\n                        float param_35 = _5215;\n                        float param_36 = _5327;\n                        float _5342 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5342;\n                        int2 param_37 = _5211 + int2(0, 1);\n                        int2 param_38 = _5200;\n                        float param_39 = _5116;\n                        float param_40 = _5122;\n                        float param_41 = _5215;\n                        float param_42 = _5342;\n                        float _5357 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5357;\n                        int2 param_43 = _5211 + int2(1, 1);\n                        int2 param_44 = _5200;\n                        float param_45 = _5116;\n                        float param_46 = _5122;\n                        float param_47 = _5215;\n                        float param_48 = _5357;\n                        float _5372 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5372;\n                    }\n                    if ((_724_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5391 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5200.x, 0), 0));\n                        float _5395;\n                        if (_5214)\n                        {\n                            _5395 = _5391.y;\n                        }\n                        else\n                        {\n                            float _5403;\n                            if (_5103 < 2.5f)\n                            {\n                                _5403 = _5391.z;\n                            }\n                            else\n                            {\n                                _5403 = _5391.w;\n                            }\n                            _5395 = _5403;\n                        }\n                        if (_5395 < 16777214.0f)\n                        {\n                            float param_49 = _5395;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5422 = !traced;\n    bool _5429;\n    if (!_5422)\n    {\n        _5429 = _724_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5429 = _5422;\n    }\n    if (_5429)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5442 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5442;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5804 = _724_fa_ct_a.x < 0.5f;\n    bool _5811;\n    if (!_5804)\n    {\n        _5811 = _2399_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5811 = _5804;\n    }\n    if (_5811)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2399_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5824 = fa_light_texel(param);\n    float _5825 = _5824.y;\n    float len = _5825;\n    if (_5825 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5835 = _724_fa_stereo_px.x > 0.0f;\n    bool _5843;\n    if (_5835)\n    {\n        _5843 = gl_FragCoord.x >= _724_fa_stereo_px.x;\n    }\n    else\n    {\n        _5843 = _5835;\n    }\n    float4 _5844;\n    if (_5843)\n    {\n        _5844 = _724_fa_camera_pos_r;\n    }\n    else\n    {\n        _5844 = _724_fa_camera_pos;\n    }\n    float _5855 = length(world - _5844.xyz);\n    float _5864 = 1.0f - smoothstep(0.5f * _724_fa_ct_b.x, _724_fa_ct_b.x, _5855);\n    if (_5864 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5870 = len;\n    float _5873 = min(_5870, 0.89999997615814208984375f * dist);\n    len = _5873;\n    float _5879 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5855);\n    float _5884 = _5879 + (0.5f * _5873);\n    float3 _5890 = world + (gn * _5879);\n    float _5892 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5953;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5907 = (float(k) + _5892) * 0.083333335816860198974609375f;\n        float3 _5915 = _5890 + (l * (_5907 * len));\n        float4 _5921 = float4(_5915, 1.0f);\n        float _5926 = dot(_724_fa_ct_vpw, _5921);\n        if (_5926 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5944 = float2(dot(_724_fa_ct_vpx, _5921), dot(_724_fa_ct_vpy, _5921)) / _5926.xx;\n        float _5948 = _5944.x * 0.5f;\n        float _5949 = _5948 + 0.5f;\n        if (_724_fa_ct_a.y > 0.5f)\n        {\n            _5953 = (_5944.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5953 = 0.5f - (_5944.y * 0.5f);\n        }\n        bool _5969 = _5949 < 0.0f;\n        bool _5976;\n        if (!_5969)\n        {\n            _5976 = _5949 >= 1.0f;\n        }\n        else\n        {\n            _5976 = _5969;\n        }\n        bool _5983;\n        if (!_5976)\n        {\n            _5983 = _5953 < 0.0f;\n        }\n        else\n        {\n            _5983 = _5976;\n        }\n        bool _5990;\n        if (!_5983)\n        {\n            _5990 = _5953 >= 1.0f;\n        }\n        else\n        {\n            _5990 = _5983;\n        }\n        if (_5990)\n        {\n            break;\n        }\n        float4 _6014 = fa_screen_tex.Load(int3(clamp(int2(float2(_5949, _5953) * _724_fa_ct_a.zw), int2(0, 0), int2(_724_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6014.w < 0.5f)\n        {\n            continue;\n        }\n        float _6032 = (dot(_724_fa_ct_fwd.xyz, _5915) + _724_fa_ct_fwd.w) - _6014.x;\n        if ((_6032 > _5879) && (_6032 < _5884))\n        {\n            occ = max(occ, (1.0f - (_5907 * _5907)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5949, 0.5f - _5948), min(_5953, 1.0f - _5953))));\n        }\n    }\n    return 1.0f - (occ * _5864);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6202 = fa_baked_keep(param);\n    if (_6202 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12112 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12112;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6228 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12114 = _6228.color;\n    float _12115 = _6228.attenuation;\n    float _12116 = _6228.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6232 = shadow_always || fa_light_is_area;\n    bool _6239;\n    if (!_6232)\n    {\n        _6239 = _2399_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6239 = _6232;\n    }\n    bool _6248;\n    if (!_6239)\n    {\n        _6248 = dot(seen, _6228.direction) > 0.0f;\n    }\n    else\n    {\n        _6248 = _6239;\n    }\n    bool _6257;\n    if (!_6248)\n    {\n        _6257 = dot(coat, _6228.direction) > 0.0f;\n    }\n    else\n    {\n        _6257 = _6248;\n    }\n    bool _6264;\n    if (_6257)\n    {\n        _6264 = _6228.type == 0;\n    }\n    else\n    {\n        _6264 = _6257;\n    }\n    if (_6264 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6228.direction;\n        float _6275 = fa_shadow_factor(param_5, param_6);\n        _12116 = _6275;\n        _12114 = (_12114 * _6275) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6292;\n        if (_6257)\n        {\n            _6292 = _6228.type != 0;\n        }\n        else\n        {\n            _6292 = _6257;\n        }\n        bool _6298;\n        if (_6292)\n        {\n            _6298 = _12115 > 0.0f;\n        }\n        else\n        {\n            _6298 = _6292;\n        }\n        if (_6298)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6228.direction;\n            float _6317 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12116 = _6317;\n            _12114 = (_12114 * _6317) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6336;\n    if (_6257)\n    {\n        _6336 = _724_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6336 = _6257;\n    }\n    bool _6342;\n    if (_6336)\n    {\n        _6342 = _12115 > 0.0f;\n    }\n    else\n    {\n        _6342 = _6336;\n    }\n    if (_6342)\n    {\n        float _6349;\n        if (_6228.type == 0)\n        {\n            _6349 = 1000000000.0f;\n        }\n        else\n        {\n            _6349 = _6228._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6228.direction;\n        float param_18 = _6349;\n        float _6367 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12116 *= _6367;\n        _12114 *= _6367;\n    }\n    float _6380 = _12115;\n    float _6381 = _6380 * _6202;\n    _12115 = _6381;\n    float3 _6385 = _12114;\n    float3 _6386 = _6385 * _6202;\n    _12114 = _6386;\n    LightSample _12131 = { _6228.direction, _6386, _6381, _12116, _6228._distance, _6228.type };\n    return _12131;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2399_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2399_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4683 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4686;\n            if (_4683 == 0)\n            {\n                _4686 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4694;\n                if (_4683 == 1)\n                {\n                    _4694 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4702;\n                    if (_4683 == 2)\n                    {\n                        _4702 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4710;\n                        if (_4683 == 3)\n                        {\n                            _4710 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4720 = (_4683 == 4).xxx;\n                            _4710 = float3(_4720.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4720.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4720.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4702 = _4710;\n                    }\n                    _4694 = _4702;\n                }\n                _4686 = _4694;\n            }\n            paint = lerp(_4686, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4742 = int(_2399_fa_shadow_cfg.x + 0.5f);\n    float _4752 = dot(world - _2399_fa_shadow_eye.xyz, _2399_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4755 = _4742 > 0;\n    bool _4764;\n    if (_4755)\n    {\n        int param = _4742 - 1;\n        _4764 = _4752 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4764 = _4755;\n    }\n    if (_4764)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4768 = _4742 > 1;\n        bool _4775;\n        if (_4768)\n        {\n            _4775 = _4752 > _2399_fa_shadow_split.x;\n        }\n        else\n        {\n            _4775 = _4768;\n        }\n        if (_4775)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4779 = _4742 > 2;\n        bool _4786;\n        if (_4779)\n        {\n            _4786 = _4752 > _2399_fa_shadow_split.y;\n        }\n        else\n        {\n            _4786 = _4779;\n        }\n        if (_4786)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4790 = _4742 > 3;\n        bool _4797;\n        if (_4790)\n        {\n            _4797 = _4752 > _2399_fa_shadow_split.z;\n        }\n        else\n        {\n            _4797 = _4790;\n        }\n        if (_4797)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_724_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10288 = int(fa_pv_info.x + 0.5f);\n    float3 _10292;\n    if (_10288 == 0)\n    {\n        _10292 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10299;\n        if (_10288 == 1)\n        {\n            _10299 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10309 = (_10288 == 2).xxx;\n            _10299 = float3(_10309.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10309.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10309.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10292 = _10299;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10292 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6851 = int2(frag) & int2(3, 3);\n    int _6854 = _6851.x;\n    int _6857 = _6851.y;\n    int _6858 = _6857 & 1;\n    int _6871 = _6857 >> 1;\n    return (float((4 * ((2 * ((_6854 & 1) ^ _6858)) + _6858)) + ((2 * ((_6854 >> 1) ^ _6871)) + _6871)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6894 = _724_fa_retro.z > 0.5f;\n    if (_6894)\n    {\n        float3 param = c;\n        float3 _6899 = fa_linear_to_srgb(param);\n        c = _6899;\n    }\n    float _6904 = exp2(_724_fa_retro.x) - 1.0f;\n    float _6909;\n    if (_724_fa_retro.y > 0.5f)\n    {\n        float _6919;\n        if (gl_FragCoord.x >= _724_fa_stereo_px.x)\n        {\n            _6919 = _724_fa_stereo_px.x;\n        }\n        else\n        {\n            _6919 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6919, 0.0f);\n        _6909 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6909 = 0.5f;\n    }\n    c = floor((c * _6904) + _6909.xxx) / _6904.xxx;\n    if (_6894)\n    {\n        float3 param_2 = c;\n        float3 _6949 = fa_srgb_to_linear(param_2);\n        c = _6949;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11764 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11764 = -_11764;\n    }\n    float2 param = fa_uv;\n    float2 _11196 = fa_retro_uv(param);\n    bool _11203 = _724_fa_stereo_px.x > 0.0f;\n    bool _11211;\n    if (_11203)\n    {\n        _11211 = gl_FragCoord.x >= _724_fa_stereo_px.x;\n    }\n    else\n    {\n        _11211 = _11203;\n    }\n    float4 _11212;\n    if (_11211)\n    {\n        _11212 = _724_fa_camera_pos_r;\n    }\n    else\n    {\n        _11212 = _724_fa_camera_pos;\n    }\n    float3 _11224 = normalize(_11212.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11777 = { fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing };\n    SurfaceInput param_2 = _11777;\n    Surface _11232 = fa_standard_surface(param_2);\n    float3 _11803 = _11232.albedo;\n    float _11804 = _11232.alpha;\n    float3 _11805 = _11232.normal;\n    float _11806 = _11232.metallic;\n    float _11807 = _11232.roughness;\n    float _11808 = _11232.occlusion;\n    float3 _11809 = _11232.emission;\n    float _11810 = _11232.clearcoat;\n    float _11811 = _11232.clearcoat_roughness;\n    float3 _11812 = _11232.sheen_color;\n    float _11813 = _11232.sheen_roughness;\n    float _11814 = _11232.anisotropy;\n    float _11815 = _11232.anisotropy_rotation;\n    float _11816 = _11232.specular;\n    float _11817 = _11232.ior;\n    float3 _11818 = _11232.specular_color;\n    float _11819 = _11232.transmission;\n    float _11820 = _11232.thickness;\n    float3 _11821 = _11232.attenuation_color;\n    float _11822 = _11232.attenuation_distance;\n    float _11823 = _11232.hair;\n    float _11824 = _11232.hair_shift;\n    float _11825 = _11232.hair_secondary_shift;\n    float3 _11826 = _11232.hair_secondary_color;\n    float _11827 = _11232.hair_wrap;\n    float2 _11828 = _11232.hair_flow;\n    SurfaceInput _11785 = { fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing };\n    SurfaceInput param_3 = _11785;\n    Surface param_4 = _11232;\n    surface(param_3, param_4);\n    _11803 = param_4.albedo;\n    _11804 = param_4.alpha;\n    _11805 = param_4.normal;\n    _11806 = param_4.metallic;\n    _11807 = param_4.roughness;\n    _11808 = param_4.occlusion;\n    _11809 = param_4.emission;\n    _11810 = param_4.clearcoat;\n    _11811 = param_4.clearcoat_roughness;\n    _11812 = param_4.sheen_color;\n    _11813 = param_4.sheen_roughness;\n    _11814 = param_4.anisotropy;\n    _11815 = param_4.anisotropy_rotation;\n    _11816 = param_4.specular;\n    _11817 = param_4.ior;\n    _11818 = param_4.specular_color;\n    _11819 = param_4.transmission;\n    _11820 = param_4.thickness;\n    _11821 = param_4.attenuation_color;\n    _11822 = param_4.attenuation_distance;\n    _11823 = param_4.hair;\n    _11824 = param_4.hair_shift;\n    _11825 = param_4.hair_secondary_shift;\n    _11826 = param_4.hair_secondary_color;\n    _11827 = param_4.hair_wrap;\n    _11828 = param_4.hair_flow;\n    if (_724_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _11934 = { _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828 };\n        Surface param_6 = _11934;\n        fa_ground_blend(param_5, param_6);\n        _11803 = param_6.albedo;\n        _11804 = param_6.alpha;\n        _11805 = param_6.normal;\n        _11806 = param_6.metallic;\n        _11807 = param_6.roughness;\n        _11808 = param_6.occlusion;\n        _11809 = param_6.emission;\n        _11810 = param_6.clearcoat;\n        _11811 = param_6.clearcoat_roughness;\n        _11812 = param_6.sheen_color;\n        _11813 = param_6.sheen_roughness;\n        _11814 = param_6.anisotropy;\n        _11815 = param_6.anisotropy_rotation;\n        _11816 = param_6.specular;\n        _11817 = param_6.ior;\n        _11818 = param_6.specular_color;\n        _11819 = param_6.transmission;\n        _11820 = param_6.thickness;\n        _11821 = param_6.attenuation_color;\n        _11822 = param_6.attenuation_distance;\n        _11823 = param_6.hair;\n        _11824 = param_6.hair_shift;\n        _11825 = param_6.hair_secondary_shift;\n        _11826 = param_6.hair_secondary_color;\n        _11827 = param_6.hair_wrap;\n        _11828 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _11764;\n    float3 param_9 = _11803;\n    float3 param_10 = _11805;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11803 = param_9;\n    _11805 = param_10;\n    if (_724_fa_emissive.w < 0.5f)\n    {\n        Surface _11987 = { _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828 };\n        Surface param_11 = _11987;\n        float3 param_12 = _11764;\n        fa_apply_weather(param_11, param_12);\n        _11803 = param_11.albedo;\n        _11804 = param_11.alpha;\n        _11805 = param_11.normal;\n        _11806 = param_11.metallic;\n        _11807 = param_11.roughness;\n        _11808 = param_11.occlusion;\n        _11809 = param_11.emission;\n        _11810 = param_11.clearcoat;\n        _11811 = param_11.clearcoat_roughness;\n        _11812 = param_11.sheen_color;\n        _11813 = param_11.sheen_roughness;\n        _11814 = param_11.anisotropy;\n        _11815 = param_11.anisotropy_rotation;\n        _11816 = param_11.specular;\n        _11817 = param_11.ior;\n        _11818 = param_11.specular_color;\n        _11819 = param_11.transmission;\n        _11820 = param_11.thickness;\n        _11821 = param_11.attenuation_color;\n        _11822 = param_11.attenuation_distance;\n        _11823 = param_11.hair;\n        _11824 = param_11.hair_shift;\n        _11825 = param_11.hair_secondary_shift;\n        _11826 = param_11.hair_secondary_color;\n        _11827 = param_11.hair_wrap;\n        _11828 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_724_fa_emissive.w > 0.5f)\n    {\n        result = _11803;\n    }\n    else\n    {\n        float3 _11295 = _11805;\n        float3 _11296 = normalize(_11295);\n        bool _11302 = _724_fa_pv.y > 0.5f;\n        bool _11308;\n        if (_11302)\n        {\n            _11308 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11308 = _11302;\n        }\n        if (_11308)\n        {\n            float3 param_13 = _11296;\n            float3 param_14 = _11224;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11805 = _11296;\n        float3 param_15 = _11296;\n        SurfaceInput _11793 = { fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing };\n        SurfaceInput param_16 = _11793;\n        Surface _12040 = { _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828 };\n        Surface param_17 = _12040;\n        float3 param_18 = fa_indirect_diffuse(param_15);\n        float3 lit = ambient(param_16, param_17, param_18);\n        int _11331 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11331; ln++)\n        {\n            int param_19 = ln;\n            int _11344 = fa_cl_light(param_19);\n            int param_20 = _11344;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            int param_21 = _11344;\n            float3 param_22 = fa_world_pos;\n            float3 param_23 = _11764;\n            float3 param_24 = _11764;\n            float3 param_25 = _11764;\n            bool param_26 = true;\n            LightSample _11365 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput _11801 = { fa_world_pos, _11764, fa_world_tangent, _11196, fa_vertex_color, _11224, gl_FrontFacing };\n            SurfaceInput param_27 = _11801;\n            Surface _12067 = { _11803, _11804, _11805, _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828 };\n            Surface param_28 = _12067;\n            LightSample param_29 = _11365;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    float3 _11380 = result;\n    float3 _11381 = _11380 + _11809;\n    result = _11381;\n    float3 param_30 = _11381;\n    float3 param_31 = fa_world_pos;\n    float3 _11387 = fa_shadow_debug(param_30, param_31);\n    result = _11387;\n    float3 param_32 = _11387;\n    result = fa_pv_debug(param_32);\n    bool _11393 = _724_fa_fog.w > 0.0f;\n    bool _11400;\n    if (!_11393)\n    {\n        _11400 = _724_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11400 = _11393;\n    }\n    if (_11400)\n    {\n        bool _11416;\n        if (_11203)\n        {\n            _11416 = gl_FragCoord.x >= _724_fa_stereo_px.x;\n        }\n        else\n        {\n            _11416 = _11203;\n        }\n        float4 _11417;\n        if (_11416)\n        {\n            _11417 = _724_fa_camera_pos_r;\n        }\n        else\n        {\n            _11417 = _724_fa_camera_pos;\n        }\n        float3 _11427 = fa_world_pos - _11417.xyz;\n        float _11433 = dot(_11427, _724_fa_fog_c.xyz);\n        bool _11437 = _724_fa_fog_c.w > 0.5f;\n        float _11438;\n        if (_11437)\n        {\n            _11438 = _11433;\n        }\n        else\n        {\n            _11438 = length(_11427);\n        }\n        float _11450 = _11438 - _724_fa_fog_b.x;\n        if (_11450 > 0.0f)\n        {\n            float _11459 = _724_fa_fog.w * _11450;\n            float tau = _11459 * _11459;\n            if (_724_fa_fog_b.y > 0.0f)\n            {\n                float _11475;\n                if (_11437)\n                {\n                    _11475 = fa_world_pos.y - (_724_fa_fog_c.y * _11433);\n                }\n                else\n                {\n                    bool _11495;\n                    if (_11203)\n                    {\n                        _11495 = gl_FragCoord.x >= _724_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11495 = _11203;\n                    }\n                    float4 _11496;\n                    if (_11495)\n                    {\n                        _11496 = _724_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11496 = _724_fa_camera_pos;\n                    }\n                    _11475 = _11496.y;\n                }\n                float _11515 = lerp(_11475, fa_world_pos.y, clamp(_724_fa_fog_b.x / _11438, 0.0f, 1.0f));\n                float _11519 = fa_world_pos.y - _11515;\n                float _11524 = _11515 - _724_fa_fog_b.z;\n                float _11529 = fa_world_pos.y - _724_fa_fog_b.z;\n                bool _11532 = _11524 <= 0.0f;\n                bool _11533 = !_11532;\n                bool _11539;\n                if (_11533)\n                {\n                    _11539 = _724_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11539 = _11532;\n                }\n                float _11540;\n                if (_11539)\n                {\n                    _11540 = _724_fa_fog_b.y;\n                }\n                else\n                {\n                    _11540 = _724_fa_fog_b.y * exp(-min(_724_fa_fog_b.w * _11524, 80.0f));\n                }\n                bool _11567;\n                if (_11533)\n                {\n                    _11567 = _724_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11567 = _11532;\n                }\n                float _11568;\n                if (_11567)\n                {\n                    _11568 = _724_fa_fog_b.y * _11524;\n                }\n                else\n                {\n                    _11568 = (_724_fa_fog_b.y * (1.0f - exp(-min(_724_fa_fog_b.w * _11524, 80.0f)))) / _724_fa_fog_b.w;\n                }\n                bool _11593 = _11529 <= 0.0f;\n                bool _11600;\n                if (!_11593)\n                {\n                    _11600 = _724_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11600 = _11593;\n                }\n                float _11601;\n                if (_11600)\n                {\n                    _11601 = _724_fa_fog_b.y * _11529;\n                }\n                else\n                {\n                    _11601 = (_724_fa_fog_b.y * (1.0f - exp(-min(_724_fa_fog_b.w * _11529, 80.0f)))) / _724_fa_fog_b.w;\n                }\n                float _11628;\n                if (abs(_11519) < 0.001000000047497451305389404296875f)\n                {\n                    _11628 = _11540;\n                }\n                else\n                {\n                    _11628 = (_11601 - _11568) / _11519;\n                }\n                tau += (_11450 * max(_11628, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_724_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11438 - _724_fa_retro_b.x) / max(_724_fa_retro_b.y - _724_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _724_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _11676 = fa_tr_blend;\n    float _11680 = max(_11676, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _11680;\n    if (_11680 > 0.0f)\n    {\n        float _11686 = 1.0f - fa_tr_blend;\n        result /= _11686.xxx;\n        _11804 *= _11686;\n    }\n    if (_724_fa_retro.x > 0.0f)\n    {\n        float3 param_33 = result;\n        float3 _11703 = fa_retro_depth(param_33);\n        result = _11703;\n    }\n    fa_frag_color = float4(result, _11804);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_724",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2399",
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
            "inst_name": "_724",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2399",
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
            "inst_name": "_724",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2399",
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
            "inst_name": "_724",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2399",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _654_fa_camera_pos : packoffset(c0);\n    float4 _654_fa_ambient : packoffset(c1);\n    float4 _654_fa_base_color : packoffset(c2);\n    float4 _654_fa_emissive : packoffset(c3);\n    float4 _654_fa_model_emissive : packoffset(c4);\n    float4 _654_fa_pbr : packoffset(c5);\n    float4 _654_fa_maps : packoffset(c6);\n    float4 _654_fa_fog : packoffset(c7);\n    float4 _654_fa_fog_b : packoffset(c8);\n    float4 _654_fa_fog_c : packoffset(c9);\n    float4 _654_fa_counts : packoffset(c10);\n    float4 _654_fa_env_sky : packoffset(c11);\n    float4 _654_fa_env_horizon : packoffset(c12);\n    float4 _654_fa_time : packoffset(c13);\n    float4 _654_fa_cl_vpx : packoffset(c14);\n    float4 _654_fa_cl_vpy : packoffset(c15);\n    float4 _654_fa_cl_vpw : packoffset(c16);\n    float4 _654_fa_cl_fwd : packoffset(c17);\n    float4 _654_fa_cl_grid : packoffset(c18);\n    float4 _654_fa_cl_info : packoffset(c19);\n    float4 _654_fa_layers_a : packoffset(c20);\n    float4 _654_fa_layers_b : packoffset(c21);\n    float4 _654_fa_layers_c : packoffset(c22);\n    float4 _654_fa_layers_d : packoffset(c23);\n    float4 _654_fa_ct_a : packoffset(c24);\n    float4 _654_fa_ct_b : packoffset(c25);\n    float4 _654_fa_ct_vpx : packoffset(c26);\n    float4 _654_fa_ct_vpy : packoffset(c27);\n    float4 _654_fa_ct_vpw : packoffset(c28);\n    float4 _654_fa_ct_fwd : packoffset(c29);\n    float4 _654_fa_tr_a : packoffset(c30);\n    float4 _654_fa_tr_b : packoffset(c31);\n    float4 _654_fa_probe_sh[9] : packoffset(c32);\n    float4 _654_fa_atlas : packoffset(c41);\n    float4 _654_fa_rpa_tile : packoffset(c42);\n    float4 _654_fa_rpa_pos : packoffset(c43);\n    float4 _654_fa_rpa_bx : packoffset(c44);\n    float4 _654_fa_rpa_by : packoffset(c45);\n    float4 _654_fa_rpa_bz : packoffset(c46);\n    float4 _654_fa_rpb_tile : packoffset(c47);\n    float4 _654_fa_rpb_pos : packoffset(c48);\n    float4 _654_fa_rpb_bx : packoffset(c49);\n    float4 _654_fa_rpb_by : packoffset(c50);\n    float4 _654_fa_rpb_bz : packoffset(c51);\n    float4 _654_fa_gi : packoffset(c52);\n    float4 _654_fa_gi_px : packoffset(c53);\n    float4 _654_fa_pv : packoffset(c54);\n    float4 _654_fa_retro : packoffset(c55);\n    float4 _654_fa_retro_b : packoffset(c56);\n    float4 _654_fa_layers_e : packoffset(c57);\n    float4 _654_fa_layers_f : packoffset(c58);\n    float4 _654_fa_leaf_a : packoffset(c59);\n    float4 _654_fa_leaf_b : packoffset(c60);\n    float4 _654_fa_weather : packoffset(c61);\n    float4 _654_fa_weather2 : packoffset(c62);\n    float4 _654_fa_vt[5] : packoffset(c63);\n    float4 _654_fa_weather3 : packoffset(c68);\n    float4 _654_fa_weather4 : packoffset(c69);\n    float4 _654_fa_camera_pos_r : packoffset(c70);\n    float4 _654_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _660;\n    if (_654_fa_retro_b.z > 0.5f)\n    {\n        _660 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _660 = uv;\n    }\n    return _660;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0f)\n    {\n        _201 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    float4 _220 = fa_vt_texel(param);\n    float2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    float2 _244 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _247 = frac(uv);\n    float2 _262 = min(floor((_247 * _244) * 0.0078125f.xx), ceil(_244 * 0.0078125f.xx) - 1.0f.xx);\n    int _278 = (int(_225.x) + (int(_262.y) * int(_225.y))) + int(_262.x);\n    int param_1 = (_213 + 8) + (_278 >> 2);\n    float4 _287 = fa_vt_texel(param_1);\n    int _291 = _278 & 3;\n    float _295;\n    if (_291 == 0)\n    {\n        _295 = _287.x;\n    }\n    else\n    {\n        float _303;\n        if (_291 == 1)\n        {\n            _303 = _287.y;\n        }\n        else\n        {\n            float _311;\n            if (_291 == 2)\n            {\n                _311 = _287.z;\n            }\n            else\n            {\n                _311 = _287.w;\n            }\n            _303 = _311;\n        }\n        _295 = _303;\n    }\n    float _325 = max(_295 - 1.0f, 0.0f);\n    float _330 = floor(_325 * 0.000244140625f);\n    float _335 = _325 - (_330 * 4096.0f);\n    float _340 = floor(_335 * 0.015625f);\n    float2 _356 = max(floor(info.yz * exp2(-_330)), 1.0f.xx);\n    return float4((((float2(_335 - (_340 * 64.0f), _340) * 136.0f) + 4.0f.xx) + clamp((_247 * _356) - (min(floor(_262 * exp2(float(level) - _330)), ceil(_356 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _356 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _413 = dx * info.yz;\n    float2 _418 = dy * info.yz;\n    float _422 = dot(_413, _413);\n    float _426 = dot(_418, _418);\n    float _448 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _459 = clamp((0.5f * log2(max(max(min(_422, _426), max(_422, _426) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _448);\n    float _462 = floor(_459);\n    weight = _459 - _462;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_462);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_462 + 1.0f, _448));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _489 = dx * tap.zw;\n    float2 _494 = dy * tap.zw;\n    float _502 = max(length(_489), length(_494)) * side;\n    float _506;\n    if (_502 > 4.0f)\n    {\n        _506 = 4.0f / _502;\n    }\n    else\n    {\n        _506 = 1.0f;\n    }\n    return float4(_489 * _506, _494 * _506);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _548 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _554 = min(_548, 128.0f.xx - _548);\n    float3 _569 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _579 = (min(_554.x, _554.y) < 2.0f).xxx;\n    return float4(float3(_579.x ? 0.0f.xxx.x : _569.x, _579.y ? 0.0f.xxx.y : _569.y, _579.z ? 0.0f.xxx.z : _569.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _636 = fa_linear_to_srgb(param);\n        c = _636;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _644 = fa_srgb_to_linear(param_1);\n            c = _644;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _687 = ddx(i.uv);\n    float2 _691 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_654_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _654_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _687;\n        float2 param_3 = _691;\n        float param_4 = _654_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _687;\n        float2 param_9 = _691;\n        float4 param_10 = param_5;\n        float param_11 = _654_fa_vt[0].w;\n        float4 _733 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _687;\n        float2 param_13 = _691;\n        float4 param_14 = param_6;\n        float param_15 = _654_fa_vt[0].w;\n        float4 _744 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _733.xy, _733.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _744.xy, _744.zw), param_7.xxxx);\n        if (_654_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _654_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_19 = _654_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _803 = fa_tex_fix(param_21, param_22);\n    float4 _1960 = base_t;\n    _1960.x = _803.x;\n    _1960.y = _803.y;\n    _1960.z = _803.z;\n    base_t = _1960;\n    float4 _818 = (_1960 * _654_fa_base_color) * i.vertex_color;\n    float3 _1892 = i.world_normal;\n    float2 _1915 = 0.0f.xx;\n    if (_654_fa_maps.z > 0.5f)\n    {\n        float2 _840 = ddx(i.uv);\n        float2 _844 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_654_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _654_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _840;\n            float2 param_26 = _844;\n            float param_27 = _654_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _840;\n            float2 param_32 = _844;\n            float4 param_33 = param_28;\n            float param_34 = _654_fa_vt[1].w;\n            float4 _883 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _840;\n            float2 param_36 = _844;\n            float4 param_37 = param_29;\n            float param_38 = _654_fa_vt[1].w;\n            float4 _894 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _883.xy, _883.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _894.xy, _894.zw), param_30.xxxx);\n            if (_654_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _654_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n        }\n        float param_42 = _654_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _953 = fa_tex_fix(param_44, param_45);\n        float3 m = (_953 * 2.0f) - 1.0f.xxx;\n        bool _960 = _654_fa_layers_f.w > 0.5f;\n        bool _967;\n        if (_960)\n        {\n            _967 = _654_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _967 = _960;\n        }\n        if (_967)\n        {\n            _1915 = m.xy;\n        }\n        else\n        {\n            float3 _976 = m;\n            float2 _978 = _976.xy * _654_fa_maps.x;\n            float3 _1969 = _976;\n            _1969.x = _978.x;\n            _1969.y = _978.y;\n            m = _1969;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1969;\n            _1892 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _992 = ddx(i.uv);\n    float2 _996 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_654_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _654_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _992;\n        float2 param_51 = _996;\n        float param_52 = _654_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _992;\n        float2 param_57 = _996;\n        float4 param_58 = param_53;\n        float param_59 = _654_fa_vt[2].w;\n        float4 _1035 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _992;\n        float2 param_61 = _996;\n        float4 param_62 = param_54;\n        float param_63 = _654_fa_vt[2].w;\n        float4 _1046 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1035.xy, _1035.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1046.xy, _1046.zw), param_55.xxxx);\n        if (_654_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _654_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_67 = _654_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1104 = fa_tex_fix(param_69, param_70);\n    float4 _1973 = mrt;\n    _1973.x = _1104.x;\n    _1973.y = _1104.y;\n    _1973.z = _1104.z;\n    mrt = _1973;\n    float2 _1130 = ddx(i.uv);\n    float2 _1134 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_654_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _654_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1130;\n        float2 param_74 = _1134;\n        float param_75 = _654_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1130;\n        float2 param_80 = _1134;\n        float4 param_81 = param_76;\n        float param_82 = _654_fa_vt[3].w;\n        float4 _1173 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1130;\n        float2 param_84 = _1134;\n        float4 param_85 = param_77;\n        float param_86 = _654_fa_vt[3].w;\n        float4 _1184 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1173.xy, _1173.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1184.xy, _1184.zw), param_78.xxxx);\n        if (_654_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _654_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_90 = _654_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1244 = fa_tex_fix(param_92, param_93);\n    float2 _1256 = ddx(i.uv);\n    float2 _1260 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_654_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _654_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1256;\n        float2 param_97 = _1260;\n        float param_98 = _654_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1256;\n        float2 param_103 = _1260;\n        float4 param_104 = param_99;\n        float param_105 = _654_fa_vt[4].w;\n        float4 _1299 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1256;\n        float2 param_107 = _1260;\n        float4 param_108 = param_100;\n        float param_109 = _654_fa_vt[4].w;\n        float4 _1310 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1299.xy, _1299.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1310.xy, _1310.zw), param_101.xxxx);\n        if (_654_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _654_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    if (_654_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _654_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1380 = fa_tex_fix(param_115, param_116);\n    float _1897 = _654_fa_layers_a.x;\n    float _1898 = _654_fa_layers_a.y;\n    float _1901 = _654_fa_layers_a.z;\n    float _1900 = _654_fa_layers_b.w;\n    float _1903 = _654_fa_layers_c.x;\n    if (_654_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_654_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1897 *= _1244.y;\n            _1898 *= _1244.z;\n            _1900 *= occ_t.w;\n        }\n        if (_654_fa_layers_c.z > 1.5f)\n        {\n            _1901 *= mrt.x;\n            _1903 *= mrt.w;\n        }\n    }\n    Surface _1942 = { _818.xyz, _818.w, _1892, clamp(_654_fa_pbr.x * _1104.z, 0.0f, 1.0f), clamp(_654_fa_pbr.y * _1104.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_654_fa_maps.y * (_1244.x - 1.0f)), _654_fa_emissive.xyz + (_654_fa_model_emissive.xyz * _1380), _1897, _1898, _654_fa_layers_b.xyz, _1900, _1901, _654_fa_layers_a.w, _1903, _654_fa_layers_c.y, _654_fa_layers_d.xyz, _654_fa_tr_a.x, _654_fa_tr_a.y, _654_fa_tr_b.xyz, _654_fa_tr_a.z, _654_fa_layers_e.x, _654_fa_layers_e.y, _654_fa_layers_e.z, _654_fa_layers_f.xyz, _654_fa_layers_e.w, _1915 };\n    return _1942;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1763 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1763 = -_1763;\n    }\n    float2 param = fa_uv;\n    float2 _1548 = fa_retro_uv(param);\n    bool _1556 = _654_fa_stereo_px.x > 0.0f;\n    bool _1564;\n    if (_1556)\n    {\n        _1564 = gl_FragCoord.x >= _654_fa_stereo_px.x;\n    }\n    else\n    {\n        _1564 = _1556;\n    }\n    float4 _1565;\n    if (_1564)\n    {\n        _1565 = _654_fa_camera_pos_r;\n    }\n    else\n    {\n        _1565 = _654_fa_camera_pos;\n    }\n    float3 _1578 = normalize(_1565.xyz - fa_world_pos);\n    SurfaceInput _1776 = { fa_world_pos, _1763, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing };\n    SurfaceInput param_1 = _1776;\n    SurfaceInput _1784 = { fa_world_pos, _1763, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing };\n    SurfaceInput param_2 = _1784;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1593 = normalize(param_3.normal);\n    float3 _1608 = normalize(float3(dot(fa_pre_r0, _1593), dot(fa_pre_r1, _1593), dot(fa_pre_r2, _1593)));\n    float _1620 = _1608.z;\n    float2 e = _1608.xy / ((abs(_1608.x) + abs(_1608.y)) + abs(_1620)).xx;\n    if (_1620 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1663 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1670;\n    if (_1663)\n    {\n        _1670 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    if (_1670)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_654",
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
            "inst_name": "_654",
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
            "inst_name": "_654",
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
            "inst_name": "_654",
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
