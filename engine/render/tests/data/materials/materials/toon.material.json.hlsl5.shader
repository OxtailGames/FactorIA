{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "hlsl5",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _646_fa_camera_pos : packoffset(c0);\n    float4 _646_fa_ambient : packoffset(c1);\n    float4 _646_fa_base_color : packoffset(c2);\n    float4 _646_fa_emissive : packoffset(c3);\n    float4 _646_fa_model_emissive : packoffset(c4);\n    float4 _646_fa_pbr : packoffset(c5);\n    float4 _646_fa_maps : packoffset(c6);\n    float4 _646_fa_fog : packoffset(c7);\n    float4 _646_fa_fog_b : packoffset(c8);\n    float4 _646_fa_fog_c : packoffset(c9);\n    float4 _646_fa_counts : packoffset(c10);\n    float4 _646_fa_env_sky : packoffset(c11);\n    float4 _646_fa_env_horizon : packoffset(c12);\n    float4 _646_fa_time : packoffset(c13);\n    float4 _646_fa_cl_vpx : packoffset(c14);\n    float4 _646_fa_cl_vpy : packoffset(c15);\n    float4 _646_fa_cl_vpw : packoffset(c16);\n    float4 _646_fa_cl_fwd : packoffset(c17);\n    float4 _646_fa_cl_grid : packoffset(c18);\n    float4 _646_fa_cl_info : packoffset(c19);\n    float4 _646_fa_layers_a : packoffset(c20);\n    float4 _646_fa_layers_b : packoffset(c21);\n    float4 _646_fa_layers_c : packoffset(c22);\n    float4 _646_fa_layers_d : packoffset(c23);\n    float4 _646_fa_ct_a : packoffset(c24);\n    float4 _646_fa_ct_b : packoffset(c25);\n    float4 _646_fa_ct_vpx : packoffset(c26);\n    float4 _646_fa_ct_vpy : packoffset(c27);\n    float4 _646_fa_ct_vpw : packoffset(c28);\n    float4 _646_fa_ct_fwd : packoffset(c29);\n    float4 _646_fa_tr_a : packoffset(c30);\n    float4 _646_fa_tr_b : packoffset(c31);\n    float4 _646_fa_probe_sh[9] : packoffset(c32);\n    float4 _646_fa_atlas : packoffset(c41);\n    float4 _646_fa_rpa_tile : packoffset(c42);\n    float4 _646_fa_rpa_pos : packoffset(c43);\n    float4 _646_fa_rpa_bx : packoffset(c44);\n    float4 _646_fa_rpa_by : packoffset(c45);\n    float4 _646_fa_rpa_bz : packoffset(c46);\n    float4 _646_fa_rpb_tile : packoffset(c47);\n    float4 _646_fa_rpb_pos : packoffset(c48);\n    float4 _646_fa_rpb_bx : packoffset(c49);\n    float4 _646_fa_rpb_by : packoffset(c50);\n    float4 _646_fa_rpb_bz : packoffset(c51);\n    float4 _646_fa_gi : packoffset(c52);\n    float4 _646_fa_gi_px : packoffset(c53);\n    float4 _646_fa_retro : packoffset(c54);\n    float4 _646_fa_retro_b : packoffset(c55);\n    float4 _646_fa_layers_e : packoffset(c56);\n    float4 _646_fa_layers_f : packoffset(c57);\n    float4 _646_fa_leaf_a : packoffset(c58);\n    float4 _646_fa_leaf_b : packoffset(c59);\n    float4 _646_fa_weather : packoffset(c60);\n    float4 _646_fa_weather2 : packoffset(c61);\n    float4 _646_fa_weather3 : packoffset(c62);\n    float4 _646_fa_weather4 : packoffset(c63);\n    float4 _646_fa_camera_pos_r : packoffset(c64);\n    float4 _646_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2333_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2333_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2333_fa_shadow_info[4] : packoffset(c20);\n    float4 _2333_fa_shadow_split : packoffset(c24);\n    float4 _2333_fa_shadow_cfg : packoffset(c25);\n    float4 _2333_fa_shadow_bias : packoffset(c26);\n    float4 _2333_fa_shadow_eye : packoffset(c27);\n    float4 _2333_fa_shadow_fwd : packoffset(c28);\n    float4 _2333_fa_shadow_lcfg : packoffset(c29);\n    float4 _2333_fa_vsm_win[12] : packoffset(c30);\n    float4 _2333_fa_vsm_ax : packoffset(c42);\n    float4 _2333_fa_vsm_ay : packoffset(c43);\n    float4 _2333_fa_vsm_az : packoffset(c44);\n    float4 _2333_fa_vsm_sel : packoffset(c45);\n    float4 _2333_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6208_dark : packoffset(c0);\n    float _6208_fa_pad0 : packoffset(c0.y);\n    float _6208_fa_pad1 : packoffset(c0.z);\n    float _6208_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6273;\n    if (_646_fa_retro_b.z > 0.5f)\n    {\n        _6273 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6273 = uv;\n    }\n    return _6273;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1595 = _646_fa_cl_info.x < 0.0f;\n    bool _1602;\n    if (!_1595)\n    {\n        _1602 = _646_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1602 = _1595;\n    }\n    bool _1610;\n    if (!_1602)\n    {\n        _1610 = _646_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1610 = _1602;\n    }\n    bool _1617;\n    if (!_1610)\n    {\n        _1617 = _646_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1617 = _1610;\n    }\n    bool _1624;\n    if (!_1617)\n    {\n        _1624 = _646_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1624 = _1617;\n    }\n    if (_1624)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1634 = float4(world_pos, 1.0f);\n    float _1640 = dot(_646_fa_cl_vpw, _1634);\n    if (!(_1640 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1662 = float2(dot(_646_fa_cl_vpx, _1634), dot(_646_fa_cl_vpy, _1634)) / _1640.xx;\n    int _1666 = int(_646_fa_cl_grid.x);\n    int _1670 = int(_646_fa_cl_grid.y);\n    int param = (int(_646_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_646_fa_cl_fwd.xyz, world_pos) + _646_fa_cl_fwd.w, _646_fa_cl_grid.w) / _646_fa_cl_grid.w) * _646_fa_cl_grid.z)), 0, int(_646_fa_cl_info.y) - 1) * _1670) + clamp(int(floor(((_1662.y * 0.5f) + 0.5f) * _646_fa_cl_grid.y)), 0, _1670 - 1)) * _1666)) + clamp(int(floor(((_1662.x * 0.5f) + 0.5f) * _646_fa_cl_grid.x)), 0, _1666 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1746 = fa_cluster_texel(param);\n    return int2(int(_1746.x), int(_1746.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5957 = dot(_646_fa_ct_fwd.xyz, world_pos) + _646_fa_ct_fwd.w;\n    float _5960 = fwidth(_5957);\n    bool _5963 = _646_fa_ct_b.y > 0.5f;\n    bool _5970;\n    if (!_5963)\n    {\n        _5970 = _646_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5970 = _5963;\n    }\n    if (_5970)\n    {\n        fa_rt_slope = min(1.5f * _5960, 0.100000001490116119384765625f * _5957);\n    }\n    fa_cl_ndir = int(_646_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5985 = fa_cluster_lookup(param);\n    fa_cl_slot = _5985.x;\n    fa_cl_local = _5985.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6257 = fa_linear_to_srgb(param);\n        c = _6257;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6265 = fa_srgb_to_linear(param_1);\n            c = _6265;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _454;\n    if (i.front_facing)\n    {\n        _454 = i.world_normal;\n    }\n    else\n    {\n        _454 = -i.world_normal;\n    }\n    float3 _478 = normalize(i.world_tangent.xyz - (_454 * dot(_454, i.world_tangent.xyz)));\n    float3 _505 = normalize(((_478 * m.x) + ((cross(_454, _478) * i.world_tangent.w) * m.y)) + (_454 * m.z));\n    float3 _508;\n    if (i.front_facing)\n    {\n        _508 = _505;\n    }\n    else\n    {\n        _508 = -_505;\n    }\n    return _508;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n    float param = _646_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6419 = fa_tex_fix(param_2, param_3);\n    float4 _10339 = base_t;\n    _10339.x = _6419.x;\n    _10339.y = _6419.y;\n    _10339.z = _6419.z;\n    base_t = _10339;\n    float4 _6433 = (_10339 * _646_fa_base_color) * i.vertex_color;\n    float3 _10081 = i.world_normal;\n    float2 _10104 = 0.0f.xx;\n    if (_646_fa_maps.z > 0.5f)\n    {\n        float param_4 = _646_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6468 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6468 * 2.0f) - 1.0f.xxx;\n        bool _6475 = _646_fa_layers_f.w > 0.5f;\n        bool _6482;\n        if (_6475)\n        {\n            _6482 = _646_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6482 = _6475;\n        }\n        if (_6482)\n        {\n            _10104 = m.xy;\n        }\n        else\n        {\n            float3 _6491 = m;\n            float2 _6493 = _6491.xy * _646_fa_maps.x;\n            float3 _10347 = _6491;\n            _10347.x = _6493.x;\n            _10347.y = _6493.y;\n            m = _10347;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10347;\n            _10081 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n    float param_10 = _646_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6523 = fa_tex_fix(param_12, param_13);\n    float4 _10350 = mrt;\n    _10350.x = _6523.x;\n    _10350.y = _6523.y;\n    _10350.z = _6523.z;\n    mrt = _10350;\n    float4 _6553 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n    float param_14 = _646_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6553.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6564 = fa_tex_fix(param_16, param_17);\n    float param_18 = _646_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6596 = fa_tex_fix(param_20, param_21);\n    float _10086 = _646_fa_layers_a.x;\n    float _10087 = _646_fa_layers_a.y;\n    float _10090 = _646_fa_layers_a.z;\n    float _10089 = _646_fa_layers_b.w;\n    float _10092 = _646_fa_layers_c.x;\n    if (_646_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_646_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10086 *= _6564.y;\n            _10087 *= _6564.z;\n            _10089 *= _6553.w;\n        }\n        if (_646_fa_layers_c.z > 1.5f)\n        {\n            _10090 *= mrt.x;\n            _10092 *= mrt.w;\n        }\n    }\n    Surface _10131 = { _6433.xyz, _6433.w, _10081, clamp(_646_fa_pbr.x * _6523.z, 0.0f, 1.0f), clamp(_646_fa_pbr.y * _6523.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_646_fa_maps.y * (_6564.x - 1.0f)), _646_fa_emissive.xyz + (_646_fa_model_emissive.xyz * _6596), _10086, _10087, _646_fa_layers_b.xyz, _10089, _10090, _646_fa_layers_a.w, _10092, _646_fa_layers_c.y, _646_fa_layers_d.xyz, _646_fa_tr_a.x, _646_fa_tr_a.y, _646_fa_tr_b.xyz, _646_fa_tr_a.z, _646_fa_layers_e.x, _646_fa_layers_e.y, _646_fa_layers_e.z, _646_fa_layers_f.xyz, _646_fa_layers_e.w, _10104 };\n    return _10131;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1826 = rect.zw - rect.xy;\n    float2 _1830 = _1826 * atlas;\n    float2 _1834 = ddx * _1830;\n    float2 _1838 = ddy * _1830;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1826), clamp(0.5f * log2(max(max(dot(_1834, _1834), dot(_1838, _1838)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1871 = _646_fa_counts.y < 0.5f;\n    bool _1878;\n    if (!_1871)\n    {\n        _1878 = _646_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1878 = _1871;\n    }\n    if (_1878)\n    {\n        return;\n    }\n    float3 _1884 = ddx(world_pos);\n    float3 _1887 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1891 = fa_cluster_texel(param);\n    int _1895 = int(_1891.w);\n    if (_1895 < 1)\n    {\n        return;\n    }\n    int _1905 = int(_646_fa_counts.y + 0.5f);\n    int param_1 = _1905;\n    float4 _1909 = fa_light_texel(param_1);\n    float2 _1912 = _1909.yz;\n    int _1916 = int(_1909.w);\n    int param_2 = _1905 + 1;\n    float4 _1921 = fa_light_texel(param_2);\n    float _1922 = _1921.x;\n    int _1928 = int(_646_fa_counts.w + 0.5f) - 1;\n    int _1932 = int(_1891.z);\n    float3 _2197;\n    for (int k = 0; k < _1895; k++)\n    {\n        int _1945 = _1932 + k;\n        int param_3 = _1916 + (_1945 >> 2);\n        int _1962 = (_1905 + 2) + (int(fa_light_texel(param_3)[_1945 & 3]) * 7);\n        int param_4 = _1962 + 6;\n        float4 _1967 = fa_light_texel(param_4);\n        if (((int(_1967.w + 0.5f) >> _1928) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1962;\n        float4 _1982 = fa_light_texel(param_5);\n        int param_6 = _1962 + 1;\n        float4 _1987 = fa_light_texel(param_6);\n        int param_7 = _1962 + 2;\n        float4 _1992 = fa_light_texel(param_7);\n        float3 _1995 = _1982.xyz;\n        float _2000 = dot(_1995, world_pos) + _1982.w;\n        float3 _2002 = _1987.xyz;\n        float _2007 = dot(_2002, world_pos) + _1987.w;\n        float3 _2009 = _1992.xyz;\n        float _2014 = dot(_2009, world_pos) + _1992.w;\n        bool _2019 = abs(_2000) > 0.5f;\n        bool _2027;\n        if (!_2019)\n        {\n            _2027 = abs(_2007) > 0.5f;\n        }\n        else\n        {\n            _2027 = _2019;\n        }\n        bool _2035;\n        if (!_2027)\n        {\n            _2035 = abs(_2014) > 0.5f;\n        }\n        else\n        {\n            _2035 = _2027;\n        }\n        if (_2035)\n        {\n            continue;\n        }\n        float _2050 = clamp(dot(geo_normal, normalize(_2009)) * _1967.z, 0.0f, 1.0f);\n        if (_2050 <= 0.0f)\n        {\n            continue;\n        }\n        float _2070 = (clamp((0.5f - abs(_2014)) * 10.0f, 0.0f, 1.0f) * _2050) * _1967.x;\n        float2 _2078 = float2(_2000 + 0.5f, 0.5f - _2007);\n        float2 _2088 = float2(dot(_1995, _1884), dot(_2002, _1884));\n        float2 _2098 = float2(dot(_1995, _1887), dot(_2002, _1887));\n        int param_8 = _1962 + 5;\n        float4 _2103 = fa_light_texel(param_8);\n        int param_9 = _1962 + 3;\n        float4 _2108 = fa_light_texel(param_9);\n        int param_10 = _1962 + 4;\n        float4 _2113 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2103.xyz;\n        bool _2123 = _2108.z > _2108.x;\n        if (_2123)\n        {\n            float4 param_11 = _2108;\n            float2 param_12 = _2078;\n            float2 param_13 = _1912;\n            float2 param_14 = _2088;\n            float2 param_15 = _2098;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1922 > 0.5f) && (_1922 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2149 = fa_dc_to_linear(param_16);\n                float4 _10182 = tx;\n                _10182.x = _2149.x;\n                _10182.y = _2149.y;\n                _10182.z = _2149.z;\n                tx = _10182;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2070 * tex_a) * _2103.w, 0.0f, 1.0f).xxx);\n        if (_2113.z > _2113.x)\n        {\n            float4 param_17 = _2113;\n            float2 param_18 = _2078;\n            float2 param_19 = _1912;\n            float2 param_20 = _2088;\n            float2 param_21 = _2098;\n            float4 _2193 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1922 > 1.5f)\n            {\n                float3 param_22 = _2193.xyz;\n                float3 _2203 = fa_dc_to_srgb(param_22);\n                _2197 = _2203;\n            }\n            else\n            {\n                _2197 = _2193.xyz;\n            }\n            float3 _2212 = (_2197 * 2.0f) - 1.0f.xxx;\n            float2 _2217 = _2212.xy * _1967.y;\n            float3 _2239 = (normalize(_1995) * _2217.x) + (normalize(_2002) * _2217.y);\n            float3 _2242 = normalize(normal);\n            normal = normalize(lerp(_2242, normalize((_2242 * max(_2212.z, 0.0500000007450580596923828125f)) + (_2239 - (_2242 * dot(_2242, _2239)))), clamp(_2070 * (_2123 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _6931 = ix < org.x;\n    bool _6940;\n    if (!_6931)\n    {\n        _6940 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6940 = _6931;\n    }\n    bool _6948;\n    if (!_6940)\n    {\n        _6948 = iz < org.y;\n    }\n    else\n    {\n        _6948 = _6940;\n    }\n    bool _6957;\n    if (!_6948)\n    {\n        _6957 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6957 = _6948;\n    }\n    if (_6957)\n    {\n        return 0.0f;\n    }\n    int _6967 = ((ix & 31) * 32) + (iz & 31);\n    int _6972 = base + (_6967 >> 2);\n    float4 _6983 = fa_light_tex.Load(int3(int2(_6972 & 1023, _6972 >> 10), 0));\n    int _6986 = _6967 & 3;\n    float _6990;\n    if (_6986 == 0)\n    {\n        _6990 = _6983.x;\n    }\n    else\n    {\n        float _6998;\n        if (_6986 == 1)\n        {\n            _6998 = _6983.y;\n        }\n        else\n        {\n            float _7006;\n            if (_6986 == 2)\n            {\n                _7006 = _6983.z;\n            }\n            else\n            {\n                _7006 = _6983.w;\n            }\n            _6998 = _7006;\n        }\n        _6990 = _6998;\n    }\n    return float(y < (_6990 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_646_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7036 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7041 = _7036.xz - 0.5f.xx;\n    float2 _7044 = floor(_7041);\n    float2 _7048 = _7041 - _7044;\n    int _7052 = int(_7044.x);\n    int _7056 = int(_7044.y);\n    int _7060 = int(_646_fa_weather3.x);\n    int2 _7068 = int2(int(_646_fa_weather3.y), int(_646_fa_weather3.z));\n    int param = _7052;\n    int param_1 = _7056;\n    float _7076 = _7036.y;\n    float param_2 = _7076;\n    int param_3 = _7060;\n    int2 param_4 = _7068;\n    int _7084 = _7052 + 1;\n    int param_5 = _7084;\n    int param_6 = _7056;\n    float param_7 = _7076;\n    int param_8 = _7060;\n    int2 param_9 = _7068;\n    int _7098 = _7056 + 1;\n    int param_10 = _7052;\n    int param_11 = _7098;\n    float param_12 = _7076;\n    int param_13 = _7060;\n    int2 param_14 = _7068;\n    int param_15 = _7084;\n    int param_16 = _7098;\n    float param_17 = _7076;\n    int param_18 = _7060;\n    int2 param_19 = _7068;\n    float _7128 = _7048.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7128), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7128), _7048.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _646_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6718 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6728 = _6718 + dot(_6718, _6718.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6728.x + _6728.y) * _6728.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6742 = floor(p);\n    float2 _6745 = frac(p);\n    float2 _6753 = (_6745 * _6745) * (3.0f.xx - (_6745 * 2.0f));\n    float2 _6758 = mod(_6742, period.xx);\n    float2 _6765 = mod(_6742 + 1.0f.xx, period.xx);\n    float2 param = _6758;\n    float2 param_1 = float2(_6765.x, _6758.y);\n    float _6777 = _6753.x;\n    float2 param_2 = float2(_6758.x, _6765.y);\n    float2 param_3 = _6765;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6777), lerp(fa_hash21(param_2), fa_hash21(param_3), _6777), _6753.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6820 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6820 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6828 = xz * 3.0f;\n    float2 _6834 = mod(floor(_6828), 3840.0f.xx);\n    float2 param = _6834 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6852 = frac(_6828) - 0.5f.xx;\n    float2 param_1 = _6834 + 3.0f.xx;\n    float2 param_2 = _6834 + 29.0f.xx;\n    float2 _6870 = _6852 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6834 + 17.0f.xx;\n    float _6882 = frac((_646_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _6885 = length(_6870);\n    float _6890 = _6885 - (_6882 * 0.3499999940395355224609375f);\n    return (_6870 / max(_6885, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_6890 * 70.0f) * (((1.0f - _6882) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_6890)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6852.x), abs(_6852.y))))) * _6820);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _7144 = clamp(_646_fa_weather.x, 0.0f, 1.0f);\n    float wet = _7144;\n    float _7148 = clamp(_646_fa_weather.y, 0.0f, 1.0f);\n    float snow = _7148;\n    float _7152 = clamp(_646_fa_weather.w, 0.0f, 1.0f);\n    float pud = _7152;\n    if (((_7144 <= 0.0f) && (_7148 <= 0.0f)) && (_7152 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7170 = 1.0f - fa_shelter(param);\n    float _7172 = wet;\n    float _7173 = _7172 * _7170;\n    wet = _7173;\n    float _7175 = snow;\n    float _7176 = _7175 * _7170;\n    snow = _7176;\n    float _7178 = pud;\n    float _7179 = _7178 * _7170;\n    pud = _7179;\n    if (((_7173 <= 0.0f) && (_7176 <= 0.0f)) && (_7179 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7194 = s.normal;\n    float _7198 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7194).y);\n    float _7201 = s.metallic;\n    float _7203 = 1.0f - clamp(_7201, 0.0f, 1.0f);\n    float _7207 = 1.0f - _7198;\n    float _7208 = wet * _7207;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7208) * _7203));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7208);\n    float _7231 = (0.300000011920928955078125f * _7208) * _7203;\n    if (_7231 > s.clearcoat)\n    {\n        s.clearcoat = _7231;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7244;\n    if (pud > 0.0f)\n    {\n        _7244 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7244 = 0.0f;\n    }\n    if (_7244 > 0.0f)\n    {\n        float2 _7262 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7262 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7262 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7296 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7244) * _7207;\n        if (_7296 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7296.xxx);\n            float _7311 = clamp(_646_fa_weather2.x, 0.0f, 1.0f);\n            if (_7311 > 0.0f)\n            {\n                float2 param_5 = _7262;\n                float param_6 = _7311;\n                float param_7 = fa_footprint;\n                float2 _7323 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7323.x, 0.0f, _7323.y) * _7296);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7296));\n            s.metallic *= (1.0f - _7296);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7296);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7296);\n            s.clearcoat = max(s.clearcoat, _7296);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_646_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7198 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7207;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7198);\n    s.clearcoat *= _7207;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _8031 = float(3 << rootLevel);\n    float span = _8031;\n    float3 _8037 = floor(rel / _8031.xxx);\n    bool _8040 = any(bool3(_8037.x < 0.0f.xxx.x, _8037.y < 0.0f.xxx.y, _8037.z < 0.0f.xxx.z));\n    bool _8048;\n    if (!_8040)\n    {\n        _8048 = any(bool3(_8037.x >= dims.x, _8037.y >= dims.y, _8037.z >= dims.z));\n    }\n    else\n    {\n        _8048 = _8040;\n    }\n    if (_8048)\n    {\n        return 0;\n    }\n    int _8068 = int((_8037.x + (dims.x * (_8037.y + (dims.y * _8037.z)))) + 0.5f);\n    int param = base + (_8068 / 4);\n    int code = int(fa_light_texel(param)[_8068 & 3]);\n    float3 org = _8037 * span;\n    int _8086 = rootLevel + 2;\n    for (int k = 0; (k < _8086) && (code > 0); k++)\n    {\n        float _8099 = span;\n        float _8100 = _8099 * 0.5f;\n        span = _8100;\n        float3 _8102 = org;\n        float3 _8107 = step(_8102 + _8100.xxx, rel);\n        org = _8102 + (_8107 * _8100);\n        int _8125 = int(((_8107.x + (2.0f * _8107.y)) + (4.0f * _8107.z)) + 0.5f);\n        int param_1 = (base + code) + (_8125 / 4);\n        code = int(fa_light_texel(param_1)[_8125 & 3]);\n    }\n    int _8142;\n    if (code < 0)\n    {\n        _8142 = -code;\n    }\n    else\n    {\n        _8142 = 0;\n    }\n    return _8142;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5454_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5454_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5415 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5418 = _5415.x;\n    float _5420 = _5415.z;\n    float2 e = float2(_5418, _5420);\n    if (_5415.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5420)) * ((_5418 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5418)) * ((_5420 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _8157 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8165 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8173 = fa_light_texel(param_2);\n    float _8177 = max(_8157.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8185 = (fa_world_pos - _8157.xyz) / _8177.xxx;\n    int _8192 = region + int(_8173.x + 0.5f);\n    int param_3 = _8192;\n    float3 param_4 = _8185;\n    float3 param_5 = _8165.xyz;\n    int param_6 = int(_8165.w + 0.5f);\n    int _8206 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8206 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _8220 = _8185 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _8224 = _8192 + _8206;\n    int param_7 = _8224;\n    float4 _8226 = fa_light_texel(param_7);\n    bool _8230 = _8226.x < 0.0f;\n    int _8233;\n    if (_8230)\n    {\n        _8233 = min(int(_8226.y + 0.5f), 8);\n    }\n    else\n    {\n        _8233 = 1;\n    }\n    float _8247 = 0.3257350027561187744140625f * n.y;\n    float _8251 = 0.3257350027561187744140625f * n.z;\n    float _8255 = 0.3257350027561187744140625f * n.x;\n    float _8262 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8269 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8278 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8285 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8298 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _8308 = 8 + int(_8173.w);\n    int _8320;\n    float _8454;\n    float _8467;\n    float _8481;\n    for (int i = 0; i < _8233; i++)\n    {\n        if (_8230)\n        {\n            int param_8 = (_8224 + 1) + (i / 4);\n            _8320 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8320 = _8206;\n        }\n        int _8342 = _8192 + _8320;\n        int param_9 = _8342;\n        float4 _8344 = fa_light_texel(param_9);\n        int _8349 = int(_8344.x + 0.5f);\n        float _8353 = float(1 << _8349);\n        float3 spot = _8185;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_8230)\n        {\n            float3 _8362 = spot;\n            float3 _8364 = _8344.yzw;\n            float3 _8371 = clamp(_8362, _8364, _8364 + (3.0f * _8353).xxx);\n            float _8378 = 1.0f - (length(_8362 - _8371) / _8353);\n            within = _8378;\n            spot = _8371;\n            if (!(_8378 > 0.0f))\n            {\n                continue;\n            }\n            float _8388 = 1.0f - within;\n            pull = within / max(_8388 * _8388, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _8177 * _8353;\n            info.x = float(_8349);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _8411 = _8344.yzw;\n        float3 _8415 = (spot - _8411) / _8353.xxx;\n        float3 _8418 = floor(_8415);\n        float3 _8419 = clamp(_8418, 0.0f.xxx, 2.0f.xxx);\n        float3 _8424 = clamp(_8415 - _8419, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        for (int k = 0; k < _8308; k++)\n        {\n            float _8440 = float(k & 1);\n            float _8444 = float((k >> 1) & 1);\n            float _8448 = float((k >> 2) & 1);\n            if (_8440 > 0.5f)\n            {\n                _8454 = _8424.x;\n            }\n            else\n            {\n                _8454 = 1.0f - _8424.x;\n            }\n            if (_8444 > 0.5f)\n            {\n                _8467 = _8424.y;\n            }\n            else\n            {\n                _8467 = 1.0f - _8424.y;\n            }\n            if (_8448 > 0.5f)\n            {\n                _8481 = _8424.z;\n            }\n            else\n            {\n                _8481 = 1.0f - _8424.z;\n            }\n            float w = (_8454 * _8467) * _8481;\n            float3 _8495 = _8419 + float3(_8440, _8444, _8448);\n            int _8508 = int(((_8495.x + (4.0f * _8495.y)) + (16.0f * _8495.z)) + 0.5f);\n            int param_10 = (_8342 + 1) + (_8508 / 4);\n            int _8522 = int(fa_light_texel(param_10)[_8508 & 3]);\n            if (_8522 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_8522 < 0))\n            {\n                continue;\n            }\n            float2 _8549 = float2(float(_8522 % 102) * 10.0f, 1024.0f + (float(_8522 / 102) * 11.0f));\n            float2 param_11 = _8549 + float2(9.5f, 10.5f);\n            float3 _8568 = ((_8220 - (_8411 + (_8495 * _8353))) * _8177) - fa_gi_fetch(param_11).xyz;\n            float _8571 = length(_8568);\n            if (_8571 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _8580 = _8568 / _8571.xxx;\n                float _8587 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_8580, n)) * 0.5f);\n                w *= (_8587 * _8587);\n                float3 param_12 = _8580;\n                float2 param_13 = (_8549 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                float4 _8604 = fa_gi_fetch(param_13);\n                float _8611 = min(_8571 / _8173.y, 1.0f);\n                float _8614 = _8604.x;\n                if (_8611 > _8614)\n                {\n                    float _8627 = max(_8604.y - (_8614 * _8614), 0.0f);\n                    float _8632 = _8611 - _8614;\n                    float _8641 = _8627 / max(_8627 + (_8632 * _8632), 9.9999999600419720025001879548654e-13f);\n                    w *= ((_8641 * _8641) * _8641);\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _8549 + float2(0.5f, 10.5f);\n            float2 param_15 = _8549 + float2(1.5f, 10.5f);\n            float2 param_16 = _8549 + float2(2.5f, 10.5f);\n            float2 param_17 = _8549 + float2(3.5f, 10.5f);\n            float2 param_18 = _8549 + float2(4.5f, 10.5f);\n            float2 param_19 = _8549 + float2(5.5f, 10.5f);\n            float2 param_20 = _8549 + float2(6.5f, 10.5f);\n            float2 param_21 = _8549 + float2(7.5f, 10.5f);\n            float2 param_22 = _8549 + float2(8.5f, 10.5f);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_15).xyz * _8247)) + (fa_gi_fetch(param_16).xyz * _8251)) + (fa_gi_fetch(param_17).xyz * _8255)) + (fa_gi_fetch(param_18).xyz * _8262)) + (fa_gi_fetch(param_19).xyz * _8269)) + (fa_gi_fetch(param_20).xyz * _8278)) + (fa_gi_fetch(param_21).xyz * _8285)) + (fa_gi_fetch(param_22).xyz * _8298)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _8749 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_8749 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_8749 / total));\n        weights += _8749;\n        if ((!_8230) || (_8749 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8418, 1.0f.xxx), 2.0f);\n        }\n        if (_8230 && (_8749 > strongest))\n        {\n            strongest = _8749;\n            spacing = _8177 * _8353;\n            info.x = float(_8349);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _8173.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _8827 = int(_646_fa_gi_px.y + 0.5f);\n    int _8832 = int(_646_fa_gi_px.z + 0.5f);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    float spacings[8];\n    float4 found[8];\n    for (int i = 0; (i < _8832) && (i < 8); i++)\n    {\n        int param = _8827;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _8859 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_8859.w > 0.0f))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _8899 = j - 1;\n            found[j] = found[_8899];\n            spacings[j] = spacings[_8899];\n            at = _8899;\n        }\n        found[at] = _8859;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    for (int k = 0; k < used; k++)\n    {\n        float _8944 = left * found[k].w;\n        bool _8947 = !(left > 0.001000000047497451305389404296875f);\n        bool _8954;\n        if (!_8947)\n        {\n            _8954 = !(_8944 > 0.0f);\n        }\n        else\n        {\n            _8954 = _8947;\n        }\n        if (_8954)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _8944);\n        left -= _8944;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0f - left;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_646_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5395 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5395;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_646_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5511 = (1.0f - _646_fa_rpa_tile.w) - _646_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5516 = _646_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5511 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5516)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _646_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5511;\n            }\n        }\n        else\n        {\n            amb = _646_fa_ambient.xyz * _5511;\n        }\n    }\n    bool _5567 = _646_fa_rpa_tile.w > 0.0f;\n    if (_5567)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _646_fa_rpa_tile.xy;\n            float param_4 = _646_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _646_fa_rpa_tile.w);\n        }\n    }\n    bool _5598 = _646_fa_rpb_tile.w > 0.0f;\n    if (_5598)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _646_fa_rpb_tile.xy;\n            float param_7 = _646_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _646_fa_rpb_tile.w);\n        }\n    }\n    if ((_5516 || _5567) || _5598)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _7412 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _7417 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _7422 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _7427 = fa_light_texel(param_3);\n    bool _7430 = _7427.z < 0.5f;\n    bool _7438;\n    if (!_7430)\n    {\n        _7438 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _7438 = _7430;\n    }\n    if (_7438)\n    {\n        return 0.0f.xxx;\n    }\n    float _7445 = max(_7412.w, 9.9999997473787516355514526367188e-05f);\n    float3 _7448 = _7417.xyz;\n    float3 _7452 = _7412.xyz;\n    float3 _7456 = (fa_world_pos - _7452) / _7445.xxx;\n    float3 _7465 = min(_7456 + 0.5f.xxx, (_7448 - 0.5f.xxx) - _7456);\n    float _7474 = min(_7465.x, min(_7465.y, _7465.z));\n    if (!(_7474 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7489 = _7448 - 1.0f.xxx;\n    float3 _7490 = clamp(_7456, 0.0f.xxx, _7489);\n    float3 _7498 = min(floor(_7490), max(_7448 - 2.0f.xxx, 0.0f.xxx));\n    float3 _7502 = _7490 - _7498;\n    float3 _7514 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _7445));\n    int _7519 = int(_7422.y + 0.5f);\n    float _7524 = 0.3257350027561187744140625f * n.y;\n    float _7528 = 0.3257350027561187744140625f * n.z;\n    float _7532 = 0.3257350027561187744140625f * n.x;\n    float _7539 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _7546 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _7555 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _7562 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _7575 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _7582 = 8 + int(_7427.w);\n    float _7609;\n    float _7622;\n    float _7636;\n    for (int k = 0; k < _7582; k++)\n    {\n        float _7595 = float(k & 1);\n        float _7599 = float((k >> 1) & 1);\n        float _7603 = float((k >> 2) & 1);\n        if (_7595 > 0.5f)\n        {\n            _7609 = _7502.x;\n        }\n        else\n        {\n            _7609 = 1.0f - _7502.x;\n        }\n        if (_7599 > 0.5f)\n        {\n            _7622 = _7502.y;\n        }\n        else\n        {\n            _7622 = 1.0f - _7502.y;\n        }\n        if (_7603 > 0.5f)\n        {\n            _7636 = _7502.z;\n        }\n        else\n        {\n            _7636 = 1.0f - _7502.z;\n        }\n        float _7646 = (_7609 * _7622) * _7636;\n        if (!(_7646 > 0.0f))\n        {\n            continue;\n        }\n        float3 _7659 = min(_7498 + float3(_7595, _7599, _7603), _7489);\n        int _7679 = int(((_7422.x + _7659.x) + (_7417.x * (_7659.y + (_7417.y * _7659.z)))) + 0.5f);\n        float2 _7693 = float2(float(_7679 % _7519) * 10.0f, 1024.0f + (float(_7679 / _7519) * 11.0f));\n        float2 param_4 = _7693 + float2(9.5f, 10.5f);\n        float4 _7701 = fa_gi_fetch(param_4);\n        bool _7704 = _7701.y < 0.5f;\n        bool _7713;\n        if (!_7704)\n        {\n            _7713 = _7701.x > _7427.y;\n        }\n        else\n        {\n            _7713 = _7704;\n        }\n        if (_7713)\n        {\n            continue;\n        }\n        float3 _7725 = _7514 - (_7452 + (_7659 * _7445));\n        float _7728 = length(_7725);\n        float3 _7734 = _7725 / max(_7728, 9.9999997473787516355514526367188e-05f).xxx;\n        float _7744 = max(9.9999997473787516355514526367188e-05f, (dot(-_7734, n) + 1.0f) * 0.5f);\n        float w = _7646 * (_7744 * _7744);\n        float3 param_5 = _7734;\n        float2 param_6 = (_7693 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _7764 = fa_gi_fetch(param_6);\n        float _7771 = _7728 / max(_7422.z, 9.9999997473787516355514526367188e-05f);\n        float _7774 = _7764.x;\n        if (_7771 > _7774)\n        {\n            float _7787 = max(_7764.y - (_7774 * _7774), 0.0f);\n            float _7792 = _7771 - _7774;\n            float _7801 = _7787 / max(_7787 + (_7792 * _7792), 9.9999999600419720025001879548654e-13f);\n            w *= ((_7801 * _7801) * _7801);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _7693 + float2(0.5f, 10.5f);\n        float2 param_8 = _7693 + float2(1.5f, 10.5f);\n        float2 param_9 = _7693 + float2(2.5f, 10.5f);\n        float2 param_10 = _7693 + float2(3.5f, 10.5f);\n        float2 param_11 = _7693 + float2(4.5f, 10.5f);\n        float2 param_12 = _7693 + float2(5.5f, 10.5f);\n        float2 param_13 = _7693 + float2(6.5f, 10.5f);\n        float2 param_14 = _7693 + float2(7.5f, 10.5f);\n        float2 param_15 = _7693 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _7524)) + (fa_gi_fetch(param_9).xyz * _7528)) + (fa_gi_fetch(param_10).xyz * _7532)) + (fa_gi_fetch(param_11).xyz * _7539)) + (fa_gi_fetch(param_12).xyz * _7546)) + (fa_gi_fetch(param_13).xyz * _7555)) + (fa_gi_fetch(param_14).xyz * _7562)) + (fa_gi_fetch(param_15).xyz * _7575)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_7474 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _7928;\n    if (_646_fa_gi.z > 0.5f)\n    {\n        _7928 = _7427.x;\n    }\n    else\n    {\n        _7928 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_7422.w * _7928);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _7948 = _646_fa_stereo_px.x > 0.0f;\n    bool _7956;\n    if (_7948)\n    {\n        _7956 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _7956 = _7948;\n    }\n    float4 _7957;\n    if (_7956)\n    {\n        _7957 = _646_fa_camera_pos_r;\n    }\n    else\n    {\n        _7957 = _646_fa_camera_pos;\n    }\n    float3 _7969 = normalize(_7957.xyz - fa_world_pos);\n    int _7974 = int(_646_fa_gi.x + 0.5f);\n    int _7979 = int(_646_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _7979) && (k < 8); k++)\n    {\n        int param = _7974 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7969;\n        float3 _8004 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8009 = param_3 * left;\n        acc += (_8004 * _8009);\n        left -= _8009;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _9045 = 1.0f - fa_pv_cover;\n    float left = _9045;\n    if ((_646_fa_gi.y > 0.5f) && (_9045 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _9060 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9060;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_646_fa_gi_px.x > 0.5f)\n    {\n        float4 _9101 = float4(fa_world_pos, 1.0f);\n        float2 _9120 = float2(dot(_646_fa_ct_vpx, _9101), dot(_646_fa_ct_vpy, _9101)) / max(dot(_646_fa_ct_vpw, _9101), 9.9999997473787516355514526367188e-05f).xx;\n        float _9129;\n        if (_646_fa_ct_a.y > 0.5f)\n        {\n            _9129 = (_9120.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9129 = 0.5f - (_9120.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_9120.x * 0.5f) + 0.5f, _9129) * _646_fa_ct_a.zw), int2(0, 0), int2(_646_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_646_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _646_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_646_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_646_fa_cl_info.x) + int(_646_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_646_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5925;\n    if (fa_lm.z > 0.5f)\n    {\n        _5925 = 0.0f;\n    }\n    else\n    {\n        _5925 = (1.0f - clamp(_646_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _5938 = _5925 < 1.0f;\n    bool _5944;\n    if (_5938)\n    {\n        int param = li;\n        _5944 = fa_light_baked(param);\n    }\n    else\n    {\n        _5944 = _5938;\n    }\n    return _5944 ? _5925 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _824 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _837 = (c - (ru * hx)) - p;\n        float3 _843 = ru * (2.0f * hx);\n        float _849 = max(dot(_843, _843), 9.9999999392252902907785028219223e-09f);\n        float _853 = dot(_837, _843);\n        float t = clamp((-_853) / _849, 0.0f, 1.0f);\n        if (_824)\n        {\n            float _868 = dot(r, _843);\n            float _874 = _849 - (_868 * _868);\n            if (abs(_874) > (9.9999997473787516355514526367188e-06f * _849))\n            {\n                t = clamp(((dot(r, _837) * _868) - _853) / _874, 0.0f, 1.0f);\n            }\n        }\n        return (p + _837) + (_843 * t);\n    }\n    float3 q = p;\n    float _906 = dot(r, axis);\n    bool _914;\n    if (_824)\n    {\n        _914 = abs(_906) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _914 = _824;\n    }\n    if (_914)\n    {\n        float _924 = dot(c - p, axis) / _906;\n        if (_924 > 0.0f)\n        {\n            q = p + (r * _924);\n        }\n    }\n    float3 _937 = q - c;\n    float2 xy = float2(dot(_937, ru), dot(_937, uu));\n    if (shape > 0.5f)\n    {\n        float _952 = length(xy);\n        if (_952 > hx)\n        {\n            xy *= (hx / _952);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _705_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _705_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _744 = dot(d, right);\n    float _748 = dot(d, up);\n    float _759;\n    if (((_744 * _744) + (_748 * _748)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _759 = atan2(_748, _744) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _759 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_759 - floor(_759)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _520 = abs(d);\n    float _522 = _520.x;\n    float _524 = _520.y;\n    bool _525 = _522 >= _524;\n    bool _533;\n    if (_525)\n    {\n        _533 = _522 >= _520.z;\n    }\n    else\n    {\n        _533 = _525;\n    }\n    int _534;\n    if (_533)\n    {\n        _534 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _548;\n        if (_524 >= _520.z)\n        {\n            _548 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _548 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _534 = _548;\n    }\n    return _534;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _990 = fa_light_base(param);\n    bool _994 = _646_fa_ambient.w > 4.5f;\n    int param_1 = _990;\n    float4 _998 = fa_light_texel(param_1);\n    int param_2 = _990 + 1;\n    float4 _1003 = fa_light_texel(param_2);\n    float _1006 = _1003.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1017 = _994 && (_1006 > 2.5f);\n    fa_light_is_area = _1017;\n    bool _1019 = _1006 < 0.5f;\n    float3 l;\n    if (_1019)\n    {\n        l = normalize(_998.xyz);\n        if (_994)\n        {\n            int param_3 = _990 + 6;\n            float4 _1033 = fa_light_texel(param_3);\n            if (_1033.z > 0.5f)\n            {\n                int param_4 = _990 + 4;\n                float4 _1043 = fa_light_texel(param_4);\n                int param_5 = _990 + 5;\n                float4 _1048 = fa_light_texel(param_5);\n                float2 param_6 = _1033.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1043.xyz) * _1043.w, (-dot(world_pos, _1048.xyz)) * _1048.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1078 = _998.xyz;\n        float3 _1080 = _1078 - world_pos;\n        float3 to_light = _1080;\n        float _1083 = length(_1080);\n        float reach = _1083;\n        bool front = true;\n        if (_1017)\n        {\n            int param_8 = _990 + 7;\n            reach = max(_1083 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _990 + 4;\n            float4 _1107 = fa_light_texel(param_9);\n            int param_10 = _990 + 5;\n            float4 _1112 = fa_light_texel(param_10);\n            int param_11 = _990 + 6;\n            float4 _1117 = fa_light_texel(param_11);\n            float _1118 = _1117.w;\n            int param_12 = _990 + 2;\n            float3 _1125 = normalize(fa_light_texel(param_12).xyz);\n            bool _1127 = _1118 > 1.5f;\n            bool _1135;\n            if (!_1127)\n            {\n                _1135 = dot(_1125, to_light) < 0.0f;\n            }\n            else\n            {\n                _1135 = _1127;\n            }\n            front = _1135;\n            float3 r = 0.0f.xxx;\n            bool _1141 = _646_fa_stereo_px.x > 0.0f;\n            bool _1152;\n            if (_1141)\n            {\n                _1152 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n            }\n            else\n            {\n                _1152 = _1141;\n            }\n            float4 _1153;\n            if (_1152)\n            {\n                _1153 = _646_fa_camera_pos_r;\n            }\n            else\n            {\n                _1153 = _646_fa_camera_pos;\n            }\n            float3 _1166 = _1153.xyz - world_pos;\n            bool _1170 = dot(n, n) > 0.5f;\n            bool _1178;\n            if (_1170)\n            {\n                _1178 = dot(_1166, _1166) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1178 = _1170;\n            }\n            if (_1178)\n            {\n                r = reflect(-normalize(_1166), normalize(n));\n            }\n            float3 param_13 = _1078;\n            float3 param_14 = _1125;\n            float3 param_15 = _1107.xyz;\n            float3 param_16 = _1112.xyz;\n            float param_17 = _1107.w;\n            float param_18 = _1112.w;\n            float param_19 = _1118;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1214 = length(to_light);\n        dist = _1214;\n        l = to_light / max(_1214, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1228 = reach / max(_998.w, 0.001000000047497451305389404296875f);\n        float _1234 = clamp(1.0f - (_1228 * _1228), 0.0f, 1.0f);\n        float _1236;\n        if (front)\n        {\n            _1236 = _1234 * _1234;\n        }\n        else\n        {\n            _1236 = 0.0f;\n        }\n        atten = _1236;\n        bool _1247 = _1006 < 2.5f;\n        if ((_1006 > 1.5f) && _1247)\n        {\n            int param_22 = _990 + 2;\n            float4 _1255 = fa_light_texel(param_22);\n            float _1265 = _1255.w;\n            int param_23 = _990 + 3;\n            float4 _1270 = fa_light_texel(param_23);\n            float _1271 = _1270.x;\n            float cos_inner = _1271;\n            if (_1271 > 1.5f)\n            {\n                cos_inner = lerp(_1265, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1265, cos_inner, dot(-l, normalize(_1255.xyz)));\n        }\n        if (_994 && (_1006 < 1.5f))\n        {\n            int param_24 = _990 + 6;\n            float4 _1295 = fa_light_texel(param_24);\n            if (_1295.z > 0.5f)\n            {\n                float3 _1303 = -to_light;\n                int param_25 = _990 + 4;\n                int param_26 = _990 + 5;\n                float3 _1317 = fa_light_texel(param_25).xyz;\n                float3 _1321 = fa_light_texel(param_26).xyz;\n                float3 _1330 = float3(dot(_1303, _1317), dot(_1303, _1321), dot(_1303, cross(_1317, _1321)));\n                float3 param_27 = _1330;\n                int _1334 = fa_cube_face(param_27);\n                int param_28 = _1334;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1361 = float2(dot(_1330, cross(param_29, param_30)), dot(_1330, param_30)) / max(dot(_1330, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1365 = _1334 / 3;\n                float2 param_31 = _1295.xy + (float2(float(_1334 - (_1365 * 3)), float(_1365)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1361.x), 0.5f - (0.5f * _1361.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _990 + 7;\n            float4 _1395 = fa_light_texel(param_33);\n            if (_1395.z > 0.5f)\n            {\n                int param_34 = _990 + 2;\n                int param_35 = _990 + 4;\n                int param_36 = _990 + 5;\n                float2 param_37 = _1395.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_994 && _1247)\n            {\n                int param_42 = _990 + 6;\n                float4 _1442 = fa_light_texel(param_42);\n                int param_43 = _990 + 7;\n                float4 _1447 = fa_light_texel(param_43);\n                bool _1450 = _1442.z > 0.5f;\n                bool _1457;\n                if (!_1450)\n                {\n                    _1457 = _1447.z > 0.5f;\n                }\n                else\n                {\n                    _1457 = _1450;\n                }\n                if (_1457)\n                {\n                    int param_44 = _990 + 2;\n                    float4 _1464 = fa_light_texel(param_44);\n                    float3 _1468 = normalize(_1464.xyz);\n                    int param_45 = _990 + 4;\n                    float4 _1473 = fa_light_texel(param_45);\n                    int param_46 = _990 + 5;\n                    float4 _1478 = fa_light_texel(param_46);\n                    if (_1450)\n                    {\n                        float3 _1486 = -to_light;\n                        float _1493 = _1464.w;\n                        float _1509 = 0.5f / max(dot(_1486, _1468) * (sqrt(max(1.0f - (_1493 * _1493), 0.0f)) / max(_1493, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1442.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1486, _1473.xyz) * _1509), 0.5f - (dot(_1486, _1478.xyz) * _1509));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1447.z > 0.5f)\n                    {\n                        float2 param_49 = _1447.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1468;\n                        float3 param_52 = _1473.xyz;\n                        float3 param_53 = _1478.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10035 = _1003.xyz * atten;\n    if (_994)\n    {\n        _10035 *= fa_light_tint;\n    }\n    int _1577;\n    if (_1019)\n    {\n        _1577 = 0;\n    }\n    else\n    {\n        _1577 = ((_1006 > 1.5f) && (_1006 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10046 = { l, _10035, atten, 1.0f, dist, _1577 };\n    return _10046;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4938 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4941 = _4938.w > 0.5f;\n    bool _4951;\n    if (_4941)\n    {\n        _4951 = abs(d - _4938.x) <= tol;\n    }\n    else\n    {\n        _4951 = _4941;\n    }\n    if (_4951)\n    {\n        best = min(best, mod(floor(_4938.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3168 = int(face.y + 0.5f);\n    int _3179 = 32 >> _3168;\n    int _3182 = 32 >> ((want < _3168) ? _3168 : want);\n    int n = _3182;\n    float2 _3194 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3206 = int2(clamp(floor(_3194 * float(_3182)), 0.0f.xx, float(_3182 - 1).xx));\n    int2 page = _3206;\n    int _3224 = (((((_3179 * _3179) - (_3182 * _3182)) * 4) / 3) + (_3206.y * _3182)) + _3206.x;\n    int param = int(face.x + 0.5f) + (_3224 >> 2);\n    float4 _3234 = fa_light_texel(param);\n    int _3237 = _3224 & 3;\n    float _3241;\n    if (_3237 == 0)\n    {\n        _3241 = _3234.x;\n    }\n    else\n    {\n        float _3249;\n        if (_3237 == 1)\n        {\n            _3249 = _3234.y;\n        }\n        else\n        {\n            float _3257;\n            if (_3237 == 2)\n            {\n                _3257 = _3234.z;\n            }\n            else\n            {\n                _3257 = _3234.w;\n            }\n            _3249 = _3257;\n        }\n        _3241 = _3249;\n    }\n    if (_3241 < 0.5f)\n    {\n        return -1;\n    }\n    int _3276 = int(_3241 + 0.5f);\n    int _3280 = (_3276 >> 14) & 15;\n    int _3282 = 32 >> _3280;\n    n = _3282;\n    float _3285 = float(_3282);\n    page = int2(clamp(floor(_3194 * _3285), 0.0f.xx, float(_3282 - 1).xx));\n    int _3297 = (_3276 & 16383) - 1;\n    int _3302 = int(_2333_fa_vsm_az.w + 0.5f);\n    float _3313 = ((2.0f * face.z) * q.z) / (_3285 * 128.0f);\n    float _3318;\n    if (biases.y > 0.0f)\n    {\n        _3318 = biases.y;\n    }\n    else\n    {\n        _3318 = 1.5f * _3313;\n    }\n    float3 _3332 = q + (dq * _3318);\n    float _3340 = _3332.z;\n    int _3360 = _3297 / _3302;\n    float2 _3370 = float2(float(_3297 - (_3360 * _3302)), float(_3360)) * 136.0f;\n    uv = ((_3370 + 4.0f.xx) + clamp(((((_3332.xy / ((2.0f * face.z) * max(_3340, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2333_fa_vsm_atlas.xy;\n    rect = float4((_3370 + 0.5f.xx) / _2333_fa_vsm_atlas.xy, (_3370 + 135.5f.xx) / _2333_fa_vsm_atlas.xy);\n    float _3400;\n    if (biases.x > 0.0f)\n    {\n        _3400 = biases.x;\n    }\n    else\n    {\n        _3400 = 1.5f * _3313;\n    }\n    z = float4(_3340 - (_3400 * (1.0f + (0.5f * biases.z))), _3313, (_3313 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3276 >> 18);\n    return _3280;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2380 = fa_shadow_depth(param, param_1);\n    float _2384;\n    if (conv.x < 0.5f)\n    {\n        _2384 = _2380;\n    }\n    else\n    {\n        _2384 = (conv.y * conv.z) / (conv.z - (_2380 * (conv.z - conv.y)));\n    }\n    return _2384;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2282;\n    if (gl_FragCoord.x >= _646_fa_stereo_px.x)\n    {\n        _2282 = _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _2282 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2282, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2430 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2436 = float2(cos(_2430), sin(_2430));\n    float2 dir = _2436;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2445;\n        if (k < 0.0f)\n        {\n            _2445 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2445 = k;\n        }\n        float _2468 = clamp((_2445 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2486 = sqrt((float(i) + 0.5f) * 0.0625f) * _2468;\n            float2 param_3 = uv + (dir * (_2333_fa_shadow_bias.zw * _2486));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2500 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2500 < (zr - (_2486 * plane)))\n            {\n                sum += _2500;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2528 = sum / cnt;\n        float _2538;\n        if (k < 0.0f)\n        {\n            _2538 = (-k) / max(_2528, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2538 = k;\n        }\n        fa_shadow_want = ((max(zr - _2528, 0.0f) * unit) * _2538) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2436;\n    }\n    float lit = 0.0f;\n    int _2572 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2572; i_1++)\n    {\n        float _2591 = sqrt((float(i_1) + 0.5f) / float(_2572)) * radius;\n        float2 param_7 = uv + (dir * (_2333_fa_shadow_bias.zw * _2591));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2591 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2572);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3434 = _646_fa_pbr.z < 0.5f;\n    bool _3441;\n    if (!_3434)\n    {\n        _3441 = _2333_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3441 = _3434;\n    }\n    if (_3441)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2333_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3454 = fa_light_texel(param);\n    float _3455 = _3454.x;\n    if (_3455 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3464 = int(_3455 + 0.5f);\n    int param_1 = _3464;\n    float4 _3468 = fa_light_texel(param_1);\n    int param_2 = _3464 + 1;\n    float4 _3473 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3476 = _3468.y;\n    if (_3476 > 0.0f)\n    {\n        float _3493 = 1.0f - smoothstep(0.75f * _3476, _3476, length(world - _2333_fa_shadow_eye.xyz));\n        fade = _3493;\n        if (_3493 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3501 = _3468.x;\n    bool _3502 = _3501 > 2.5f;\n    int face = 0;\n    bool _3506 = _3501 > 3.5f;\n    bool _3518;\n    if (!_3506)\n    {\n        bool _3511 = !_3502;\n        bool _3517;\n        if (_3511)\n        {\n            _3517 = _3501 > 1.5f;\n        }\n        else\n        {\n            _3517 = _3511;\n        }\n        _3518 = _3517;\n    }\n    else\n    {\n        _3518 = _3506;\n    }\n    if (_3518)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3532 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3538 = sqrt(1.0f - (_3532 * _3532));\n    int _3543 = int(_3468.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3502)\n    {\n        int param_4 = _3464 + 2;\n        float4 _3562 = fa_light_texel(param_4);\n        int param_5 = (_3464 + 3) + face;\n        float4 _3569 = fa_light_texel(param_5);\n        if (_3569.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3580 = world - lpos;\n        float3 axis;\n        if (_3506)\n        {\n            int param_6 = face;\n            float3 param_7 = _3580;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3538;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3464 + 4;\n            float3 _3610 = fa_light_texel(param_12).xyz;\n            int param_13 = _3464 + 5;\n            float3 _3616 = fa_light_texel(param_13).xyz;\n            int param_14 = _3464 + 6;\n            float3 _3622 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3580, _3610), dot(_3580, _3616), dot(_3580, _3622));\n            float3 _3642 = float3(dot(n, _3610), dot(n, _3616), dot(n, _3622));\n            axis = _3642;\n            dq = _3642 * _3538;\n        }\n        planes = _3562.xy;\n        bool _3652 = q.z < _3562.x;\n        bool _3661;\n        if (!_3652)\n        {\n            _3661 = q.z > planes.y;\n        }\n        else\n        {\n            _3661 = _3652;\n        }\n        bool _3674;\n        if (!_3661)\n        {\n            _3674 = abs(q.x) > (_3562.w * q.z);\n        }\n        else\n        {\n            _3674 = _3661;\n        }\n        bool _3687;\n        if (!_3674)\n        {\n            _3687 = abs(q.y) > (_3562.w * q.z);\n        }\n        else\n        {\n            _3687 = _3674;\n        }\n        if (_3687)\n        {\n            return 1.0f;\n        }\n        float _3694 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3473.xy, min(sqrt(1.0f - (_3694 * _3694)) / max(abs(dot(n, _3580)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3569.xy, _3562.w, 0.0f);\n        int _3767 = clamp(int(floor(log2(max(max((_2333_fa_vsm_sel.x * dot(world - _2333_fa_shadow_eye.xyz, _2333_fa_shadow_fwd.xyz)) + _2333_fa_vsm_sel.y, 0.0f) / max(_3562.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3473.z)), int(_3569.z + 0.5f), 5);\n        own = _3767;\n        bool _3772 = (_3543 == 2) && (_3767 < 5);\n        wide = _3772;\n        tries = _3772 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3781 = (_3464 + 2) + (face * 6);\n        int param_15 = _3781;\n        int param_16 = _3781 + 1;\n        int param_17 = _3781 + 3;\n        float4 _3795 = fa_light_texel(param_17);\n        int param_18 = _3781 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3781 + 5;\n        float4 _3804 = fa_light_texel(param_19);\n        float _3816 = _3804.x * max(dot(_3795, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3833 = clamp(dot(n, _3795.xyz), -1.0f, 1.0f);\n        float _3852 = min(sqrt(1.0f - (_3833 * _3833)) / max(abs(dot(n, world - lpos)) / max(dot(_3795, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3855 = _3473.y;\n        float _3857;\n        if (_3855 > 0.0f)\n        {\n            _3857 = _3855;\n        }\n        else\n        {\n            _3857 = 1.5f * _3816;\n        }\n        float4 _3877 = float4(world + (n * (_3857 * _3538)), 1.0f);\n        float _3881 = dot(_3795, _3877);\n        if (_3881 < _3804.y)\n        {\n            return 1.0f;\n        }\n        float2 _3898 = float2(dot(fa_light_texel(param_15), _3877), dot(fa_light_texel(param_16), _3877)) / _3881.xx;\n        uv = _3898;\n        bool _3903 = _3898.x < rect.x;\n        bool _3912;\n        if (!_3903)\n        {\n            _3912 = uv.x > rect.z;\n        }\n        else\n        {\n            _3912 = _3903;\n        }\n        bool _3921;\n        if (!_3912)\n        {\n            _3921 = uv.y < rect.y;\n        }\n        else\n        {\n            _3921 = _3912;\n        }\n        bool _3930;\n        if (!_3921)\n        {\n            _3930 = uv.y > rect.w;\n        }\n        else\n        {\n            _3930 = _3921;\n        }\n        if (_3930)\n        {\n            return 1.0f;\n        }\n        float _3936 = _3473.x;\n        float _3938;\n        if (_3936 > 0.0f)\n        {\n            _3938 = _3936;\n        }\n        else\n        {\n            _3938 = 1.5f * _3816;\n        }\n        z = float4(_3881 - (_3938 * (1.0f + (0.5f * _3852))), _3816, (_3816 * min(_3852, 3.0f)) * 0.5f, 0.0f);\n        planes = _3804.yz;\n    }\n    float s = -1.0f;\n    int _3978;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4010;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3502)\n        {\n            if (wide)\n            {\n                _3978 = min((own + 2), 5);\n            }\n            else\n            {\n                _3978 = own;\n            }\n            int param_20 = _3978;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3999 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3999;\n            if (_3999 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4010 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4010 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3543;\n        float param_37 = _3468.w;\n        float param_38 = _4010;\n        float _4053 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4053 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4053;\n        if (_3502)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4073;\n    if (s < 0.0f)\n    {\n        _4073 = 1.0f;\n    }\n    else\n    {\n        _4073 = lerp(1.0f, s, fade);\n    }\n    return _4073;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4971 = _646_fa_ct_b.w > 0.5f;\n    bool _4977;\n    if (_4971)\n    {\n        _4977 = _646_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4977 = _4971;\n    }\n    bool _4983;\n    if (_4977)\n    {\n        _4983 = _2333_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4983 = _4977;\n    }\n    if (_4983)\n    {\n        int param = (int(_2333_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4995 = fa_light_texel(param);\n        float _4996 = _4995.z;\n        if (_4996 > 0.5f)\n        {\n            traced = true;\n            float _5009 = dot(_646_fa_ct_fwd.xyz, world) + _646_fa_ct_fwd.w;\n            float _5015 = ((0.00200000009499490261077880859375f * _5009) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5021 = float4(world, 1.0f);\n            float _5026 = dot(_646_fa_ct_vpw, _5021);\n            if (_5026 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5043 = float2(dot(_646_fa_ct_vpx, _5021), dot(_646_fa_ct_vpy, _5021)) / _5026.xx;\n                float _5048 = (_5043.x * 0.5f) + 0.5f;\n                float _5052;\n                if (_646_fa_ct_a.y > 0.5f)\n                {\n                    _5052 = (_5043.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5052 = 0.5f - (_5043.y * 0.5f);\n                }\n                bool _5068 = _5048 >= 0.0f;\n                bool _5074;\n                if (_5068)\n                {\n                    _5074 = _5048 < 1.0f;\n                }\n                else\n                {\n                    _5074 = _5068;\n                }\n                bool _5080;\n                if (_5074)\n                {\n                    _5080 = _5052 >= 0.0f;\n                }\n                else\n                {\n                    _5080 = _5074;\n                }\n                bool _5086;\n                if (_5080)\n                {\n                    _5086 = _5052 < 1.0f;\n                }\n                else\n                {\n                    _5086 = _5080;\n                }\n                if (_5086)\n                {\n                    int2 _5093 = int2(_646_fa_ct_a.zw);\n                    int2 _5104 = clamp(int2(float2(_5048, _5052) * _646_fa_ct_a.zw), int2(0, 0), _5093 - int2(1, 1));\n                    float _5108;\n                    if (_4996 < 1.5f)\n                    {\n                        _5108 = 1.0f;\n                    }\n                    else\n                    {\n                        _5108 = (_4996 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5123 = fa_screen_tex.Load(int3(_5104, 0));\n                    bool _5126 = _5123.w > 0.5f;\n                    bool _5136;\n                    if (_5126)\n                    {\n                        _5136 = abs(_5009 - _5123.x) <= _5015;\n                    }\n                    else\n                    {\n                        _5136 = _5126;\n                    }\n                    if (_5136)\n                    {\n                        best = mod(floor(_5123.z / _5108), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5104 + int2(-1, -1);\n                        int2 param_2 = _5093;\n                        float param_3 = _5009;\n                        float param_4 = _5015;\n                        float param_5 = _5108;\n                        float param_6 = best;\n                        float _5161 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5161;\n                        int2 param_7 = _5104 + int2(0, -1);\n                        int2 param_8 = _5093;\n                        float param_9 = _5009;\n                        float param_10 = _5015;\n                        float param_11 = _5108;\n                        float param_12 = _5161;\n                        float _5176 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5176;\n                        int2 param_13 = _5104 + int2(1, -1);\n                        int2 param_14 = _5093;\n                        float param_15 = _5009;\n                        float param_16 = _5015;\n                        float param_17 = _5108;\n                        float param_18 = _5176;\n                        float _5191 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5191;\n                        int2 param_19 = _5104 + int2(-1, 0);\n                        int2 param_20 = _5093;\n                        float param_21 = _5009;\n                        float param_22 = _5015;\n                        float param_23 = _5108;\n                        float param_24 = _5191;\n                        float _5206 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5206;\n                        int2 param_25 = _5104 + int2(1, 0);\n                        int2 param_26 = _5093;\n                        float param_27 = _5009;\n                        float param_28 = _5015;\n                        float param_29 = _5108;\n                        float param_30 = _5206;\n                        float _5221 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5221;\n                        int2 param_31 = _5104 + int2(-1, 1);\n                        int2 param_32 = _5093;\n                        float param_33 = _5009;\n                        float param_34 = _5015;\n                        float param_35 = _5108;\n                        float param_36 = _5221;\n                        float _5236 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5236;\n                        int2 param_37 = _5104 + int2(0, 1);\n                        int2 param_38 = _5093;\n                        float param_39 = _5009;\n                        float param_40 = _5015;\n                        float param_41 = _5108;\n                        float param_42 = _5236;\n                        float _5251 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5251;\n                        int2 param_43 = _5104 + int2(1, 1);\n                        int2 param_44 = _5093;\n                        float param_45 = _5009;\n                        float param_46 = _5015;\n                        float param_47 = _5108;\n                        float param_48 = _5251;\n                        float _5266 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5266;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5269 = !traced;\n    bool _5276;\n    if (!_5269)\n    {\n        _5276 = _646_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5276 = _5269;\n    }\n    if (_5276)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5289 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5289;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2321;\n    if (i == 0)\n    {\n        _2321 = _2333_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2339;\n        if (i == 1)\n        {\n            _2339 = _2333_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2347;\n            if (i == 2)\n            {\n                _2347 = _2333_fa_shadow_split.z;\n            }\n            else\n            {\n                _2347 = _2333_fa_shadow_split.w;\n            }\n            _2339 = _2347;\n        }\n        _2321 = _2339;\n    }\n    return _2321;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2637 = max(_2333_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2642 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2648 = sqrt(1.0f - (_2642 * _2642));\n    float _2656 = min(_2648 / max(_2642, 0.20000000298023223876953125f), 4.0f);\n    float _2661;\n    if (_2333_fa_shadow_bias.y > 0.0f)\n    {\n        _2661 = _2333_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2661 = 1.5f * _2333_fa_shadow_info[ci].x;\n    }\n    float4 _2686 = mul(float4(world + (n * (_2661 * _2648)), 1.0f), _2333_fa_shadow_mat[ci]);\n    rect = _2333_fa_shadow_rect[ci];\n    uv = _2686.xy;\n    z = 0.0f.xxxx;\n    float _2694 = _2686.x;\n    bool _2697 = _2694 < rect.x;\n    bool _2706;\n    if (!_2697)\n    {\n        _2706 = _2694 > rect.z;\n    }\n    else\n    {\n        _2706 = _2697;\n    }\n    bool _2715;\n    if (!_2706)\n    {\n        _2715 = _2686.y < rect.y;\n    }\n    else\n    {\n        _2715 = _2706;\n    }\n    bool _2724;\n    if (!_2715)\n    {\n        _2724 = _2686.y > rect.w;\n    }\n    else\n    {\n        _2724 = _2715;\n    }\n    bool _2731;\n    if (!_2724)\n    {\n        _2731 = _2686.z > 1.0f;\n    }\n    else\n    {\n        _2731 = _2724;\n    }\n    if (_2731)\n    {\n        return false;\n    }\n    float _2740;\n    if (_2333_fa_shadow_bias.x > 0.0f)\n    {\n        _2740 = _2333_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2740 = 1.5f * _2333_fa_shadow_info[ci].x;\n    }\n    z = float4(_2686.z - ((_2740 * (1.0f + (0.5f * _2656))) / _2637), _2333_fa_shadow_info[ci].x, _2637, ((_2333_fa_shadow_info[ci].x * min(_2656, 3.0f)) * 0.5f) / _2637);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2333_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2790 = fa_vsm_texel(param);\n    int _2793 = entry & 3;\n    float _2796;\n    if (_2793 == 0)\n    {\n        _2796 = _2790.x;\n    }\n    else\n    {\n        float _2804;\n        if (_2793 == 1)\n        {\n            _2804 = _2790.y;\n        }\n        else\n        {\n            float _2812;\n            if (_2793 == 2)\n            {\n                _2812 = _2790.z;\n            }\n            else\n            {\n                _2812 = _2790.w;\n            }\n            _2804 = _2812;\n        }\n        _2796 = _2804;\n    }\n    return _2796;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2839 = 0.125f * exp2(float(level));\n    float _2845 = exp2(float(got - level));\n    float _2868 = _2839 * _2845;\n    return float4(_2333_fa_vsm_win[got].xy + (floor((page + floor(((_2333_fa_vsm_win[level].xy - _2333_fa_vsm_win[got].xy) / _2839.xx) + 0.5f.xx)) / _2845.xx) * _2868), _2868, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2887 = 0.125f * exp2(float(level));\n    float2 _2896 = floor((at - _2333_fa_vsm_win[level].xy) / _2887.xx);\n    float _2898 = _2896.x;\n    bool _2899 = _2898 < 0.0f;\n    bool _2906;\n    if (!_2899)\n    {\n        _2906 = _2896.y < 0.0f;\n    }\n    else\n    {\n        _2906 = _2899;\n    }\n    bool _2913;\n    if (!_2906)\n    {\n        _2913 = _2898 >= 64.0f;\n    }\n    else\n    {\n        _2913 = _2906;\n    }\n    bool _2920;\n    if (!_2913)\n    {\n        _2920 = _2896.y >= 64.0f;\n    }\n    else\n    {\n        _2920 = _2913;\n    }\n    if (_2920)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2936 = (int2(_2333_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2896)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2936.y * 64) + _2936.x;\n    float _2948 = fa_vsm_entry(param, param_1);\n    if (_2948 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2960 = (int(_2948 + 0.5f) >> 14) & 15;\n    if (_2960 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2960;\n        float2 param_4 = _2896;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2948);\n    }\n    return float4(_2333_fa_vsm_win[level].xy + (_2896 * _2887), _2887, _2948);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2997 = int(found.w + 0.5f);\n    int _3005 = (_2997 & 16383) - 1;\n    int _3011 = int(_2333_fa_vsm_az.w + 0.5f);\n    float _3015 = found.z * 0.0078125f;\n    float _3020;\n    if (_2333_fa_shadow_bias.y > 0.0f)\n    {\n        _3020 = _2333_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3020 = found.z * 0.01171875f;\n    }\n    float _3033 = _3020 * b.z;\n    int _3059 = _3005 / _3011;\n    float2 _3070 = float2(float(_3005 - (_3059 * _3011)), float(_3059)) * 136.0f;\n    uv = ((_3070 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3033)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2333_fa_vsm_atlas.xy;\n    rect = float4((_3070 + 0.5f.xx) / _2333_fa_vsm_atlas.xy, (_3070 + 135.5f.xx) / _2333_fa_vsm_atlas.xy);\n    float _3104 = max(_2333_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3109;\n    if (_2333_fa_shadow_bias.x > 0.0f)\n    {\n        _3109 = _2333_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3109 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3033)) - _2333_fa_vsm_ax.w) * _2333_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3109 * (1.0f + (0.5f * b.w))) / _3104), _3015, _3104, ((_3015 * min(b.w, 3.0f)) * 0.5f) / _3104);\n    fa_vsm_fresh = float(_2997 >> 18);\n    return (_2997 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_646_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4093 = int(_2333_fa_shadow_cfg.x + 0.5f);\n    if (_4093 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4102 = _2333_fa_shadow_lcfg.y > 0.5f;\n    float _4112 = dot(world - _2333_fa_shadow_eye.xyz, _2333_fa_shadow_fwd.xyz);\n    float _4115;\n    if (_4102)\n    {\n        _4115 = _2333_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4093 - 1;\n        _4115 = fa_shadow_split_at(param);\n    }\n    if (_4112 > _4115)\n    {\n        return 1.0f;\n    }\n    int _4137 = int(_2333_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4102)\n    {\n        int _4154 = int(_2333_fa_vsm_sel.w + 0.5f);\n        float _4169 = log2(max(((_2333_fa_vsm_sel.x * _4112) + _2333_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2333_fa_vsm_sel.z;\n        int _4174 = clamp(int(floor(_4169)), 0, _4154);\n        own = _4174;\n        if (((_2333_fa_shadow_cfg.y > 0.0f) && (_4169 > 0.0f)) && (_4174 < _4154))\n        {\n            t = clamp((frac(_4169) - (1.0f - _2333_fa_shadow_cfg.y)) / _2333_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4199 = (_4137 == 2) && (own < _4154);\n        wide = _4199;\n        int _4201;\n        if (_4199)\n        {\n            _4201 = min((own + 2), _4154);\n        }\n        else\n        {\n            _4201 = own;\n        }\n        m = _4201;\n        end = _4154 + 1;\n        tries = _4154 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4217 = _4093 > 1;\n        bool _4224;\n        if (_4217)\n        {\n            _4224 = _4112 > _2333_fa_shadow_split.x;\n        }\n        else\n        {\n            _4224 = _4217;\n        }\n        if (_4224)\n        {\n            m = 1;\n        }\n        bool _4228 = _4093 > 2;\n        bool _4235;\n        if (_4228)\n        {\n            _4235 = _4112 > _2333_fa_shadow_split.y;\n        }\n        else\n        {\n            _4235 = _4228;\n        }\n        if (_4235)\n        {\n            m = 2;\n        }\n        bool _4239 = _4093 > 3;\n        bool _4246;\n        if (_4239)\n        {\n            _4246 = _4112 > _2333_fa_shadow_split.z;\n        }\n        else\n        {\n            _4246 = _4239;\n        }\n        if (_4246)\n        {\n            m = 3;\n        }\n        int _4250 = min(_4093, 4);\n        end = _4250;\n        tries = _4250;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4102)\n    {\n        pa = float4(dot(world, _2333_fa_vsm_ax.xyz), dot(world, _2333_fa_vsm_ay.xyz), dot(n, _2333_fa_vsm_ax.xyz), dot(n, _2333_fa_vsm_ay.xyz));\n        float _4286 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4292 = sqrt(1.0f - (_4286 * _4286));\n        pb = float4(dot(world, _2333_fa_vsm_az.xyz), dot(n, _2333_fa_vsm_az.xyz), _4292, min(_4292 / max(_4286, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4385;\n    int _4456;\n    float _4484;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4102)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4339 = fa_vsm_page_at(param_1, param_2);\n            float _4341 = _4339.w;\n            bool _4342 = _4341 >= 0.0f;\n            has = _4342;\n            none = (_4341 > (-1.5f)) && (!_4342);\n            if (_4342)\n            {\n                float4 param_3 = _4339;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4362 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4362;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4378 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4378;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4385 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4385 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4137;\n            float param_25 = _2333_fa_shadow_cfg.w;\n            float param_26 = _4385;\n            float _4427 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4427;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4456 = end;\n            }\n            else\n            {\n                _4456 = m + 1;\n            }\n            m = _4456;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4102)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2333_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4484 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4484 = _2333_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4503 = _2333_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4484, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4112 - (fa_shadow_split_at(param_29) - _4503)) / _4503, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4102)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4102)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4552 = max(_2333_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2333_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4112 - (_2333_fa_shadow_split.x - _4552)) / _4552, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4573;\n        if ((found + 1) < _4093)\n        {\n            _4573 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4573 = 1.0f;\n        }\n        s = lerp(s, _4573, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4745 = _646_fa_ct_b.y > 0.5f;\n    bool _4751;\n    if (_4745)\n    {\n        _4751 = _646_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4751 = _4745;\n    }\n    if (_4751)\n    {\n        float _4765 = dot(_646_fa_ct_fwd.xyz, fa_world_pos) + _646_fa_ct_fwd.w;\n        float4 _4773 = float4(fa_world_pos, 1.0f);\n        float _4779 = dot(_646_fa_ct_vpw, _4773);\n        if (_4779 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4798 = float2(dot(_646_fa_ct_vpx, _4773), dot(_646_fa_ct_vpy, _4773)) / _4779.xx;\n            float _4803 = (_4798.x * 0.5f) + 0.5f;\n            float _4807;\n            if (_646_fa_ct_a.y > 0.5f)\n            {\n                _4807 = (_4798.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4807 = 0.5f - (_4798.y * 0.5f);\n            }\n            bool _4823 = _4803 >= 0.0f;\n            bool _4829;\n            if (_4823)\n            {\n                _4829 = _4803 < 1.0f;\n            }\n            else\n            {\n                _4829 = _4823;\n            }\n            bool _4835;\n            if (_4829)\n            {\n                _4835 = _4807 >= 0.0f;\n            }\n            else\n            {\n                _4835 = _4829;\n            }\n            bool _4841;\n            if (_4835)\n            {\n                _4841 = _4807 < 1.0f;\n            }\n            else\n            {\n                _4841 = _4835;\n            }\n            if (_4841)\n            {\n                float4 _4866 = fa_screen_tex.Load(int3(clamp(int2(float2(_4803, _4807) * _646_fa_ct_a.zw), int2(0, 0), int2(_646_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4869 = _4866.w > 0.5f;\n                bool _4885;\n                if (_4869)\n                {\n                    _4885 = abs(_4765 - _4866.x) <= (((0.00200000009499490261077880859375f * _4765) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4885 = _4869;\n                }\n                if (_4885)\n                {\n                    rt_hit = true;\n                    rt_vis = _4866.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4892 = !rt_hit;\n    bool _4899;\n    if (!_4892)\n    {\n        _4899 = _646_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4899 = _4892;\n    }\n    if (_4899)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4908 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4908;\n    }\n    if (rt_hit)\n    {\n        float _4915;\n        if (_646_fa_ct_b.z > 0.5f)\n        {\n            _4915 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4915 = rt_vis;\n        }\n        return _4915;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5651 = _646_fa_ct_a.x < 0.5f;\n    bool _5658;\n    if (!_5651)\n    {\n        _5658 = _2333_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5658 = _5651;\n    }\n    if (_5658)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2333_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5671 = fa_light_texel(param);\n    float _5672 = _5671.y;\n    float len = _5672;\n    if (_5672 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5682 = _646_fa_stereo_px.x > 0.0f;\n    bool _5690;\n    if (_5682)\n    {\n        _5690 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _5690 = _5682;\n    }\n    float4 _5691;\n    if (_5690)\n    {\n        _5691 = _646_fa_camera_pos_r;\n    }\n    else\n    {\n        _5691 = _646_fa_camera_pos;\n    }\n    float _5702 = length(world - _5691.xyz);\n    float _5711 = 1.0f - smoothstep(0.5f * _646_fa_ct_b.x, _646_fa_ct_b.x, _5702);\n    if (_5711 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5717 = len;\n    float _5720 = min(_5717, 0.89999997615814208984375f * dist);\n    len = _5720;\n    float _5726 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5702);\n    float _5731 = _5726 + (0.5f * _5720);\n    float3 _5737 = world + (gn * _5726);\n    float _5739 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5800;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5754 = (float(k) + _5739) * 0.083333335816860198974609375f;\n        float3 _5762 = _5737 + (l * (_5754 * len));\n        float4 _5768 = float4(_5762, 1.0f);\n        float _5773 = dot(_646_fa_ct_vpw, _5768);\n        if (_5773 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5791 = float2(dot(_646_fa_ct_vpx, _5768), dot(_646_fa_ct_vpy, _5768)) / _5773.xx;\n        float _5795 = _5791.x * 0.5f;\n        float _5796 = _5795 + 0.5f;\n        if (_646_fa_ct_a.y > 0.5f)\n        {\n            _5800 = (_5791.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5800 = 0.5f - (_5791.y * 0.5f);\n        }\n        bool _5816 = _5796 < 0.0f;\n        bool _5823;\n        if (!_5816)\n        {\n            _5823 = _5796 >= 1.0f;\n        }\n        else\n        {\n            _5823 = _5816;\n        }\n        bool _5830;\n        if (!_5823)\n        {\n            _5830 = _5800 < 0.0f;\n        }\n        else\n        {\n            _5830 = _5823;\n        }\n        bool _5837;\n        if (!_5830)\n        {\n            _5837 = _5800 >= 1.0f;\n        }\n        else\n        {\n            _5837 = _5830;\n        }\n        if (_5837)\n        {\n            break;\n        }\n        float4 _5861 = fa_screen_tex.Load(int3(clamp(int2(float2(_5796, _5800) * _646_fa_ct_a.zw), int2(0, 0), int2(_646_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5861.w < 0.5f)\n        {\n            continue;\n        }\n        float _5879 = (dot(_646_fa_ct_fwd.xyz, _5762) + _646_fa_ct_fwd.w) - _5861.x;\n        if ((_5879 > _5726) && (_5879 < _5731))\n        {\n            occ = max(occ, (1.0f - (_5754 * _5754)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5796, 0.5f - _5795), min(_5800, 1.0f - _5800))));\n        }\n    }\n    return 1.0f - (occ * _5711);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6011 = fa_baked_keep(param);\n    if (_6011 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10059 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10059;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6037 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10061 = _6037.color;\n    float _10062 = _6037.attenuation;\n    float _10063 = _6037.shadow;\n    bool _6041 = shadow_always || fa_light_is_area;\n    bool _6048;\n    if (!_6041)\n    {\n        _6048 = _2333_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6048 = _6041;\n    }\n    bool _6057;\n    if (!_6048)\n    {\n        _6057 = dot(seen, _6037.direction) > 0.0f;\n    }\n    else\n    {\n        _6057 = _6048;\n    }\n    bool _6066;\n    if (!_6057)\n    {\n        _6066 = dot(coat, _6037.direction) > 0.0f;\n    }\n    else\n    {\n        _6066 = _6057;\n    }\n    bool _6073;\n    if (_6066)\n    {\n        _6073 = _6037.type == 0;\n    }\n    else\n    {\n        _6073 = _6066;\n    }\n    if (_6073 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6037.direction;\n        float _6084 = fa_shadow_factor(param_5, param_6);\n        _10063 = _6084;\n        _10061 *= _6084;\n    }\n    else\n    {\n        bool _6099;\n        if (_6066)\n        {\n            _6099 = _6037.type != 0;\n        }\n        else\n        {\n            _6099 = _6066;\n        }\n        bool _6105;\n        if (_6099)\n        {\n            _6105 = _10062 > 0.0f;\n        }\n        else\n        {\n            _6105 = _6099;\n        }\n        if (_6105)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6037.direction;\n            float _6124 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10063 = _6124;\n            _10061 *= _6124;\n        }\n    }\n    bool _6138;\n    if (_6066)\n    {\n        _6138 = _646_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6138 = _6066;\n    }\n    bool _6144;\n    if (_6138)\n    {\n        _6144 = _10062 > 0.0f;\n    }\n    else\n    {\n        _6144 = _6138;\n    }\n    if (_6144)\n    {\n        float _6151;\n        if (_6037.type == 0)\n        {\n            _6151 = 1000000000.0f;\n        }\n        else\n        {\n            _6151 = _6037._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6037.direction;\n        float param_18 = _6151;\n        float _6169 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10063 *= _6169;\n        _10061 *= _6169;\n    }\n    float _6182 = _10062;\n    float _6183 = _6182 * _6011;\n    _10062 = _6183;\n    float3 _6187 = _10061;\n    float3 _6188 = _6187 * _6011;\n    _10061 = _6188;\n    LightSample _10078 = { _6037.direction, _6188, _6183, _10063, _6037._distance, _6037.type };\n    return _10078;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6202;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _6202 = 1.0f;\n    }\n    else\n    {\n        _6202 = _6208_dark;\n    }\n    return (s.albedo * l.color) * _6202;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2333_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2333_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4617 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4620;\n            if (_4617 == 0)\n            {\n                _4620 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4628;\n                if (_4617 == 1)\n                {\n                    _4628 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4636;\n                    if (_4617 == 2)\n                    {\n                        _4636 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4644;\n                        if (_4617 == 3)\n                        {\n                            _4644 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4654 = (_4617 == 4).xxx;\n                            _4644 = float3(_4654.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4654.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4654.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4636 = _4644;\n                    }\n                    _4628 = _4636;\n                }\n                _4620 = _4628;\n            }\n            paint = lerp(_4620, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4676 = int(_2333_fa_shadow_cfg.x + 0.5f);\n    float _4686 = dot(world - _2333_fa_shadow_eye.xyz, _2333_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4689 = _4676 > 0;\n    bool _4698;\n    if (_4689)\n    {\n        int param = _4676 - 1;\n        _4698 = _4686 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4698 = _4689;\n    }\n    if (_4698)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4702 = _4676 > 1;\n        bool _4709;\n        if (_4702)\n        {\n            _4709 = _4686 > _2333_fa_shadow_split.x;\n        }\n        else\n        {\n            _4709 = _4702;\n        }\n        if (_4709)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4713 = _4676 > 2;\n        bool _4720;\n        if (_4713)\n        {\n            _4720 = _4686 > _2333_fa_shadow_split.y;\n        }\n        else\n        {\n            _4720 = _4713;\n        }\n        if (_4720)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4724 = _4676 > 3;\n        bool _4731;\n        if (_4724)\n        {\n            _4731 = _4686 > _2333_fa_shadow_split.z;\n        }\n        else\n        {\n            _4731 = _4724;\n        }\n        if (_4731)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_646_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _8993 = int(fa_pv_info.x + 0.5f);\n    float3 _8997;\n    if (_8993 == 0)\n    {\n        _8997 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _9004;\n        if (_8993 == 1)\n        {\n            _9004 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _9014 = (_8993 == 2).xxx;\n            _9004 = float3(_9014.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _9014.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _9014.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _8997 = _9004;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _8997 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6289 = int2(frag) & int2(3, 3);\n    int _6292 = _6289.x;\n    int _6295 = _6289.y;\n    int _6296 = _6295 & 1;\n    int _6309 = _6295 >> 1;\n    return (float((4 * ((2 * ((_6292 & 1) ^ _6296)) + _6296)) + ((2 * ((_6292 >> 1) ^ _6309)) + _6309)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6332 = _646_fa_retro.z > 0.5f;\n    if (_6332)\n    {\n        float3 param = c;\n        float3 _6337 = fa_linear_to_srgb(param);\n        c = _6337;\n    }\n    float _6342 = exp2(_646_fa_retro.x) - 1.0f;\n    float _6347;\n    if (_646_fa_retro.y > 0.5f)\n    {\n        float _6357;\n        if (gl_FragCoord.x >= _646_fa_stereo_px.x)\n        {\n            _6357 = _646_fa_stereo_px.x;\n        }\n        else\n        {\n            _6357 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6357, 0.0f);\n        _6347 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6347 = 0.5f;\n    }\n    c = floor((c * _6342) + _6347.xxx) / _6342.xxx;\n    if (_6332)\n    {\n        float3 param_2 = c;\n        float3 _6387 = fa_srgb_to_linear(param_2);\n        c = _6387;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _9799 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9799 = -_9799;\n    }\n    float2 param = fa_uv;\n    float2 _9247 = fa_retro_uv(param);\n    bool _9254 = _646_fa_stereo_px.x > 0.0f;\n    bool _9262;\n    if (_9254)\n    {\n        _9262 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _9262 = _9254;\n    }\n    float4 _9263;\n    if (_9262)\n    {\n        _9263 = _646_fa_camera_pos_r;\n    }\n    else\n    {\n        _9263 = _646_fa_camera_pos;\n    }\n    float3 _9275 = normalize(_9263.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _9812 = { fa_world_pos, _9799, fa_world_tangent, _9247, fa_vertex_color, _9275, gl_FrontFacing };\n    SurfaceInput param_2 = _9812;\n    Surface _9283 = fa_standard_surface(param_2);\n    float3 _9830 = _9283.albedo;\n    float _9831 = _9283.alpha;\n    float3 _9832 = _9283.normal;\n    float _9833 = _9283.metallic;\n    float _9834 = _9283.roughness;\n    float _9835 = _9283.occlusion;\n    float3 _9836 = _9283.emission;\n    float _9837 = _9283.clearcoat;\n    float _9838 = _9283.clearcoat_roughness;\n    float3 _9839 = _9283.sheen_color;\n    float _9840 = _9283.sheen_roughness;\n    float _9841 = _9283.anisotropy;\n    float _9842 = _9283.anisotropy_rotation;\n    float _9843 = _9283.specular;\n    float _9844 = _9283.ior;\n    float3 _9845 = _9283.specular_color;\n    float _9846 = _9283.transmission;\n    float _9847 = _9283.thickness;\n    float3 _9848 = _9283.attenuation_color;\n    float _9849 = _9283.attenuation_distance;\n    float _9850 = _9283.hair;\n    float _9851 = _9283.hair_shift;\n    float _9852 = _9283.hair_secondary_shift;\n    float3 _9853 = _9283.hair_secondary_color;\n    float _9854 = _9283.hair_wrap;\n    float2 _9855 = _9283.hair_flow;\n    SurfaceInput _9820 = { fa_world_pos, _9799, fa_world_tangent, _9247, fa_vertex_color, _9275, gl_FrontFacing };\n    SurfaceInput param_3 = _9820;\n    Surface param_4 = _9283;\n    surface(param_3, param_4);\n    _9830 = param_4.albedo;\n    _9831 = param_4.alpha;\n    _9832 = param_4.normal;\n    _9833 = param_4.metallic;\n    _9834 = param_4.roughness;\n    _9835 = param_4.occlusion;\n    _9836 = param_4.emission;\n    _9837 = param_4.clearcoat;\n    _9838 = param_4.clearcoat_roughness;\n    _9839 = param_4.sheen_color;\n    _9840 = param_4.sheen_roughness;\n    _9841 = param_4.anisotropy;\n    _9842 = param_4.anisotropy_rotation;\n    _9843 = param_4.specular;\n    _9844 = param_4.ior;\n    _9845 = param_4.specular_color;\n    _9846 = param_4.transmission;\n    _9847 = param_4.thickness;\n    _9848 = param_4.attenuation_color;\n    _9849 = param_4.attenuation_distance;\n    _9850 = param_4.hair;\n    _9851 = param_4.hair_shift;\n    _9852 = param_4.hair_secondary_shift;\n    _9853 = param_4.hair_secondary_color;\n    _9854 = param_4.hair_wrap;\n    _9855 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _9799;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9830 = param_7;\n    _9832 = param_8;\n    if (_646_fa_emissive.w < 0.5f)\n    {\n        Surface _9961 = { _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848, _9849, _9850, _9851, _9852, _9853, _9854, _9855 };\n        Surface param_9 = _9961;\n        float3 param_10 = _9799;\n        fa_apply_weather(param_9, param_10);\n        _9830 = param_9.albedo;\n        _9831 = param_9.alpha;\n        _9832 = param_9.normal;\n        _9833 = param_9.metallic;\n        _9834 = param_9.roughness;\n        _9835 = param_9.occlusion;\n        _9836 = param_9.emission;\n        _9837 = param_9.clearcoat;\n        _9838 = param_9.clearcoat_roughness;\n        _9839 = param_9.sheen_color;\n        _9840 = param_9.sheen_roughness;\n        _9841 = param_9.anisotropy;\n        _9842 = param_9.anisotropy_rotation;\n        _9843 = param_9.specular;\n        _9844 = param_9.ior;\n        _9845 = param_9.specular_color;\n        _9846 = param_9.transmission;\n        _9847 = param_9.thickness;\n        _9848 = param_9.attenuation_color;\n        _9849 = param_9.attenuation_distance;\n        _9850 = param_9.hair;\n        _9851 = param_9.hair_shift;\n        _9852 = param_9.hair_secondary_shift;\n        _9853 = param_9.hair_secondary_color;\n        _9854 = param_9.hair_wrap;\n        _9855 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_646_fa_emissive.w > 0.5f)\n    {\n        result = _9830;\n    }\n    else\n    {\n        float3 _9334 = _9832;\n        float3 _9335 = normalize(_9334);\n        bool _9341 = _646_fa_gi_px.z > 0.5f;\n        bool _9347;\n        if (_9341)\n        {\n            _9347 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _9347 = _9341;\n        }\n        if (_9347)\n        {\n            float3 param_11 = _9335;\n            float3 param_12 = _9275;\n            fa_pv_apply(param_11, param_12);\n        }\n        _9832 = _9335;\n        float3 param_13 = _9335;\n        float3 lit = (fa_indirect_diffuse(param_13) * _9830) * _9835;\n        int _9370 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9370; ln++)\n        {\n            int param_14 = ln;\n            int _9383 = fa_cl_light(param_14);\n            int param_15 = _9383;\n            if (fa_baked_keep(param_15) <= 0.0f)\n            {\n                continue;\n            }\n            int param_16 = _9383;\n            float3 param_17 = fa_world_pos;\n            float3 param_18 = _9799;\n            float3 param_19 = _9799;\n            float3 param_20 = _9799;\n            bool param_21 = true;\n            LightSample _9404 = fa_light_shadowed(param_16, param_17, param_18, param_19, param_20, param_21);\n            SurfaceInput _9828 = { fa_world_pos, _9799, fa_world_tangent, _9247, fa_vertex_color, _9275, gl_FrontFacing };\n            SurfaceInput param_22 = _9828;\n            Surface _10014 = { _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848, _9849, _9850, _9851, _9852, _9853, _9854, _9855 };\n            Surface param_23 = _10014;\n            LightSample param_24 = _9404;\n            lit += light(param_22, param_23, param_24);\n        }\n        result = lit;\n    }\n    float3 _9419 = result;\n    float3 _9420 = _9419 + _9836;\n    result = _9420;\n    float3 param_25 = _9420;\n    float3 param_26 = fa_world_pos;\n    float3 _9426 = fa_shadow_debug(param_25, param_26);\n    result = _9426;\n    float3 param_27 = _9426;\n    result = fa_pv_debug(param_27);\n    bool _9432 = _646_fa_fog.w > 0.0f;\n    bool _9439;\n    if (!_9432)\n    {\n        _9439 = _646_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9439 = _9432;\n    }\n    if (_9439)\n    {\n        bool _9455;\n        if (_9254)\n        {\n            _9455 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n        }\n        else\n        {\n            _9455 = _9254;\n        }\n        float4 _9456;\n        if (_9455)\n        {\n            _9456 = _646_fa_camera_pos_r;\n        }\n        else\n        {\n            _9456 = _646_fa_camera_pos;\n        }\n        float3 _9466 = fa_world_pos - _9456.xyz;\n        float _9472 = dot(_9466, _646_fa_fog_c.xyz);\n        bool _9476 = _646_fa_fog_c.w > 0.5f;\n        float _9477;\n        if (_9476)\n        {\n            _9477 = _9472;\n        }\n        else\n        {\n            _9477 = length(_9466);\n        }\n        float _9489 = _9477 - _646_fa_fog_b.x;\n        if (_9489 > 0.0f)\n        {\n            float _9498 = _646_fa_fog.w * _9489;\n            float tau = _9498 * _9498;\n            if (_646_fa_fog_b.y > 0.0f)\n            {\n                float _9514;\n                if (_9476)\n                {\n                    _9514 = fa_world_pos.y - (_646_fa_fog_c.y * _9472);\n                }\n                else\n                {\n                    bool _9534;\n                    if (_9254)\n                    {\n                        _9534 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9534 = _9254;\n                    }\n                    float4 _9535;\n                    if (_9534)\n                    {\n                        _9535 = _646_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9535 = _646_fa_camera_pos;\n                    }\n                    _9514 = _9535.y;\n                }\n                float _9554 = lerp(_9514, fa_world_pos.y, clamp(_646_fa_fog_b.x / _9477, 0.0f, 1.0f));\n                float _9558 = fa_world_pos.y - _9554;\n                float _9563 = _9554 - _646_fa_fog_b.z;\n                float _9568 = fa_world_pos.y - _646_fa_fog_b.z;\n                bool _9571 = _9563 <= 0.0f;\n                bool _9572 = !_9571;\n                bool _9578;\n                if (_9572)\n                {\n                    _9578 = _646_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9578 = _9571;\n                }\n                float _9579;\n                if (_9578)\n                {\n                    _9579 = _646_fa_fog_b.y;\n                }\n                else\n                {\n                    _9579 = _646_fa_fog_b.y * exp(-min(_646_fa_fog_b.w * _9563, 80.0f));\n                }\n                bool _9606;\n                if (_9572)\n                {\n                    _9606 = _646_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9606 = _9571;\n                }\n                float _9607;\n                if (_9606)\n                {\n                    _9607 = _646_fa_fog_b.y * _9563;\n                }\n                else\n                {\n                    _9607 = (_646_fa_fog_b.y * (1.0f - exp(-min(_646_fa_fog_b.w * _9563, 80.0f)))) / _646_fa_fog_b.w;\n                }\n                bool _9632 = _9568 <= 0.0f;\n                bool _9639;\n                if (!_9632)\n                {\n                    _9639 = _646_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9639 = _9632;\n                }\n                float _9640;\n                if (_9639)\n                {\n                    _9640 = _646_fa_fog_b.y * _9568;\n                }\n                else\n                {\n                    _9640 = (_646_fa_fog_b.y * (1.0f - exp(-min(_646_fa_fog_b.w * _9568, 80.0f)))) / _646_fa_fog_b.w;\n                }\n                float _9667;\n                if (abs(_9558) < 0.001000000047497451305389404296875f)\n                {\n                    _9667 = _9579;\n                }\n                else\n                {\n                    _9667 = (_9640 - _9607) / _9558;\n                }\n                tau += (_9489 * max(_9667, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_646_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9477 - _646_fa_retro_b.x) / max(_646_fa_retro_b.y - _646_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _646_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_646_fa_retro.x > 0.0f)\n    {\n        float3 param_28 = result;\n        float3 _9737 = fa_retro_depth(param_28);\n        result = _9737;\n    }\n    fa_frag_color = float4(result, _9831);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2333",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6208",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _786 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _786;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _793 = _602.world_pos;\n    fa_world_pos = _793;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_793, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _806 = clip;\n        inside = _806.w + (_649 * _806.x);\n        _806.x = (0.5f * _806.x) + ((0.5f * _649) * _806.w);\n        clip = _806;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_89",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_335",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2333",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6208",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2333",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6208",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1055 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1055;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1062 = _861.world_pos;\n    fa_world_pos = _1062;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1062, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1087 = clip;\n        inside = _1087.w + (_908 * _1087.x);\n        _1087.x = (0.5f * _1087.x) + ((0.5f * _908) * _1087.w);\n        clip = _1087;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_105",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_372",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2333",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6208",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _203_fa_camera_pos : packoffset(c0);\n    float4 _203_fa_ambient : packoffset(c1);\n    float4 _203_fa_base_color : packoffset(c2);\n    float4 _203_fa_emissive : packoffset(c3);\n    float4 _203_fa_model_emissive : packoffset(c4);\n    float4 _203_fa_pbr : packoffset(c5);\n    float4 _203_fa_maps : packoffset(c6);\n    float4 _203_fa_fog : packoffset(c7);\n    float4 _203_fa_fog_b : packoffset(c8);\n    float4 _203_fa_fog_c : packoffset(c9);\n    float4 _203_fa_counts : packoffset(c10);\n    float4 _203_fa_env_sky : packoffset(c11);\n    float4 _203_fa_env_horizon : packoffset(c12);\n    float4 _203_fa_time : packoffset(c13);\n    float4 _203_fa_cl_vpx : packoffset(c14);\n    float4 _203_fa_cl_vpy : packoffset(c15);\n    float4 _203_fa_cl_vpw : packoffset(c16);\n    float4 _203_fa_cl_fwd : packoffset(c17);\n    float4 _203_fa_cl_grid : packoffset(c18);\n    float4 _203_fa_cl_info : packoffset(c19);\n    float4 _203_fa_layers_a : packoffset(c20);\n    float4 _203_fa_layers_b : packoffset(c21);\n    float4 _203_fa_layers_c : packoffset(c22);\n    float4 _203_fa_layers_d : packoffset(c23);\n    float4 _203_fa_ct_a : packoffset(c24);\n    float4 _203_fa_ct_b : packoffset(c25);\n    float4 _203_fa_ct_vpx : packoffset(c26);\n    float4 _203_fa_ct_vpy : packoffset(c27);\n    float4 _203_fa_ct_vpw : packoffset(c28);\n    float4 _203_fa_ct_fwd : packoffset(c29);\n    float4 _203_fa_tr_a : packoffset(c30);\n    float4 _203_fa_tr_b : packoffset(c31);\n    float4 _203_fa_probe_sh[9] : packoffset(c32);\n    float4 _203_fa_atlas : packoffset(c41);\n    float4 _203_fa_rpa_tile : packoffset(c42);\n    float4 _203_fa_rpa_pos : packoffset(c43);\n    float4 _203_fa_rpa_bx : packoffset(c44);\n    float4 _203_fa_rpa_by : packoffset(c45);\n    float4 _203_fa_rpa_bz : packoffset(c46);\n    float4 _203_fa_rpb_tile : packoffset(c47);\n    float4 _203_fa_rpb_pos : packoffset(c48);\n    float4 _203_fa_rpb_bx : packoffset(c49);\n    float4 _203_fa_rpb_by : packoffset(c50);\n    float4 _203_fa_rpb_bz : packoffset(c51);\n    float4 _203_fa_gi : packoffset(c52);\n    float4 _203_fa_gi_px : packoffset(c53);\n    float4 _203_fa_retro : packoffset(c54);\n    float4 _203_fa_retro_b : packoffset(c55);\n    float4 _203_fa_layers_e : packoffset(c56);\n    float4 _203_fa_layers_f : packoffset(c57);\n    float4 _203_fa_leaf_a : packoffset(c58);\n    float4 _203_fa_leaf_b : packoffset(c59);\n    float4 _203_fa_weather : packoffset(c60);\n    float4 _203_fa_weather2 : packoffset(c61);\n    float4 _203_fa_weather3 : packoffset(c62);\n    float4 _203_fa_weather4 : packoffset(c63);\n    float4 _203_fa_camera_pos_r : packoffset(c64);\n    float4 _203_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _209;\n    if (_203_fa_retro_b.z > 0.5f)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param = _203_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _262 = fa_tex_fix(param_2, param_3);\n    float4 _1027 = base_t;\n    _1027.x = _262.x;\n    _1027.y = _262.y;\n    _1027.z = _262.z;\n    base_t = _1027;\n    float4 _278 = (_1027 * _203_fa_base_color) * i.vertex_color;\n    float3 _970 = i.world_normal;\n    float2 _993 = 0.0f.xx;\n    if (_203_fa_maps.z > 0.5f)\n    {\n        float param_4 = _203_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _317 = fa_tex_fix(param_6, param_7);\n        float3 m = (_317 * 2.0f) - 1.0f.xxx;\n        bool _325 = _203_fa_layers_f.w > 0.5f;\n        bool _332;\n        if (_325)\n        {\n            _332 = _203_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _993 = m.xy;\n        }\n        else\n        {\n            float3 _341 = m;\n            float2 _343 = _341.xy * _203_fa_maps.x;\n            float3 _1035 = _341;\n            _1035.x = _343.x;\n            _1035.y = _343.y;\n            m = _1035;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1035;\n            _970 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_10 = _203_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _374 = fa_tex_fix(param_12, param_13);\n    float4 _1038 = mrt;\n    _1038.x = _374.x;\n    _1038.y = _374.y;\n    _1038.z = _374.z;\n    mrt = _1038;\n    float4 _406 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_14 = _203_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = _203_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _450 = fa_tex_fix(param_20, param_21);\n    float _975 = _203_fa_layers_a.x;\n    float _976 = _203_fa_layers_a.y;\n    float _979 = _203_fa_layers_a.z;\n    float _978 = _203_fa_layers_b.w;\n    float _981 = _203_fa_layers_c.x;\n    if (_203_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_203_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _975 *= _418.y;\n            _976 *= _418.z;\n            _978 *= _406.w;\n        }\n        if (_203_fa_layers_c.z > 1.5f)\n        {\n            _979 *= mrt.x;\n            _981 *= mrt.w;\n        }\n    }\n    Surface _1020 = { _278.xyz, _278.w, _970, clamp(_203_fa_pbr.x * _374.z, 0.0f, 1.0f), clamp(_203_fa_pbr.y * _374.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_203_fa_maps.y * (_418.x - 1.0f)), _203_fa_emissive.xyz + (_203_fa_model_emissive.xyz * _450), _975, _976, _203_fa_layers_b.xyz, _978, _979, _203_fa_layers_a.w, _981, _203_fa_layers_c.y, _203_fa_layers_d.xyz, _203_fa_tr_a.x, _203_fa_tr_a.y, _203_fa_tr_b.xyz, _203_fa_tr_a.z, _203_fa_layers_e.x, _203_fa_layers_e.y, _203_fa_layers_e.z, _203_fa_layers_f.xyz, _203_fa_layers_e.w, _993 };\n    return _1020;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _841 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _841 = -_841;\n    }\n    float2 param = fa_uv;\n    float2 _620 = fa_retro_uv(param);\n    bool _628 = _203_fa_stereo_px.x > 0.0f;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= _203_fa_stereo_px.x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    float4 _637;\n    if (_636)\n    {\n        _637 = _203_fa_camera_pos_r;\n    }\n    else\n    {\n        _637 = _203_fa_camera_pos;\n    }\n    float3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput _854 = { fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_1 = _854;\n    SurfaceInput _862 = { fa_world_pos, _841, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_2 = _862;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _665 = normalize(param_3.normal);\n    float3 _680 = normalize(float3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    float2 e = _680.xy / ((abs(_680.x) + abs(_680.y)) + abs(_692)).xx;\n    if (_692 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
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
          }
        ],
        "samplers": [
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1109 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1109;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1116 = _843.world_pos;\n    float4 _853 = float4(_1116, 1.0f);\n    fa_world_pos = _1116;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1116 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_112",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_361",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_797",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1608 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1608;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1615 = _1321.world_pos;\n    float4 _1331 = float4(_1615, 1.0f);\n    fa_world_pos = _1615;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1615 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_136",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_406",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1275",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_203",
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
