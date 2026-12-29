{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "hlsl5",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _717_fa_camera_pos : packoffset(c0);\n    float4 _717_fa_ambient : packoffset(c1);\n    float4 _717_fa_base_color : packoffset(c2);\n    float4 _717_fa_emissive : packoffset(c3);\n    float4 _717_fa_model_emissive : packoffset(c4);\n    float4 _717_fa_pbr : packoffset(c5);\n    float4 _717_fa_maps : packoffset(c6);\n    float4 _717_fa_fog : packoffset(c7);\n    float4 _717_fa_fog_b : packoffset(c8);\n    float4 _717_fa_fog_c : packoffset(c9);\n    float4 _717_fa_counts : packoffset(c10);\n    float4 _717_fa_env_sky : packoffset(c11);\n    float4 _717_fa_env_horizon : packoffset(c12);\n    float4 _717_fa_time : packoffset(c13);\n    float4 _717_fa_cl_vpx : packoffset(c14);\n    float4 _717_fa_cl_vpy : packoffset(c15);\n    float4 _717_fa_cl_vpw : packoffset(c16);\n    float4 _717_fa_cl_fwd : packoffset(c17);\n    float4 _717_fa_cl_grid : packoffset(c18);\n    float4 _717_fa_cl_info : packoffset(c19);\n    float4 _717_fa_layers_a : packoffset(c20);\n    float4 _717_fa_layers_b : packoffset(c21);\n    float4 _717_fa_layers_c : packoffset(c22);\n    float4 _717_fa_layers_d : packoffset(c23);\n    float4 _717_fa_ct_a : packoffset(c24);\n    float4 _717_fa_ct_b : packoffset(c25);\n    float4 _717_fa_ct_vpx : packoffset(c26);\n    float4 _717_fa_ct_vpy : packoffset(c27);\n    float4 _717_fa_ct_vpw : packoffset(c28);\n    float4 _717_fa_ct_fwd : packoffset(c29);\n    float4 _717_fa_tr_a : packoffset(c30);\n    float4 _717_fa_tr_b : packoffset(c31);\n    float4 _717_fa_probe_sh[9] : packoffset(c32);\n    float4 _717_fa_atlas : packoffset(c41);\n    float4 _717_fa_rpa_tile : packoffset(c42);\n    float4 _717_fa_rpa_pos : packoffset(c43);\n    float4 _717_fa_rpa_bx : packoffset(c44);\n    float4 _717_fa_rpa_by : packoffset(c45);\n    float4 _717_fa_rpa_bz : packoffset(c46);\n    float4 _717_fa_rpb_tile : packoffset(c47);\n    float4 _717_fa_rpb_pos : packoffset(c48);\n    float4 _717_fa_rpb_bx : packoffset(c49);\n    float4 _717_fa_rpb_by : packoffset(c50);\n    float4 _717_fa_rpb_bz : packoffset(c51);\n    float4 _717_fa_gi : packoffset(c52);\n    float4 _717_fa_gi_px : packoffset(c53);\n    float4 _717_fa_pv : packoffset(c54);\n    float4 _717_fa_retro : packoffset(c55);\n    float4 _717_fa_retro_b : packoffset(c56);\n    float4 _717_fa_layers_e : packoffset(c57);\n    float4 _717_fa_layers_f : packoffset(c58);\n    float4 _717_fa_leaf_a : packoffset(c59);\n    float4 _717_fa_leaf_b : packoffset(c60);\n    float4 _717_fa_weather : packoffset(c61);\n    float4 _717_fa_weather2 : packoffset(c62);\n    float4 _717_fa_vt[5] : packoffset(c63);\n    float4 _717_fa_weather3 : packoffset(c68);\n    float4 _717_fa_weather4 : packoffset(c69);\n    float4 _717_fa_camera_pos_r : packoffset(c70);\n    float4 _717_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2392_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2392_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2392_fa_shadow_info[4] : packoffset(c20);\n    float4 _2392_fa_shadow_split : packoffset(c24);\n    float4 _2392_fa_shadow_cfg : packoffset(c25);\n    float4 _2392_fa_shadow_bias : packoffset(c26);\n    float4 _2392_fa_shadow_eye : packoffset(c27);\n    float4 _2392_fa_shadow_fwd : packoffset(c28);\n    float4 _2392_fa_shadow_lcfg : packoffset(c29);\n    float4 _2392_fa_vsm_win[12] : packoffset(c30);\n    float4 _2392_fa_vsm_ax : packoffset(c42);\n    float4 _2392_fa_vsm_ay : packoffset(c43);\n    float4 _2392_fa_vsm_az : packoffset(c44);\n    float4 _2392_fa_vsm_sel : packoffset(c45);\n    float4 _2392_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6399_dark : packoffset(c0);\n    float _6399_fa_pad0 : packoffset(c0.y);\n    float _6399_fa_pad1 : packoffset(c0.z);\n    float _6399_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6851;\n    if (_717_fa_retro_b.z > 0.5f)\n    {\n        _6851 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6851 = uv;\n    }\n    return _6851;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1654 = _717_fa_cl_info.x < 0.0f;\n    bool _1661;\n    if (!_1654)\n    {\n        _1661 = _717_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1661 = _1654;\n    }\n    bool _1669;\n    if (!_1661)\n    {\n        _1669 = _717_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1669 = _1661;\n    }\n    bool _1676;\n    if (!_1669)\n    {\n        _1676 = _717_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1676 = _1669;\n    }\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = _717_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    if (_1683)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1693 = float4(world_pos, 1.0f);\n    float _1699 = dot(_717_fa_cl_vpw, _1693);\n    if (!(_1699 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1721 = float2(dot(_717_fa_cl_vpx, _1693), dot(_717_fa_cl_vpy, _1693)) / _1699.xx;\n    int _1725 = int(_717_fa_cl_grid.x);\n    int _1729 = int(_717_fa_cl_grid.y);\n    int param = (int(_717_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_717_fa_cl_fwd.xyz, world_pos) + _717_fa_cl_fwd.w, _717_fa_cl_grid.w) / _717_fa_cl_grid.w) * _717_fa_cl_grid.z)), 0, int(_717_fa_cl_info.y) - 1) * _1729) + clamp(int(floor(((_1721.y * 0.5f) + 0.5f) * _717_fa_cl_grid.y)), 0, _1729 - 1)) * _1725)) + clamp(int(floor(((_1721.x * 0.5f) + 0.5f) * _717_fa_cl_grid.x)), 0, _1725 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1805 = fa_cluster_texel(param);\n    return int2(int(_1805.x), int(_1805.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6141 = dot(_717_fa_ct_fwd.xyz, world_pos) + _717_fa_ct_fwd.w;\n    float _6144 = fwidth(_6141);\n    bool _6147 = _717_fa_ct_b.y > 0.5f;\n    bool _6154;\n    if (!_6147)\n    {\n        _6154 = _717_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6154 = _6147;\n    }\n    if (_6154)\n    {\n        fa_rt_slope = min(1.5f * _6144, 0.100000001490116119384765625f * _6141);\n    }\n    fa_cl_ndir = int(_717_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6169 = fa_cluster_lookup(param);\n    fa_cl_slot = _6169.x;\n    fa_cl_local = _6169.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6428;\n    if (info.x < 0.0f)\n    {\n        _6428 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6428 = info.x;\n    }\n    int _6439 = int(_6428);\n    int param = _6439 + (level >> 1);\n    float4 _6446 = fa_vt_texel(param);\n    float2 _6451;\n    if ((level & 1) == 0)\n    {\n        _6451 = _6446.xy;\n    }\n    else\n    {\n        _6451 = _6446.zw;\n    }\n    float2 _6469 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6472 = frac(uv);\n    float2 _6486 = min(floor((_6472 * _6469) * 0.0078125f.xx), ceil(_6469 * 0.0078125f.xx) - 1.0f.xx);\n    int _6502 = (int(_6451.x) + (int(_6486.y) * int(_6451.y))) + int(_6486.x);\n    int param_1 = (_6439 + 8) + (_6502 >> 2);\n    float4 _6510 = fa_vt_texel(param_1);\n    int _6513 = _6502 & 3;\n    float _6517;\n    if (_6513 == 0)\n    {\n        _6517 = _6510.x;\n    }\n    else\n    {\n        float _6525;\n        if (_6513 == 1)\n        {\n            _6525 = _6510.y;\n        }\n        else\n        {\n            float _6533;\n            if (_6513 == 2)\n            {\n                _6533 = _6510.z;\n            }\n            else\n            {\n                _6533 = _6510.w;\n            }\n            _6525 = _6533;\n        }\n        _6517 = _6525;\n    }\n    float _6547 = max(_6517 - 1.0f, 0.0f);\n    float _6552 = floor(_6547 * 0.000244140625f);\n    float _6557 = _6547 - (_6552 * 4096.0f);\n    float _6561 = floor(_6557 * 0.015625f);\n    float2 _6577 = max(floor(info.yz * exp2(-_6552)), 1.0f.xx);\n    return float4((((float2(_6557 - (_6561 * 64.0f), _6561) * 136.0f) + 4.0f.xx) + clamp((_6472 * _6577) - (min(floor(_6486 * exp2(float(level) - _6552)), ceil(_6577 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6577 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6630 = dx * info.yz;\n    float2 _6635 = dy * info.yz;\n    float _6639 = dot(_6630, _6630);\n    float _6643 = dot(_6635, _6635);\n    float _6664 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6673 = clamp((0.5f * log2(max(max(min(_6639, _6643), max(_6639, _6643) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6664);\n    float _6676 = floor(_6673);\n    weight = _6673 - _6676;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6676);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6676 + 1.0f, _6664));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6703 = dx * tap.zw;\n    float2 _6708 = dy * tap.zw;\n    float _6716 = max(length(_6703), length(_6708)) * side;\n    float _6720;\n    if (_6716 > 4.0f)\n    {\n        _6720 = 4.0f / _6716;\n    }\n    else\n    {\n        _6720 = 1.0f;\n    }\n    return float4(_6703 * _6720, _6708 * _6720);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6762 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6768 = min(_6762, 128.0f.xx - _6762);\n    float3 _6782 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6790 = (min(_6768.x, _6768.y) < 2.0f).xxx;\n    return float4(float3(_6790.x ? 0.0f.xxx.x : _6782.x, _6790.y ? 0.0f.xxx.y : _6782.y, _6790.z ? 0.0f.xxx.z : _6782.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6835 = fa_linear_to_srgb(param);\n        c = _6835;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6843 = fa_srgb_to_linear(param_1);\n            c = _6843;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _524;\n    if (i.front_facing)\n    {\n        _524 = i.world_normal;\n    }\n    else\n    {\n        _524 = -i.world_normal;\n    }\n    float3 _548 = normalize(i.world_tangent.xyz - (_524 * dot(_524, i.world_tangent.xyz)));\n    float3 _575 = normalize(((_548 * m.x) + ((cross(_524, _548) * i.world_tangent.w) * m.y)) + (_524 * m.z));\n    float3 _578;\n    if (i.front_facing)\n    {\n        _578 = _575;\n    }\n    else\n    {\n        _578 = -_575;\n    }\n    return _578;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _6980 = ddx(i.uv);\n    float2 _6984 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_717_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _717_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6980;\n        float2 param_3 = _6984;\n        float param_4 = _717_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _6980;\n        float2 param_9 = _6984;\n        float4 param_10 = param_5;\n        float param_11 = _717_fa_vt[0].w;\n        float4 _7024 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6980;\n        float2 param_13 = _6984;\n        float4 param_14 = param_6;\n        float param_15 = _717_fa_vt[0].w;\n        float4 _7035 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _7024.xy, _7024.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7035.xy, _7035.zw), param_7.xxxx);\n        if (_717_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _717_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _717_fa_env_horizon.w);\n    }\n    float param_19 = _717_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7094 = fa_tex_fix(param_21, param_22);\n    float4 _12385 = base_t;\n    _12385.x = _7094.x;\n    _12385.y = _7094.y;\n    _12385.z = _7094.z;\n    base_t = _12385;\n    float4 _7108 = (_12385 * _717_fa_base_color) * i.vertex_color;\n    float3 _12110 = i.world_normal;\n    float2 _12133 = 0.0f.xx;\n    if (_717_fa_maps.z > 0.5f)\n    {\n        float2 _7128 = ddx(i.uv);\n        float2 _7132 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_717_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _717_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7128;\n            float2 param_26 = _7132;\n            float param_27 = _717_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7128;\n            float2 param_32 = _7132;\n            float4 param_33 = param_28;\n            float param_34 = _717_fa_vt[1].w;\n            float4 _7171 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7128;\n            float2 param_36 = _7132;\n            float4 param_37 = param_29;\n            float param_38 = _717_fa_vt[1].w;\n            float4 _7182 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7171.xy, _7171.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7182.xy, _7182.zw), param_30.xxxx);\n            if (_717_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _717_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _717_fa_env_horizon.w);\n        }\n        float param_42 = _717_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7241 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7241 * 2.0f) - 1.0f.xxx;\n        bool _7248 = _717_fa_layers_f.w > 0.5f;\n        bool _7255;\n        if (_7248)\n        {\n            _7255 = _717_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7255 = _7248;\n        }\n        if (_7255)\n        {\n            _12133 = m.xy;\n        }\n        else\n        {\n            float3 _7264 = m;\n            float2 _7266 = _7264.xy * _717_fa_maps.x;\n            float3 _12394 = _7264;\n            _12394.x = _7266.x;\n            _12394.y = _7266.y;\n            m = _12394;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12394;\n            _12110 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7280 = ddx(i.uv);\n    float2 _7284 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_717_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _717_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7280;\n        float2 param_51 = _7284;\n        float param_52 = _717_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7280;\n        float2 param_57 = _7284;\n        float4 param_58 = param_53;\n        float param_59 = _717_fa_vt[2].w;\n        float4 _7323 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7280;\n        float2 param_61 = _7284;\n        float4 param_62 = param_54;\n        float param_63 = _717_fa_vt[2].w;\n        float4 _7334 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7323.xy, _7323.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7334.xy, _7334.zw), param_55.xxxx);\n        if (_717_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _717_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _717_fa_env_horizon.w);\n    }\n    float param_67 = _717_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7392 = fa_tex_fix(param_69, param_70);\n    float4 _12398 = mrt;\n    _12398.x = _7392.x;\n    _12398.y = _7392.y;\n    _12398.z = _7392.z;\n    mrt = _12398;\n    float2 _7416 = ddx(i.uv);\n    float2 _7420 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_717_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _717_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7416;\n        float2 param_74 = _7420;\n        float param_75 = _717_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7416;\n        float2 param_80 = _7420;\n        float4 param_81 = param_76;\n        float param_82 = _717_fa_vt[3].w;\n        float4 _7459 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7416;\n        float2 param_84 = _7420;\n        float4 param_85 = param_77;\n        float param_86 = _717_fa_vt[3].w;\n        float4 _7470 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7459.xy, _7459.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7470.xy, _7470.zw), param_78.xxxx);\n        if (_717_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _717_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _717_fa_env_horizon.w);\n    }\n    float param_90 = _717_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7529 = fa_tex_fix(param_92, param_93);\n    float2 _7541 = ddx(i.uv);\n    float2 _7545 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_717_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _717_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7541;\n        float2 param_97 = _7545;\n        float param_98 = _717_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7541;\n        float2 param_103 = _7545;\n        float4 param_104 = param_99;\n        float param_105 = _717_fa_vt[4].w;\n        float4 _7584 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7541;\n        float2 param_107 = _7545;\n        float4 param_108 = param_100;\n        float param_109 = _717_fa_vt[4].w;\n        float4 _7595 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7584.xy, _7584.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7595.xy, _7595.zw), param_101.xxxx);\n        if (_717_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _717_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _717_fa_env_horizon.w);\n    }\n    if (_717_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _717_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7665 = fa_tex_fix(param_115, param_116);\n    float _12115 = _717_fa_layers_a.x;\n    float _12116 = _717_fa_layers_a.y;\n    float _12119 = _717_fa_layers_a.z;\n    float _12118 = _717_fa_layers_b.w;\n    float _12121 = _717_fa_layers_c.x;\n    if (_717_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_717_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12115 *= _7529.y;\n            _12116 *= _7529.z;\n            _12118 *= occ_t.w;\n        }\n        if (_717_fa_layers_c.z > 1.5f)\n        {\n            _12119 *= mrt.x;\n            _12121 *= mrt.w;\n        }\n    }\n    Surface _12160 = { _7108.xyz, _7108.w, _12110, clamp(_717_fa_pbr.x * _7392.z, 0.0f, 1.0f), clamp(_717_fa_pbr.y * _7392.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_717_fa_maps.y * (_7529.x - 1.0f)), _717_fa_emissive.xyz + (_717_fa_model_emissive.xyz * _7665), _12115, _12116, _717_fa_layers_b.xyz, _12118, _12119, _717_fa_layers_a.w, _12121, _717_fa_layers_c.y, _717_fa_layers_d.xyz, _717_fa_tr_a.x, _717_fa_tr_a.y, _717_fa_tr_b.xyz, _717_fa_tr_a.z, _717_fa_layers_e.x, _717_fa_layers_e.y, _717_fa_layers_e.z, _717_fa_layers_f.xyz, _717_fa_layers_e.w, _12133 };\n    return _12160;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _10537 = fa_light_texel(param);\n    float2 _10542;\n    if ((level & 1) == 0)\n    {\n        _10542 = _10537.xy;\n    }\n    else\n    {\n        _10542 = _10537.zw;\n    }\n    float2 _10560 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10574 = min(floor((uv * _10560) * 0.0078125f.xx), ceil(_10560 * 0.0078125f.xx) - 1.0f.xx);\n    int _10590 = (int(_10542.x) + (int(_10574.y) * int(_10542.y))) + int(_10574.x);\n    int param_1 = (base_levels + 8) + (_10590 >> 2);\n    float4 _10598 = fa_light_texel(param_1);\n    int _10601 = _10590 & 3;\n    float _10605;\n    if (_10601 == 0)\n    {\n        _10605 = _10598.x;\n    }\n    else\n    {\n        float _10613;\n        if (_10601 == 1)\n        {\n            _10613 = _10598.y;\n        }\n        else\n        {\n            float _10621;\n            if (_10601 == 2)\n            {\n                _10621 = _10598.z;\n            }\n            else\n            {\n                _10621 = _10598.w;\n            }\n            _10613 = _10621;\n        }\n        _10605 = _10613;\n    }\n    float _10635 = max(_10605 - 1.0f, 0.0f);\n    float _10639 = floor(_10635 * 0.000244140625f);\n    float _10644 = _10635 - (_10639 * 4096.0f);\n    float _10648 = floor(_10644 * 0.015625f);\n    float2 _10664 = max(floor(g0.yz * exp2(-_10639)), 1.0f.xx);\n    return float4(((float2(_10644 - (_10648 * 64.0f), _10648) * 136.0f) + 4.0f.xx) + clamp((uv * _10664) - (min(floor(_10574 * exp2(float(level) - _10639)), ceil(_10664 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _10664);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _10711 = int(_717_fa_retro_b.w + 0.5f);\n    int param = _10711 - 1;\n    float4 _10716 = fa_light_texel(param);\n    int param_1 = _10711;\n    float4 _10721 = fa_light_texel(param_1);\n    int param_2 = _10711 + 1;\n    float4 _10726 = fa_light_texel(param_2);\n    int param_3 = _10711 + 2;\n    float4 _10731 = fa_light_texel(param_3);\n    int param_4 = _10711 + 3;\n    float4 _10736 = fa_light_texel(param_4);\n    int param_5 = _10711 + 4;\n    float4 _10741 = fa_light_texel(param_5);\n    float4 _10747 = float4(world, 1.0f);\n    float _10754 = dot(_10721, _10747);\n    float3 _10761 = ddx(world);\n    float3 _10764 = ddy(world);\n    float2 _10769 = _10736.xy;\n    float2 _10772 = (float3(dot(_10716, _10747), _10754, dot(_10726, _10747)).xz * _10769) + 0.5f.xx;\n    bool _10776 = any(bool2(_10772.x < 0.0f.xx.x, _10772.y < 0.0f.xx.y));\n    bool _10783;\n    if (!_10776)\n    {\n        _10783 = any(bool2(_10772.x > 1.0f.xx.x, _10772.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _10783 = _10776;\n    }\n    if (_10783)\n    {\n        return;\n    }\n    float3 _10789 = _10716.xyz;\n    float3 _10793 = _10726.xyz;\n    float2 _10801 = _10731.yz;\n    float2 _10802 = (float2(dot(_10789, _10761), dot(_10793, _10761)) * _10769) * _10801;\n    float2 _10818 = (float2(dot(_10789, _10764), dot(_10793, _10764)) * _10769) * _10801;\n    float _10822 = dot(_10802, _10802);\n    float _10826 = dot(_10818, _10818);\n    float4 param_6 = _10731;\n    int param_7 = int(_10731.x + 0.5f);\n    float2 param_8 = _10772;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_10822, _10826), max(_10822, _10826) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _10736.z - 1.0f));\n    float4 _10859 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _10864 = _10859.xy - 0.5f.xx;\n    float2 _10867 = floor(_10864);\n    int2 _10868 = int2(_10867);\n    float2 _10879 = _10864 - _10867;\n    float4 _10886 = fa_emissive_tex.Load(int3(_10868, 0));\n    float4 _10894 = fa_emissive_tex.Load(int3(_10868 + int2(1, 0), 0));\n    float4 _10902 = fa_emissive_tex.Load(int3(_10868 + int2(0, 1), 0));\n    float4 _10910 = fa_emissive_tex.Load(int3(_10868 + int2(1, 1), 0));\n    int2 _10917 = _10868 + int2(int(_10731.w + 0.5f), 0);\n    float4 _10919 = fa_emissive_tex.Load(int3(_10917, 0));\n    float4 _10929 = fa_emissive_tex.Load(int3(_10917 + int2(1, 0), 0));\n    float4 _10939 = fa_emissive_tex.Load(int3(_10917 + int2(0, 1), 0));\n    float4 _10949 = fa_emissive_tex.Load(int3(_10917 + int2(1, 1), 0));\n    float _10960 = ((_10886.w * 65280.0f) + (_10919.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10969 = ((_10894.w * 65280.0f) + (_10929.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10978 = ((_10902.w * 65280.0f) + (_10939.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10987 = ((_10910.w * 65280.0f) + (_10949.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10994 = _10879.x;\n    float _11002 = _10879.y;\n    float _11005 = _10741.y;\n    float _11020 = 1.0f - smoothstep(0.0f, _717_fa_leaf_b.w, (_10754 - (_10741.x + (lerp(lerp(_10960, _10969, _10994), lerp(_10978, _10987, _10994), _11002) * _11005))) * _10741.z);\n    if (_11020 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11031 = _10994.xxxx;\n    float4 _11041 = _11002.xxxx;\n    float4 _11042 = lerp(lerp(_10886, _10894, _11031), lerp(_10902, _10910, _11031), _11041);\n    float4 _11059 = lerp(lerp(_10919, _10929, _11031), lerp(_10939, _10949, _11031), _11041);\n    float2 _11069 = 1.0f.xx / max(_10769 * _10859.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11107 = (_11059.xy * 2.0f) - 1.0f.xx;\n    float3 _11127 = (normalize(float3(-((lerp(_10969 - _10960, _10987 - _10978, _11002) * _11005) / _11069.x), 1.0f, -((lerp(_10978 - _10960, _10987 - _10969, _10994) * _11005) / _11069.y))) * sqrt(max(1.0f - dot(_11107, _11107), 0.0f))) + float3(_11107.x, 0.0f, _11107.y);\n    float3 _11152;\n    if (_10736.w > 0.5f)\n    {\n        float3 param_10 = _11042.xyz;\n        float param_11 = 1.0f;\n        float3 _11159 = fa_tex_fix(param_10, param_11);\n        _11152 = _11159;\n    }\n    else\n    {\n        _11152 = _11042.xyz;\n    }\n    float3 _11165 = _11020.xxx;\n    s.albedo = lerp(s.albedo, _11152, _11165);\n    s.normal = normalize(lerp(s.normal, normalize(((_10789 * _11127.x) + (_10721.xyz * _11127.y)) + (_10793 * _11127.z)), _11165));\n    s.roughness = lerp(s.roughness, _11059.z, _11020);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1885 = rect.zw - rect.xy;\n    float2 _1889 = _1885 * atlas;\n    float2 _1893 = ddx * _1889;\n    float2 _1897 = ddy * _1889;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1885), clamp(0.5f * log2(max(max(dot(_1893, _1893), dot(_1897, _1897)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1930 = _717_fa_counts.y < 0.5f;\n    bool _1937;\n    if (!_1930)\n    {\n        _1937 = _717_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1937 = _1930;\n    }\n    if (_1937)\n    {\n        return;\n    }\n    float3 _1943 = ddx(world_pos);\n    float3 _1946 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1950 = fa_cluster_texel(param);\n    int _1954 = int(_1950.w);\n    if (_1954 < 1)\n    {\n        return;\n    }\n    int _1964 = int(_717_fa_counts.y + 0.5f);\n    int param_1 = _1964;\n    float4 _1968 = fa_light_texel(param_1);\n    float2 _1971 = _1968.yz;\n    int _1975 = int(_1968.w);\n    int param_2 = _1964 + 1;\n    float4 _1980 = fa_light_texel(param_2);\n    float _1981 = _1980.x;\n    int _1987 = int(_717_fa_counts.w + 0.5f) - 1;\n    int _1991 = int(_1950.z);\n    float3 _2256;\n    for (int k = 0; k < _1954; k++)\n    {\n        int _2004 = _1991 + k;\n        int param_3 = _1975 + (_2004 >> 2);\n        int _2021 = (_1964 + 2) + (int(fa_light_texel(param_3)[_2004 & 3]) * 7);\n        int param_4 = _2021 + 6;\n        float4 _2026 = fa_light_texel(param_4);\n        if (((int(_2026.w + 0.5f) >> _1987) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2021;\n        float4 _2041 = fa_light_texel(param_5);\n        int param_6 = _2021 + 1;\n        float4 _2046 = fa_light_texel(param_6);\n        int param_7 = _2021 + 2;\n        float4 _2051 = fa_light_texel(param_7);\n        float3 _2054 = _2041.xyz;\n        float _2059 = dot(_2054, world_pos) + _2041.w;\n        float3 _2061 = _2046.xyz;\n        float _2066 = dot(_2061, world_pos) + _2046.w;\n        float3 _2068 = _2051.xyz;\n        float _2073 = dot(_2068, world_pos) + _2051.w;\n        bool _2078 = abs(_2059) > 0.5f;\n        bool _2086;\n        if (!_2078)\n        {\n            _2086 = abs(_2066) > 0.5f;\n        }\n        else\n        {\n            _2086 = _2078;\n        }\n        bool _2094;\n        if (!_2086)\n        {\n            _2094 = abs(_2073) > 0.5f;\n        }\n        else\n        {\n            _2094 = _2086;\n        }\n        if (_2094)\n        {\n            continue;\n        }\n        float _2109 = clamp(dot(geo_normal, normalize(_2068)) * _2026.z, 0.0f, 1.0f);\n        if (_2109 <= 0.0f)\n        {\n            continue;\n        }\n        float _2129 = (clamp((0.5f - abs(_2073)) * 10.0f, 0.0f, 1.0f) * _2109) * _2026.x;\n        float2 _2137 = float2(_2059 + 0.5f, 0.5f - _2066);\n        float2 _2147 = float2(dot(_2054, _1943), dot(_2061, _1943));\n        float2 _2157 = float2(dot(_2054, _1946), dot(_2061, _1946));\n        int param_8 = _2021 + 5;\n        float4 _2162 = fa_light_texel(param_8);\n        int param_9 = _2021 + 3;\n        float4 _2167 = fa_light_texel(param_9);\n        int param_10 = _2021 + 4;\n        float4 _2172 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2162.xyz;\n        bool _2182 = _2167.z > _2167.x;\n        if (_2182)\n        {\n            float4 param_11 = _2167;\n            float2 param_12 = _2137;\n            float2 param_13 = _1971;\n            float2 param_14 = _2147;\n            float2 param_15 = _2157;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1981 > 0.5f) && (_1981 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2208 = fa_dc_to_linear(param_16);\n                float4 _12211 = tx;\n                _12211.x = _2208.x;\n                _12211.y = _2208.y;\n                _12211.z = _2208.z;\n                tx = _12211;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2129 * tex_a) * _2162.w, 0.0f, 1.0f).xxx);\n        if (_2172.z > _2172.x)\n        {\n            float4 param_17 = _2172;\n            float2 param_18 = _2137;\n            float2 param_19 = _1971;\n            float2 param_20 = _2147;\n            float2 param_21 = _2157;\n            float4 _2252 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1981 > 1.5f)\n            {\n                float3 param_22 = _2252.xyz;\n                float3 _2262 = fa_dc_to_srgb(param_22);\n                _2256 = _2262;\n            }\n            else\n            {\n                _2256 = _2252.xyz;\n            }\n            float3 _2271 = (_2256 * 2.0f) - 1.0f.xxx;\n            float2 _2276 = _2271.xy * _2026.y;\n            float3 _2298 = (normalize(_2054) * _2276.x) + (normalize(_2061) * _2276.y);\n            float3 _2301 = normalize(normal);\n            normal = normalize(lerp(_2301, normalize((_2301 * max(_2271.z, 0.0500000007450580596923828125f)) + (_2298 - (_2301 * dot(_2301, _2298)))), clamp(_2129 * (_2182 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8000 = ix < org.x;\n    bool _8009;\n    if (!_8000)\n    {\n        _8009 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8009 = _8000;\n    }\n    bool _8017;\n    if (!_8009)\n    {\n        _8017 = iz < org.y;\n    }\n    else\n    {\n        _8017 = _8009;\n    }\n    bool _8026;\n    if (!_8017)\n    {\n        _8026 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8026 = _8017;\n    }\n    if (_8026)\n    {\n        return 0.0f;\n    }\n    int _8036 = ((ix & 31) * 32) + (iz & 31);\n    int _8041 = base + (_8036 >> 2);\n    float4 _8052 = fa_light_tex.Load(int3(int2(_8041 & 1023, _8041 >> 10), 0));\n    int _8055 = _8036 & 3;\n    float _8059;\n    if (_8055 == 0)\n    {\n        _8059 = _8052.x;\n    }\n    else\n    {\n        float _8067;\n        if (_8055 == 1)\n        {\n            _8067 = _8052.y;\n        }\n        else\n        {\n            float _8075;\n            if (_8055 == 2)\n            {\n                _8075 = _8052.z;\n            }\n            else\n            {\n                _8075 = _8052.w;\n            }\n            _8067 = _8075;\n        }\n        _8059 = _8067;\n    }\n    return float(y < (_8059 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_717_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8105 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8110 = _8105.xz - 0.5f.xx;\n    float2 _8113 = floor(_8110);\n    float2 _8117 = _8110 - _8113;\n    int _8121 = int(_8113.x);\n    int _8125 = int(_8113.y);\n    int _8129 = int(_717_fa_weather3.x);\n    int2 _8137 = int2(int(_717_fa_weather3.y), int(_717_fa_weather3.z));\n    int param = _8121;\n    int param_1 = _8125;\n    float _8145 = _8105.y;\n    float param_2 = _8145;\n    int param_3 = _8129;\n    int2 param_4 = _8137;\n    int _8153 = _8121 + 1;\n    int param_5 = _8153;\n    int param_6 = _8125;\n    float param_7 = _8145;\n    int param_8 = _8129;\n    int2 param_9 = _8137;\n    int _8167 = _8125 + 1;\n    int param_10 = _8121;\n    int param_11 = _8167;\n    float param_12 = _8145;\n    int param_13 = _8129;\n    int2 param_14 = _8137;\n    int param_15 = _8153;\n    int param_16 = _8167;\n    float param_17 = _8145;\n    int param_18 = _8129;\n    int2 param_19 = _8137;\n    float _8197 = _8117.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8197), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8197), _8117.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _717_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7787 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7797 = _7787 + dot(_7787, _7787.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7797.x + _7797.y) * _7797.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7811 = floor(p);\n    float2 _7814 = frac(p);\n    float2 _7822 = (_7814 * _7814) * (3.0f.xx - (_7814 * 2.0f));\n    float2 _7827 = mod(_7811, period.xx);\n    float2 _7834 = mod(_7811 + 1.0f.xx, period.xx);\n    float2 param = _7827;\n    float2 param_1 = float2(_7834.x, _7827.y);\n    float _7846 = _7822.x;\n    float2 param_2 = float2(_7827.x, _7834.y);\n    float2 param_3 = _7834;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7846), lerp(fa_hash21(param_2), fa_hash21(param_3), _7846), _7822.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7889 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7889 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7897 = xz * 3.0f;\n    float2 _7903 = mod(floor(_7897), 3840.0f.xx);\n    float2 param = _7903 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7921 = frac(_7897) - 0.5f.xx;\n    float2 param_1 = _7903 + 3.0f.xx;\n    float2 param_2 = _7903 + 29.0f.xx;\n    float2 _7939 = _7921 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7903 + 17.0f.xx;\n    float _7951 = frac((_717_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7954 = length(_7939);\n    float _7959 = _7954 - (_7951 * 0.3499999940395355224609375f);\n    return (_7939 / max(_7954, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7959 * 70.0f) * (((1.0f - _7951) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7959)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7921.x), abs(_7921.y))))) * _7889);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8213 = clamp(_717_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8213;\n    float _8217 = clamp(_717_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8217;\n    float _8221 = clamp(_717_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8221;\n    if (((_8213 <= 0.0f) && (_8217 <= 0.0f)) && (_8221 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8239 = 1.0f - fa_shelter(param);\n    float _8241 = wet;\n    float _8242 = _8241 * _8239;\n    wet = _8242;\n    float _8244 = snow;\n    float _8245 = _8244 * _8239;\n    snow = _8245;\n    float _8247 = pud;\n    float _8248 = _8247 * _8239;\n    pud = _8248;\n    if (((_8242 <= 0.0f) && (_8245 <= 0.0f)) && (_8248 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8263 = s.normal;\n    float _8267 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8263).y);\n    float _8270 = s.metallic;\n    float _8272 = 1.0f - clamp(_8270, 0.0f, 1.0f);\n    float _8276 = 1.0f - _8267;\n    float _8277 = wet * _8276;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8277) * _8272));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8277);\n    float _8300 = (0.300000011920928955078125f * _8277) * _8272;\n    if (_8300 > s.clearcoat)\n    {\n        s.clearcoat = _8300;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8313;\n    if (pud > 0.0f)\n    {\n        _8313 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8313 = 0.0f;\n    }\n    if (_8313 > 0.0f)\n    {\n        float2 _8331 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8331 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8331 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8365 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8313) * _8276;\n        if (_8365 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8365.xxx);\n            float _8380 = clamp(_717_fa_weather2.x, 0.0f, 1.0f);\n            if (_8380 > 0.0f)\n            {\n                float2 param_5 = _8331;\n                float param_6 = _8380;\n                float param_7 = fa_footprint;\n                float2 _8392 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8392.x, 0.0f, _8392.y) * _8365);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8365));\n            s.metallic *= (1.0f - _8365);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8365);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8365);\n            s.clearcoat = max(s.clearcoat, _8365);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_717_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8267 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8276;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8267);\n    s.clearcoat *= _8276;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9100 = float(3 << rootLevel);\n    float span = _9100;\n    float3 _9106 = floor(rel / _9100.xxx);\n    bool _9109 = any(bool3(_9106.x < 0.0f.xxx.x, _9106.y < 0.0f.xxx.y, _9106.z < 0.0f.xxx.z));\n    bool _9117;\n    if (!_9109)\n    {\n        _9117 = any(bool3(_9106.x >= dims.x, _9106.y >= dims.y, _9106.z >= dims.z));\n    }\n    else\n    {\n        _9117 = _9109;\n    }\n    if (_9117)\n    {\n        return 0;\n    }\n    int _9137 = int((_9106.x + (dims.x * (_9106.y + (dims.y * _9106.z)))) + 0.5f);\n    int param = base + (_9137 / 4);\n    int code = int(fa_light_texel(param)[_9137 & 3]);\n    float3 org = _9106 * span;\n    int _9155 = rootLevel + 2;\n    for (int k = 0; (k < _9155) && (code > 0); k++)\n    {\n        float _9168 = span;\n        float _9169 = _9168 * 0.5f;\n        span = _9169;\n        float3 _9171 = org;\n        float3 _9176 = step(_9171 + _9169.xxx, rel);\n        org = _9171 + (_9176 * _9169);\n        int _9194 = int(((_9176.x + (2.0f * _9176.y)) + (4.0f * _9176.z)) + 0.5f);\n        int param_1 = (base + code) + (_9194 / 4);\n        code = int(fa_light_texel(param_1)[_9194 & 3]);\n    }\n    int _9211;\n    if (code < 0)\n    {\n        _9211 = -code;\n    }\n    else\n    {\n        _9211 = 0;\n    }\n    return _9211;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5600_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5600_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5561 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5564 = _5561.x;\n    float _5566 = _5561.z;\n    float2 e = float2(_5564, _5566);\n    if (_5561.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5566)) * ((_5564 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5564)) * ((_5566 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9226 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9234 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9242 = fa_light_texel(param_2);\n    float _9246 = max(_9226.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9254 = (fa_world_pos - _9226.xyz) / _9246.xxx;\n    int _9261 = region + int(_9242.x + 0.5f);\n    int param_3 = _9261;\n    float3 param_4 = _9254;\n    float3 param_5 = _9234.xyz;\n    int param_6 = int(_9234.w + 0.5f);\n    int _9275 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9275 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9289 = _9254 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9293 = _9261 + _9275;\n    int param_7 = _9293;\n    float4 _9295 = fa_light_texel(param_7);\n    bool _9299 = _9295.x < 0.0f;\n    int _9302;\n    if (_9299)\n    {\n        _9302 = min(int(_9295.y + 0.5f), 8);\n    }\n    else\n    {\n        _9302 = 1;\n    }\n    float _9316 = 0.3257350027561187744140625f * n.y;\n    float _9320 = 0.3257350027561187744140625f * n.z;\n    float _9324 = 0.3257350027561187744140625f * n.x;\n    float _9331 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9338 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9347 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9354 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9367 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9377 = 8 + int(_9242.w);\n    int _9389;\n    float _9545;\n    float _9558;\n    float _9572;\n    for (int i = 0; i < _9302; i++)\n    {\n        if (_9299)\n        {\n            int param_8 = (_9293 + 1) + (i / 4);\n            _9389 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9389 = _9275;\n        }\n        float4 brick = _9295;\n        if (_9299)\n        {\n            int param_9 = _9261 + _9389;\n            brick = fa_light_texel(param_9);\n        }\n        int _9422 = int(brick.x + 0.5f);\n        int _9425 = _9422 & 15;\n        float _9429 = float(1 << _9425);\n        bool _9432 = !_9299;\n        bool _9438;\n        if (_9432)\n        {\n            _9438 = (_9422 & 16) != 0;\n        }\n        else\n        {\n            _9438 = _9432;\n        }\n        bool _9442 = (_9422 & 32) != 0;\n        float3 spot = _9254;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9299)\n        {\n            float3 _9451 = spot;\n            float3 _9460 = clamp(_9451, brick.yzw, brick.yzw + (3.0f * _9429).xxx);\n            float _9467 = 1.0f - (length(_9451 - _9460) / _9429);\n            within = _9467;\n            spot = _9460;\n            if (!(_9467 > 0.0f))\n            {\n                continue;\n            }\n            float _9477 = 1.0f - within;\n            pull = within / max(_9477 * _9477, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9246 * _9429;\n            info.x = float(_9425);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9504 = (spot - brick.yzw) / _9429.xxx;\n        float3 _9507 = floor(_9504);\n        float3 _9508 = clamp(_9507, 0.0f.xxx, 2.0f.xxx);\n        float3 _9513 = clamp(_9504 - _9508, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9377; k++)\n        {\n            float _9531 = float(k & 1);\n            float _9535 = float((k >> 1) & 1);\n            float _9539 = float((k >> 2) & 1);\n            if (_9531 > 0.5f)\n            {\n                _9545 = _9513.x;\n            }\n            else\n            {\n                _9545 = 1.0f - _9513.x;\n            }\n            if (_9535 > 0.5f)\n            {\n                _9558 = _9513.y;\n            }\n            else\n            {\n                _9558 = 1.0f - _9513.y;\n            }\n            if (_9539 > 0.5f)\n            {\n                _9572 = _9513.z;\n            }\n            else\n            {\n                _9572 = 1.0f - _9513.z;\n            }\n            float w = (_9545 * _9558) * _9572;\n            float3 _9586 = _9508 + float3(_9531, _9535, _9539);\n            int _9599 = int(((_9586.x + (4.0f * _9586.y)) + (16.0f * _9586.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9261 + _9389) + 1) + (_9599 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9619 = int(blocks[_9599 & 3]);\n            if (_9619 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9619 < 0))\n            {\n                continue;\n            }\n            float2 _9646 = float2(float(_9619 % 102) * 10.0f, 1024.0f + (float(_9619 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9442)\n            {\n                float2 param_11 = _9646 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9669 = ((_9289 - (brick.yzw + (_9586 * _9429))) * _9246) - moved;\n            float _9672 = length(_9669);\n            if (_9672 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9681 = _9669 / _9672.xxx;\n                float _9688 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9681, n)) * 0.5f);\n                w *= (_9688 * _9688);\n                if (!_9438)\n                {\n                    float3 param_12 = _9681;\n                    float2 param_13 = (_9646 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9709 = fa_gi_fetch(param_13);\n                    float _9716 = min(_9672 / _9242.y, 1.0f);\n                    float _9719 = _9709.x;\n                    if (_9716 > _9719)\n                    {\n                        float _9732 = max(_9709.y - (_9719 * _9719), 0.0f);\n                        float _9737 = _9716 - _9719;\n                        float _9746 = _9732 / max(_9732 + (_9737 * _9737), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9746 * _9746) * _9746);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9646 + float2(0.5f, 10.5f);\n            float4 _9766 = fa_gi_fetch(param_14);\n            float2 param_15 = _9646 + float2(1.5f, 10.5f);\n            float4 _9771 = fa_gi_fetch(param_15);\n            float2 param_16 = _9646 + float2(2.5f, 10.5f);\n            float4 _9776 = fa_gi_fetch(param_16);\n            float2 param_17 = _9646 + float2(3.5f, 10.5f);\n            float4 _9781 = fa_gi_fetch(param_17);\n            float2 param_18 = _9646 + float2(4.5f, 10.5f);\n            float4 _9786 = fa_gi_fetch(param_18);\n            float2 param_19 = _9646 + float2(5.5f, 10.5f);\n            float4 _9791 = fa_gi_fetch(param_19);\n            float2 param_20 = _9646 + float2(6.5f, 10.5f);\n            here += ((((((((((_9766.xyz * 0.2820948064327239990234375f) + (float3(_9766.w, _9771.xy) * _9316)) + (float3(_9771.zw, _9776.x) * _9320)) + (_9776.yzw * _9324)) + (_9781.xyz * _9331)) + (float3(_9781.w, _9786.xy) * _9338)) + (float3(_9786.zw, _9791.x) * _9347)) + (_9791.yzw * _9354)) + (fa_gi_fetch(param_20).xyz * _9367)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9882 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9882 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9882 / total));\n        weights += _9882;\n        if (_9432 || (_9882 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9507, 1.0f.xxx), 2.0f);\n        }\n        if (_9299 && (_9882 > strongest))\n        {\n            strongest = _9882;\n            spacing = _9246 * _9429;\n            info.x = float(_9425);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9242.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9956 = !moving;\n    bool _9963;\n    if (_9956)\n    {\n        _9963 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9963 = _9956;\n    }\n    if (_9963)\n    {\n        return;\n    }\n    float4 _9968 = slot;\n    float _9970 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9968;\n    spacing = _9970;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9979 = left * layer.w;\n    bool _9982 = !(left > 0.001000000047497451305389404296875f);\n    bool _9989;\n    if (!_9982)\n    {\n        _9989 = !(_9979 > 0.0f);\n    }\n    else\n    {\n        _9989 = _9982;\n    }\n    if (_9989)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9979);\n    left -= _9979;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10007 = int(_717_fa_pv.x + 0.5f);\n    int _10012 = int(_717_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10012) && (i < 8); i++)\n    {\n        int param = _10007;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10055 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10055;\n        if (!(_10055.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10012 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_717_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5541 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5541;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_717_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5657 = (1.0f - _717_fa_rpa_tile.w) - _717_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5662 = _717_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5657 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5662)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _717_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5657;\n            }\n        }\n        else\n        {\n            amb = _717_fa_ambient.xyz * _5657;\n        }\n    }\n    bool _5713 = _717_fa_rpa_tile.w > 0.0f;\n    if (_5713)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _717_fa_rpa_tile.xy;\n            float param_4 = _717_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _717_fa_rpa_tile.w);\n        }\n    }\n    bool _5744 = _717_fa_rpb_tile.w > 0.0f;\n    if (_5744)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _717_fa_rpb_tile.xy;\n            float param_7 = _717_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _717_fa_rpb_tile.w);\n        }\n    }\n    if ((_5662 || _5713) || _5744)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8481 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8486 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8491 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8496 = fa_light_texel(param_3);\n    bool _8499 = _8496.z < 0.5f;\n    bool _8507;\n    if (!_8499)\n    {\n        _8507 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8507 = _8499;\n    }\n    if (_8507)\n    {\n        return 0.0f.xxx;\n    }\n    float _8514 = max(_8481.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8517 = _8486.xyz;\n    float3 _8521 = _8481.xyz;\n    float3 _8525 = (fa_world_pos - _8521) / _8514.xxx;\n    float3 _8534 = min(_8525 + 0.5f.xxx, (_8517 - 0.5f.xxx) - _8525);\n    float _8543 = min(_8534.x, min(_8534.y, _8534.z));\n    if (!(_8543 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8558 = _8517 - 1.0f.xxx;\n    float3 _8559 = clamp(_8525, 0.0f.xxx, _8558);\n    float3 _8567 = min(floor(_8559), max(_8517 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8571 = _8559 - _8567;\n    float3 _8583 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8514));\n    int _8588 = int(_8491.y + 0.5f);\n    float _8593 = 0.3257350027561187744140625f * n.y;\n    float _8597 = 0.3257350027561187744140625f * n.z;\n    float _8601 = 0.3257350027561187744140625f * n.x;\n    float _8608 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8615 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8624 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8631 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8644 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8651 = 8 + int(_8496.w);\n    float _8678;\n    float _8691;\n    float _8705;\n    for (int k = 0; k < _8651; k++)\n    {\n        float _8664 = float(k & 1);\n        float _8668 = float((k >> 1) & 1);\n        float _8672 = float((k >> 2) & 1);\n        if (_8664 > 0.5f)\n        {\n            _8678 = _8571.x;\n        }\n        else\n        {\n            _8678 = 1.0f - _8571.x;\n        }\n        if (_8668 > 0.5f)\n        {\n            _8691 = _8571.y;\n        }\n        else\n        {\n            _8691 = 1.0f - _8571.y;\n        }\n        if (_8672 > 0.5f)\n        {\n            _8705 = _8571.z;\n        }\n        else\n        {\n            _8705 = 1.0f - _8571.z;\n        }\n        float _8715 = (_8678 * _8691) * _8705;\n        if (!(_8715 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8728 = min(_8567 + float3(_8664, _8668, _8672), _8558);\n        int _8748 = int(((_8491.x + _8728.x) + (_8486.x * (_8728.y + (_8486.y * _8728.z)))) + 0.5f);\n        float2 _8762 = float2(float(_8748 % _8588) * 10.0f, 1024.0f + (float(_8748 / _8588) * 11.0f));\n        float2 param_4 = _8762 + float2(9.5f, 10.5f);\n        float4 _8770 = fa_gi_fetch(param_4);\n        bool _8773 = _8770.y < 0.5f;\n        bool _8782;\n        if (!_8773)\n        {\n            _8782 = _8770.x > _8496.y;\n        }\n        else\n        {\n            _8782 = _8773;\n        }\n        if (_8782)\n        {\n            continue;\n        }\n        float3 _8794 = _8583 - (_8521 + (_8728 * _8514));\n        float _8797 = length(_8794);\n        float3 _8803 = _8794 / max(_8797, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8813 = max(9.9999997473787516355514526367188e-05f, (dot(-_8803, n) + 1.0f) * 0.5f);\n        float w = _8715 * (_8813 * _8813);\n        float3 param_5 = _8803;\n        float2 param_6 = (_8762 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8833 = fa_gi_fetch(param_6);\n        float _8840 = _8797 / max(_8491.z, 9.9999997473787516355514526367188e-05f);\n        float _8843 = _8833.x;\n        if (_8840 > _8843)\n        {\n            float _8856 = max(_8833.y - (_8843 * _8843), 0.0f);\n            float _8861 = _8840 - _8843;\n            float _8870 = _8856 / max(_8856 + (_8861 * _8861), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8870 * _8870) * _8870);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8762 + float2(0.5f, 10.5f);\n        float2 param_8 = _8762 + float2(1.5f, 10.5f);\n        float2 param_9 = _8762 + float2(2.5f, 10.5f);\n        float2 param_10 = _8762 + float2(3.5f, 10.5f);\n        float2 param_11 = _8762 + float2(4.5f, 10.5f);\n        float2 param_12 = _8762 + float2(5.5f, 10.5f);\n        float2 param_13 = _8762 + float2(6.5f, 10.5f);\n        float2 param_14 = _8762 + float2(7.5f, 10.5f);\n        float2 param_15 = _8762 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8593)) + (fa_gi_fetch(param_9).xyz * _8597)) + (fa_gi_fetch(param_10).xyz * _8601)) + (fa_gi_fetch(param_11).xyz * _8608)) + (fa_gi_fetch(param_12).xyz * _8615)) + (fa_gi_fetch(param_13).xyz * _8624)) + (fa_gi_fetch(param_14).xyz * _8631)) + (fa_gi_fetch(param_15).xyz * _8644)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8543 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8997;\n    if (_717_fa_gi.z > 0.5f)\n    {\n        _8997 = _8496.x;\n    }\n    else\n    {\n        _8997 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8491.w * _8997);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _9017 = _717_fa_stereo_px.x > 0.0f;\n    bool _9025;\n    if (_9017)\n    {\n        _9025 = gl_FragCoord.x >= _717_fa_stereo_px.x;\n    }\n    else\n    {\n        _9025 = _9017;\n    }\n    float4 _9026;\n    if (_9025)\n    {\n        _9026 = _717_fa_camera_pos_r;\n    }\n    else\n    {\n        _9026 = _717_fa_camera_pos;\n    }\n    float3 _9038 = normalize(_9026.xyz - fa_world_pos);\n    int _9043 = int(_717_fa_gi.x + 0.5f);\n    int _9048 = int(_717_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9048) && (k < 8); k++)\n    {\n        int param = _9043 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9038;\n        float3 _9073 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9078 = param_3 * left;\n        acc += (_9073 * _9078);\n        left -= _9078;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10356 = 1.0f - fa_pv_cover;\n    float left = _10356;\n    if ((_717_fa_gi.y > 0.5f) && (_10356 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10371 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10371;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_717_fa_gi_px.x > 0.5f)\n    {\n        float4 _10412 = float4(fa_world_pos, 1.0f);\n        float2 _10431 = float2(dot(_717_fa_ct_vpx, _10412), dot(_717_fa_ct_vpy, _10412)) / max(dot(_717_fa_ct_vpw, _10412), 9.9999997473787516355514526367188e-05f).xx;\n        float _10440;\n        if (_717_fa_ct_a.y > 0.5f)\n        {\n            _10440 = (_10431.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10440 = 0.5f - (_10431.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10431.x * 0.5f) + 0.5f, _10440) * _717_fa_ct_a.zw), int2(0, 0), int2(_717_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_717_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _717_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_717_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_717_fa_cl_info.x) + int(_717_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_717_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6071;\n    if (fa_lm.z > 0.5f)\n    {\n        _6071 = 0.0f;\n    }\n    else\n    {\n        _6071 = (1.0f - clamp(_717_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6087 = _717_fa_gi_px.y > 0.5f;\n    if ((_6071 >= 1.0f) && (!_6087))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6102 = fa_light_texel(param_1);\n    bool _6117;\n    if (_6087)\n    {\n        _6117 = (int(_6102.y + 0.5f) & (int(_717_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6117 = _6087;\n    }\n    if (_6117)\n    {\n        return 0.0f;\n    }\n    bool _6122 = _6071 < 1.0f;\n    bool _6128;\n    if (_6122)\n    {\n        _6128 = _6102.w > 0.5f;\n    }\n    else\n    {\n        _6128 = _6122;\n    }\n    return _6128 ? _6071 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _884 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _897 = (c - (ru * hx)) - p;\n        float3 _903 = ru * (2.0f * hx);\n        float _909 = max(dot(_903, _903), 9.9999999392252902907785028219223e-09f);\n        float _913 = dot(_897, _903);\n        float t = clamp((-_913) / _909, 0.0f, 1.0f);\n        if (_884)\n        {\n            float _928 = dot(r, _903);\n            float _934 = _909 - (_928 * _928);\n            if (abs(_934) > (9.9999997473787516355514526367188e-06f * _909))\n            {\n                t = clamp(((dot(r, _897) * _928) - _913) / _934, 0.0f, 1.0f);\n            }\n        }\n        return (p + _897) + (_903 * t);\n    }\n    float3 q = p;\n    float _966 = dot(r, axis);\n    bool _974;\n    if (_884)\n    {\n        _974 = abs(_966) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _974 = _884;\n    }\n    if (_974)\n    {\n        float _984 = dot(c - p, axis) / _966;\n        if (_984 > 0.0f)\n        {\n            q = p + (r * _984);\n        }\n    }\n    float3 _997 = q - c;\n    float2 xy = float2(dot(_997, ru), dot(_997, uu));\n    if (shape > 0.5f)\n    {\n        float _1012 = length(xy);\n        if (_1012 > hx)\n        {\n            xy *= (hx / _1012);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _765_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _765_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _803 = dot(d, right);\n    float _807 = dot(d, up);\n    float _818;\n    if (((_803 * _803) + (_807 * _807)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _818 = atan2(_807, _803) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _818 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_818 - floor(_818)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _590 = abs(d);\n    float _592 = _590.x;\n    float _594 = _590.y;\n    bool _595 = _592 >= _594;\n    bool _603;\n    if (_595)\n    {\n        _603 = _592 >= _590.z;\n    }\n    else\n    {\n        _603 = _595;\n    }\n    int _604;\n    if (_603)\n    {\n        _604 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _617;\n        if (_594 >= _590.z)\n        {\n            _617 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _617 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _604 = _617;\n    }\n    return _604;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1050 = fa_light_base(param);\n    bool _1054 = _717_fa_ambient.w > 4.5f;\n    int param_1 = _1050;\n    float4 _1058 = fa_light_texel(param_1);\n    int param_2 = _1050 + 1;\n    float4 _1063 = fa_light_texel(param_2);\n    float _1066 = _1063.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1076 = _1054 && (_1066 > 2.5f);\n    fa_light_is_area = _1076;\n    bool _1078 = _1066 < 0.5f;\n    float3 l;\n    if (_1078)\n    {\n        l = normalize(_1058.xyz);\n        if (_1054)\n        {\n            int param_3 = _1050 + 6;\n            float4 _1092 = fa_light_texel(param_3);\n            if (_1092.z > 0.5f)\n            {\n                int param_4 = _1050 + 4;\n                float4 _1102 = fa_light_texel(param_4);\n                int param_5 = _1050 + 5;\n                float4 _1107 = fa_light_texel(param_5);\n                float2 param_6 = _1092.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1102.xyz) * _1102.w, (-dot(world_pos, _1107.xyz)) * _1107.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1137 = _1058.xyz;\n        float3 _1139 = _1137 - world_pos;\n        float3 to_light = _1139;\n        float _1142 = length(_1139);\n        float reach = _1142;\n        bool front = true;\n        if (_1076)\n        {\n            int param_8 = _1050 + 7;\n            reach = max(_1142 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1050 + 4;\n            float4 _1166 = fa_light_texel(param_9);\n            int param_10 = _1050 + 5;\n            float4 _1171 = fa_light_texel(param_10);\n            int param_11 = _1050 + 6;\n            float4 _1176 = fa_light_texel(param_11);\n            float _1177 = _1176.w;\n            int param_12 = _1050 + 2;\n            float3 _1184 = normalize(fa_light_texel(param_12).xyz);\n            bool _1186 = _1177 > 1.5f;\n            bool _1194;\n            if (!_1186)\n            {\n                _1194 = dot(_1184, to_light) < 0.0f;\n            }\n            else\n            {\n                _1194 = _1186;\n            }\n            front = _1194;\n            float3 r = 0.0f.xxx;\n            bool _1200 = _717_fa_stereo_px.x > 0.0f;\n            bool _1211;\n            if (_1200)\n            {\n                _1211 = gl_FragCoord.x >= _717_fa_stereo_px.x;\n            }\n            else\n            {\n                _1211 = _1200;\n            }\n            float4 _1212;\n            if (_1211)\n            {\n                _1212 = _717_fa_camera_pos_r;\n            }\n            else\n            {\n                _1212 = _717_fa_camera_pos;\n            }\n            float3 _1225 = _1212.xyz - world_pos;\n            bool _1229 = dot(n, n) > 0.5f;\n            bool _1237;\n            if (_1229)\n            {\n                _1237 = dot(_1225, _1225) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            if (_1237)\n            {\n                r = reflect(-normalize(_1225), normalize(n));\n            }\n            float3 param_13 = _1137;\n            float3 param_14 = _1184;\n            float3 param_15 = _1166.xyz;\n            float3 param_16 = _1171.xyz;\n            float param_17 = _1166.w;\n            float param_18 = _1171.w;\n            float param_19 = _1177;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1273 = length(to_light);\n        dist = _1273;\n        l = to_light / max(_1273, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1287 = reach / max(_1058.w, 0.001000000047497451305389404296875f);\n        float _1293 = clamp(1.0f - (_1287 * _1287), 0.0f, 1.0f);\n        float _1295;\n        if (front)\n        {\n            _1295 = _1293 * _1293;\n        }\n        else\n        {\n            _1295 = 0.0f;\n        }\n        atten = _1295;\n        bool _1306 = _1066 < 2.5f;\n        if ((_1066 > 1.5f) && _1306)\n        {\n            int param_22 = _1050 + 2;\n            float4 _1314 = fa_light_texel(param_22);\n            float _1324 = _1314.w;\n            int param_23 = _1050 + 3;\n            float4 _1329 = fa_light_texel(param_23);\n            float _1330 = _1329.x;\n            float cos_inner = _1330;\n            if (_1330 > 1.5f)\n            {\n                cos_inner = lerp(_1324, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1324, cos_inner, dot(-l, normalize(_1314.xyz)));\n        }\n        if (_1054 && (_1066 < 1.5f))\n        {\n            int param_24 = _1050 + 6;\n            float4 _1354 = fa_light_texel(param_24);\n            if (_1354.z > 0.5f)\n            {\n                float3 _1362 = -to_light;\n                int param_25 = _1050 + 4;\n                int param_26 = _1050 + 5;\n                float3 _1376 = fa_light_texel(param_25).xyz;\n                float3 _1380 = fa_light_texel(param_26).xyz;\n                float3 _1389 = float3(dot(_1362, _1376), dot(_1362, _1380), dot(_1362, cross(_1376, _1380)));\n                float3 param_27 = _1389;\n                int _1393 = fa_cube_face(param_27);\n                int param_28 = _1393;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1420 = float2(dot(_1389, cross(param_29, param_30)), dot(_1389, param_30)) / max(dot(_1389, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1424 = _1393 / 3;\n                float2 param_31 = _1354.xy + (float2(float(_1393 - (_1424 * 3)), float(_1424)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1420.x), 0.5f - (0.5f * _1420.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1050 + 7;\n            float4 _1454 = fa_light_texel(param_33);\n            if (_1454.z > 0.5f)\n            {\n                int param_34 = _1050 + 2;\n                int param_35 = _1050 + 4;\n                int param_36 = _1050 + 5;\n                float2 param_37 = _1454.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1054 && _1306)\n            {\n                int param_42 = _1050 + 6;\n                float4 _1501 = fa_light_texel(param_42);\n                int param_43 = _1050 + 7;\n                float4 _1506 = fa_light_texel(param_43);\n                bool _1509 = _1501.z > 0.5f;\n                bool _1516;\n                if (!_1509)\n                {\n                    _1516 = _1506.z > 0.5f;\n                }\n                else\n                {\n                    _1516 = _1509;\n                }\n                if (_1516)\n                {\n                    int param_44 = _1050 + 2;\n                    float4 _1523 = fa_light_texel(param_44);\n                    float3 _1527 = normalize(_1523.xyz);\n                    int param_45 = _1050 + 4;\n                    float4 _1532 = fa_light_texel(param_45);\n                    int param_46 = _1050 + 5;\n                    float4 _1537 = fa_light_texel(param_46);\n                    if (_1509)\n                    {\n                        float3 _1545 = -to_light;\n                        float _1552 = _1523.w;\n                        float _1568 = 0.5f / max(dot(_1545, _1527) * (sqrt(max(1.0f - (_1552 * _1552), 0.0f)) / max(_1552, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1501.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1545, _1532.xyz) * _1568), 0.5f - (dot(_1545, _1537.xyz) * _1568));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1506.z > 0.5f)\n                    {\n                        float2 param_49 = _1506.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1527;\n                        float3 param_52 = _1532.xyz;\n                        float3 param_53 = _1537.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12064 = _1063.xyz * atten;\n    if (_1054)\n    {\n        _12064 *= fa_light_tint;\n    }\n    int _1636;\n    if (_1078)\n    {\n        _1636 = 0;\n    }\n    else\n    {\n        _1636 = ((_1066 > 1.5f) && (_1066 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12075 = { l, _12064, atten, 1.0f, dist, _1636 };\n    return _12075;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5031 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5038 = fa_screen_tex.Load(int3(_5031, 0));\n    bool _5041 = _5038.w > 0.5f;\n    bool _5051;\n    if (_5041)\n    {\n        _5051 = abs(d - _5038.x) <= tol;\n    }\n    else\n    {\n        _5051 = _5041;\n    }\n    if (_5051)\n    {\n        best = min(best, mod(floor(_5038.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5031;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3227 = int(face.y + 0.5f);\n    int _3238 = 32 >> _3227;\n    int _3241 = 32 >> ((want < _3227) ? _3227 : want);\n    int n = _3241;\n    float2 _3253 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3265 = int2(clamp(floor(_3253 * float(_3241)), 0.0f.xx, float(_3241 - 1).xx));\n    int2 page = _3265;\n    int _3283 = (((((_3238 * _3238) - (_3241 * _3241)) * 4) / 3) + (_3265.y * _3241)) + _3265.x;\n    int param = int(face.x + 0.5f) + (_3283 >> 2);\n    float4 _3293 = fa_light_texel(param);\n    int _3296 = _3283 & 3;\n    float _3300;\n    if (_3296 == 0)\n    {\n        _3300 = _3293.x;\n    }\n    else\n    {\n        float _3308;\n        if (_3296 == 1)\n        {\n            _3308 = _3293.y;\n        }\n        else\n        {\n            float _3316;\n            if (_3296 == 2)\n            {\n                _3316 = _3293.z;\n            }\n            else\n            {\n                _3316 = _3293.w;\n            }\n            _3308 = _3316;\n        }\n        _3300 = _3308;\n    }\n    if (_3300 < 0.5f)\n    {\n        return -1;\n    }\n    int _3335 = int(_3300 + 0.5f);\n    int _3339 = (_3335 >> 14) & 15;\n    int _3341 = 32 >> _3339;\n    n = _3341;\n    float _3344 = float(_3341);\n    page = int2(clamp(floor(_3253 * _3344), 0.0f.xx, float(_3341 - 1).xx));\n    int _3356 = (_3335 & 16383) - 1;\n    int _3361 = int(_2392_fa_vsm_az.w + 0.5f);\n    float _3372 = ((2.0f * face.z) * q.z) / (_3344 * 128.0f);\n    float _3377;\n    if (biases.y > 0.0f)\n    {\n        _3377 = biases.y;\n    }\n    else\n    {\n        _3377 = 1.5f * _3372;\n    }\n    float3 _3391 = q + (dq * _3377);\n    float _3399 = _3391.z;\n    int _3419 = _3356 / _3361;\n    float2 _3429 = float2(float(_3356 - (_3419 * _3361)), float(_3419)) * 136.0f;\n    uv = ((_3429 + 4.0f.xx) + clamp(((((_3391.xy / ((2.0f * face.z) * max(_3399, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2392_fa_vsm_atlas.xy;\n    rect = float4((_3429 + 0.5f.xx) / _2392_fa_vsm_atlas.xy, (_3429 + 135.5f.xx) / _2392_fa_vsm_atlas.xy);\n    float _3459;\n    if (biases.x > 0.0f)\n    {\n        _3459 = biases.x;\n    }\n    else\n    {\n        _3459 = 1.5f * _3372;\n    }\n    z = float4(_3399 - (_3459 * (1.0f + (0.5f * biases.z))), _3372, (_3372 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3335 >> 18);\n    return _3339;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2439 = fa_shadow_depth(param, param_1);\n    float _2443;\n    if (conv.x < 0.5f)\n    {\n        _2443 = _2439;\n    }\n    else\n    {\n        _2443 = (conv.y * conv.z) / (conv.z - (_2439 * (conv.z - conv.y)));\n    }\n    return _2443;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2341;\n    if (gl_FragCoord.x >= _717_fa_stereo_px.x)\n    {\n        _2341 = _717_fa_stereo_px.x;\n    }\n    else\n    {\n        _2341 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2341, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2489 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2495 = float2(cos(_2489), sin(_2489));\n    float2 dir = _2495;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2504;\n        if (k < 0.0f)\n        {\n            _2504 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2504 = k;\n        }\n        float _2527 = clamp((_2504 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2545 = sqrt((float(i) + 0.5f) * 0.0625f) * _2527;\n            float2 param_3 = uv + (dir * (_2392_fa_shadow_bias.zw * _2545));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2559 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2559 < (zr - (_2545 * plane)))\n            {\n                sum += _2559;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2587 = sum / cnt;\n        float _2597;\n        if (k < 0.0f)\n        {\n            _2597 = (-k) / max(_2587, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2597 = k;\n        }\n        fa_shadow_want = ((max(zr - _2587, 0.0f) * unit) * _2597) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2495;\n    }\n    float lit = 0.0f;\n    int _2631 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2631; i_1++)\n    {\n        float _2650 = sqrt((float(i_1) + 0.5f) / float(_2631)) * radius;\n        float2 param_7 = uv + (dir * (_2392_fa_shadow_bias.zw * _2650));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2650 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2631);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3493 = _717_fa_pbr.z < 0.5f;\n    bool _3500;\n    if (!_3493)\n    {\n        _3500 = _2392_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3500 = _3493;\n    }\n    if (_3500)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2392_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3513 = fa_light_texel(param);\n    float _3514 = _3513.x;\n    if (_3514 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3523 = int(_3514 + 0.5f);\n    int param_1 = _3523;\n    float4 _3527 = fa_light_texel(param_1);\n    int param_2 = _3523 + 1;\n    float4 _3532 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3535 = _3527.y;\n    if (_3535 > 0.0f)\n    {\n        float _3552 = 1.0f - smoothstep(0.75f * _3535, _3535, length(world - _2392_fa_shadow_eye.xyz));\n        fade = _3552;\n        if (_3552 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3560 = _3527.x;\n    bool _3561 = _3560 > 2.5f;\n    int face = 0;\n    bool _3565 = _3560 > 3.5f;\n    bool _3577;\n    if (!_3565)\n    {\n        bool _3570 = !_3561;\n        bool _3576;\n        if (_3570)\n        {\n            _3576 = _3560 > 1.5f;\n        }\n        else\n        {\n            _3576 = _3570;\n        }\n        _3577 = _3576;\n    }\n    else\n    {\n        _3577 = _3565;\n    }\n    if (_3577)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3591 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3597 = sqrt(1.0f - (_3591 * _3591));\n    int _3602 = int(_3527.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3561)\n    {\n        int param_4 = _3523 + 2;\n        float4 _3621 = fa_light_texel(param_4);\n        int param_5 = (_3523 + 3) + face;\n        float4 _3628 = fa_light_texel(param_5);\n        if (_3628.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3639 = world - lpos;\n        float3 axis;\n        if (_3565)\n        {\n            int param_6 = face;\n            float3 param_7 = _3639;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3597;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3523 + 4;\n            float3 _3669 = fa_light_texel(param_12).xyz;\n            int param_13 = _3523 + 5;\n            float3 _3675 = fa_light_texel(param_13).xyz;\n            int param_14 = _3523 + 6;\n            float3 _3681 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3639, _3669), dot(_3639, _3675), dot(_3639, _3681));\n            float3 _3701 = float3(dot(n, _3669), dot(n, _3675), dot(n, _3681));\n            axis = _3701;\n            dq = _3701 * _3597;\n        }\n        planes = _3621.xy;\n        bool _3711 = q.z < _3621.x;\n        bool _3720;\n        if (!_3711)\n        {\n            _3720 = q.z > planes.y;\n        }\n        else\n        {\n            _3720 = _3711;\n        }\n        bool _3733;\n        if (!_3720)\n        {\n            _3733 = abs(q.x) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3733 = _3720;\n        }\n        bool _3746;\n        if (!_3733)\n        {\n            _3746 = abs(q.y) > (_3621.w * q.z);\n        }\n        else\n        {\n            _3746 = _3733;\n        }\n        if (_3746)\n        {\n            return 1.0f;\n        }\n        float _3753 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3532.xy, min(sqrt(1.0f - (_3753 * _3753)) / max(abs(dot(n, _3639)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3628.xy, _3621.w, 0.0f);\n        int _3826 = clamp(int(floor(log2(max(max((_2392_fa_vsm_sel.x * dot(world - _2392_fa_shadow_eye.xyz, _2392_fa_shadow_fwd.xyz)) + _2392_fa_vsm_sel.y, 0.0f) / max(_3621.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3532.z)), int(_3628.z + 0.5f), 5);\n        own = _3826;\n        bool _3831 = (_3602 == 2) && (_3826 < 5);\n        wide = _3831;\n        tries = _3831 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3840 = (_3523 + 2) + (face * 6);\n        int param_15 = _3840;\n        int param_16 = _3840 + 1;\n        int param_17 = _3840 + 3;\n        float4 _3854 = fa_light_texel(param_17);\n        int param_18 = _3840 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3840 + 5;\n        float4 _3863 = fa_light_texel(param_19);\n        float _3875 = _3863.x * max(dot(_3854, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3892 = clamp(dot(n, _3854.xyz), -1.0f, 1.0f);\n        float _3911 = min(sqrt(1.0f - (_3892 * _3892)) / max(abs(dot(n, world - lpos)) / max(dot(_3854, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3914 = _3532.y;\n        float _3916;\n        if (_3914 > 0.0f)\n        {\n            _3916 = _3914;\n        }\n        else\n        {\n            _3916 = 1.5f * _3875;\n        }\n        float4 _3936 = float4(world + (n * (_3916 * _3597)), 1.0f);\n        float _3940 = dot(_3854, _3936);\n        if (_3940 < _3863.y)\n        {\n            return 1.0f;\n        }\n        float2 _3957 = float2(dot(fa_light_texel(param_15), _3936), dot(fa_light_texel(param_16), _3936)) / _3940.xx;\n        uv = _3957;\n        bool _3962 = _3957.x < rect.x;\n        bool _3971;\n        if (!_3962)\n        {\n            _3971 = uv.x > rect.z;\n        }\n        else\n        {\n            _3971 = _3962;\n        }\n        bool _3980;\n        if (!_3971)\n        {\n            _3980 = uv.y < rect.y;\n        }\n        else\n        {\n            _3980 = _3971;\n        }\n        bool _3989;\n        if (!_3980)\n        {\n            _3989 = uv.y > rect.w;\n        }\n        else\n        {\n            _3989 = _3980;\n        }\n        if (_3989)\n        {\n            return 1.0f;\n        }\n        float _3995 = _3532.x;\n        float _3997;\n        if (_3995 > 0.0f)\n        {\n            _3997 = _3995;\n        }\n        else\n        {\n            _3997 = 1.5f * _3875;\n        }\n        z = float4(_3940 - (_3997 * (1.0f + (0.5f * _3911))), _3875, (_3875 * min(_3911, 3.0f)) * 0.5f, 0.0f);\n        planes = _3863.yz;\n    }\n    float s = -1.0f;\n    int _4037;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4069;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3561)\n        {\n            if (wide)\n            {\n                _4037 = min((own + 2), 5);\n            }\n            else\n            {\n                _4037 = own;\n            }\n            int param_20 = _4037;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4058 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4058;\n            if (_4058 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4069 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4069 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3602;\n        float param_37 = _3527.w;\n        float param_38 = _4069;\n        float _4112 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4112 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4112;\n        if (_3561)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4132;\n    if (s < 0.0f)\n    {\n        _4132 = 1.0f;\n    }\n    else\n    {\n        _4132 = lerp(1.0f, s, fade);\n    }\n    return _4132;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5071 = _717_fa_ct_b.w > 0.5f;\n    bool _5077;\n    if (_5071)\n    {\n        _5077 = _717_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5077 = _5071;\n    }\n    bool _5083;\n    if (_5077)\n    {\n        _5083 = _2392_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5083 = _5077;\n    }\n    if (_5083)\n    {\n        int param = (int(_2392_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5095 = fa_light_texel(param);\n        float _5096 = _5095.z;\n        if (_5096 > 0.5f)\n        {\n            traced = true;\n            float _5109 = dot(_717_fa_ct_fwd.xyz, world) + _717_fa_ct_fwd.w;\n            float _5114 = fa_rt_slope;\n            float _5115 = ((0.00200000009499490261077880859375f * _5109) + 0.00999999977648258209228515625f) + _5114;\n            float4 _5121 = float4(world, 1.0f);\n            float _5126 = dot(_717_fa_ct_vpw, _5121);\n            if (_5126 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5143 = float2(dot(_717_fa_ct_vpx, _5121), dot(_717_fa_ct_vpy, _5121)) / _5126.xx;\n                float _5148 = (_5143.x * 0.5f) + 0.5f;\n                float _5152;\n                if (_717_fa_ct_a.y > 0.5f)\n                {\n                    _5152 = (_5143.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5152 = 0.5f - (_5143.y * 0.5f);\n                }\n                bool _5168 = _5148 >= 0.0f;\n                bool _5174;\n                if (_5168)\n                {\n                    _5174 = _5148 < 1.0f;\n                }\n                else\n                {\n                    _5174 = _5168;\n                }\n                bool _5180;\n                if (_5174)\n                {\n                    _5180 = _5152 >= 0.0f;\n                }\n                else\n                {\n                    _5180 = _5174;\n                }\n                bool _5186;\n                if (_5180)\n                {\n                    _5186 = _5152 < 1.0f;\n                }\n                else\n                {\n                    _5186 = _5180;\n                }\n                if (_5186)\n                {\n                    int2 _5193 = int2(_717_fa_ct_a.zw);\n                    int2 _5204 = clamp(int2(float2(_5148, _5152) * _717_fa_ct_a.zw), int2(0, 0), _5193 - int2(1, 1));\n                    bool _5207 = _5096 < 1.5f;\n                    float _5208;\n                    if (_5207)\n                    {\n                        _5208 = 1.0f;\n                    }\n                    else\n                    {\n                        _5208 = (_5096 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5222 = fa_screen_tex.Load(int3(_5204, 0));\n                    bool _5225 = _5222.w > 0.5f;\n                    bool _5235;\n                    if (_5225)\n                    {\n                        _5235 = abs(_5109 - _5222.x) <= _5115;\n                    }\n                    else\n                    {\n                        _5235 = _5225;\n                    }\n                    if (_5235)\n                    {\n                        best = mod(floor(_5222.z / _5208), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5204;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5204 + int2(-1, -1);\n                        int2 param_2 = _5193;\n                        float param_3 = _5109;\n                        float param_4 = _5115;\n                        float param_5 = _5208;\n                        float param_6 = best;\n                        float _5260 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5260;\n                        int2 param_7 = _5204 + int2(0, -1);\n                        int2 param_8 = _5193;\n                        float param_9 = _5109;\n                        float param_10 = _5115;\n                        float param_11 = _5208;\n                        float param_12 = _5260;\n                        float _5275 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5275;\n                        int2 param_13 = _5204 + int2(1, -1);\n                        int2 param_14 = _5193;\n                        float param_15 = _5109;\n                        float param_16 = _5115;\n                        float param_17 = _5208;\n                        float param_18 = _5275;\n                        float _5290 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5290;\n                        int2 param_19 = _5204 + int2(-1, 0);\n                        int2 param_20 = _5193;\n                        float param_21 = _5109;\n                        float param_22 = _5115;\n                        float param_23 = _5208;\n                        float param_24 = _5290;\n                        float _5305 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5305;\n                        int2 param_25 = _5204 + int2(1, 0);\n                        int2 param_26 = _5193;\n                        float param_27 = _5109;\n                        float param_28 = _5115;\n                        float param_29 = _5208;\n                        float param_30 = _5305;\n                        float _5320 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5320;\n                        int2 param_31 = _5204 + int2(-1, 1);\n                        int2 param_32 = _5193;\n                        float param_33 = _5109;\n                        float param_34 = _5115;\n                        float param_35 = _5208;\n                        float param_36 = _5320;\n                        float _5335 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5335;\n                        int2 param_37 = _5204 + int2(0, 1);\n                        int2 param_38 = _5193;\n                        float param_39 = _5109;\n                        float param_40 = _5115;\n                        float param_41 = _5208;\n                        float param_42 = _5335;\n                        float _5350 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5350;\n                        int2 param_43 = _5204 + int2(1, 1);\n                        int2 param_44 = _5193;\n                        float param_45 = _5109;\n                        float param_46 = _5115;\n                        float param_47 = _5208;\n                        float param_48 = _5350;\n                        float _5365 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5365;\n                    }\n                    if ((_717_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5384 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5193.x, 0), 0));\n                        float _5388;\n                        if (_5207)\n                        {\n                            _5388 = _5384.y;\n                        }\n                        else\n                        {\n                            float _5396;\n                            if (_5096 < 2.5f)\n                            {\n                                _5396 = _5384.z;\n                            }\n                            else\n                            {\n                                _5396 = _5384.w;\n                            }\n                            _5388 = _5396;\n                        }\n                        if (_5388 < 16777214.0f)\n                        {\n                            float param_49 = _5388;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5415 = !traced;\n    bool _5422;\n    if (!_5415)\n    {\n        _5422 = _717_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5422 = _5415;\n    }\n    if (_5422)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5435 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5435;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2380;\n    if (i == 0)\n    {\n        _2380 = _2392_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2398;\n        if (i == 1)\n        {\n            _2398 = _2392_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2406;\n            if (i == 2)\n            {\n                _2406 = _2392_fa_shadow_split.z;\n            }\n            else\n            {\n                _2406 = _2392_fa_shadow_split.w;\n            }\n            _2398 = _2406;\n        }\n        _2380 = _2398;\n    }\n    return _2380;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2696 = max(_2392_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2701 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2707 = sqrt(1.0f - (_2701 * _2701));\n    float _2715 = min(_2707 / max(_2701, 0.20000000298023223876953125f), 4.0f);\n    float _2720;\n    if (_2392_fa_shadow_bias.y > 0.0f)\n    {\n        _2720 = _2392_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2720 = 1.5f * _2392_fa_shadow_info[ci].x;\n    }\n    float4 _2745 = mul(float4(world + (n * (_2720 * _2707)), 1.0f), _2392_fa_shadow_mat[ci]);\n    rect = _2392_fa_shadow_rect[ci];\n    uv = _2745.xy;\n    z = 0.0f.xxxx;\n    float _2753 = _2745.x;\n    bool _2756 = _2753 < rect.x;\n    bool _2765;\n    if (!_2756)\n    {\n        _2765 = _2753 > rect.z;\n    }\n    else\n    {\n        _2765 = _2756;\n    }\n    bool _2774;\n    if (!_2765)\n    {\n        _2774 = _2745.y < rect.y;\n    }\n    else\n    {\n        _2774 = _2765;\n    }\n    bool _2783;\n    if (!_2774)\n    {\n        _2783 = _2745.y > rect.w;\n    }\n    else\n    {\n        _2783 = _2774;\n    }\n    bool _2790;\n    if (!_2783)\n    {\n        _2790 = _2745.z > 1.0f;\n    }\n    else\n    {\n        _2790 = _2783;\n    }\n    if (_2790)\n    {\n        return false;\n    }\n    float _2799;\n    if (_2392_fa_shadow_bias.x > 0.0f)\n    {\n        _2799 = _2392_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2799 = 1.5f * _2392_fa_shadow_info[ci].x;\n    }\n    z = float4(_2745.z - ((_2799 * (1.0f + (0.5f * _2715))) / _2696), _2392_fa_shadow_info[ci].x, _2696, ((_2392_fa_shadow_info[ci].x * min(_2715, 3.0f)) * 0.5f) / _2696);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2392_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2849 = fa_vsm_texel(param);\n    int _2852 = entry & 3;\n    float _2855;\n    if (_2852 == 0)\n    {\n        _2855 = _2849.x;\n    }\n    else\n    {\n        float _2863;\n        if (_2852 == 1)\n        {\n            _2863 = _2849.y;\n        }\n        else\n        {\n            float _2871;\n            if (_2852 == 2)\n            {\n                _2871 = _2849.z;\n            }\n            else\n            {\n                _2871 = _2849.w;\n            }\n            _2863 = _2871;\n        }\n        _2855 = _2863;\n    }\n    return _2855;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2898 = 0.125f * exp2(float(level));\n    float _2904 = exp2(float(got - level));\n    float _2927 = _2898 * _2904;\n    return float4(_2392_fa_vsm_win[got].xy + (floor((page + floor(((_2392_fa_vsm_win[level].xy - _2392_fa_vsm_win[got].xy) / _2898.xx) + 0.5f.xx)) / _2904.xx) * _2927), _2927, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2946 = 0.125f * exp2(float(level));\n    float2 _2955 = floor((at - _2392_fa_vsm_win[level].xy) / _2946.xx);\n    float _2957 = _2955.x;\n    bool _2958 = _2957 < 0.0f;\n    bool _2965;\n    if (!_2958)\n    {\n        _2965 = _2955.y < 0.0f;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2957 >= 64.0f;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2955.y >= 64.0f;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2995 = (int2(_2392_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2955)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2995.y * 64) + _2995.x;\n    float _3007 = fa_vsm_entry(param, param_1);\n    if (_3007 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3019 = (int(_3007 + 0.5f) >> 14) & 15;\n    if (_3019 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3019;\n        float2 param_4 = _2955;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3007);\n    }\n    return float4(_2392_fa_vsm_win[level].xy + (_2955 * _2946), _2946, _3007);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3056 = int(found.w + 0.5f);\n    int _3064 = (_3056 & 16383) - 1;\n    int _3070 = int(_2392_fa_vsm_az.w + 0.5f);\n    float _3074 = found.z * 0.0078125f;\n    float _3079;\n    if (_2392_fa_shadow_bias.y > 0.0f)\n    {\n        _3079 = _2392_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3079 = found.z * 0.01171875f;\n    }\n    float _3092 = _3079 * b.z;\n    int _3118 = _3064 / _3070;\n    float2 _3129 = float2(float(_3064 - (_3118 * _3070)), float(_3118)) * 136.0f;\n    uv = ((_3129 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3092)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2392_fa_vsm_atlas.xy;\n    rect = float4((_3129 + 0.5f.xx) / _2392_fa_vsm_atlas.xy, (_3129 + 135.5f.xx) / _2392_fa_vsm_atlas.xy);\n    float _3163 = max(_2392_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3168;\n    if (_2392_fa_shadow_bias.x > 0.0f)\n    {\n        _3168 = _2392_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3168 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3092)) - _2392_fa_vsm_ax.w) * _2392_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3168 * (1.0f + (0.5f * b.w))) / _3163), _3074, _3163, ((_3074 * min(b.w, 3.0f)) * 0.5f) / _3163);\n    fa_vsm_fresh = float(_3056 >> 18);\n    return (_3056 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_717_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4152 = int(_2392_fa_shadow_cfg.x + 0.5f);\n    if (_4152 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4161 = _2392_fa_shadow_lcfg.y > 0.5f;\n    float _4171 = dot(world - _2392_fa_shadow_eye.xyz, _2392_fa_shadow_fwd.xyz);\n    float _4174;\n    if (_4161)\n    {\n        _4174 = _2392_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4152 - 1;\n        _4174 = fa_shadow_split_at(param);\n    }\n    if (_4171 > _4174)\n    {\n        return 1.0f;\n    }\n    int _4196 = int(_2392_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4161)\n    {\n        int _4213 = int(_2392_fa_vsm_sel.w + 0.5f);\n        float _4228 = log2(max(((_2392_fa_vsm_sel.x * _4171) + _2392_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2392_fa_vsm_sel.z;\n        int _4233 = clamp(int(floor(_4228)), 0, _4213);\n        own = _4233;\n        if (((_2392_fa_shadow_cfg.y > 0.0f) && (_4228 > 0.0f)) && (_4233 < _4213))\n        {\n            t = clamp((frac(_4228) - (1.0f - _2392_fa_shadow_cfg.y)) / _2392_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4258 = (_4196 == 2) && (own < _4213);\n        wide = _4258;\n        int _4260;\n        if (_4258)\n        {\n            _4260 = min((own + 2), _4213);\n        }\n        else\n        {\n            _4260 = own;\n        }\n        m = _4260;\n        end = _4213 + 1;\n        tries = _4213 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4276 = _4152 > 1;\n        bool _4283;\n        if (_4276)\n        {\n            _4283 = _4171 > _2392_fa_shadow_split.x;\n        }\n        else\n        {\n            _4283 = _4276;\n        }\n        if (_4283)\n        {\n            m = 1;\n        }\n        bool _4287 = _4152 > 2;\n        bool _4294;\n        if (_4287)\n        {\n            _4294 = _4171 > _2392_fa_shadow_split.y;\n        }\n        else\n        {\n            _4294 = _4287;\n        }\n        if (_4294)\n        {\n            m = 2;\n        }\n        bool _4298 = _4152 > 3;\n        bool _4305;\n        if (_4298)\n        {\n            _4305 = _4171 > _2392_fa_shadow_split.z;\n        }\n        else\n        {\n            _4305 = _4298;\n        }\n        if (_4305)\n        {\n            m = 3;\n        }\n        int _4309 = min(_4152, 4);\n        end = _4309;\n        tries = _4309;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4161)\n    {\n        pa = float4(dot(world, _2392_fa_vsm_ax.xyz), dot(world, _2392_fa_vsm_ay.xyz), dot(n, _2392_fa_vsm_ax.xyz), dot(n, _2392_fa_vsm_ay.xyz));\n        float _4345 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4351 = sqrt(1.0f - (_4345 * _4345));\n        pb = float4(dot(world, _2392_fa_vsm_az.xyz), dot(n, _2392_fa_vsm_az.xyz), _4351, min(_4351 / max(_4345, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4444;\n    int _4515;\n    float _4543;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4161)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4398 = fa_vsm_page_at(param_1, param_2);\n            float _4400 = _4398.w;\n            bool _4401 = _4400 >= 0.0f;\n            has = _4401;\n            none = (_4400 > (-1.5f)) && (!_4401);\n            if (_4401)\n            {\n                float4 param_3 = _4398;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4421 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4421;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4437 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4437;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4444 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4444 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4196;\n            float param_25 = _2392_fa_shadow_cfg.w;\n            float param_26 = _4444;\n            float _4486 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4486;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4515 = end;\n            }\n            else\n            {\n                _4515 = m + 1;\n            }\n            m = _4515;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4161)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2392_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4543 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4543 = _2392_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4562 = _2392_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4543, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4171 - (fa_shadow_split_at(param_29) - _4562)) / _4562, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4161)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4161)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4611 = max(_2392_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2392_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4171 - (_2392_fa_shadow_split.x - _4611)) / _4611, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4632;\n        if ((found + 1) < _4152)\n        {\n            _4632 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4632 = 1.0f;\n        }\n        s = lerp(s, _4632, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4822 = _717_fa_ct_b.y > 0.5f;\n    bool _4828;\n    if (_4822)\n    {\n        _4828 = _717_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4828 = _4822;\n    }\n    if (_4828)\n    {\n        float _4842 = dot(_717_fa_ct_fwd.xyz, fa_world_pos) + _717_fa_ct_fwd.w;\n        float4 _4850 = float4(fa_world_pos, 1.0f);\n        float _4856 = dot(_717_fa_ct_vpw, _4850);\n        if (_4856 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4875 = float2(dot(_717_fa_ct_vpx, _4850), dot(_717_fa_ct_vpy, _4850)) / _4856.xx;\n            float _4880 = (_4875.x * 0.5f) + 0.5f;\n            float _4884;\n            if (_717_fa_ct_a.y > 0.5f)\n            {\n                _4884 = (_4875.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4884 = 0.5f - (_4875.y * 0.5f);\n            }\n            bool _4900 = _4880 >= 0.0f;\n            bool _4906;\n            if (_4900)\n            {\n                _4906 = _4880 < 1.0f;\n            }\n            else\n            {\n                _4906 = _4900;\n            }\n            bool _4912;\n            if (_4906)\n            {\n                _4912 = _4884 >= 0.0f;\n            }\n            else\n            {\n                _4912 = _4906;\n            }\n            bool _4918;\n            if (_4912)\n            {\n                _4918 = _4884 < 1.0f;\n            }\n            else\n            {\n                _4918 = _4912;\n            }\n            if (_4918)\n            {\n                int2 _4934 = clamp(int2(float2(_4880, _4884) * _717_fa_ct_a.zw), int2(0, 0), int2(_717_fa_ct_a.zw) - int2(1, 1));\n                float4 _4942 = fa_screen_tex.Load(int3(_4934, 0));\n                bool _4945 = _4942.w > 0.5f;\n                bool _4961;\n                if (_4945)\n                {\n                    _4961 = abs(_4842 - _4942.x) <= (((0.00200000009499490261077880859375f * _4842) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4961 = _4945;\n                }\n                if (_4961)\n                {\n                    rt_hit = true;\n                    rt_vis = _4942.y;\n                    if (_717_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4981 = fa_screen_tex.Load(int3(_4934 + int2(int(_717_fa_ct_a.z), 0), 0));\n                        float _4982 = _4981.x;\n                        if (_4982 < 16777214.0f)\n                        {\n                            float param = _4982;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4995 = _717_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _4995)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5008 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5008;\n    }\n    if (rt_hit)\n    {\n        float _5013;\n        if (_4995)\n        {\n            _5013 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5013 = rt_vis;\n        }\n        return _5013;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5797 = _717_fa_ct_a.x < 0.5f;\n    bool _5804;\n    if (!_5797)\n    {\n        _5804 = _2392_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5804 = _5797;\n    }\n    if (_5804)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2392_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5817 = fa_light_texel(param);\n    float _5818 = _5817.y;\n    float len = _5818;\n    if (_5818 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5828 = _717_fa_stereo_px.x > 0.0f;\n    bool _5836;\n    if (_5828)\n    {\n        _5836 = gl_FragCoord.x >= _717_fa_stereo_px.x;\n    }\n    else\n    {\n        _5836 = _5828;\n    }\n    float4 _5837;\n    if (_5836)\n    {\n        _5837 = _717_fa_camera_pos_r;\n    }\n    else\n    {\n        _5837 = _717_fa_camera_pos;\n    }\n    float _5848 = length(world - _5837.xyz);\n    float _5857 = 1.0f - smoothstep(0.5f * _717_fa_ct_b.x, _717_fa_ct_b.x, _5848);\n    if (_5857 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5863 = len;\n    float _5866 = min(_5863, 0.89999997615814208984375f * dist);\n    len = _5866;\n    float _5872 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5848);\n    float _5877 = _5872 + (0.5f * _5866);\n    float3 _5883 = world + (gn * _5872);\n    float _5885 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5946;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5900 = (float(k) + _5885) * 0.083333335816860198974609375f;\n        float3 _5908 = _5883 + (l * (_5900 * len));\n        float4 _5914 = float4(_5908, 1.0f);\n        float _5919 = dot(_717_fa_ct_vpw, _5914);\n        if (_5919 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5937 = float2(dot(_717_fa_ct_vpx, _5914), dot(_717_fa_ct_vpy, _5914)) / _5919.xx;\n        float _5941 = _5937.x * 0.5f;\n        float _5942 = _5941 + 0.5f;\n        if (_717_fa_ct_a.y > 0.5f)\n        {\n            _5946 = (_5937.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5946 = 0.5f - (_5937.y * 0.5f);\n        }\n        bool _5962 = _5942 < 0.0f;\n        bool _5969;\n        if (!_5962)\n        {\n            _5969 = _5942 >= 1.0f;\n        }\n        else\n        {\n            _5969 = _5962;\n        }\n        bool _5976;\n        if (!_5969)\n        {\n            _5976 = _5946 < 0.0f;\n        }\n        else\n        {\n            _5976 = _5969;\n        }\n        bool _5983;\n        if (!_5976)\n        {\n            _5983 = _5946 >= 1.0f;\n        }\n        else\n        {\n            _5983 = _5976;\n        }\n        if (_5983)\n        {\n            break;\n        }\n        float4 _6007 = fa_screen_tex.Load(int3(clamp(int2(float2(_5942, _5946) * _717_fa_ct_a.zw), int2(0, 0), int2(_717_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6007.w < 0.5f)\n        {\n            continue;\n        }\n        float _6025 = (dot(_717_fa_ct_fwd.xyz, _5908) + _717_fa_ct_fwd.w) - _6007.x;\n        if ((_6025 > _5872) && (_6025 < _5877))\n        {\n            occ = max(occ, (1.0f - (_5900 * _5900)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5942, 0.5f - _5941), min(_5946, 1.0f - _5946))));\n        }\n    }\n    return 1.0f - (occ * _5857);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6195 = fa_baked_keep(param);\n    if (_6195 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12088 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12088;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6221 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12090 = _6221.color;\n    float _12091 = _6221.attenuation;\n    float _12092 = _6221.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6225 = shadow_always || fa_light_is_area;\n    bool _6232;\n    if (!_6225)\n    {\n        _6232 = _2392_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6232 = _6225;\n    }\n    bool _6241;\n    if (!_6232)\n    {\n        _6241 = dot(seen, _6221.direction) > 0.0f;\n    }\n    else\n    {\n        _6241 = _6232;\n    }\n    bool _6250;\n    if (!_6241)\n    {\n        _6250 = dot(coat, _6221.direction) > 0.0f;\n    }\n    else\n    {\n        _6250 = _6241;\n    }\n    bool _6257;\n    if (_6250)\n    {\n        _6257 = _6221.type == 0;\n    }\n    else\n    {\n        _6257 = _6250;\n    }\n    if (_6257 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6221.direction;\n        float _6268 = fa_shadow_factor(param_5, param_6);\n        _12092 = _6268;\n        _12090 = (_12090 * _6268) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6285;\n        if (_6250)\n        {\n            _6285 = _6221.type != 0;\n        }\n        else\n        {\n            _6285 = _6250;\n        }\n        bool _6291;\n        if (_6285)\n        {\n            _6291 = _12091 > 0.0f;\n        }\n        else\n        {\n            _6291 = _6285;\n        }\n        if (_6291)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6221.direction;\n            float _6310 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12092 = _6310;\n            _12090 = (_12090 * _6310) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6329;\n    if (_6250)\n    {\n        _6329 = _717_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6329 = _6250;\n    }\n    bool _6335;\n    if (_6329)\n    {\n        _6335 = _12091 > 0.0f;\n    }\n    else\n    {\n        _6335 = _6329;\n    }\n    if (_6335)\n    {\n        float _6342;\n        if (_6221.type == 0)\n        {\n            _6342 = 1000000000.0f;\n        }\n        else\n        {\n            _6342 = _6221._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6221.direction;\n        float param_18 = _6342;\n        float _6360 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12092 *= _6360;\n        _12090 *= _6360;\n    }\n    float _6373 = _12091;\n    float _6374 = _6373 * _6195;\n    _12091 = _6374;\n    float3 _6378 = _12090;\n    float3 _6379 = _6378 * _6195;\n    _12090 = _6379;\n    LightSample _12107 = { _6221.direction, _6379, _6374, _12092, _6221._distance, _6221.type };\n    return _12107;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6393;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _6393 = 1.0f;\n    }\n    else\n    {\n        _6393 = _6399_dark;\n    }\n    return (s.albedo * l.color) * _6393;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2392_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2392_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4676 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4679;\n            if (_4676 == 0)\n            {\n                _4679 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4687;\n                if (_4676 == 1)\n                {\n                    _4687 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4695;\n                    if (_4676 == 2)\n                    {\n                        _4695 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4703;\n                        if (_4676 == 3)\n                        {\n                            _4703 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4713 = (_4676 == 4).xxx;\n                            _4703 = float3(_4713.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4713.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4713.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4695 = _4703;\n                    }\n                    _4687 = _4695;\n                }\n                _4679 = _4687;\n            }\n            paint = lerp(_4679, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4735 = int(_2392_fa_shadow_cfg.x + 0.5f);\n    float _4745 = dot(world - _2392_fa_shadow_eye.xyz, _2392_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4748 = _4735 > 0;\n    bool _4757;\n    if (_4748)\n    {\n        int param = _4735 - 1;\n        _4757 = _4745 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4757 = _4748;\n    }\n    if (_4757)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4761 = _4735 > 1;\n        bool _4768;\n        if (_4761)\n        {\n            _4768 = _4745 > _2392_fa_shadow_split.x;\n        }\n        else\n        {\n            _4768 = _4761;\n        }\n        if (_4768)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4772 = _4735 > 2;\n        bool _4779;\n        if (_4772)\n        {\n            _4779 = _4745 > _2392_fa_shadow_split.y;\n        }\n        else\n        {\n            _4779 = _4772;\n        }\n        if (_4779)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4783 = _4735 > 3;\n        bool _4790;\n        if (_4783)\n        {\n            _4790 = _4745 > _2392_fa_shadow_split.z;\n        }\n        else\n        {\n            _4790 = _4783;\n        }\n        if (_4790)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_717_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10304 = int(fa_pv_info.x + 0.5f);\n    float3 _10308;\n    if (_10304 == 0)\n    {\n        _10308 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10315;\n        if (_10304 == 1)\n        {\n            _10315 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10325 = (_10304 == 2).xxx;\n            _10315 = float3(_10325.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10325.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10325.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10308 = _10315;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10308 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6867 = int2(frag) & int2(3, 3);\n    int _6870 = _6867.x;\n    int _6873 = _6867.y;\n    int _6874 = _6873 & 1;\n    int _6887 = _6873 >> 1;\n    return (float((4 * ((2 * ((_6870 & 1) ^ _6874)) + _6874)) + ((2 * ((_6870 >> 1) ^ _6887)) + _6887)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6910 = _717_fa_retro.z > 0.5f;\n    if (_6910)\n    {\n        float3 param = c;\n        float3 _6915 = fa_linear_to_srgb(param);\n        c = _6915;\n    }\n    float _6920 = exp2(_717_fa_retro.x) - 1.0f;\n    float _6925;\n    if (_717_fa_retro.y > 0.5f)\n    {\n        float _6935;\n        if (gl_FragCoord.x >= _717_fa_stereo_px.x)\n        {\n            _6935 = _717_fa_stereo_px.x;\n        }\n        else\n        {\n            _6935 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6935, 0.0f);\n        _6925 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6925 = 0.5f;\n    }\n    c = floor((c * _6920) + _6925.xxx) / _6920.xxx;\n    if (_6910)\n    {\n        float3 param_2 = c;\n        float3 _6965 = fa_srgb_to_linear(param_2);\n        c = _6965;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11775 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11775 = -_11775;\n    }\n    float2 param = fa_uv;\n    float2 _11212 = fa_retro_uv(param);\n    bool _11219 = _717_fa_stereo_px.x > 0.0f;\n    bool _11227;\n    if (_11219)\n    {\n        _11227 = gl_FragCoord.x >= _717_fa_stereo_px.x;\n    }\n    else\n    {\n        _11227 = _11219;\n    }\n    float4 _11228;\n    if (_11227)\n    {\n        _11228 = _717_fa_camera_pos_r;\n    }\n    else\n    {\n        _11228 = _717_fa_camera_pos;\n    }\n    float3 _11240 = normalize(_11228.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11788 = { fa_world_pos, _11775, fa_world_tangent, _11212, fa_vertex_color, _11240, gl_FrontFacing };\n    SurfaceInput param_2 = _11788;\n    Surface _11248 = fa_standard_surface(param_2);\n    float3 _11806 = _11248.albedo;\n    float _11807 = _11248.alpha;\n    float3 _11808 = _11248.normal;\n    float _11809 = _11248.metallic;\n    float _11810 = _11248.roughness;\n    float _11811 = _11248.occlusion;\n    float3 _11812 = _11248.emission;\n    float _11813 = _11248.clearcoat;\n    float _11814 = _11248.clearcoat_roughness;\n    float3 _11815 = _11248.sheen_color;\n    float _11816 = _11248.sheen_roughness;\n    float _11817 = _11248.anisotropy;\n    float _11818 = _11248.anisotropy_rotation;\n    float _11819 = _11248.specular;\n    float _11820 = _11248.ior;\n    float3 _11821 = _11248.specular_color;\n    float _11822 = _11248.transmission;\n    float _11823 = _11248.thickness;\n    float3 _11824 = _11248.attenuation_color;\n    float _11825 = _11248.attenuation_distance;\n    float _11826 = _11248.hair;\n    float _11827 = _11248.hair_shift;\n    float _11828 = _11248.hair_secondary_shift;\n    float3 _11829 = _11248.hair_secondary_color;\n    float _11830 = _11248.hair_wrap;\n    float2 _11831 = _11248.hair_flow;\n    SurfaceInput _11796 = { fa_world_pos, _11775, fa_world_tangent, _11212, fa_vertex_color, _11240, gl_FrontFacing };\n    SurfaceInput param_3 = _11796;\n    Surface param_4 = _11248;\n    surface(param_3, param_4);\n    _11806 = param_4.albedo;\n    _11807 = param_4.alpha;\n    _11808 = param_4.normal;\n    _11809 = param_4.metallic;\n    _11810 = param_4.roughness;\n    _11811 = param_4.occlusion;\n    _11812 = param_4.emission;\n    _11813 = param_4.clearcoat;\n    _11814 = param_4.clearcoat_roughness;\n    _11815 = param_4.sheen_color;\n    _11816 = param_4.sheen_roughness;\n    _11817 = param_4.anisotropy;\n    _11818 = param_4.anisotropy_rotation;\n    _11819 = param_4.specular;\n    _11820 = param_4.ior;\n    _11821 = param_4.specular_color;\n    _11822 = param_4.transmission;\n    _11823 = param_4.thickness;\n    _11824 = param_4.attenuation_color;\n    _11825 = param_4.attenuation_distance;\n    _11826 = param_4.hair;\n    _11827 = param_4.hair_shift;\n    _11828 = param_4.hair_secondary_shift;\n    _11829 = param_4.hair_secondary_color;\n    _11830 = param_4.hair_wrap;\n    _11831 = param_4.hair_flow;\n    if (_717_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _11937 = { _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831 };\n        Surface param_6 = _11937;\n        fa_ground_blend(param_5, param_6);\n        _11806 = param_6.albedo;\n        _11807 = param_6.alpha;\n        _11808 = param_6.normal;\n        _11809 = param_6.metallic;\n        _11810 = param_6.roughness;\n        _11811 = param_6.occlusion;\n        _11812 = param_6.emission;\n        _11813 = param_6.clearcoat;\n        _11814 = param_6.clearcoat_roughness;\n        _11815 = param_6.sheen_color;\n        _11816 = param_6.sheen_roughness;\n        _11817 = param_6.anisotropy;\n        _11818 = param_6.anisotropy_rotation;\n        _11819 = param_6.specular;\n        _11820 = param_6.ior;\n        _11821 = param_6.specular_color;\n        _11822 = param_6.transmission;\n        _11823 = param_6.thickness;\n        _11824 = param_6.attenuation_color;\n        _11825 = param_6.attenuation_distance;\n        _11826 = param_6.hair;\n        _11827 = param_6.hair_shift;\n        _11828 = param_6.hair_secondary_shift;\n        _11829 = param_6.hair_secondary_color;\n        _11830 = param_6.hair_wrap;\n        _11831 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _11775;\n    float3 param_9 = _11806;\n    float3 param_10 = _11808;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11806 = param_9;\n    _11808 = param_10;\n    if (_717_fa_emissive.w < 0.5f)\n    {\n        Surface _11990 = { _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831 };\n        Surface param_11 = _11990;\n        float3 param_12 = _11775;\n        fa_apply_weather(param_11, param_12);\n        _11806 = param_11.albedo;\n        _11807 = param_11.alpha;\n        _11808 = param_11.normal;\n        _11809 = param_11.metallic;\n        _11810 = param_11.roughness;\n        _11811 = param_11.occlusion;\n        _11812 = param_11.emission;\n        _11813 = param_11.clearcoat;\n        _11814 = param_11.clearcoat_roughness;\n        _11815 = param_11.sheen_color;\n        _11816 = param_11.sheen_roughness;\n        _11817 = param_11.anisotropy;\n        _11818 = param_11.anisotropy_rotation;\n        _11819 = param_11.specular;\n        _11820 = param_11.ior;\n        _11821 = param_11.specular_color;\n        _11822 = param_11.transmission;\n        _11823 = param_11.thickness;\n        _11824 = param_11.attenuation_color;\n        _11825 = param_11.attenuation_distance;\n        _11826 = param_11.hair;\n        _11827 = param_11.hair_shift;\n        _11828 = param_11.hair_secondary_shift;\n        _11829 = param_11.hair_secondary_color;\n        _11830 = param_11.hair_wrap;\n        _11831 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_717_fa_emissive.w > 0.5f)\n    {\n        result = _11806;\n    }\n    else\n    {\n        float3 _11311 = _11808;\n        float3 _11312 = normalize(_11311);\n        bool _11318 = _717_fa_pv.y > 0.5f;\n        bool _11324;\n        if (_11318)\n        {\n            _11324 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11324 = _11318;\n        }\n        if (_11324)\n        {\n            float3 param_13 = _11312;\n            float3 param_14 = _11240;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11808 = _11312;\n        float3 param_15 = _11312;\n        float3 lit = (fa_indirect_diffuse(param_15) * _11806) * _11811;\n        int _11347 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11347; ln++)\n        {\n            int param_16 = ln;\n            int _11360 = fa_cl_light(param_16);\n            int param_17 = _11360;\n            if (fa_baked_keep(param_17) <= 0.0f)\n            {\n                continue;\n            }\n            int param_18 = _11360;\n            float3 param_19 = fa_world_pos;\n            float3 param_20 = _11775;\n            float3 param_21 = _11775;\n            float3 param_22 = _11775;\n            bool param_23 = true;\n            LightSample _11381 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23);\n            SurfaceInput _11804 = { fa_world_pos, _11775, fa_world_tangent, _11212, fa_vertex_color, _11240, gl_FrontFacing };\n            SurfaceInput param_24 = _11804;\n            Surface _12043 = { _11806, _11807, _11808, _11809, _11810, _11811, _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831 };\n            Surface param_25 = _12043;\n            LightSample param_26 = _11381;\n            lit += light(param_24, param_25, param_26);\n        }\n        result = lit;\n    }\n    float3 _11396 = result;\n    float3 _11397 = _11396 + _11812;\n    result = _11397;\n    float3 param_27 = _11397;\n    float3 param_28 = fa_world_pos;\n    float3 _11403 = fa_shadow_debug(param_27, param_28);\n    result = _11403;\n    float3 param_29 = _11403;\n    result = fa_pv_debug(param_29);\n    bool _11409 = _717_fa_fog.w > 0.0f;\n    bool _11416;\n    if (!_11409)\n    {\n        _11416 = _717_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11416 = _11409;\n    }\n    if (_11416)\n    {\n        bool _11432;\n        if (_11219)\n        {\n            _11432 = gl_FragCoord.x >= _717_fa_stereo_px.x;\n        }\n        else\n        {\n            _11432 = _11219;\n        }\n        float4 _11433;\n        if (_11432)\n        {\n            _11433 = _717_fa_camera_pos_r;\n        }\n        else\n        {\n            _11433 = _717_fa_camera_pos;\n        }\n        float3 _11443 = fa_world_pos - _11433.xyz;\n        float _11449 = dot(_11443, _717_fa_fog_c.xyz);\n        bool _11453 = _717_fa_fog_c.w > 0.5f;\n        float _11454;\n        if (_11453)\n        {\n            _11454 = _11449;\n        }\n        else\n        {\n            _11454 = length(_11443);\n        }\n        float _11466 = _11454 - _717_fa_fog_b.x;\n        if (_11466 > 0.0f)\n        {\n            float _11475 = _717_fa_fog.w * _11466;\n            float tau = _11475 * _11475;\n            if (_717_fa_fog_b.y > 0.0f)\n            {\n                float _11491;\n                if (_11453)\n                {\n                    _11491 = fa_world_pos.y - (_717_fa_fog_c.y * _11449);\n                }\n                else\n                {\n                    bool _11511;\n                    if (_11219)\n                    {\n                        _11511 = gl_FragCoord.x >= _717_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11511 = _11219;\n                    }\n                    float4 _11512;\n                    if (_11511)\n                    {\n                        _11512 = _717_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11512 = _717_fa_camera_pos;\n                    }\n                    _11491 = _11512.y;\n                }\n                float _11531 = lerp(_11491, fa_world_pos.y, clamp(_717_fa_fog_b.x / _11454, 0.0f, 1.0f));\n                float _11535 = fa_world_pos.y - _11531;\n                float _11540 = _11531 - _717_fa_fog_b.z;\n                float _11545 = fa_world_pos.y - _717_fa_fog_b.z;\n                bool _11548 = _11540 <= 0.0f;\n                bool _11549 = !_11548;\n                bool _11555;\n                if (_11549)\n                {\n                    _11555 = _717_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11555 = _11548;\n                }\n                float _11556;\n                if (_11555)\n                {\n                    _11556 = _717_fa_fog_b.y;\n                }\n                else\n                {\n                    _11556 = _717_fa_fog_b.y * exp(-min(_717_fa_fog_b.w * _11540, 80.0f));\n                }\n                bool _11583;\n                if (_11549)\n                {\n                    _11583 = _717_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11583 = _11548;\n                }\n                float _11584;\n                if (_11583)\n                {\n                    _11584 = _717_fa_fog_b.y * _11540;\n                }\n                else\n                {\n                    _11584 = (_717_fa_fog_b.y * (1.0f - exp(-min(_717_fa_fog_b.w * _11540, 80.0f)))) / _717_fa_fog_b.w;\n                }\n                bool _11609 = _11545 <= 0.0f;\n                bool _11616;\n                if (!_11609)\n                {\n                    _11616 = _717_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11616 = _11609;\n                }\n                float _11617;\n                if (_11616)\n                {\n                    _11617 = _717_fa_fog_b.y * _11545;\n                }\n                else\n                {\n                    _11617 = (_717_fa_fog_b.y * (1.0f - exp(-min(_717_fa_fog_b.w * _11545, 80.0f)))) / _717_fa_fog_b.w;\n                }\n                float _11644;\n                if (abs(_11535) < 0.001000000047497451305389404296875f)\n                {\n                    _11644 = _11556;\n                }\n                else\n                {\n                    _11644 = (_11617 - _11584) / _11535;\n                }\n                tau += (_11466 * max(_11644, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_717_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11454 - _717_fa_retro_b.x) / max(_717_fa_retro_b.y - _717_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _717_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_717_fa_retro.x > 0.0f)\n    {\n        float3 param_30 = result;\n        float3 _11714 = fa_retro_depth(param_30);\n        result = _11714;\n    }\n    fa_frag_color = float4(result, _11807);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_717",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6399",
            "hlsl_register_b_n": 5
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _97_fa_view_proj : packoffset(c0);\n    row_major float4x4 _97_fa_light_vp : packoffset(c4);\n    float4 _97_fa_uv_scale : packoffset(c8);\n    float4 _97_fa_time : packoffset(c9);\n    float4 _97_fa_lm_so : packoffset(c10);\n    float4 _97_fa_retro : packoffset(c11);\n    float4 _97_fa_weather : packoffset(c12);\n    float4 _97_fa_weather2 : packoffset(c13);\n    float4 _97_fa_wind_a : packoffset(c14);\n    float4 _97_fa_wind_b : packoffset(c15);\n    row_major float4x4 _97_fa_view_proj_r : packoffset(c16);\n    float4 _97_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _204 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_204 >> 16) & 255), float((_204 >> 8) & 255), float(_204 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _375;\n    if (h <= (-3))\n    {\n        _375 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _375 = h;\n    }\n    return _375;\n}\n\nint fa_morph_header()\n{\n    int param = int(_389_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _398 = fa_morph_header();\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    float4 _407 = fa_pal_texel(param);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (gl_VertexIndex >= _417)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _473;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        float4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _417) + gl_VertexIndex) * _434;\n        int param_2 = _491;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _491 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _550 = tangent;\n    float3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_426 & 2) != 0)\n        {\n            float4 _582 = tangent;\n            float4 _584 = tangent;\n            float4 _589 = tangent;\n            float3 _591 = _589.xyz * rsqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _807 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _97_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _807;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _105 = _97_fa_stereo.x > 0.5f;\n    bool _115;\n    if (_105)\n    {\n        _115 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _115 = _105;\n    }\n    float4x4 _117;\n    if (_115)\n    {\n        _117 = _97_fa_view_proj_r;\n    }\n    else\n    {\n        _117 = _97_fa_view_proj;\n    }\n    return _117;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _134 = _97_fa_retro.x > 0.0f;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0f;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        float2 _154 = float2(_97_fa_retro.x * _97_fa_retro.y, _97_fa_retro.x) * 0.5f;\n        float4 _155 = p;\n        float _158 = p.w;\n        float _169 = p.w;\n        float2 _170 = (floor(((_155.xy / _158.xx) * _154) + 0.5f.xx) / _154) * _169;\n        p.x = _170.x;\n        p.y = _170.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _182;\n    if (_97_fa_retro.z > 0.5f)\n    {\n        _182 = uv * p.w;\n    }\n    else\n    {\n        _182 = uv;\n    }\n    return _182;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _623 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _814 = _623.world_pos;\n    fa_world_pos = _814;\n    fa_world_normal = _623.world_normal;\n    fa_world_tangent = _623.world_tangent;\n    fa_vertex_color = _623.color;\n    float4 _648 = mul(float4(_814, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_6 = _648;\n    float4 _651 = fa_retro_snap(param_6);\n    clip = _651;\n    float2 param_7 = _623.uv;\n    float4 param_8 = _651;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_97_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _827 = clip;\n        inside = _827.w + (_670 * _827.x);\n        _827.x = (0.5f * _827.x) + ((0.5f * _670) * _827.w);\n        clip = _827;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_717",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6399",
            "hlsl_register_b_n": 5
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _84_fa_view_proj : packoffset(c0);\n    row_major float4x4 _84_fa_light_vp : packoffset(c4);\n    float4 _84_fa_uv_scale : packoffset(c8);\n    float4 _84_fa_time : packoffset(c9);\n    float4 _84_fa_lm_so : packoffset(c10);\n    float4 _84_fa_retro : packoffset(c11);\n    float4 _84_fa_weather : packoffset(c12);\n    float4 _84_fa_weather2 : packoffset(c13);\n    float4 _84_fa_wind_a : packoffset(c14);\n    float4 _84_fa_wind_b : packoffset(c15);\n    row_major float4x4 _84_fa_view_proj_r : packoffset(c16);\n    float4 _84_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_376_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _389 = int(_376_fa_skin_layout.x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = asfloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0f) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0f)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0f))\n        {\n            float4 _522 = total.xxxx;\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _775 = { mul(float4(position, 1.0f), model).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * _84_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _775;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _91 = _84_fa_stereo.x > 0.5f;\n    bool _101;\n    if (_91)\n    {\n        _101 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _101 = _91;\n    }\n    float4x4 _103;\n    if (_101)\n    {\n        _103 = _84_fa_view_proj_r;\n    }\n    else\n    {\n        _103 = _84_fa_view_proj;\n    }\n    return _103;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _84_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_84_fa_retro.x * _84_fa_retro.y, _84_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_84_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _782 = _596.world_pos;\n    fa_world_pos = _782;\n    fa_world_normal = _596.world_normal;\n    fa_world_tangent = _596.world_tangent;\n    fa_vertex_color = _596.color;\n    float4 _621 = mul(float4(_782, 1.0f), fa_view_proj_eye());\n    float4 clip = _621;\n    float4 param_6 = _621;\n    float4 _624 = fa_retro_snap(param_6);\n    clip = _624;\n    float2 param_7 = _596.uv;\n    float4 param_8 = _624;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_84_fa_stereo.x > 0.5f)\n    {\n        float _643 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _799 = clip;\n        inside = _799.w + (_643 * _799.x);\n        _799.x = (0.5f * _799.x) + ((0.5f * _643) * _799.w);\n        clip = _799;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _737 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_737, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_717",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6399",
            "hlsl_register_b_n": 5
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _405_fa_skin_info : packoffset(c0);\n    float4 _405_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _637;\n    if (h <= (-3))\n    {\n        _637 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _637 = h;\n    }\n    return _637;\n}\n\nint fa_morph_header()\n{\n    int param = int(_405_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _657 = fa_morph_header();\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    float4 _666 = fa_pal_texel(param);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (gl_VertexIndex >= _676)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _732;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        float4 _727 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _732 = _727.xy;\n        }\n        else\n        {\n            _732 = _727.zw;\n        }\n        int _750 = ((int(_732.x) * _676) + gl_VertexIndex) * _693;\n        int param_2 = _750;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _732.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _750 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _732.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _750 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _732.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _809 = tangent;\n    float3 _811 = _809.xyz + dt;\n    tangent.x = _811.x;\n    tangent.y = _811.y;\n    tangent.z = _811.z;\n    bool _825;\n    if (shading)\n    {\n        _825 = int(_405_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _825 = shading;\n    }\n    if (_825)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_685 & 2) != 0)\n        {\n            float4 _841 = tangent;\n            float4 _843 = tangent;\n            float4 _848 = tangent;\n            float3 _850 = _848.xyz * rsqrt(max(dot(_841.xyz, _843.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _850.x;\n            tangent.y = _850.y;\n            tangent.z = _850.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _371 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _371) & 65535u);\n    return float((weights[i >> 1] >> _371) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_405_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _418 = int(_405_fa_skin_layout.x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = asfloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0f) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0f)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0f))\n        {\n            float4 _551 = total.xxxx;\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1079 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1079;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _149 = _113_fa_retro.x > 0.0f;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0f;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        float2 _169 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _170 = p;\n        float _173 = p.w;\n        float _184 = p.w;\n        float2 _185 = (floor(((_170.xy / _173.xx) * _169) + 0.5f.xx) / _169) * _184;\n        p.x = _185.x;\n        p.y = _185.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _197;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _197 = uv * p.w;\n    }\n    else\n    {\n        _197 = uv;\n    }\n    return _197;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _882 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1086 = _882.world_pos;\n    fa_world_pos = _1086;\n    fa_world_normal = _882.world_normal;\n    fa_world_tangent = _882.world_tangent;\n    fa_vertex_color = _882.color;\n    float4 _907 = mul(float4(_1086, 1.0f), fa_view_proj_eye());\n    float4 clip = _907;\n    float4 param_6 = _907;\n    float4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    float2 param_7 = _882.uv;\n    float4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_113_fa_stereo.x > 0.5f)\n    {\n        float _929 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1111 = clip;\n        inside = _1111.w + (_929 * _1111.x);\n        _1111.x = (0.5f * _1111.x) + ((0.5f * _929) * _1111.w);\n        clip = _1111;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _966 = int(fa_inst_m0.w);\n    fa_anim_header = _966;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _966;\n    float4x4 _1046 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1046, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_717",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2392",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6399",
            "hlsl_register_b_n": 5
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0f);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_642 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _653_fa_camera_pos : packoffset(c0);\n    float4 _653_fa_ambient : packoffset(c1);\n    float4 _653_fa_base_color : packoffset(c2);\n    float4 _653_fa_emissive : packoffset(c3);\n    float4 _653_fa_model_emissive : packoffset(c4);\n    float4 _653_fa_pbr : packoffset(c5);\n    float4 _653_fa_maps : packoffset(c6);\n    float4 _653_fa_fog : packoffset(c7);\n    float4 _653_fa_fog_b : packoffset(c8);\n    float4 _653_fa_fog_c : packoffset(c9);\n    float4 _653_fa_counts : packoffset(c10);\n    float4 _653_fa_env_sky : packoffset(c11);\n    float4 _653_fa_env_horizon : packoffset(c12);\n    float4 _653_fa_time : packoffset(c13);\n    float4 _653_fa_cl_vpx : packoffset(c14);\n    float4 _653_fa_cl_vpy : packoffset(c15);\n    float4 _653_fa_cl_vpw : packoffset(c16);\n    float4 _653_fa_cl_fwd : packoffset(c17);\n    float4 _653_fa_cl_grid : packoffset(c18);\n    float4 _653_fa_cl_info : packoffset(c19);\n    float4 _653_fa_layers_a : packoffset(c20);\n    float4 _653_fa_layers_b : packoffset(c21);\n    float4 _653_fa_layers_c : packoffset(c22);\n    float4 _653_fa_layers_d : packoffset(c23);\n    float4 _653_fa_ct_a : packoffset(c24);\n    float4 _653_fa_ct_b : packoffset(c25);\n    float4 _653_fa_ct_vpx : packoffset(c26);\n    float4 _653_fa_ct_vpy : packoffset(c27);\n    float4 _653_fa_ct_vpw : packoffset(c28);\n    float4 _653_fa_ct_fwd : packoffset(c29);\n    float4 _653_fa_tr_a : packoffset(c30);\n    float4 _653_fa_tr_b : packoffset(c31);\n    float4 _653_fa_probe_sh[9] : packoffset(c32);\n    float4 _653_fa_atlas : packoffset(c41);\n    float4 _653_fa_rpa_tile : packoffset(c42);\n    float4 _653_fa_rpa_pos : packoffset(c43);\n    float4 _653_fa_rpa_bx : packoffset(c44);\n    float4 _653_fa_rpa_by : packoffset(c45);\n    float4 _653_fa_rpa_bz : packoffset(c46);\n    float4 _653_fa_rpb_tile : packoffset(c47);\n    float4 _653_fa_rpb_pos : packoffset(c48);\n    float4 _653_fa_rpb_bx : packoffset(c49);\n    float4 _653_fa_rpb_by : packoffset(c50);\n    float4 _653_fa_rpb_bz : packoffset(c51);\n    float4 _653_fa_gi : packoffset(c52);\n    float4 _653_fa_gi_px : packoffset(c53);\n    float4 _653_fa_pv : packoffset(c54);\n    float4 _653_fa_retro : packoffset(c55);\n    float4 _653_fa_retro_b : packoffset(c56);\n    float4 _653_fa_layers_e : packoffset(c57);\n    float4 _653_fa_layers_f : packoffset(c58);\n    float4 _653_fa_leaf_a : packoffset(c59);\n    float4 _653_fa_leaf_b : packoffset(c60);\n    float4 _653_fa_weather : packoffset(c61);\n    float4 _653_fa_weather2 : packoffset(c62);\n    float4 _653_fa_vt[5] : packoffset(c63);\n    float4 _653_fa_weather3 : packoffset(c68);\n    float4 _653_fa_weather4 : packoffset(c69);\n    float4 _653_fa_camera_pos_r : packoffset(c70);\n    float4 _653_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _659;\n    if (_653_fa_retro_b.z > 0.5f)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0f)\n    {\n        _200 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    float4 _219 = fa_vt_texel(param);\n    float2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    float2 _243 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _246 = frac(uv);\n    float2 _261 = min(floor((_246 * _243) * 0.0078125f.xx), ceil(_243 * 0.0078125f.xx) - 1.0f.xx);\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    float4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0f, 0.0f);\n    float _329 = floor(_324 * 0.000244140625f);\n    float _334 = _324 - (_329 * 4096.0f);\n    float _339 = floor(_334 * 0.015625f);\n    float2 _355 = max(floor(info.yz * exp2(-_329)), 1.0f.xx);\n    return float4((((float2(_334 - (_339 * 64.0f), _339) * 136.0f) + 4.0f.xx) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _355 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _412 = dx * info.yz;\n    float2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _458 = clamp((0.5f * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0f, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _488 = dx * tap.zw;\n    float2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0f)\n    {\n        _505 = 4.0f / _501;\n    }\n    else\n    {\n        _505 = 1.0f;\n    }\n    return float4(_488 * _505, _493 * _505);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _547 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _553 = min(_547, 128.0f.xx - _547);\n    float3 _568 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _578 = (min(_553.x, _553.y) < 2.0f).xxx;\n    return float4(float3(_578.x ? 0.0f.xxx.x : _568.x, _578.y ? 0.0f.xxx.y : _568.y, _578.z ? 0.0f.xxx.z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _686 = ddx(i.uv);\n    float2 _690 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_653_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _653_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _686;\n        float2 param_3 = _690;\n        float param_4 = _653_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _686;\n        float2 param_9 = _690;\n        float4 param_10 = param_5;\n        float param_11 = _653_fa_vt[0].w;\n        float4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _686;\n        float2 param_13 = _690;\n        float4 param_14 = param_6;\n        float param_15 = _653_fa_vt[0].w;\n        float4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _732.xy, _732.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _743.xy, _743.zw), param_7.xxxx);\n        if (_653_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _653_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_19 = _653_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _802 = fa_tex_fix(param_21, param_22);\n    float4 _1962 = base_t;\n    _1962.x = _802.x;\n    _1962.y = _802.y;\n    _1962.z = _802.z;\n    base_t = _1962;\n    float4 _817 = (_1962 * _653_fa_base_color) * i.vertex_color;\n    float3 _1894 = i.world_normal;\n    float2 _1917 = 0.0f.xx;\n    if (_653_fa_maps.z > 0.5f)\n    {\n        float2 _839 = ddx(i.uv);\n        float2 _843 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_653_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _653_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _839;\n            float2 param_26 = _843;\n            float param_27 = _653_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _839;\n            float2 param_32 = _843;\n            float4 param_33 = param_28;\n            float param_34 = _653_fa_vt[1].w;\n            float4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _839;\n            float2 param_36 = _843;\n            float4 param_37 = param_29;\n            float param_38 = _653_fa_vt[1].w;\n            float4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _882.xy, _882.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _893.xy, _893.zw), param_30.xxxx);\n            if (_653_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _653_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n        }\n        float param_42 = _653_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _952 = fa_tex_fix(param_44, param_45);\n        float3 m = (_952 * 2.0f) - 1.0f.xxx;\n        bool _959 = _653_fa_layers_f.w > 0.5f;\n        bool _966;\n        if (_959)\n        {\n            _966 = _653_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1917 = m.xy;\n        }\n        else\n        {\n            float3 _975 = m;\n            float2 _977 = _975.xy * _653_fa_maps.x;\n            float3 _1971 = _975;\n            _1971.x = _977.x;\n            _1971.y = _977.y;\n            m = _1971;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1971;\n            _1894 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _991 = ddx(i.uv);\n    float2 _995 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_653_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _653_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _991;\n        float2 param_51 = _995;\n        float param_52 = _653_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _991;\n        float2 param_57 = _995;\n        float4 param_58 = param_53;\n        float param_59 = _653_fa_vt[2].w;\n        float4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _991;\n        float2 param_61 = _995;\n        float4 param_62 = param_54;\n        float param_63 = _653_fa_vt[2].w;\n        float4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1034.xy, _1034.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1045.xy, _1045.zw), param_55.xxxx);\n        if (_653_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _653_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_67 = _653_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1103 = fa_tex_fix(param_69, param_70);\n    float4 _1975 = mrt;\n    _1975.x = _1103.x;\n    _1975.y = _1103.y;\n    _1975.z = _1103.z;\n    mrt = _1975;\n    float2 _1129 = ddx(i.uv);\n    float2 _1133 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_653_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _653_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1129;\n        float2 param_74 = _1133;\n        float param_75 = _653_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1129;\n        float2 param_80 = _1133;\n        float4 param_81 = param_76;\n        float param_82 = _653_fa_vt[3].w;\n        float4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1129;\n        float2 param_84 = _1133;\n        float4 param_85 = param_77;\n        float param_86 = _653_fa_vt[3].w;\n        float4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1172.xy, _1172.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1183.xy, _1183.zw), param_78.xxxx);\n        if (_653_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _653_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    float param_90 = _653_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1243 = fa_tex_fix(param_92, param_93);\n    float2 _1255 = ddx(i.uv);\n    float2 _1259 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_653_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _653_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1255;\n        float2 param_97 = _1259;\n        float param_98 = _653_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1255;\n        float2 param_103 = _1259;\n        float4 param_104 = param_99;\n        float param_105 = _653_fa_vt[4].w;\n        float4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1255;\n        float2 param_107 = _1259;\n        float4 param_108 = param_100;\n        float param_109 = _653_fa_vt[4].w;\n        float4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1298.xy, _1298.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1309.xy, _1309.zw), param_101.xxxx);\n        if (_653_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _653_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _653_fa_env_horizon.w);\n    }\n    if (_653_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _653_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1379 = fa_tex_fix(param_115, param_116);\n    float _1899 = _653_fa_layers_a.x;\n    float _1900 = _653_fa_layers_a.y;\n    float _1903 = _653_fa_layers_a.z;\n    float _1902 = _653_fa_layers_b.w;\n    float _1905 = _653_fa_layers_c.x;\n    if (_653_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_653_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1899 *= _1243.y;\n            _1900 *= _1243.z;\n            _1902 *= occ_t.w;\n        }\n        if (_653_fa_layers_c.z > 1.5f)\n        {\n            _1903 *= mrt.x;\n            _1905 *= mrt.w;\n        }\n    }\n    Surface _1944 = { _817.xyz, _817.w, _1894, clamp(_653_fa_pbr.x * _1103.z, 0.0f, 1.0f), clamp(_653_fa_pbr.y * _1103.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_653_fa_maps.y * (_1243.x - 1.0f)), _653_fa_emissive.xyz + (_653_fa_model_emissive.xyz * _1379), _1899, _1900, _653_fa_layers_b.xyz, _1902, _1903, _653_fa_layers_a.w, _1905, _653_fa_layers_c.y, _653_fa_layers_d.xyz, _653_fa_tr_a.x, _653_fa_tr_a.y, _653_fa_tr_b.xyz, _653_fa_tr_a.z, _653_fa_layers_e.x, _653_fa_layers_e.y, _653_fa_layers_e.z, _653_fa_layers_f.xyz, _653_fa_layers_e.w, _1917 };\n    return _1944;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1765 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1765 = -_1765;\n    }\n    float2 param = fa_uv;\n    float2 _1547 = fa_retro_uv(param);\n    bool _1555 = _653_fa_stereo_px.x > 0.0f;\n    bool _1563;\n    if (_1555)\n    {\n        _1563 = gl_FragCoord.x >= _653_fa_stereo_px.x;\n    }\n    else\n    {\n        _1563 = _1555;\n    }\n    float4 _1564;\n    if (_1563)\n    {\n        _1564 = _653_fa_camera_pos_r;\n    }\n    else\n    {\n        _1564 = _653_fa_camera_pos;\n    }\n    float3 _1577 = normalize(_1564.xyz - fa_world_pos);\n    SurfaceInput _1778 = { fa_world_pos, _1765, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing };\n    SurfaceInput param_1 = _1778;\n    SurfaceInput _1786 = { fa_world_pos, _1765, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing };\n    SurfaceInput param_2 = _1786;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1592 = normalize(param_3.normal);\n    float3 _1607 = normalize(float3(dot(fa_pre_r0, _1592), dot(fa_pre_r1, _1592), dot(fa_pre_r2, _1592)));\n    float _1619 = _1607.z;\n    float2 e = _1607.xy / ((abs(_1607.x) + abs(_1607.y)) + abs(_1619)).xx;\n    if (_1619 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1662 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1669;\n    if (_1662)\n    {\n        _1669 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _119_fa_view_proj : packoffset(c0);\n    row_major float4x4 _119_fa_light_vp : packoffset(c4);\n    float4 _119_fa_uv_scale : packoffset(c8);\n    float4 _119_fa_time : packoffset(c9);\n    float4 _119_fa_lm_so : packoffset(c10);\n    float4 _119_fa_retro : packoffset(c11);\n    float4 _119_fa_weather : packoffset(c12);\n    float4 _119_fa_weather2 : packoffset(c13);\n    float4 _119_fa_wind_a : packoffset(c14);\n    float4 _119_fa_wind_b : packoffset(c15);\n    row_major float4x4 _119_fa_view_proj_r : packoffset(c16);\n    float4 _119_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _851_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _851_fa_vel_prev_vp : packoffset(c4);\n    float4 _851_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _400;\n    if (h <= (-3))\n    {\n        _400 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _400 = h;\n    }\n    return _400;\n}\n\nint fa_morph_header()\n{\n    int param = int(_414_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _423 = fa_morph_header();\n    if (_423 < 0)\n    {\n        return;\n    }\n    int param = _423;\n    float4 _432 = fa_pal_texel(param);\n    int _438 = min(int(_432.x), 64);\n    int _442 = int(_432.y);\n    int _447 = max(int(_432.z), 1);\n    int _451 = int(_432.w);\n    int _454 = _451 & 1;\n    int _455 = 1 + _454;\n    int _459 = _455 + ((_451 >> 1) & 1);\n    if (gl_VertexIndex >= _442)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _498;\n    for (int i = 0; i < _438; i++)\n    {\n        int param_1 = (_423 + 1) + (i >> 1);\n        float4 _493 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _498 = _493.xy;\n        }\n        else\n        {\n            _498 = _493.zw;\n        }\n        int _516 = ((int(_498.x) * _442) + gl_VertexIndex) * _459;\n        int param_2 = _516;\n        int param_3 = _447;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _498.y);\n        if (shading)\n        {\n            if (_454 != 0)\n            {\n                int param_4 = _516 + 1;\n                int param_5 = _447;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _498.y);\n            }\n            if ((_451 & 2) != 0)\n            {\n                int param_6 = _516 + _455;\n                int param_7 = _447;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _498.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _575 = tangent;\n    float3 _577 = _575.xyz + dt;\n    tangent.x = _577.x;\n    tangent.y = _577.y;\n    tangent.z = _577.z;\n    bool _591;\n    if (shading)\n    {\n        _591 = int(_414_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _591 = shading;\n    }\n    if (_591)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_451 & 2) != 0)\n        {\n            float4 _607 = tangent;\n            float4 _609 = tangent;\n            float4 _614 = tangent;\n            float3 _616 = _614.xyz * rsqrt(max(dot(_607.xyz, _609.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _616.x;\n            tangent.y = _616.y;\n            tangent.z = _616.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _119_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1136 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _119_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1136;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _127 = _119_fa_stereo.x > 0.5f;\n    bool _137;\n    if (_127)\n    {\n        _137 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _137 = _127;\n    }\n    float4x4 _139;\n    if (_137)\n    {\n        _139 = _119_fa_view_proj_r;\n    }\n    else\n    {\n        _139 = _119_fa_view_proj;\n    }\n    return _139;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _155 = _119_fa_retro.x > 0.0f;\n    bool _162;\n    if (_155)\n    {\n        _162 = p.w > 0.0f;\n    }\n    else\n    {\n        _162 = _155;\n    }\n    if (_162)\n    {\n        float2 _175 = float2(_119_fa_retro.x * _119_fa_retro.y, _119_fa_retro.x) * 0.5f;\n        float4 _176 = p;\n        float _179 = p.w;\n        float _190 = p.w;\n        float2 _191 = (floor(((_176.xy / _179.xx) * _175) + 0.5f.xx) / _175) * _190;\n        p.x = _191.x;\n        p.y = _191.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _203;\n    if (_119_fa_retro.z > 0.5f)\n    {\n        _203 = uv * p.w;\n    }\n    else\n    {\n        _203 = uv;\n    }\n    return _203;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _643 = fa_pal_texel(param);\n    int _648 = min(int(_643.x), 64);\n    int _652 = int(_643.y);\n    int _657 = max(int(_643.z), 1);\n    int _661 = int(_643.w);\n    int _669 = (1 + (_661 & 1)) + ((_661 >> 1) & 1);\n    if (gl_VertexIndex >= _652)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _700;\n    for (int i = 0; i < _648; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _695 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _700 = _695.xy;\n        }\n        else\n        {\n            _700 = _695.zw;\n        }\n        int param_2 = ((int(_700.x) * _652) + gl_VertexIndex) * _669;\n        int param_3 = _657;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _700.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _736 = int(_414_fa_skin_info.z);\n    int hp = _736;\n    int _739;\n    if (_736 == (-2))\n    {\n        _739 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _739 = fa_morph_at(param);\n    }\n    hp = _739;\n    if (_739 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _855;\n    if (has_prev)\n    {\n        _855 = _851_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _855 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _870 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1143 = _870.world_pos;\n    float4 _880 = float4(_1143, 1.0f);\n    fa_world_pos = _1143;\n    fa_world_normal = _870.world_normal;\n    fa_world_tangent = _870.world_tangent;\n    fa_vertex_color = _870.color;\n    float4 _898 = mul(_880, fa_view_proj_eye());\n    float4 clip = _898;\n    float4 param_6 = _898;\n    float4 _904 = fa_retro_snap(param_6);\n    clip = _904;\n    float2 param_7 = _870.uv;\n    float4 param_8 = _904;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_880, _119_fa_light_vp).z;\n    fa_pre_r0 = float3(_119_fa_light_vp[0].x, _119_fa_light_vp[1].x, _119_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_119_fa_light_vp[0].y, _119_fa_light_vp[1].y, _119_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_119_fa_light_vp[0].z, _119_fa_light_vp[1].z, _119_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_855)\n    {\n        float4 _967 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_880, _851_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1143 + mul(_967, fa_prev_model()).xyz) - mul(_967, model).xyz, 1.0f), _851_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _108_fa_view_proj : packoffset(c0);\n    row_major float4x4 _108_fa_light_vp : packoffset(c4);\n    float4 _108_fa_uv_scale : packoffset(c8);\n    float4 _108_fa_time : packoffset(c9);\n    float4 _108_fa_lm_so : packoffset(c10);\n    float4 _108_fa_retro : packoffset(c11);\n    float4 _108_fa_weather : packoffset(c12);\n    float4 _108_fa_weather2 : packoffset(c13);\n    float4 _108_fa_wind_a : packoffset(c14);\n    float4 _108_fa_wind_b : packoffset(c15);\n    row_major float4x4 _108_fa_view_proj_r : packoffset(c16);\n    float4 _108_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _403_fa_skin_info : packoffset(c0);\n    float4 _403_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _883_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _883_fa_vel_prev_vp : packoffset(c4);\n    float4 _883_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _213 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_213 >> 16) & 255), float((_213 >> 8) & 255), float(_213 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _369 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _369) & 65535u);\n    return float((weights[i >> 1] >> _369) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _415 = int(_403_fa_skin_layout.x);\n    if (_415 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _432 = asfloat(weights[i]);\n            int _445 = base + ((int(joints[i]) + ((_432 < 0.0f) ? 256 : 0)) * 3);\n            float _448 = abs(_432);\n            int param = _445;\n            r0 += (fa_pal_texel(param) * _448);\n            int param_1 = _445 + 1;\n            r1 += (fa_pal_texel(param_1) * _448);\n            int param_2 = _445 + 2;\n            r2 += (fa_pal_texel(param_2) * _448);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _415)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _499 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_499 == 0.0f)\n            {\n                break;\n            }\n            int _510 = base + (param_6 * 3);\n            total += _499;\n            int param_7 = _510;\n            r0 += (fa_pal_texel(param_7) * _499);\n            int param_8 = _510 + 1;\n            r1 += (fa_pal_texel(param_8) * _499);\n            int param_9 = _510 + 2;\n            r2 += (fa_pal_texel(param_9) * _499);\n        }\n        if ((_415 < 8) && (total > 0.0f))\n        {\n            float4 _548 = total.xxxx;\n            r0 /= _548;\n            r1 /= _548;\n            r2 /= _548;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _108_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1172 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _108_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1172;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _115 = _108_fa_stereo.x > 0.5f;\n    bool _125;\n    if (_115)\n    {\n        _125 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _125 = _115;\n    }\n    float4x4 _127;\n    if (_125)\n    {\n        _127 = _108_fa_view_proj_r;\n    }\n    else\n    {\n        _127 = _108_fa_view_proj;\n    }\n    return _127;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _143 = _108_fa_retro.x > 0.0f;\n    bool _150;\n    if (_143)\n    {\n        _150 = p.w > 0.0f;\n    }\n    else\n    {\n        _150 = _143;\n    }\n    if (_150)\n    {\n        float2 _163 = float2(_108_fa_retro.x * _108_fa_retro.y, _108_fa_retro.x) * 0.5f;\n        float4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        float2 _179 = (floor(((_164.xy / _167.xx) * _163) + 0.5f.xx) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _191;\n    if (_108_fa_retro.z > 0.5f)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_403_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _633 = int(_403_fa_skin_layout.x);\n    if (_633 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _650 = asfloat(weights[i]);\n            int _662 = base + ((int(joints[i]) + ((_650 < 0.0f) ? 256 : 0)) * 3);\n            float _665 = abs(_650);\n            int param = _662;\n            r0 += (fa_prev_pal_texel(param) * _665);\n            int param_1 = _662 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _665);\n            int param_2 = _662 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _665);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _633)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _716 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_716 == 0.0f)\n            {\n                break;\n            }\n            int _727 = base + (param_6 * 3);\n            total += _716;\n            int param_7 = _727;\n            r0 += (fa_prev_pal_texel(param_7) * _716);\n            int param_8 = _727 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _716);\n            int param_9 = _727 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _716);\n        }\n        if ((_633 < 8) && (total > 0.0f))\n        {\n            float4 _765 = total.xxxx;\n            r0 /= _765;\n            r1 /= _765;\n            r2 /= _765;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1071, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _887;\n    if (has_prev)\n    {\n        _887 = _883_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _887 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _902 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1179 = _902.world_pos;\n    float4 _912 = float4(_1179, 1.0f);\n    fa_world_pos = _1179;\n    fa_world_normal = _902.world_normal;\n    fa_world_tangent = _902.world_tangent;\n    fa_vertex_color = _902.color;\n    float4 _930 = mul(_912, fa_view_proj_eye());\n    float4 clip = _930;\n    float4 param_6 = _930;\n    float4 _936 = fa_retro_snap(param_6);\n    clip = _936;\n    float2 param_7 = _902.uv;\n    float4 param_8 = _936;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_912, _108_fa_light_vp).z;\n    fa_pre_r0 = float3(_108_fa_light_vp[0].x, _108_fa_light_vp[1].x, _108_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_108_fa_light_vp[0].y, _108_fa_light_vp[1].y, _108_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_108_fa_light_vp[0].z, _108_fa_light_vp[1].z, _108_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_887)\n    {\n        float4 _1000 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_912, _883_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1179 + mul(_1000, fa_prev_model()).xyz) - mul(_1000, model).xyz, 1.0f), _883_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1131, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _143_fa_view_proj : packoffset(c0);\n    row_major float4x4 _143_fa_light_vp : packoffset(c4);\n    float4 _143_fa_uv_scale : packoffset(c8);\n    float4 _143_fa_time : packoffset(c9);\n    float4 _143_fa_lm_so : packoffset(c10);\n    float4 _143_fa_retro : packoffset(c11);\n    float4 _143_fa_weather : packoffset(c12);\n    float4 _143_fa_weather2 : packoffset(c13);\n    float4 _143_fa_wind_a : packoffset(c14);\n    float4 _143_fa_wind_b : packoffset(c15);\n    row_major float4x4 _143_fa_view_proj_r : packoffset(c16);\n    float4 _143_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _438_fa_skin_info : packoffset(c0);\n    float4 _438_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1329_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1329_fa_vel_prev_vp : packoffset(c4);\n    float4 _1329_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _248 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_248 >> 16) & 255), float((_248 >> 8) & 255), float(_248 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _886;\n    if (h <= (-3))\n    {\n        _886 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _886 = h;\n    }\n    return _886;\n}\n\nint fa_morph_header()\n{\n    int param = int(_438_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _906 = fa_morph_header();\n    if (_906 < 0)\n    {\n        return;\n    }\n    int param = _906;\n    float4 _915 = fa_pal_texel(param);\n    int _921 = min(int(_915.x), 64);\n    int _925 = int(_915.y);\n    int _930 = max(int(_915.z), 1);\n    int _934 = int(_915.w);\n    int _937 = _934 & 1;\n    int _938 = 1 + _937;\n    int _942 = _938 + ((_934 >> 1) & 1);\n    if (gl_VertexIndex >= _925)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _981;\n    for (int i = 0; i < _921; i++)\n    {\n        int param_1 = (_906 + 1) + (i >> 1);\n        float4 _976 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _981 = _976.xy;\n        }\n        else\n        {\n            _981 = _976.zw;\n        }\n        int _999 = ((int(_981.x) * _925) + gl_VertexIndex) * _942;\n        int param_2 = _999;\n        int param_3 = _930;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _981.y);\n        if (shading)\n        {\n            if (_937 != 0)\n            {\n                int param_4 = _999 + 1;\n                int param_5 = _930;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _981.y);\n            }\n            if ((_934 & 2) != 0)\n            {\n                int param_6 = _999 + _938;\n                int param_7 = _930;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _981.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1058 = tangent;\n    float3 _1060 = _1058.xyz + dt;\n    tangent.x = _1060.x;\n    tangent.y = _1060.y;\n    tangent.z = _1060.z;\n    bool _1074;\n    if (shading)\n    {\n        _1074 = int(_438_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1074 = shading;\n    }\n    if (_1074)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_934 & 2) != 0)\n        {\n            float4 _1090 = tangent;\n            float4 _1092 = tangent;\n            float4 _1097 = tangent;\n            float3 _1099 = _1097.xyz * rsqrt(max(dot(_1090.xyz, _1092.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1099.x;\n            tangent.y = _1099.y;\n            tangent.z = _1099.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _404 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _404) & 65535u);\n    return float((weights[i >> 1] >> _404) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _450 = int(_438_fa_skin_layout.x);\n    if (_450 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _467 = asfloat(weights[i]);\n            int _480 = base + ((int(joints[i]) + ((_467 < 0.0f) ? 256 : 0)) * 3);\n            float _483 = abs(_467);\n            int param = _480;\n            r0 += (fa_pal_texel(param) * _483);\n            int param_1 = _480 + 1;\n            r1 += (fa_pal_texel(param_1) * _483);\n            int param_2 = _480 + 2;\n            r2 += (fa_pal_texel(param_2) * _483);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _450)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _534 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_534 == 0.0f)\n            {\n                break;\n            }\n            int _545 = base + (param_6 * 3);\n            total += _534;\n            int param_7 = _545;\n            r0 += (fa_pal_texel(param_7) * _534);\n            int param_8 = _545 + 1;\n            r1 += (fa_pal_texel(param_8) * _534);\n            int param_9 = _545 + 2;\n            r2 += (fa_pal_texel(param_9) * _534);\n        }\n        if ((_450 < 8) && (total > 0.0f))\n        {\n            float4 _583 = total.xxxx;\n            r0 /= _583;\n            r1 /= _583;\n            r2 /= _583;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _143_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _303 = cross(model[1].xyz, model[2].xyz);\n    float _307 = (dot(model[0].xyz, _303) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1638 = { mul(float4(position, 1.0f), model).xyz, (((_303 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _307, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _307), texcoord0 * _143_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1638;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _150 = _143_fa_stereo.x > 0.5f;\n    bool _160;\n    if (_150)\n    {\n        _160 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _160 = _150;\n    }\n    float4x4 _162;\n    if (_160)\n    {\n        _162 = _143_fa_view_proj_r;\n    }\n    else\n    {\n        _162 = _143_fa_view_proj;\n    }\n    return _162;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _178 = _143_fa_retro.x > 0.0f;\n    bool _185;\n    if (_178)\n    {\n        _185 = p.w > 0.0f;\n    }\n    else\n    {\n        _185 = _178;\n    }\n    if (_185)\n    {\n        float2 _198 = float2(_143_fa_retro.x * _143_fa_retro.y, _143_fa_retro.x) * 0.5f;\n        float4 _199 = p;\n        float _202 = p.w;\n        float _213 = p.w;\n        float2 _214 = (floor(((_199.xy / _202.xx) * _198) + 0.5f.xx) / _198) * _213;\n        p.x = _214.x;\n        p.y = _214.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _226;\n    if (_143_fa_retro.z > 0.5f)\n    {\n        _226 = uv * p.w;\n    }\n    else\n    {\n        _226 = uv;\n    }\n    return _226;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_438_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _668 = int(_438_fa_skin_layout.x);\n    if (_668 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _685 = asfloat(weights[i]);\n            int _697 = base + ((int(joints[i]) + ((_685 < 0.0f) ? 256 : 0)) * 3);\n            float _700 = abs(_685);\n            int param = _697;\n            r0 += (fa_prev_pal_texel(param) * _700);\n            int param_1 = _697 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _700);\n            int param_2 = _697 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _700);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _668)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _751 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_751 == 0.0f)\n            {\n                break;\n            }\n            int _762 = base + (param_6 * 3);\n            total += _751;\n            int param_7 = _762;\n            r0 += (fa_prev_pal_texel(param_7) * _751);\n            int param_8 = _762 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _751);\n            int param_9 = _762 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _751);\n        }\n        if ((_668 < 8) && (total > 0.0f))\n        {\n            float4 _800 = total.xxxx;\n            r0 /= _800;\n            r1 /= _800;\n            r2 /= _800;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1126 = fa_pal_texel(param);\n    int _1131 = min(int(_1126.x), 64);\n    int _1135 = int(_1126.y);\n    int _1140 = max(int(_1126.z), 1);\n    int _1144 = int(_1126.w);\n    int _1152 = (1 + (_1144 & 1)) + ((_1144 >> 1) & 1);\n    if (gl_VertexIndex >= _1135)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1183;\n    for (int i = 0; i < _1131; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1178 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1183 = _1178.xy;\n        }\n        else\n        {\n            _1183 = _1178.zw;\n        }\n        int param_2 = ((int(_1183.x) * _1135) + gl_VertexIndex) * _1152;\n        int param_3 = _1140;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1183.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1219 = int(_438_fa_skin_info.z);\n    int hp = _1219;\n    int _1222;\n    if (_1219 == (-2))\n    {\n        _1222 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1222 = fa_morph_at(param);\n    }\n    hp = _1222;\n    if (_1222 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1516 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1516, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1333;\n    if (has_prev)\n    {\n        _1333 = _1329_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1645 = _1348.world_pos;\n    float4 _1358 = float4(_1645, 1.0f);\n    fa_world_pos = _1645;\n    fa_world_normal = _1348.world_normal;\n    fa_world_tangent = _1348.world_tangent;\n    fa_vertex_color = _1348.color;\n    float4 _1376 = mul(_1358, fa_view_proj_eye());\n    float4 clip = _1376;\n    float4 param_6 = _1376;\n    float4 _1382 = fa_retro_snap(param_6);\n    clip = _1382;\n    float2 param_7 = _1348.uv;\n    float4 param_8 = _1382;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1358, _143_fa_light_vp).z;\n    fa_pre_r0 = float3(_143_fa_light_vp[0].x, _143_fa_light_vp[1].x, _143_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_143_fa_light_vp[0].y, _143_fa_light_vp[1].y, _143_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_143_fa_light_vp[0].z, _143_fa_light_vp[1].z, _143_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1333)\n    {\n        float4 _1445 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1358, _1329_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1645 + mul(_1445, fa_prev_model()).xyz) - mul(_1445, model).xyz, 1.0f), _1329_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1525 = int(fa_inst_m0.w);\n    fa_anim_header = _1525;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1525;\n    float4x4 _1601 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1601, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
