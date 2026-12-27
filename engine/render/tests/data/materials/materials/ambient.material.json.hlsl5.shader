{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _472 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _472;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _479 = _309.world_pos;\n    fa_world_pos = _479;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_479, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _484 = clip;\n        inside = _484.w + (_356 * _484.x);\n        _484.x = (0.5f * _484.x) + ((0.5f * _356) * _484.w);\n        clip = _484;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _652_fa_camera_pos : packoffset(c0);\n    float4 _652_fa_ambient : packoffset(c1);\n    float4 _652_fa_base_color : packoffset(c2);\n    float4 _652_fa_emissive : packoffset(c3);\n    float4 _652_fa_model_emissive : packoffset(c4);\n    float4 _652_fa_pbr : packoffset(c5);\n    float4 _652_fa_maps : packoffset(c6);\n    float4 _652_fa_fog : packoffset(c7);\n    float4 _652_fa_fog_b : packoffset(c8);\n    float4 _652_fa_fog_c : packoffset(c9);\n    float4 _652_fa_counts : packoffset(c10);\n    float4 _652_fa_env_sky : packoffset(c11);\n    float4 _652_fa_env_horizon : packoffset(c12);\n    float4 _652_fa_time : packoffset(c13);\n    float4 _652_fa_cl_vpx : packoffset(c14);\n    float4 _652_fa_cl_vpy : packoffset(c15);\n    float4 _652_fa_cl_vpw : packoffset(c16);\n    float4 _652_fa_cl_fwd : packoffset(c17);\n    float4 _652_fa_cl_grid : packoffset(c18);\n    float4 _652_fa_cl_info : packoffset(c19);\n    float4 _652_fa_layers_a : packoffset(c20);\n    float4 _652_fa_layers_b : packoffset(c21);\n    float4 _652_fa_layers_c : packoffset(c22);\n    float4 _652_fa_layers_d : packoffset(c23);\n    float4 _652_fa_ct_a : packoffset(c24);\n    float4 _652_fa_ct_b : packoffset(c25);\n    float4 _652_fa_ct_vpx : packoffset(c26);\n    float4 _652_fa_ct_vpy : packoffset(c27);\n    float4 _652_fa_ct_vpw : packoffset(c28);\n    float4 _652_fa_ct_fwd : packoffset(c29);\n    float4 _652_fa_tr_a : packoffset(c30);\n    float4 _652_fa_tr_b : packoffset(c31);\n    float4 _652_fa_probe_sh[9] : packoffset(c32);\n    float4 _652_fa_atlas : packoffset(c41);\n    float4 _652_fa_rpa_tile : packoffset(c42);\n    float4 _652_fa_rpa_pos : packoffset(c43);\n    float4 _652_fa_rpa_bx : packoffset(c44);\n    float4 _652_fa_rpa_by : packoffset(c45);\n    float4 _652_fa_rpa_bz : packoffset(c46);\n    float4 _652_fa_rpb_tile : packoffset(c47);\n    float4 _652_fa_rpb_pos : packoffset(c48);\n    float4 _652_fa_rpb_bx : packoffset(c49);\n    float4 _652_fa_rpb_by : packoffset(c50);\n    float4 _652_fa_rpb_bz : packoffset(c51);\n    float4 _652_fa_gi : packoffset(c52);\n    float4 _652_fa_gi_px : packoffset(c53);\n    float4 _652_fa_retro : packoffset(c54);\n    float4 _652_fa_retro_b : packoffset(c55);\n    float4 _652_fa_layers_e : packoffset(c56);\n    float4 _652_fa_layers_f : packoffset(c57);\n    float4 _652_fa_leaf_a : packoffset(c58);\n    float4 _652_fa_leaf_b : packoffset(c59);\n    float4 _652_fa_weather : packoffset(c60);\n    float4 _652_fa_weather2 : packoffset(c61);\n    float4 _652_fa_weather3 : packoffset(c62);\n    float4 _652_fa_weather4 : packoffset(c63);\n    float4 _652_fa_camera_pos_r : packoffset(c64);\n    float4 _652_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2339_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2339_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2339_fa_shadow_info[4] : packoffset(c20);\n    float4 _2339_fa_shadow_split : packoffset(c24);\n    float4 _2339_fa_shadow_cfg : packoffset(c25);\n    float4 _2339_fa_shadow_bias : packoffset(c26);\n    float4 _2339_fa_shadow_eye : packoffset(c27);\n    float4 _2339_fa_shadow_fwd : packoffset(c28);\n    float4 _2339_fa_shadow_lcfg : packoffset(c29);\n    float4 _2339_fa_vsm_win[12] : packoffset(c30);\n    float4 _2339_fa_vsm_ax : packoffset(c42);\n    float4 _2339_fa_vsm_ay : packoffset(c43);\n    float4 _2339_fa_vsm_az : packoffset(c44);\n    float4 _2339_fa_vsm_sel : packoffset(c45);\n    float4 _2339_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6258;\n    if (_652_fa_retro_b.z > 0.5f)\n    {\n        _6258 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6258 = uv;\n    }\n    return _6258;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1601 = _652_fa_cl_info.x < 0.0f;\n    bool _1608;\n    if (!_1601)\n    {\n        _1608 = _652_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1608 = _1601;\n    }\n    bool _1616;\n    if (!_1608)\n    {\n        _1616 = _652_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1616 = _1608;\n    }\n    bool _1623;\n    if (!_1616)\n    {\n        _1623 = _652_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1623 = _1616;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = _652_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    if (_1630)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1640 = float4(world_pos, 1.0f);\n    float _1646 = dot(_652_fa_cl_vpw, _1640);\n    if (!(_1646 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1668 = float2(dot(_652_fa_cl_vpx, _1640), dot(_652_fa_cl_vpy, _1640)) / _1646.xx;\n    int _1672 = int(_652_fa_cl_grid.x);\n    int _1676 = int(_652_fa_cl_grid.y);\n    int param = (int(_652_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_652_fa_cl_fwd.xyz, world_pos) + _652_fa_cl_fwd.w, _652_fa_cl_grid.w) / _652_fa_cl_grid.w) * _652_fa_cl_grid.z)), 0, int(_652_fa_cl_info.y) - 1) * _1676) + clamp(int(floor(((_1668.y * 0.5f) + 0.5f) * _652_fa_cl_grid.y)), 0, _1676 - 1)) * _1672)) + clamp(int(floor(((_1668.x * 0.5f) + 0.5f) * _652_fa_cl_grid.x)), 0, _1672 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1752 = fa_cluster_texel(param);\n    return int2(int(_1752.x), int(_1752.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5963 = dot(_652_fa_ct_fwd.xyz, world_pos) + _652_fa_ct_fwd.w;\n    float _5966 = fwidth(_5963);\n    bool _5969 = _652_fa_ct_b.y > 0.5f;\n    bool _5976;\n    if (!_5969)\n    {\n        _5976 = _652_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5976 = _5969;\n    }\n    if (_5976)\n    {\n        fa_rt_slope = min(1.5f * _5966, 0.100000001490116119384765625f * _5963);\n    }\n    fa_cl_ndir = int(_652_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5991 = fa_cluster_lookup(param);\n    fa_cl_slot = _5991.x;\n    fa_cl_local = _5991.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6242 = fa_linear_to_srgb(param);\n        c = _6242;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6250 = fa_srgb_to_linear(param_1);\n            c = _6250;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _460;\n    if (i.front_facing)\n    {\n        _460 = i.world_normal;\n    }\n    else\n    {\n        _460 = -i.world_normal;\n    }\n    float3 _484 = normalize(i.world_tangent.xyz - (_460 * dot(_460, i.world_tangent.xyz)));\n    float3 _511 = normalize(((_484 * m.x) + ((cross(_460, _484) * i.world_tangent.w) * m.y)) + (_460 * m.z));\n    float3 _514;\n    if (i.front_facing)\n    {\n        _514 = _511;\n    }\n    else\n    {\n        _514 = -_511;\n    }\n    return _514;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param = _652_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6404 = fa_tex_fix(param_2, param_3);\n    float4 _10359 = base_t;\n    _10359.x = _6404.x;\n    _10359.y = _6404.y;\n    _10359.z = _6404.z;\n    base_t = _10359;\n    float4 _6418 = (_10359 * _652_fa_base_color) * i.vertex_color;\n    float3 _10101 = i.world_normal;\n    float2 _10124 = 0.0f.xx;\n    if (_652_fa_maps.z > 0.5f)\n    {\n        float param_4 = _652_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6453 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6453 * 2.0f) - 1.0f.xxx;\n        bool _6460 = _652_fa_layers_f.w > 0.5f;\n        bool _6467;\n        if (_6460)\n        {\n            _6467 = _652_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6467 = _6460;\n        }\n        if (_6467)\n        {\n            _10124 = m.xy;\n        }\n        else\n        {\n            float3 _6476 = m;\n            float2 _6478 = _6476.xy * _652_fa_maps.x;\n            float3 _10367 = _6476;\n            _10367.x = _6478.x;\n            _10367.y = _6478.y;\n            m = _10367;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10367;\n            _10101 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param_10 = _652_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6508 = fa_tex_fix(param_12, param_13);\n    float4 _10370 = mrt;\n    _10370.x = _6508.x;\n    _10370.y = _6508.y;\n    _10370.z = _6508.z;\n    mrt = _10370;\n    float4 _6538 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w);\n    float param_14 = _652_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6538.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6549 = fa_tex_fix(param_16, param_17);\n    float param_18 = _652_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _652_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6581 = fa_tex_fix(param_20, param_21);\n    float _10106 = _652_fa_layers_a.x;\n    float _10107 = _652_fa_layers_a.y;\n    float _10110 = _652_fa_layers_a.z;\n    float _10109 = _652_fa_layers_b.w;\n    float _10112 = _652_fa_layers_c.x;\n    if (_652_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_652_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10106 *= _6549.y;\n            _10107 *= _6549.z;\n            _10109 *= _6538.w;\n        }\n        if (_652_fa_layers_c.z > 1.5f)\n        {\n            _10110 *= mrt.x;\n            _10112 *= mrt.w;\n        }\n    }\n    Surface _10151 = { _6418.xyz, _6418.w, _10101, clamp(_652_fa_pbr.x * _6508.z, 0.0f, 1.0f), clamp(_652_fa_pbr.y * _6508.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_652_fa_maps.y * (_6549.x - 1.0f)), _652_fa_emissive.xyz + (_652_fa_model_emissive.xyz * _6581), _10106, _10107, _652_fa_layers_b.xyz, _10109, _10110, _652_fa_layers_a.w, _10112, _652_fa_layers_c.y, _652_fa_layers_d.xyz, _652_fa_tr_a.x, _652_fa_tr_a.y, _652_fa_tr_b.xyz, _652_fa_tr_a.z, _652_fa_layers_e.x, _652_fa_layers_e.y, _652_fa_layers_e.z, _652_fa_layers_f.xyz, _652_fa_layers_e.w, _10124 };\n    return _10151;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1832 = rect.zw - rect.xy;\n    float2 _1836 = _1832 * atlas;\n    float2 _1840 = ddx * _1836;\n    float2 _1844 = ddy * _1836;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1832), clamp(0.5f * log2(max(max(dot(_1840, _1840), dot(_1844, _1844)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1877 = _652_fa_counts.y < 0.5f;\n    bool _1884;\n    if (!_1877)\n    {\n        _1884 = _652_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1884 = _1877;\n    }\n    if (_1884)\n    {\n        return;\n    }\n    float3 _1890 = ddx(world_pos);\n    float3 _1893 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1897 = fa_cluster_texel(param);\n    int _1901 = int(_1897.w);\n    if (_1901 < 1)\n    {\n        return;\n    }\n    int _1911 = int(_652_fa_counts.y + 0.5f);\n    int param_1 = _1911;\n    float4 _1915 = fa_light_texel(param_1);\n    float2 _1918 = _1915.yz;\n    int _1922 = int(_1915.w);\n    int param_2 = _1911 + 1;\n    float4 _1927 = fa_light_texel(param_2);\n    float _1928 = _1927.x;\n    int _1934 = int(_652_fa_counts.w + 0.5f) - 1;\n    int _1938 = int(_1897.z);\n    float3 _2203;\n    for (int k = 0; k < _1901; k++)\n    {\n        int _1951 = _1938 + k;\n        int param_3 = _1922 + (_1951 >> 2);\n        int _1968 = (_1911 + 2) + (int(fa_light_texel(param_3)[_1951 & 3]) * 7);\n        int param_4 = _1968 + 6;\n        float4 _1973 = fa_light_texel(param_4);\n        if (((int(_1973.w + 0.5f) >> _1934) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1968;\n        float4 _1988 = fa_light_texel(param_5);\n        int param_6 = _1968 + 1;\n        float4 _1993 = fa_light_texel(param_6);\n        int param_7 = _1968 + 2;\n        float4 _1998 = fa_light_texel(param_7);\n        float3 _2001 = _1988.xyz;\n        float _2006 = dot(_2001, world_pos) + _1988.w;\n        float3 _2008 = _1993.xyz;\n        float _2013 = dot(_2008, world_pos) + _1993.w;\n        float3 _2015 = _1998.xyz;\n        float _2020 = dot(_2015, world_pos) + _1998.w;\n        bool _2025 = abs(_2006) > 0.5f;\n        bool _2033;\n        if (!_2025)\n        {\n            _2033 = abs(_2013) > 0.5f;\n        }\n        else\n        {\n            _2033 = _2025;\n        }\n        bool _2041;\n        if (!_2033)\n        {\n            _2041 = abs(_2020) > 0.5f;\n        }\n        else\n        {\n            _2041 = _2033;\n        }\n        if (_2041)\n        {\n            continue;\n        }\n        float _2056 = clamp(dot(geo_normal, normalize(_2015)) * _1973.z, 0.0f, 1.0f);\n        if (_2056 <= 0.0f)\n        {\n            continue;\n        }\n        float _2076 = (clamp((0.5f - abs(_2020)) * 10.0f, 0.0f, 1.0f) * _2056) * _1973.x;\n        float2 _2084 = float2(_2006 + 0.5f, 0.5f - _2013);\n        float2 _2094 = float2(dot(_2001, _1890), dot(_2008, _1890));\n        float2 _2104 = float2(dot(_2001, _1893), dot(_2008, _1893));\n        int param_8 = _1968 + 5;\n        float4 _2109 = fa_light_texel(param_8);\n        int param_9 = _1968 + 3;\n        float4 _2114 = fa_light_texel(param_9);\n        int param_10 = _1968 + 4;\n        float4 _2119 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2109.xyz;\n        bool _2129 = _2114.z > _2114.x;\n        if (_2129)\n        {\n            float4 param_11 = _2114;\n            float2 param_12 = _2084;\n            float2 param_13 = _1918;\n            float2 param_14 = _2094;\n            float2 param_15 = _2104;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1928 > 0.5f) && (_1928 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2155 = fa_dc_to_linear(param_16);\n                float4 _10202 = tx;\n                _10202.x = _2155.x;\n                _10202.y = _2155.y;\n                _10202.z = _2155.z;\n                tx = _10202;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2076 * tex_a) * _2109.w, 0.0f, 1.0f).xxx);\n        if (_2119.z > _2119.x)\n        {\n            float4 param_17 = _2119;\n            float2 param_18 = _2084;\n            float2 param_19 = _1918;\n            float2 param_20 = _2094;\n            float2 param_21 = _2104;\n            float4 _2199 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1928 > 1.5f)\n            {\n                float3 param_22 = _2199.xyz;\n                float3 _2209 = fa_dc_to_srgb(param_22);\n                _2203 = _2209;\n            }\n            else\n            {\n                _2203 = _2199.xyz;\n            }\n            float3 _2218 = (_2203 * 2.0f) - 1.0f.xxx;\n            float2 _2223 = _2218.xy * _1973.y;\n            float3 _2245 = (normalize(_2001) * _2223.x) + (normalize(_2008) * _2223.y);\n            float3 _2248 = normalize(normal);\n            normal = normalize(lerp(_2248, normalize((_2248 * max(_2218.z, 0.0500000007450580596923828125f)) + (_2245 - (_2248 * dot(_2248, _2245)))), clamp(_2076 * (_2129 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _6916 = ix < org.x;\n    bool _6925;\n    if (!_6916)\n    {\n        _6925 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6925 = _6916;\n    }\n    bool _6933;\n    if (!_6925)\n    {\n        _6933 = iz < org.y;\n    }\n    else\n    {\n        _6933 = _6925;\n    }\n    bool _6942;\n    if (!_6933)\n    {\n        _6942 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6942 = _6933;\n    }\n    if (_6942)\n    {\n        return 0.0f;\n    }\n    int _6952 = ((ix & 31) * 32) + (iz & 31);\n    int _6957 = base + (_6952 >> 2);\n    float4 _6968 = fa_light_tex.Load(int3(int2(_6957 & 1023, _6957 >> 10), 0));\n    int _6971 = _6952 & 3;\n    float _6975;\n    if (_6971 == 0)\n    {\n        _6975 = _6968.x;\n    }\n    else\n    {\n        float _6983;\n        if (_6971 == 1)\n        {\n            _6983 = _6968.y;\n        }\n        else\n        {\n            float _6991;\n            if (_6971 == 2)\n            {\n                _6991 = _6968.z;\n            }\n            else\n            {\n                _6991 = _6968.w;\n            }\n            _6983 = _6991;\n        }\n        _6975 = _6983;\n    }\n    return float(y < (_6975 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_652_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7021 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7026 = _7021.xz - 0.5f.xx;\n    float2 _7029 = floor(_7026);\n    float2 _7033 = _7026 - _7029;\n    int _7037 = int(_7029.x);\n    int _7041 = int(_7029.y);\n    int _7045 = int(_652_fa_weather3.x);\n    int2 _7053 = int2(int(_652_fa_weather3.y), int(_652_fa_weather3.z));\n    int param = _7037;\n    int param_1 = _7041;\n    float _7061 = _7021.y;\n    float param_2 = _7061;\n    int param_3 = _7045;\n    int2 param_4 = _7053;\n    int _7069 = _7037 + 1;\n    int param_5 = _7069;\n    int param_6 = _7041;\n    float param_7 = _7061;\n    int param_8 = _7045;\n    int2 param_9 = _7053;\n    int _7083 = _7041 + 1;\n    int param_10 = _7037;\n    int param_11 = _7083;\n    float param_12 = _7061;\n    int param_13 = _7045;\n    int2 param_14 = _7053;\n    int param_15 = _7069;\n    int param_16 = _7083;\n    float param_17 = _7061;\n    int param_18 = _7045;\n    int2 param_19 = _7053;\n    float _7113 = _7033.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7113), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7113), _7033.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _652_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6703 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6713 = _6703 + dot(_6703, _6703.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6713.x + _6713.y) * _6713.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6727 = floor(p);\n    float2 _6730 = frac(p);\n    float2 _6738 = (_6730 * _6730) * (3.0f.xx - (_6730 * 2.0f));\n    float2 _6743 = mod(_6727, period.xx);\n    float2 _6750 = mod(_6727 + 1.0f.xx, period.xx);\n    float2 param = _6743;\n    float2 param_1 = float2(_6750.x, _6743.y);\n    float _6762 = _6738.x;\n    float2 param_2 = float2(_6743.x, _6750.y);\n    float2 param_3 = _6750;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6762), lerp(fa_hash21(param_2), fa_hash21(param_3), _6762), _6738.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6805 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6805 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6813 = xz * 3.0f;\n    float2 _6819 = mod(floor(_6813), 3840.0f.xx);\n    float2 param = _6819 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6837 = frac(_6813) - 0.5f.xx;\n    float2 param_1 = _6819 + 3.0f.xx;\n    float2 param_2 = _6819 + 29.0f.xx;\n    float2 _6855 = _6837 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6819 + 17.0f.xx;\n    float _6867 = frac((_652_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _6870 = length(_6855);\n    float _6875 = _6870 - (_6867 * 0.3499999940395355224609375f);\n    return (_6855 / max(_6870, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_6875 * 70.0f) * (((1.0f - _6867) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_6875)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6837.x), abs(_6837.y))))) * _6805);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _7129 = clamp(_652_fa_weather.x, 0.0f, 1.0f);\n    float wet = _7129;\n    float _7133 = clamp(_652_fa_weather.y, 0.0f, 1.0f);\n    float snow = _7133;\n    float _7137 = clamp(_652_fa_weather.w, 0.0f, 1.0f);\n    float pud = _7137;\n    if (((_7129 <= 0.0f) && (_7133 <= 0.0f)) && (_7137 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7155 = 1.0f - fa_shelter(param);\n    float _7157 = wet;\n    float _7158 = _7157 * _7155;\n    wet = _7158;\n    float _7160 = snow;\n    float _7161 = _7160 * _7155;\n    snow = _7161;\n    float _7163 = pud;\n    float _7164 = _7163 * _7155;\n    pud = _7164;\n    if (((_7158 <= 0.0f) && (_7161 <= 0.0f)) && (_7164 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7179 = s.normal;\n    float _7183 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7179).y);\n    float _7186 = s.metallic;\n    float _7188 = 1.0f - clamp(_7186, 0.0f, 1.0f);\n    float _7192 = 1.0f - _7183;\n    float _7193 = wet * _7192;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7193) * _7188));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7193);\n    float _7216 = (0.300000011920928955078125f * _7193) * _7188;\n    if (_7216 > s.clearcoat)\n    {\n        s.clearcoat = _7216;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7229;\n    if (pud > 0.0f)\n    {\n        _7229 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7229 = 0.0f;\n    }\n    if (_7229 > 0.0f)\n    {\n        float2 _7247 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7247 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7247 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7281 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7229) * _7192;\n        if (_7281 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7281.xxx);\n            float _7296 = clamp(_652_fa_weather2.x, 0.0f, 1.0f);\n            if (_7296 > 0.0f)\n            {\n                float2 param_5 = _7247;\n                float param_6 = _7296;\n                float param_7 = fa_footprint;\n                float2 _7308 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7308.x, 0.0f, _7308.y) * _7281);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7281));\n            s.metallic *= (1.0f - _7281);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7281);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7281);\n            s.clearcoat = max(s.clearcoat, _7281);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_652_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7183 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7192;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7183);\n    s.clearcoat *= _7192;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _8016 = float(3 << rootLevel);\n    float span = _8016;\n    float3 _8022 = floor(rel / _8016.xxx);\n    bool _8025 = any(bool3(_8022.x < 0.0f.xxx.x, _8022.y < 0.0f.xxx.y, _8022.z < 0.0f.xxx.z));\n    bool _8033;\n    if (!_8025)\n    {\n        _8033 = any(bool3(_8022.x >= dims.x, _8022.y >= dims.y, _8022.z >= dims.z));\n    }\n    else\n    {\n        _8033 = _8025;\n    }\n    if (_8033)\n    {\n        return 0;\n    }\n    int _8053 = int((_8022.x + (dims.x * (_8022.y + (dims.y * _8022.z)))) + 0.5f);\n    int param = base + (_8053 / 4);\n    int code = int(fa_light_texel(param)[_8053 & 3]);\n    float3 org = _8022 * span;\n    int _8071 = rootLevel + 2;\n    for (int k = 0; (k < _8071) && (code > 0); k++)\n    {\n        float _8084 = span;\n        float _8085 = _8084 * 0.5f;\n        span = _8085;\n        float3 _8087 = org;\n        float3 _8092 = step(_8087 + _8085.xxx, rel);\n        org = _8087 + (_8092 * _8085);\n        int _8110 = int(((_8092.x + (2.0f * _8092.y)) + (4.0f * _8092.z)) + 0.5f);\n        int param_1 = (base + code) + (_8110 / 4);\n        code = int(fa_light_texel(param_1)[_8110 & 3]);\n    }\n    int _8127;\n    if (code < 0)\n    {\n        _8127 = -code;\n    }\n    else\n    {\n        _8127 = 0;\n    }\n    return _8127;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5460_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5460_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5421 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5424 = _5421.x;\n    float _5426 = _5421.z;\n    float2 e = float2(_5424, _5426);\n    if (_5421.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5426)) * ((_5424 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5424)) * ((_5426 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _8142 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8150 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8158 = fa_light_texel(param_2);\n    float _8162 = max(_8142.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8170 = (fa_world_pos - _8142.xyz) / _8162.xxx;\n    int _8177 = region + int(_8158.x + 0.5f);\n    int param_3 = _8177;\n    float3 param_4 = _8170;\n    float3 param_5 = _8150.xyz;\n    int param_6 = int(_8150.w + 0.5f);\n    int _8191 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8191 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _8205 = _8170 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _8209 = _8177 + _8191;\n    int param_7 = _8209;\n    float4 _8211 = fa_light_texel(param_7);\n    bool _8215 = _8211.x < 0.0f;\n    int _8218;\n    if (_8215)\n    {\n        _8218 = min(int(_8211.y + 0.5f), 8);\n    }\n    else\n    {\n        _8218 = 1;\n    }\n    float _8232 = 0.3257350027561187744140625f * n.y;\n    float _8236 = 0.3257350027561187744140625f * n.z;\n    float _8240 = 0.3257350027561187744140625f * n.x;\n    float _8247 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8254 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8263 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8270 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8283 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _8293 = 8 + int(_8158.w);\n    int _8305;\n    float _8439;\n    float _8452;\n    float _8466;\n    for (int i = 0; i < _8218; i++)\n    {\n        if (_8215)\n        {\n            int param_8 = (_8209 + 1) + (i / 4);\n            _8305 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8305 = _8191;\n        }\n        int _8327 = _8177 + _8305;\n        int param_9 = _8327;\n        float4 _8329 = fa_light_texel(param_9);\n        int _8334 = int(_8329.x + 0.5f);\n        float _8338 = float(1 << _8334);\n        float3 spot = _8170;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_8215)\n        {\n            float3 _8347 = spot;\n            float3 _8349 = _8329.yzw;\n            float3 _8356 = clamp(_8347, _8349, _8349 + (3.0f * _8338).xxx);\n            float _8363 = 1.0f - (length(_8347 - _8356) / _8338);\n            within = _8363;\n            spot = _8356;\n            if (!(_8363 > 0.0f))\n            {\n                continue;\n            }\n            float _8373 = 1.0f - within;\n            pull = within / max(_8373 * _8373, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _8162 * _8338;\n            info.x = float(_8334);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _8396 = _8329.yzw;\n        float3 _8400 = (spot - _8396) / _8338.xxx;\n        float3 _8403 = floor(_8400);\n        float3 _8404 = clamp(_8403, 0.0f.xxx, 2.0f.xxx);\n        float3 _8409 = clamp(_8400 - _8404, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        for (int k = 0; k < _8293; k++)\n        {\n            float _8425 = float(k & 1);\n            float _8429 = float((k >> 1) & 1);\n            float _8433 = float((k >> 2) & 1);\n            if (_8425 > 0.5f)\n            {\n                _8439 = _8409.x;\n            }\n            else\n            {\n                _8439 = 1.0f - _8409.x;\n            }\n            if (_8429 > 0.5f)\n            {\n                _8452 = _8409.y;\n            }\n            else\n            {\n                _8452 = 1.0f - _8409.y;\n            }\n            if (_8433 > 0.5f)\n            {\n                _8466 = _8409.z;\n            }\n            else\n            {\n                _8466 = 1.0f - _8409.z;\n            }\n            float w = (_8439 * _8452) * _8466;\n            float3 _8480 = _8404 + float3(_8425, _8429, _8433);\n            int _8493 = int(((_8480.x + (4.0f * _8480.y)) + (16.0f * _8480.z)) + 0.5f);\n            int param_10 = (_8327 + 1) + (_8493 / 4);\n            int _8507 = int(fa_light_texel(param_10)[_8493 & 3]);\n            if (_8507 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_8507 < 0))\n            {\n                continue;\n            }\n            float2 _8534 = float2(float(_8507 % 102) * 10.0f, 1024.0f + (float(_8507 / 102) * 11.0f));\n            float2 param_11 = _8534 + float2(9.5f, 10.5f);\n            float3 _8553 = ((_8205 - (_8396 + (_8480 * _8338))) * _8162) - fa_gi_fetch(param_11).xyz;\n            float _8556 = length(_8553);\n            if (_8556 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _8565 = _8553 / _8556.xxx;\n                float _8572 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_8565, n)) * 0.5f);\n                w *= (_8572 * _8572);\n                float3 param_12 = _8565;\n                float2 param_13 = (_8534 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                float4 _8589 = fa_gi_fetch(param_13);\n                float _8596 = min(_8556 / _8158.y, 1.0f);\n                float _8599 = _8589.x;\n                if (_8596 > _8599)\n                {\n                    float _8612 = max(_8589.y - (_8599 * _8599), 0.0f);\n                    float _8617 = _8596 - _8599;\n                    float _8626 = _8612 / max(_8612 + (_8617 * _8617), 9.9999999600419720025001879548654e-13f);\n                    w *= ((_8626 * _8626) * _8626);\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _8534 + float2(0.5f, 10.5f);\n            float2 param_15 = _8534 + float2(1.5f, 10.5f);\n            float2 param_16 = _8534 + float2(2.5f, 10.5f);\n            float2 param_17 = _8534 + float2(3.5f, 10.5f);\n            float2 param_18 = _8534 + float2(4.5f, 10.5f);\n            float2 param_19 = _8534 + float2(5.5f, 10.5f);\n            float2 param_20 = _8534 + float2(6.5f, 10.5f);\n            float2 param_21 = _8534 + float2(7.5f, 10.5f);\n            float2 param_22 = _8534 + float2(8.5f, 10.5f);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_15).xyz * _8232)) + (fa_gi_fetch(param_16).xyz * _8236)) + (fa_gi_fetch(param_17).xyz * _8240)) + (fa_gi_fetch(param_18).xyz * _8247)) + (fa_gi_fetch(param_19).xyz * _8254)) + (fa_gi_fetch(param_20).xyz * _8263)) + (fa_gi_fetch(param_21).xyz * _8270)) + (fa_gi_fetch(param_22).xyz * _8283)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _8734 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_8734 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_8734 / total));\n        weights += _8734;\n        if ((!_8215) || (_8734 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8403, 1.0f.xxx), 2.0f);\n        }\n        if (_8215 && (_8734 > strongest))\n        {\n            strongest = _8734;\n            spacing = _8162 * _8338;\n            info.x = float(_8334);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _8158.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _8812 = int(_652_fa_gi_px.y + 0.5f);\n    int _8817 = int(_652_fa_gi_px.z + 0.5f);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    float spacings[8];\n    float4 found[8];\n    for (int i = 0; (i < _8817) && (i < 8); i++)\n    {\n        int param = _8812;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _8844 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_8844.w > 0.0f))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _8884 = j - 1;\n            found[j] = found[_8884];\n            spacings[j] = spacings[_8884];\n            at = _8884;\n        }\n        found[at] = _8844;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    for (int k = 0; k < used; k++)\n    {\n        float _8929 = left * found[k].w;\n        bool _8932 = !(left > 0.001000000047497451305389404296875f);\n        bool _8939;\n        if (!_8932)\n        {\n            _8939 = !(_8929 > 0.0f);\n        }\n        else\n        {\n            _8939 = _8932;\n        }\n        if (_8939)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _8929);\n        left -= _8929;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0f - left;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_652_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5401 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5401;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_652_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5517 = (1.0f - _652_fa_rpa_tile.w) - _652_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5522 = _652_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5517 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5522)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _652_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5517;\n            }\n        }\n        else\n        {\n            amb = _652_fa_ambient.xyz * _5517;\n        }\n    }\n    bool _5573 = _652_fa_rpa_tile.w > 0.0f;\n    if (_5573)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _652_fa_rpa_tile.xy;\n            float param_4 = _652_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _652_fa_rpa_tile.w);\n        }\n    }\n    bool _5604 = _652_fa_rpb_tile.w > 0.0f;\n    if (_5604)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _652_fa_rpb_tile.xy;\n            float param_7 = _652_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _652_fa_rpb_tile.w);\n        }\n    }\n    if ((_5522 || _5573) || _5604)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _7397 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _7402 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _7407 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _7412 = fa_light_texel(param_3);\n    bool _7415 = _7412.z < 0.5f;\n    bool _7423;\n    if (!_7415)\n    {\n        _7423 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _7423 = _7415;\n    }\n    if (_7423)\n    {\n        return 0.0f.xxx;\n    }\n    float _7430 = max(_7397.w, 9.9999997473787516355514526367188e-05f);\n    float3 _7433 = _7402.xyz;\n    float3 _7437 = _7397.xyz;\n    float3 _7441 = (fa_world_pos - _7437) / _7430.xxx;\n    float3 _7450 = min(_7441 + 0.5f.xxx, (_7433 - 0.5f.xxx) - _7441);\n    float _7459 = min(_7450.x, min(_7450.y, _7450.z));\n    if (!(_7459 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7474 = _7433 - 1.0f.xxx;\n    float3 _7475 = clamp(_7441, 0.0f.xxx, _7474);\n    float3 _7483 = min(floor(_7475), max(_7433 - 2.0f.xxx, 0.0f.xxx));\n    float3 _7487 = _7475 - _7483;\n    float3 _7499 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _7430));\n    int _7504 = int(_7407.y + 0.5f);\n    float _7509 = 0.3257350027561187744140625f * n.y;\n    float _7513 = 0.3257350027561187744140625f * n.z;\n    float _7517 = 0.3257350027561187744140625f * n.x;\n    float _7524 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _7531 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _7540 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _7547 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _7560 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _7567 = 8 + int(_7412.w);\n    float _7594;\n    float _7607;\n    float _7621;\n    for (int k = 0; k < _7567; k++)\n    {\n        float _7580 = float(k & 1);\n        float _7584 = float((k >> 1) & 1);\n        float _7588 = float((k >> 2) & 1);\n        if (_7580 > 0.5f)\n        {\n            _7594 = _7487.x;\n        }\n        else\n        {\n            _7594 = 1.0f - _7487.x;\n        }\n        if (_7584 > 0.5f)\n        {\n            _7607 = _7487.y;\n        }\n        else\n        {\n            _7607 = 1.0f - _7487.y;\n        }\n        if (_7588 > 0.5f)\n        {\n            _7621 = _7487.z;\n        }\n        else\n        {\n            _7621 = 1.0f - _7487.z;\n        }\n        float _7631 = (_7594 * _7607) * _7621;\n        if (!(_7631 > 0.0f))\n        {\n            continue;\n        }\n        float3 _7644 = min(_7483 + float3(_7580, _7584, _7588), _7474);\n        int _7664 = int(((_7407.x + _7644.x) + (_7402.x * (_7644.y + (_7402.y * _7644.z)))) + 0.5f);\n        float2 _7678 = float2(float(_7664 % _7504) * 10.0f, 1024.0f + (float(_7664 / _7504) * 11.0f));\n        float2 param_4 = _7678 + float2(9.5f, 10.5f);\n        float4 _7686 = fa_gi_fetch(param_4);\n        bool _7689 = _7686.y < 0.5f;\n        bool _7698;\n        if (!_7689)\n        {\n            _7698 = _7686.x > _7412.y;\n        }\n        else\n        {\n            _7698 = _7689;\n        }\n        if (_7698)\n        {\n            continue;\n        }\n        float3 _7710 = _7499 - (_7437 + (_7644 * _7430));\n        float _7713 = length(_7710);\n        float3 _7719 = _7710 / max(_7713, 9.9999997473787516355514526367188e-05f).xxx;\n        float _7729 = max(9.9999997473787516355514526367188e-05f, (dot(-_7719, n) + 1.0f) * 0.5f);\n        float w = _7631 * (_7729 * _7729);\n        float3 param_5 = _7719;\n        float2 param_6 = (_7678 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _7749 = fa_gi_fetch(param_6);\n        float _7756 = _7713 / max(_7407.z, 9.9999997473787516355514526367188e-05f);\n        float _7759 = _7749.x;\n        if (_7756 > _7759)\n        {\n            float _7772 = max(_7749.y - (_7759 * _7759), 0.0f);\n            float _7777 = _7756 - _7759;\n            float _7786 = _7772 / max(_7772 + (_7777 * _7777), 9.9999999600419720025001879548654e-13f);\n            w *= ((_7786 * _7786) * _7786);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _7678 + float2(0.5f, 10.5f);\n        float2 param_8 = _7678 + float2(1.5f, 10.5f);\n        float2 param_9 = _7678 + float2(2.5f, 10.5f);\n        float2 param_10 = _7678 + float2(3.5f, 10.5f);\n        float2 param_11 = _7678 + float2(4.5f, 10.5f);\n        float2 param_12 = _7678 + float2(5.5f, 10.5f);\n        float2 param_13 = _7678 + float2(6.5f, 10.5f);\n        float2 param_14 = _7678 + float2(7.5f, 10.5f);\n        float2 param_15 = _7678 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _7509)) + (fa_gi_fetch(param_9).xyz * _7513)) + (fa_gi_fetch(param_10).xyz * _7517)) + (fa_gi_fetch(param_11).xyz * _7524)) + (fa_gi_fetch(param_12).xyz * _7531)) + (fa_gi_fetch(param_13).xyz * _7540)) + (fa_gi_fetch(param_14).xyz * _7547)) + (fa_gi_fetch(param_15).xyz * _7560)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_7459 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _7913;\n    if (_652_fa_gi.z > 0.5f)\n    {\n        _7913 = _7412.x;\n    }\n    else\n    {\n        _7913 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_7407.w * _7913);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _7933 = _652_fa_stereo_px.x > 0.0f;\n    bool _7941;\n    if (_7933)\n    {\n        _7941 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _7941 = _7933;\n    }\n    float4 _7942;\n    if (_7941)\n    {\n        _7942 = _652_fa_camera_pos_r;\n    }\n    else\n    {\n        _7942 = _652_fa_camera_pos;\n    }\n    float3 _7954 = normalize(_7942.xyz - fa_world_pos);\n    int _7959 = int(_652_fa_gi.x + 0.5f);\n    int _7964 = int(_652_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _7964) && (k < 8); k++)\n    {\n        int param = _7959 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7954;\n        float3 _7989 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _7994 = param_3 * left;\n        acc += (_7989 * _7994);\n        left -= _7994;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _9030 = 1.0f - fa_pv_cover;\n    float left = _9030;\n    if ((_652_fa_gi.y > 0.5f) && (_9030 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _9045 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9045;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_652_fa_gi_px.x > 0.5f)\n    {\n        float4 _9086 = float4(fa_world_pos, 1.0f);\n        float2 _9105 = float2(dot(_652_fa_ct_vpx, _9086), dot(_652_fa_ct_vpy, _9086)) / max(dot(_652_fa_ct_vpw, _9086), 9.9999997473787516355514526367188e-05f).xx;\n        float _9114;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _9114 = (_9105.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9114 = 0.5f - (_9105.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_9105.x * 0.5f) + 0.5f, _9114) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_652_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _652_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat3 ambient(SurfaceInput i, Surface s, float3 ambientColor)\n{\n    return float3(0.0f, ambientColor.y, 0.0f);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_652_fa_cl_info.x) + int(_652_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_652_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5931;\n    if (fa_lm.z > 0.5f)\n    {\n        _5931 = 0.0f;\n    }\n    else\n    {\n        _5931 = (1.0f - clamp(_652_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _5944 = _5931 < 1.0f;\n    bool _5950;\n    if (_5944)\n    {\n        int param = li;\n        _5950 = fa_light_baked(param);\n    }\n    else\n    {\n        _5950 = _5944;\n    }\n    return _5950 ? _5931 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _830 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _843 = (c - (ru * hx)) - p;\n        float3 _849 = ru * (2.0f * hx);\n        float _855 = max(dot(_849, _849), 9.9999999392252902907785028219223e-09f);\n        float _859 = dot(_843, _849);\n        float t = clamp((-_859) / _855, 0.0f, 1.0f);\n        if (_830)\n        {\n            float _874 = dot(r, _849);\n            float _880 = _855 - (_874 * _874);\n            if (abs(_880) > (9.9999997473787516355514526367188e-06f * _855))\n            {\n                t = clamp(((dot(r, _843) * _874) - _859) / _880, 0.0f, 1.0f);\n            }\n        }\n        return (p + _843) + (_849 * t);\n    }\n    float3 q = p;\n    float _912 = dot(r, axis);\n    bool _920;\n    if (_830)\n    {\n        _920 = abs(_912) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _920 = _830;\n    }\n    if (_920)\n    {\n        float _930 = dot(c - p, axis) / _912;\n        if (_930 > 0.0f)\n        {\n            q = p + (r * _930);\n        }\n    }\n    float3 _943 = q - c;\n    float2 xy = float2(dot(_943, ru), dot(_943, uu));\n    if (shape > 0.5f)\n    {\n        float _958 = length(xy);\n        if (_958 > hx)\n        {\n            xy *= (hx / _958);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _711_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _711_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _750 = dot(d, right);\n    float _754 = dot(d, up);\n    float _765;\n    if (((_750 * _750) + (_754 * _754)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _765 = atan2(_754, _750) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _765 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_765 - floor(_765)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _526 = abs(d);\n    float _528 = _526.x;\n    float _530 = _526.y;\n    bool _531 = _528 >= _530;\n    bool _539;\n    if (_531)\n    {\n        _539 = _528 >= _526.z;\n    }\n    else\n    {\n        _539 = _531;\n    }\n    int _540;\n    if (_539)\n    {\n        _540 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _554;\n        if (_530 >= _526.z)\n        {\n            _554 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _554 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _540 = _554;\n    }\n    return _540;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _996 = fa_light_base(param);\n    bool _1000 = _652_fa_ambient.w > 4.5f;\n    int param_1 = _996;\n    float4 _1004 = fa_light_texel(param_1);\n    int param_2 = _996 + 1;\n    float4 _1009 = fa_light_texel(param_2);\n    float _1012 = _1009.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1023 = _1000 && (_1012 > 2.5f);\n    fa_light_is_area = _1023;\n    bool _1025 = _1012 < 0.5f;\n    float3 l;\n    if (_1025)\n    {\n        l = normalize(_1004.xyz);\n        if (_1000)\n        {\n            int param_3 = _996 + 6;\n            float4 _1039 = fa_light_texel(param_3);\n            if (_1039.z > 0.5f)\n            {\n                int param_4 = _996 + 4;\n                float4 _1049 = fa_light_texel(param_4);\n                int param_5 = _996 + 5;\n                float4 _1054 = fa_light_texel(param_5);\n                float2 param_6 = _1039.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1049.xyz) * _1049.w, (-dot(world_pos, _1054.xyz)) * _1054.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1084 = _1004.xyz;\n        float3 _1086 = _1084 - world_pos;\n        float3 to_light = _1086;\n        float _1089 = length(_1086);\n        float reach = _1089;\n        bool front = true;\n        if (_1023)\n        {\n            int param_8 = _996 + 7;\n            reach = max(_1089 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _996 + 4;\n            float4 _1113 = fa_light_texel(param_9);\n            int param_10 = _996 + 5;\n            float4 _1118 = fa_light_texel(param_10);\n            int param_11 = _996 + 6;\n            float4 _1123 = fa_light_texel(param_11);\n            float _1124 = _1123.w;\n            int param_12 = _996 + 2;\n            float3 _1131 = normalize(fa_light_texel(param_12).xyz);\n            bool _1133 = _1124 > 1.5f;\n            bool _1141;\n            if (!_1133)\n            {\n                _1141 = dot(_1131, to_light) < 0.0f;\n            }\n            else\n            {\n                _1141 = _1133;\n            }\n            front = _1141;\n            float3 r = 0.0f.xxx;\n            bool _1147 = _652_fa_stereo_px.x > 0.0f;\n            bool _1158;\n            if (_1147)\n            {\n                _1158 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n            }\n            else\n            {\n                _1158 = _1147;\n            }\n            float4 _1159;\n            if (_1158)\n            {\n                _1159 = _652_fa_camera_pos_r;\n            }\n            else\n            {\n                _1159 = _652_fa_camera_pos;\n            }\n            float3 _1172 = _1159.xyz - world_pos;\n            bool _1176 = dot(n, n) > 0.5f;\n            bool _1184;\n            if (_1176)\n            {\n                _1184 = dot(_1172, _1172) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1184 = _1176;\n            }\n            if (_1184)\n            {\n                r = reflect(-normalize(_1172), normalize(n));\n            }\n            float3 param_13 = _1084;\n            float3 param_14 = _1131;\n            float3 param_15 = _1113.xyz;\n            float3 param_16 = _1118.xyz;\n            float param_17 = _1113.w;\n            float param_18 = _1118.w;\n            float param_19 = _1124;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1220 = length(to_light);\n        dist = _1220;\n        l = to_light / max(_1220, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1234 = reach / max(_1004.w, 0.001000000047497451305389404296875f);\n        float _1240 = clamp(1.0f - (_1234 * _1234), 0.0f, 1.0f);\n        float _1242;\n        if (front)\n        {\n            _1242 = _1240 * _1240;\n        }\n        else\n        {\n            _1242 = 0.0f;\n        }\n        atten = _1242;\n        bool _1253 = _1012 < 2.5f;\n        if ((_1012 > 1.5f) && _1253)\n        {\n            int param_22 = _996 + 2;\n            float4 _1261 = fa_light_texel(param_22);\n            float _1271 = _1261.w;\n            int param_23 = _996 + 3;\n            float4 _1276 = fa_light_texel(param_23);\n            float _1277 = _1276.x;\n            float cos_inner = _1277;\n            if (_1277 > 1.5f)\n            {\n                cos_inner = lerp(_1271, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1271, cos_inner, dot(-l, normalize(_1261.xyz)));\n        }\n        if (_1000 && (_1012 < 1.5f))\n        {\n            int param_24 = _996 + 6;\n            float4 _1301 = fa_light_texel(param_24);\n            if (_1301.z > 0.5f)\n            {\n                float3 _1309 = -to_light;\n                int param_25 = _996 + 4;\n                int param_26 = _996 + 5;\n                float3 _1323 = fa_light_texel(param_25).xyz;\n                float3 _1327 = fa_light_texel(param_26).xyz;\n                float3 _1336 = float3(dot(_1309, _1323), dot(_1309, _1327), dot(_1309, cross(_1323, _1327)));\n                float3 param_27 = _1336;\n                int _1340 = fa_cube_face(param_27);\n                int param_28 = _1340;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1367 = float2(dot(_1336, cross(param_29, param_30)), dot(_1336, param_30)) / max(dot(_1336, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1371 = _1340 / 3;\n                float2 param_31 = _1301.xy + (float2(float(_1340 - (_1371 * 3)), float(_1371)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1367.x), 0.5f - (0.5f * _1367.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _996 + 7;\n            float4 _1401 = fa_light_texel(param_33);\n            if (_1401.z > 0.5f)\n            {\n                int param_34 = _996 + 2;\n                int param_35 = _996 + 4;\n                int param_36 = _996 + 5;\n                float2 param_37 = _1401.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1000 && _1253)\n            {\n                int param_42 = _996 + 6;\n                float4 _1448 = fa_light_texel(param_42);\n                int param_43 = _996 + 7;\n                float4 _1453 = fa_light_texel(param_43);\n                bool _1456 = _1448.z > 0.5f;\n                bool _1463;\n                if (!_1456)\n                {\n                    _1463 = _1453.z > 0.5f;\n                }\n                else\n                {\n                    _1463 = _1456;\n                }\n                if (_1463)\n                {\n                    int param_44 = _996 + 2;\n                    float4 _1470 = fa_light_texel(param_44);\n                    float3 _1474 = normalize(_1470.xyz);\n                    int param_45 = _996 + 4;\n                    float4 _1479 = fa_light_texel(param_45);\n                    int param_46 = _996 + 5;\n                    float4 _1484 = fa_light_texel(param_46);\n                    if (_1456)\n                    {\n                        float3 _1492 = -to_light;\n                        float _1499 = _1470.w;\n                        float _1515 = 0.5f / max(dot(_1492, _1474) * (sqrt(max(1.0f - (_1499 * _1499), 0.0f)) / max(_1499, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1448.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1492, _1479.xyz) * _1515), 0.5f - (dot(_1492, _1484.xyz) * _1515));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1453.z > 0.5f)\n                    {\n                        float2 param_49 = _1453.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1474;\n                        float3 param_52 = _1479.xyz;\n                        float3 param_53 = _1484.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10055 = _1009.xyz * atten;\n    if (_1000)\n    {\n        _10055 *= fa_light_tint;\n    }\n    int _1583;\n    if (_1025)\n    {\n        _1583 = 0;\n    }\n    else\n    {\n        _1583 = ((_1012 > 1.5f) && (_1012 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10066 = { l, _10055, atten, 1.0f, dist, _1583 };\n    return _10066;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4944 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4947 = _4944.w > 0.5f;\n    bool _4957;\n    if (_4947)\n    {\n        _4957 = abs(d - _4944.x) <= tol;\n    }\n    else\n    {\n        _4957 = _4947;\n    }\n    if (_4957)\n    {\n        best = min(best, mod(floor(_4944.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3174 = int(face.y + 0.5f);\n    int _3185 = 32 >> _3174;\n    int _3188 = 32 >> ((want < _3174) ? _3174 : want);\n    int n = _3188;\n    float2 _3200 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3212 = int2(clamp(floor(_3200 * float(_3188)), 0.0f.xx, float(_3188 - 1).xx));\n    int2 page = _3212;\n    int _3230 = (((((_3185 * _3185) - (_3188 * _3188)) * 4) / 3) + (_3212.y * _3188)) + _3212.x;\n    int param = int(face.x + 0.5f) + (_3230 >> 2);\n    float4 _3240 = fa_light_texel(param);\n    int _3243 = _3230 & 3;\n    float _3247;\n    if (_3243 == 0)\n    {\n        _3247 = _3240.x;\n    }\n    else\n    {\n        float _3255;\n        if (_3243 == 1)\n        {\n            _3255 = _3240.y;\n        }\n        else\n        {\n            float _3263;\n            if (_3243 == 2)\n            {\n                _3263 = _3240.z;\n            }\n            else\n            {\n                _3263 = _3240.w;\n            }\n            _3255 = _3263;\n        }\n        _3247 = _3255;\n    }\n    if (_3247 < 0.5f)\n    {\n        return -1;\n    }\n    int _3282 = int(_3247 + 0.5f);\n    int _3286 = (_3282 >> 14) & 15;\n    int _3288 = 32 >> _3286;\n    n = _3288;\n    float _3291 = float(_3288);\n    page = int2(clamp(floor(_3200 * _3291), 0.0f.xx, float(_3288 - 1).xx));\n    int _3303 = (_3282 & 16383) - 1;\n    int _3308 = int(_2339_fa_vsm_az.w + 0.5f);\n    float _3319 = ((2.0f * face.z) * q.z) / (_3291 * 128.0f);\n    float _3324;\n    if (biases.y > 0.0f)\n    {\n        _3324 = biases.y;\n    }\n    else\n    {\n        _3324 = 1.5f * _3319;\n    }\n    float3 _3338 = q + (dq * _3324);\n    float _3346 = _3338.z;\n    int _3366 = _3303 / _3308;\n    float2 _3376 = float2(float(_3303 - (_3366 * _3308)), float(_3366)) * 136.0f;\n    uv = ((_3376 + 4.0f.xx) + clamp(((((_3338.xy / ((2.0f * face.z) * max(_3346, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2339_fa_vsm_atlas.xy;\n    rect = float4((_3376 + 0.5f.xx) / _2339_fa_vsm_atlas.xy, (_3376 + 135.5f.xx) / _2339_fa_vsm_atlas.xy);\n    float _3406;\n    if (biases.x > 0.0f)\n    {\n        _3406 = biases.x;\n    }\n    else\n    {\n        _3406 = 1.5f * _3319;\n    }\n    z = float4(_3346 - (_3406 * (1.0f + (0.5f * biases.z))), _3319, (_3319 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3282 >> 18);\n    return _3286;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2386 = fa_shadow_depth(param, param_1);\n    float _2390;\n    if (conv.x < 0.5f)\n    {\n        _2390 = _2386;\n    }\n    else\n    {\n        _2390 = (conv.y * conv.z) / (conv.z - (_2386 * (conv.z - conv.y)));\n    }\n    return _2390;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2288;\n    if (gl_FragCoord.x >= _652_fa_stereo_px.x)\n    {\n        _2288 = _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _2288 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2288, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2436 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2442 = float2(cos(_2436), sin(_2436));\n    float2 dir = _2442;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2451;\n        if (k < 0.0f)\n        {\n            _2451 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2451 = k;\n        }\n        float _2474 = clamp((_2451 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2492 = sqrt((float(i) + 0.5f) * 0.0625f) * _2474;\n            float2 param_3 = uv + (dir * (_2339_fa_shadow_bias.zw * _2492));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2506 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2506 < (zr - (_2492 * plane)))\n            {\n                sum += _2506;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2534 = sum / cnt;\n        float _2544;\n        if (k < 0.0f)\n        {\n            _2544 = (-k) / max(_2534, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2544 = k;\n        }\n        fa_shadow_want = ((max(zr - _2534, 0.0f) * unit) * _2544) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2442;\n    }\n    float lit = 0.0f;\n    int _2578 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2578; i_1++)\n    {\n        float _2597 = sqrt((float(i_1) + 0.5f) / float(_2578)) * radius;\n        float2 param_7 = uv + (dir * (_2339_fa_shadow_bias.zw * _2597));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2597 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2578);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3440 = _652_fa_pbr.z < 0.5f;\n    bool _3447;\n    if (!_3440)\n    {\n        _3447 = _2339_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3447 = _3440;\n    }\n    if (_3447)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2339_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3460 = fa_light_texel(param);\n    float _3461 = _3460.x;\n    if (_3461 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3470 = int(_3461 + 0.5f);\n    int param_1 = _3470;\n    float4 _3474 = fa_light_texel(param_1);\n    int param_2 = _3470 + 1;\n    float4 _3479 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3482 = _3474.y;\n    if (_3482 > 0.0f)\n    {\n        float _3499 = 1.0f - smoothstep(0.75f * _3482, _3482, length(world - _2339_fa_shadow_eye.xyz));\n        fade = _3499;\n        if (_3499 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3507 = _3474.x;\n    bool _3508 = _3507 > 2.5f;\n    int face = 0;\n    bool _3512 = _3507 > 3.5f;\n    bool _3524;\n    if (!_3512)\n    {\n        bool _3517 = !_3508;\n        bool _3523;\n        if (_3517)\n        {\n            _3523 = _3507 > 1.5f;\n        }\n        else\n        {\n            _3523 = _3517;\n        }\n        _3524 = _3523;\n    }\n    else\n    {\n        _3524 = _3512;\n    }\n    if (_3524)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3538 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3544 = sqrt(1.0f - (_3538 * _3538));\n    int _3549 = int(_3474.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3508)\n    {\n        int param_4 = _3470 + 2;\n        float4 _3568 = fa_light_texel(param_4);\n        int param_5 = (_3470 + 3) + face;\n        float4 _3575 = fa_light_texel(param_5);\n        if (_3575.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3586 = world - lpos;\n        float3 axis;\n        if (_3512)\n        {\n            int param_6 = face;\n            float3 param_7 = _3586;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3544;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3470 + 4;\n            float3 _3616 = fa_light_texel(param_12).xyz;\n            int param_13 = _3470 + 5;\n            float3 _3622 = fa_light_texel(param_13).xyz;\n            int param_14 = _3470 + 6;\n            float3 _3628 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3586, _3616), dot(_3586, _3622), dot(_3586, _3628));\n            float3 _3648 = float3(dot(n, _3616), dot(n, _3622), dot(n, _3628));\n            axis = _3648;\n            dq = _3648 * _3544;\n        }\n        planes = _3568.xy;\n        bool _3658 = q.z < _3568.x;\n        bool _3667;\n        if (!_3658)\n        {\n            _3667 = q.z > planes.y;\n        }\n        else\n        {\n            _3667 = _3658;\n        }\n        bool _3680;\n        if (!_3667)\n        {\n            _3680 = abs(q.x) > (_3568.w * q.z);\n        }\n        else\n        {\n            _3680 = _3667;\n        }\n        bool _3693;\n        if (!_3680)\n        {\n            _3693 = abs(q.y) > (_3568.w * q.z);\n        }\n        else\n        {\n            _3693 = _3680;\n        }\n        if (_3693)\n        {\n            return 1.0f;\n        }\n        float _3700 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3479.xy, min(sqrt(1.0f - (_3700 * _3700)) / max(abs(dot(n, _3586)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3575.xy, _3568.w, 0.0f);\n        int _3773 = clamp(int(floor(log2(max(max((_2339_fa_vsm_sel.x * dot(world - _2339_fa_shadow_eye.xyz, _2339_fa_shadow_fwd.xyz)) + _2339_fa_vsm_sel.y, 0.0f) / max(_3568.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3479.z)), int(_3575.z + 0.5f), 5);\n        own = _3773;\n        bool _3778 = (_3549 == 2) && (_3773 < 5);\n        wide = _3778;\n        tries = _3778 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3787 = (_3470 + 2) + (face * 6);\n        int param_15 = _3787;\n        int param_16 = _3787 + 1;\n        int param_17 = _3787 + 3;\n        float4 _3801 = fa_light_texel(param_17);\n        int param_18 = _3787 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3787 + 5;\n        float4 _3810 = fa_light_texel(param_19);\n        float _3822 = _3810.x * max(dot(_3801, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3839 = clamp(dot(n, _3801.xyz), -1.0f, 1.0f);\n        float _3858 = min(sqrt(1.0f - (_3839 * _3839)) / max(abs(dot(n, world - lpos)) / max(dot(_3801, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3861 = _3479.y;\n        float _3863;\n        if (_3861 > 0.0f)\n        {\n            _3863 = _3861;\n        }\n        else\n        {\n            _3863 = 1.5f * _3822;\n        }\n        float4 _3883 = float4(world + (n * (_3863 * _3544)), 1.0f);\n        float _3887 = dot(_3801, _3883);\n        if (_3887 < _3810.y)\n        {\n            return 1.0f;\n        }\n        float2 _3904 = float2(dot(fa_light_texel(param_15), _3883), dot(fa_light_texel(param_16), _3883)) / _3887.xx;\n        uv = _3904;\n        bool _3909 = _3904.x < rect.x;\n        bool _3918;\n        if (!_3909)\n        {\n            _3918 = uv.x > rect.z;\n        }\n        else\n        {\n            _3918 = _3909;\n        }\n        bool _3927;\n        if (!_3918)\n        {\n            _3927 = uv.y < rect.y;\n        }\n        else\n        {\n            _3927 = _3918;\n        }\n        bool _3936;\n        if (!_3927)\n        {\n            _3936 = uv.y > rect.w;\n        }\n        else\n        {\n            _3936 = _3927;\n        }\n        if (_3936)\n        {\n            return 1.0f;\n        }\n        float _3942 = _3479.x;\n        float _3944;\n        if (_3942 > 0.0f)\n        {\n            _3944 = _3942;\n        }\n        else\n        {\n            _3944 = 1.5f * _3822;\n        }\n        z = float4(_3887 - (_3944 * (1.0f + (0.5f * _3858))), _3822, (_3822 * min(_3858, 3.0f)) * 0.5f, 0.0f);\n        planes = _3810.yz;\n    }\n    float s = -1.0f;\n    int _3984;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4016;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3508)\n        {\n            if (wide)\n            {\n                _3984 = min((own + 2), 5);\n            }\n            else\n            {\n                _3984 = own;\n            }\n            int param_20 = _3984;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4005 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4005;\n            if (_4005 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4016 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4016 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3549;\n        float param_37 = _3474.w;\n        float param_38 = _4016;\n        float _4059 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4059 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4059;\n        if (_3508)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4079;\n    if (s < 0.0f)\n    {\n        _4079 = 1.0f;\n    }\n    else\n    {\n        _4079 = lerp(1.0f, s, fade);\n    }\n    return _4079;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4977 = _652_fa_ct_b.w > 0.5f;\n    bool _4983;\n    if (_4977)\n    {\n        _4983 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4983 = _4977;\n    }\n    bool _4989;\n    if (_4983)\n    {\n        _4989 = _2339_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4989 = _4983;\n    }\n    if (_4989)\n    {\n        int param = (int(_2339_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5001 = fa_light_texel(param);\n        float _5002 = _5001.z;\n        if (_5002 > 0.5f)\n        {\n            traced = true;\n            float _5015 = dot(_652_fa_ct_fwd.xyz, world) + _652_fa_ct_fwd.w;\n            float _5021 = ((0.00200000009499490261077880859375f * _5015) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5027 = float4(world, 1.0f);\n            float _5032 = dot(_652_fa_ct_vpw, _5027);\n            if (_5032 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5049 = float2(dot(_652_fa_ct_vpx, _5027), dot(_652_fa_ct_vpy, _5027)) / _5032.xx;\n                float _5054 = (_5049.x * 0.5f) + 0.5f;\n                float _5058;\n                if (_652_fa_ct_a.y > 0.5f)\n                {\n                    _5058 = (_5049.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5058 = 0.5f - (_5049.y * 0.5f);\n                }\n                bool _5074 = _5054 >= 0.0f;\n                bool _5080;\n                if (_5074)\n                {\n                    _5080 = _5054 < 1.0f;\n                }\n                else\n                {\n                    _5080 = _5074;\n                }\n                bool _5086;\n                if (_5080)\n                {\n                    _5086 = _5058 >= 0.0f;\n                }\n                else\n                {\n                    _5086 = _5080;\n                }\n                bool _5092;\n                if (_5086)\n                {\n                    _5092 = _5058 < 1.0f;\n                }\n                else\n                {\n                    _5092 = _5086;\n                }\n                if (_5092)\n                {\n                    int2 _5099 = int2(_652_fa_ct_a.zw);\n                    int2 _5110 = clamp(int2(float2(_5054, _5058) * _652_fa_ct_a.zw), int2(0, 0), _5099 - int2(1, 1));\n                    float _5114;\n                    if (_5002 < 1.5f)\n                    {\n                        _5114 = 1.0f;\n                    }\n                    else\n                    {\n                        _5114 = (_5002 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5129 = fa_screen_tex.Load(int3(_5110, 0));\n                    bool _5132 = _5129.w > 0.5f;\n                    bool _5142;\n                    if (_5132)\n                    {\n                        _5142 = abs(_5015 - _5129.x) <= _5021;\n                    }\n                    else\n                    {\n                        _5142 = _5132;\n                    }\n                    if (_5142)\n                    {\n                        best = mod(floor(_5129.z / _5114), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5110 + int2(-1, -1);\n                        int2 param_2 = _5099;\n                        float param_3 = _5015;\n                        float param_4 = _5021;\n                        float param_5 = _5114;\n                        float param_6 = best;\n                        float _5167 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5167;\n                        int2 param_7 = _5110 + int2(0, -1);\n                        int2 param_8 = _5099;\n                        float param_9 = _5015;\n                        float param_10 = _5021;\n                        float param_11 = _5114;\n                        float param_12 = _5167;\n                        float _5182 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5182;\n                        int2 param_13 = _5110 + int2(1, -1);\n                        int2 param_14 = _5099;\n                        float param_15 = _5015;\n                        float param_16 = _5021;\n                        float param_17 = _5114;\n                        float param_18 = _5182;\n                        float _5197 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5197;\n                        int2 param_19 = _5110 + int2(-1, 0);\n                        int2 param_20 = _5099;\n                        float param_21 = _5015;\n                        float param_22 = _5021;\n                        float param_23 = _5114;\n                        float param_24 = _5197;\n                        float _5212 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5212;\n                        int2 param_25 = _5110 + int2(1, 0);\n                        int2 param_26 = _5099;\n                        float param_27 = _5015;\n                        float param_28 = _5021;\n                        float param_29 = _5114;\n                        float param_30 = _5212;\n                        float _5227 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5227;\n                        int2 param_31 = _5110 + int2(-1, 1);\n                        int2 param_32 = _5099;\n                        float param_33 = _5015;\n                        float param_34 = _5021;\n                        float param_35 = _5114;\n                        float param_36 = _5227;\n                        float _5242 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5242;\n                        int2 param_37 = _5110 + int2(0, 1);\n                        int2 param_38 = _5099;\n                        float param_39 = _5015;\n                        float param_40 = _5021;\n                        float param_41 = _5114;\n                        float param_42 = _5242;\n                        float _5257 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5257;\n                        int2 param_43 = _5110 + int2(1, 1);\n                        int2 param_44 = _5099;\n                        float param_45 = _5015;\n                        float param_46 = _5021;\n                        float param_47 = _5114;\n                        float param_48 = _5257;\n                        float _5272 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5272;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5275 = !traced;\n    bool _5282;\n    if (!_5275)\n    {\n        _5282 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5282 = _5275;\n    }\n    if (_5282)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5295 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5295;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2327;\n    if (i == 0)\n    {\n        _2327 = _2339_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2345;\n        if (i == 1)\n        {\n            _2345 = _2339_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2353;\n            if (i == 2)\n            {\n                _2353 = _2339_fa_shadow_split.z;\n            }\n            else\n            {\n                _2353 = _2339_fa_shadow_split.w;\n            }\n            _2345 = _2353;\n        }\n        _2327 = _2345;\n    }\n    return _2327;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2643 = max(_2339_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2648 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2654 = sqrt(1.0f - (_2648 * _2648));\n    float _2662 = min(_2654 / max(_2648, 0.20000000298023223876953125f), 4.0f);\n    float _2667;\n    if (_2339_fa_shadow_bias.y > 0.0f)\n    {\n        _2667 = _2339_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2667 = 1.5f * _2339_fa_shadow_info[ci].x;\n    }\n    float4 _2692 = mul(float4(world + (n * (_2667 * _2654)), 1.0f), _2339_fa_shadow_mat[ci]);\n    rect = _2339_fa_shadow_rect[ci];\n    uv = _2692.xy;\n    z = 0.0f.xxxx;\n    float _2700 = _2692.x;\n    bool _2703 = _2700 < rect.x;\n    bool _2712;\n    if (!_2703)\n    {\n        _2712 = _2700 > rect.z;\n    }\n    else\n    {\n        _2712 = _2703;\n    }\n    bool _2721;\n    if (!_2712)\n    {\n        _2721 = _2692.y < rect.y;\n    }\n    else\n    {\n        _2721 = _2712;\n    }\n    bool _2730;\n    if (!_2721)\n    {\n        _2730 = _2692.y > rect.w;\n    }\n    else\n    {\n        _2730 = _2721;\n    }\n    bool _2737;\n    if (!_2730)\n    {\n        _2737 = _2692.z > 1.0f;\n    }\n    else\n    {\n        _2737 = _2730;\n    }\n    if (_2737)\n    {\n        return false;\n    }\n    float _2746;\n    if (_2339_fa_shadow_bias.x > 0.0f)\n    {\n        _2746 = _2339_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2746 = 1.5f * _2339_fa_shadow_info[ci].x;\n    }\n    z = float4(_2692.z - ((_2746 * (1.0f + (0.5f * _2662))) / _2643), _2339_fa_shadow_info[ci].x, _2643, ((_2339_fa_shadow_info[ci].x * min(_2662, 3.0f)) * 0.5f) / _2643);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2339_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2796 = fa_vsm_texel(param);\n    int _2799 = entry & 3;\n    float _2802;\n    if (_2799 == 0)\n    {\n        _2802 = _2796.x;\n    }\n    else\n    {\n        float _2810;\n        if (_2799 == 1)\n        {\n            _2810 = _2796.y;\n        }\n        else\n        {\n            float _2818;\n            if (_2799 == 2)\n            {\n                _2818 = _2796.z;\n            }\n            else\n            {\n                _2818 = _2796.w;\n            }\n            _2810 = _2818;\n        }\n        _2802 = _2810;\n    }\n    return _2802;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2845 = 0.125f * exp2(float(level));\n    float _2851 = exp2(float(got - level));\n    float _2874 = _2845 * _2851;\n    return float4(_2339_fa_vsm_win[got].xy + (floor((page + floor(((_2339_fa_vsm_win[level].xy - _2339_fa_vsm_win[got].xy) / _2845.xx) + 0.5f.xx)) / _2851.xx) * _2874), _2874, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2893 = 0.125f * exp2(float(level));\n    float2 _2902 = floor((at - _2339_fa_vsm_win[level].xy) / _2893.xx);\n    float _2904 = _2902.x;\n    bool _2905 = _2904 < 0.0f;\n    bool _2912;\n    if (!_2905)\n    {\n        _2912 = _2902.y < 0.0f;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    bool _2919;\n    if (!_2912)\n    {\n        _2919 = _2904 >= 64.0f;\n    }\n    else\n    {\n        _2919 = _2912;\n    }\n    bool _2926;\n    if (!_2919)\n    {\n        _2926 = _2902.y >= 64.0f;\n    }\n    else\n    {\n        _2926 = _2919;\n    }\n    if (_2926)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2942 = (int2(_2339_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2902)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2942.y * 64) + _2942.x;\n    float _2954 = fa_vsm_entry(param, param_1);\n    if (_2954 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2966 = (int(_2954 + 0.5f) >> 14) & 15;\n    if (_2966 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2966;\n        float2 param_4 = _2902;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2954);\n    }\n    return float4(_2339_fa_vsm_win[level].xy + (_2902 * _2893), _2893, _2954);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3003 = int(found.w + 0.5f);\n    int _3011 = (_3003 & 16383) - 1;\n    int _3017 = int(_2339_fa_vsm_az.w + 0.5f);\n    float _3021 = found.z * 0.0078125f;\n    float _3026;\n    if (_2339_fa_shadow_bias.y > 0.0f)\n    {\n        _3026 = _2339_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3026 = found.z * 0.01171875f;\n    }\n    float _3039 = _3026 * b.z;\n    int _3065 = _3011 / _3017;\n    float2 _3076 = float2(float(_3011 - (_3065 * _3017)), float(_3065)) * 136.0f;\n    uv = ((_3076 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3039)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2339_fa_vsm_atlas.xy;\n    rect = float4((_3076 + 0.5f.xx) / _2339_fa_vsm_atlas.xy, (_3076 + 135.5f.xx) / _2339_fa_vsm_atlas.xy);\n    float _3110 = max(_2339_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3115;\n    if (_2339_fa_shadow_bias.x > 0.0f)\n    {\n        _3115 = _2339_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3115 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3039)) - _2339_fa_vsm_ax.w) * _2339_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3115 * (1.0f + (0.5f * b.w))) / _3110), _3021, _3110, ((_3021 * min(b.w, 3.0f)) * 0.5f) / _3110);\n    fa_vsm_fresh = float(_3003 >> 18);\n    return (_3003 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_652_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4099 = int(_2339_fa_shadow_cfg.x + 0.5f);\n    if (_4099 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4108 = _2339_fa_shadow_lcfg.y > 0.5f;\n    float _4118 = dot(world - _2339_fa_shadow_eye.xyz, _2339_fa_shadow_fwd.xyz);\n    float _4121;\n    if (_4108)\n    {\n        _4121 = _2339_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4099 - 1;\n        _4121 = fa_shadow_split_at(param);\n    }\n    if (_4118 > _4121)\n    {\n        return 1.0f;\n    }\n    int _4143 = int(_2339_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4108)\n    {\n        int _4160 = int(_2339_fa_vsm_sel.w + 0.5f);\n        float _4175 = log2(max(((_2339_fa_vsm_sel.x * _4118) + _2339_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2339_fa_vsm_sel.z;\n        int _4180 = clamp(int(floor(_4175)), 0, _4160);\n        own = _4180;\n        if (((_2339_fa_shadow_cfg.y > 0.0f) && (_4175 > 0.0f)) && (_4180 < _4160))\n        {\n            t = clamp((frac(_4175) - (1.0f - _2339_fa_shadow_cfg.y)) / _2339_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4205 = (_4143 == 2) && (own < _4160);\n        wide = _4205;\n        int _4207;\n        if (_4205)\n        {\n            _4207 = min((own + 2), _4160);\n        }\n        else\n        {\n            _4207 = own;\n        }\n        m = _4207;\n        end = _4160 + 1;\n        tries = _4160 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4223 = _4099 > 1;\n        bool _4230;\n        if (_4223)\n        {\n            _4230 = _4118 > _2339_fa_shadow_split.x;\n        }\n        else\n        {\n            _4230 = _4223;\n        }\n        if (_4230)\n        {\n            m = 1;\n        }\n        bool _4234 = _4099 > 2;\n        bool _4241;\n        if (_4234)\n        {\n            _4241 = _4118 > _2339_fa_shadow_split.y;\n        }\n        else\n        {\n            _4241 = _4234;\n        }\n        if (_4241)\n        {\n            m = 2;\n        }\n        bool _4245 = _4099 > 3;\n        bool _4252;\n        if (_4245)\n        {\n            _4252 = _4118 > _2339_fa_shadow_split.z;\n        }\n        else\n        {\n            _4252 = _4245;\n        }\n        if (_4252)\n        {\n            m = 3;\n        }\n        int _4256 = min(_4099, 4);\n        end = _4256;\n        tries = _4256;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4108)\n    {\n        pa = float4(dot(world, _2339_fa_vsm_ax.xyz), dot(world, _2339_fa_vsm_ay.xyz), dot(n, _2339_fa_vsm_ax.xyz), dot(n, _2339_fa_vsm_ay.xyz));\n        float _4292 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4298 = sqrt(1.0f - (_4292 * _4292));\n        pb = float4(dot(world, _2339_fa_vsm_az.xyz), dot(n, _2339_fa_vsm_az.xyz), _4298, min(_4298 / max(_4292, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4391;\n    int _4462;\n    float _4490;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4108)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4345 = fa_vsm_page_at(param_1, param_2);\n            float _4347 = _4345.w;\n            bool _4348 = _4347 >= 0.0f;\n            has = _4348;\n            none = (_4347 > (-1.5f)) && (!_4348);\n            if (_4348)\n            {\n                float4 param_3 = _4345;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4368 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4368;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4384 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4384;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4391 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4391 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4143;\n            float param_25 = _2339_fa_shadow_cfg.w;\n            float param_26 = _4391;\n            float _4433 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4433;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4462 = end;\n            }\n            else\n            {\n                _4462 = m + 1;\n            }\n            m = _4462;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4108)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2339_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4490 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4490 = _2339_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4509 = _2339_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4490, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4118 - (fa_shadow_split_at(param_29) - _4509)) / _4509, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4108)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4108)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4558 = max(_2339_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2339_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4118 - (_2339_fa_shadow_split.x - _4558)) / _4558, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4579;\n        if ((found + 1) < _4099)\n        {\n            _4579 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4579 = 1.0f;\n        }\n        s = lerp(s, _4579, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4751 = _652_fa_ct_b.y > 0.5f;\n    bool _4757;\n    if (_4751)\n    {\n        _4757 = _652_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4757 = _4751;\n    }\n    if (_4757)\n    {\n        float _4771 = dot(_652_fa_ct_fwd.xyz, fa_world_pos) + _652_fa_ct_fwd.w;\n        float4 _4779 = float4(fa_world_pos, 1.0f);\n        float _4785 = dot(_652_fa_ct_vpw, _4779);\n        if (_4785 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4804 = float2(dot(_652_fa_ct_vpx, _4779), dot(_652_fa_ct_vpy, _4779)) / _4785.xx;\n            float _4809 = (_4804.x * 0.5f) + 0.5f;\n            float _4813;\n            if (_652_fa_ct_a.y > 0.5f)\n            {\n                _4813 = (_4804.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4813 = 0.5f - (_4804.y * 0.5f);\n            }\n            bool _4829 = _4809 >= 0.0f;\n            bool _4835;\n            if (_4829)\n            {\n                _4835 = _4809 < 1.0f;\n            }\n            else\n            {\n                _4835 = _4829;\n            }\n            bool _4841;\n            if (_4835)\n            {\n                _4841 = _4813 >= 0.0f;\n            }\n            else\n            {\n                _4841 = _4835;\n            }\n            bool _4847;\n            if (_4841)\n            {\n                _4847 = _4813 < 1.0f;\n            }\n            else\n            {\n                _4847 = _4841;\n            }\n            if (_4847)\n            {\n                float4 _4872 = fa_screen_tex.Load(int3(clamp(int2(float2(_4809, _4813) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4875 = _4872.w > 0.5f;\n                bool _4891;\n                if (_4875)\n                {\n                    _4891 = abs(_4771 - _4872.x) <= (((0.00200000009499490261077880859375f * _4771) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4891 = _4875;\n                }\n                if (_4891)\n                {\n                    rt_hit = true;\n                    rt_vis = _4872.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4898 = !rt_hit;\n    bool _4905;\n    if (!_4898)\n    {\n        _4905 = _652_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4905 = _4898;\n    }\n    if (_4905)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4914 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4914;\n    }\n    if (rt_hit)\n    {\n        float _4921;\n        if (_652_fa_ct_b.z > 0.5f)\n        {\n            _4921 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4921 = rt_vis;\n        }\n        return _4921;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5657 = _652_fa_ct_a.x < 0.5f;\n    bool _5664;\n    if (!_5657)\n    {\n        _5664 = _2339_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5664 = _5657;\n    }\n    if (_5664)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2339_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5677 = fa_light_texel(param);\n    float _5678 = _5677.y;\n    float len = _5678;\n    if (_5678 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5688 = _652_fa_stereo_px.x > 0.0f;\n    bool _5696;\n    if (_5688)\n    {\n        _5696 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _5696 = _5688;\n    }\n    float4 _5697;\n    if (_5696)\n    {\n        _5697 = _652_fa_camera_pos_r;\n    }\n    else\n    {\n        _5697 = _652_fa_camera_pos;\n    }\n    float _5708 = length(world - _5697.xyz);\n    float _5717 = 1.0f - smoothstep(0.5f * _652_fa_ct_b.x, _652_fa_ct_b.x, _5708);\n    if (_5717 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5723 = len;\n    float _5726 = min(_5723, 0.89999997615814208984375f * dist);\n    len = _5726;\n    float _5732 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5708);\n    float _5737 = _5732 + (0.5f * _5726);\n    float3 _5743 = world + (gn * _5732);\n    float _5745 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5806;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5760 = (float(k) + _5745) * 0.083333335816860198974609375f;\n        float3 _5768 = _5743 + (l * (_5760 * len));\n        float4 _5774 = float4(_5768, 1.0f);\n        float _5779 = dot(_652_fa_ct_vpw, _5774);\n        if (_5779 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5797 = float2(dot(_652_fa_ct_vpx, _5774), dot(_652_fa_ct_vpy, _5774)) / _5779.xx;\n        float _5801 = _5797.x * 0.5f;\n        float _5802 = _5801 + 0.5f;\n        if (_652_fa_ct_a.y > 0.5f)\n        {\n            _5806 = (_5797.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5806 = 0.5f - (_5797.y * 0.5f);\n        }\n        bool _5822 = _5802 < 0.0f;\n        bool _5829;\n        if (!_5822)\n        {\n            _5829 = _5802 >= 1.0f;\n        }\n        else\n        {\n            _5829 = _5822;\n        }\n        bool _5836;\n        if (!_5829)\n        {\n            _5836 = _5806 < 0.0f;\n        }\n        else\n        {\n            _5836 = _5829;\n        }\n        bool _5843;\n        if (!_5836)\n        {\n            _5843 = _5806 >= 1.0f;\n        }\n        else\n        {\n            _5843 = _5836;\n        }\n        if (_5843)\n        {\n            break;\n        }\n        float4 _5867 = fa_screen_tex.Load(int3(clamp(int2(float2(_5802, _5806) * _652_fa_ct_a.zw), int2(0, 0), int2(_652_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5867.w < 0.5f)\n        {\n            continue;\n        }\n        float _5885 = (dot(_652_fa_ct_fwd.xyz, _5768) + _652_fa_ct_fwd.w) - _5867.x;\n        if ((_5885 > _5732) && (_5885 < _5737))\n        {\n            occ = max(occ, (1.0f - (_5760 * _5760)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5802, 0.5f - _5801), min(_5806, 1.0f - _5806))));\n        }\n    }\n    return 1.0f - (occ * _5717);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6017 = fa_baked_keep(param);\n    if (_6017 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10079 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10079;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6043 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10081 = _6043.color;\n    float _10082 = _6043.attenuation;\n    float _10083 = _6043.shadow;\n    bool _6047 = shadow_always || fa_light_is_area;\n    bool _6054;\n    if (!_6047)\n    {\n        _6054 = _2339_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6054 = _6047;\n    }\n    bool _6063;\n    if (!_6054)\n    {\n        _6063 = dot(seen, _6043.direction) > 0.0f;\n    }\n    else\n    {\n        _6063 = _6054;\n    }\n    bool _6072;\n    if (!_6063)\n    {\n        _6072 = dot(coat, _6043.direction) > 0.0f;\n    }\n    else\n    {\n        _6072 = _6063;\n    }\n    bool _6079;\n    if (_6072)\n    {\n        _6079 = _6043.type == 0;\n    }\n    else\n    {\n        _6079 = _6072;\n    }\n    if (_6079 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6043.direction;\n        float _6090 = fa_shadow_factor(param_5, param_6);\n        _10083 = _6090;\n        _10081 *= _6090;\n    }\n    else\n    {\n        bool _6105;\n        if (_6072)\n        {\n            _6105 = _6043.type != 0;\n        }\n        else\n        {\n            _6105 = _6072;\n        }\n        bool _6111;\n        if (_6105)\n        {\n            _6111 = _10082 > 0.0f;\n        }\n        else\n        {\n            _6111 = _6105;\n        }\n        if (_6111)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6043.direction;\n            float _6130 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10083 = _6130;\n            _10081 *= _6130;\n        }\n    }\n    bool _6144;\n    if (_6072)\n    {\n        _6144 = _652_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6144 = _6072;\n    }\n    bool _6150;\n    if (_6144)\n    {\n        _6150 = _10082 > 0.0f;\n    }\n    else\n    {\n        _6150 = _6144;\n    }\n    if (_6150)\n    {\n        float _6157;\n        if (_6043.type == 0)\n        {\n            _6157 = 1000000000.0f;\n        }\n        else\n        {\n            _6157 = _6043._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6043.direction;\n        float param_18 = _6157;\n        float _6175 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10083 *= _6175;\n        _10081 *= _6175;\n    }\n    float _6188 = _10082;\n    float _6189 = _6188 * _6017;\n    _10082 = _6189;\n    float3 _6193 = _10081;\n    float3 _6194 = _6193 * _6017;\n    _10081 = _6194;\n    LightSample _10098 = { _6043.direction, _6194, _6189, _10083, _6043._distance, _6043.type };\n    return _10098;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return 0.0f.xxx;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2339_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2339_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4623 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4626;\n            if (_4623 == 0)\n            {\n                _4626 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4634;\n                if (_4623 == 1)\n                {\n                    _4634 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4642;\n                    if (_4623 == 2)\n                    {\n                        _4642 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4650;\n                        if (_4623 == 3)\n                        {\n                            _4650 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4660 = (_4623 == 4).xxx;\n                            _4650 = float3(_4660.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4660.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4660.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4642 = _4650;\n                    }\n                    _4634 = _4642;\n                }\n                _4626 = _4634;\n            }\n            paint = lerp(_4626, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4682 = int(_2339_fa_shadow_cfg.x + 0.5f);\n    float _4692 = dot(world - _2339_fa_shadow_eye.xyz, _2339_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4695 = _4682 > 0;\n    bool _4704;\n    if (_4695)\n    {\n        int param = _4682 - 1;\n        _4704 = _4692 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4704 = _4695;\n    }\n    if (_4704)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4708 = _4682 > 1;\n        bool _4715;\n        if (_4708)\n        {\n            _4715 = _4692 > _2339_fa_shadow_split.x;\n        }\n        else\n        {\n            _4715 = _4708;\n        }\n        if (_4715)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4719 = _4682 > 2;\n        bool _4726;\n        if (_4719)\n        {\n            _4726 = _4692 > _2339_fa_shadow_split.y;\n        }\n        else\n        {\n            _4726 = _4719;\n        }\n        if (_4726)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4730 = _4682 > 3;\n        bool _4737;\n        if (_4730)\n        {\n            _4737 = _4692 > _2339_fa_shadow_split.z;\n        }\n        else\n        {\n            _4737 = _4730;\n        }\n        if (_4737)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_652_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _8978 = int(fa_pv_info.x + 0.5f);\n    float3 _8982;\n    if (_8978 == 0)\n    {\n        _8982 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _8989;\n        if (_8978 == 1)\n        {\n            _8989 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _8999 = (_8978 == 2).xxx;\n            _8989 = float3(_8999.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _8999.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _8999.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _8982 = _8989;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _8982 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6274 = int2(frag) & int2(3, 3);\n    int _6277 = _6274.x;\n    int _6280 = _6274.y;\n    int _6281 = _6280 & 1;\n    int _6294 = _6280 >> 1;\n    return (float((4 * ((2 * ((_6277 & 1) ^ _6281)) + _6281)) + ((2 * ((_6277 >> 1) ^ _6294)) + _6294)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6317 = _652_fa_retro.z > 0.5f;\n    if (_6317)\n    {\n        float3 param = c;\n        float3 _6322 = fa_linear_to_srgb(param);\n        c = _6322;\n    }\n    float _6327 = exp2(_652_fa_retro.x) - 1.0f;\n    float _6332;\n    if (_652_fa_retro.y > 0.5f)\n    {\n        float _6342;\n        if (gl_FragCoord.x >= _652_fa_stereo_px.x)\n        {\n            _6342 = _652_fa_stereo_px.x;\n        }\n        else\n        {\n            _6342 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6342, 0.0f);\n        _6332 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6332 = 0.5f;\n    }\n    c = floor((c * _6327) + _6332.xxx) / _6327.xxx;\n    if (_6317)\n    {\n        float3 param_2 = c;\n        float3 _6372 = fa_srgb_to_linear(param_2);\n        c = _6372;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _9784 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9784 = -_9784;\n    }\n    float2 param = fa_uv;\n    float2 _9232 = fa_retro_uv(param);\n    bool _9239 = _652_fa_stereo_px.x > 0.0f;\n    bool _9247;\n    if (_9239)\n    {\n        _9247 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n    }\n    else\n    {\n        _9247 = _9239;\n    }\n    float4 _9248;\n    if (_9247)\n    {\n        _9248 = _652_fa_camera_pos_r;\n    }\n    else\n    {\n        _9248 = _652_fa_camera_pos;\n    }\n    float3 _9260 = normalize(_9248.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _9797 = { fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing };\n    SurfaceInput param_2 = _9797;\n    Surface _9268 = fa_standard_surface(param_2);\n    float3 _9823 = _9268.albedo;\n    float _9824 = _9268.alpha;\n    float3 _9825 = _9268.normal;\n    float _9826 = _9268.metallic;\n    float _9827 = _9268.roughness;\n    float _9828 = _9268.occlusion;\n    float3 _9829 = _9268.emission;\n    float _9830 = _9268.clearcoat;\n    float _9831 = _9268.clearcoat_roughness;\n    float3 _9832 = _9268.sheen_color;\n    float _9833 = _9268.sheen_roughness;\n    float _9834 = _9268.anisotropy;\n    float _9835 = _9268.anisotropy_rotation;\n    float _9836 = _9268.specular;\n    float _9837 = _9268.ior;\n    float3 _9838 = _9268.specular_color;\n    float _9839 = _9268.transmission;\n    float _9840 = _9268.thickness;\n    float3 _9841 = _9268.attenuation_color;\n    float _9842 = _9268.attenuation_distance;\n    float _9843 = _9268.hair;\n    float _9844 = _9268.hair_shift;\n    float _9845 = _9268.hair_secondary_shift;\n    float3 _9846 = _9268.hair_secondary_color;\n    float _9847 = _9268.hair_wrap;\n    float2 _9848 = _9268.hair_flow;\n    SurfaceInput _9805 = { fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing };\n    SurfaceInput param_3 = _9805;\n    Surface param_4 = _9268;\n    surface(param_3, param_4);\n    _9823 = param_4.albedo;\n    _9824 = param_4.alpha;\n    _9825 = param_4.normal;\n    _9826 = param_4.metallic;\n    _9827 = param_4.roughness;\n    _9828 = param_4.occlusion;\n    _9829 = param_4.emission;\n    _9830 = param_4.clearcoat;\n    _9831 = param_4.clearcoat_roughness;\n    _9832 = param_4.sheen_color;\n    _9833 = param_4.sheen_roughness;\n    _9834 = param_4.anisotropy;\n    _9835 = param_4.anisotropy_rotation;\n    _9836 = param_4.specular;\n    _9837 = param_4.ior;\n    _9838 = param_4.specular_color;\n    _9839 = param_4.transmission;\n    _9840 = param_4.thickness;\n    _9841 = param_4.attenuation_color;\n    _9842 = param_4.attenuation_distance;\n    _9843 = param_4.hair;\n    _9844 = param_4.hair_shift;\n    _9845 = param_4.hair_secondary_shift;\n    _9846 = param_4.hair_secondary_color;\n    _9847 = param_4.hair_wrap;\n    _9848 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _9784;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9823 = param_7;\n    _9825 = param_8;\n    if (_652_fa_emissive.w < 0.5f)\n    {\n        Surface _9954 = { _9823, _9824, _9825, _9826, _9827, _9828, _9829, _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848 };\n        Surface param_9 = _9954;\n        float3 param_10 = _9784;\n        fa_apply_weather(param_9, param_10);\n        _9823 = param_9.albedo;\n        _9824 = param_9.alpha;\n        _9825 = param_9.normal;\n        _9826 = param_9.metallic;\n        _9827 = param_9.roughness;\n        _9828 = param_9.occlusion;\n        _9829 = param_9.emission;\n        _9830 = param_9.clearcoat;\n        _9831 = param_9.clearcoat_roughness;\n        _9832 = param_9.sheen_color;\n        _9833 = param_9.sheen_roughness;\n        _9834 = param_9.anisotropy;\n        _9835 = param_9.anisotropy_rotation;\n        _9836 = param_9.specular;\n        _9837 = param_9.ior;\n        _9838 = param_9.specular_color;\n        _9839 = param_9.transmission;\n        _9840 = param_9.thickness;\n        _9841 = param_9.attenuation_color;\n        _9842 = param_9.attenuation_distance;\n        _9843 = param_9.hair;\n        _9844 = param_9.hair_shift;\n        _9845 = param_9.hair_secondary_shift;\n        _9846 = param_9.hair_secondary_color;\n        _9847 = param_9.hair_wrap;\n        _9848 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_652_fa_emissive.w > 0.5f)\n    {\n        result = _9823;\n    }\n    else\n    {\n        float3 _9319 = _9825;\n        float3 _9320 = normalize(_9319);\n        bool _9326 = _652_fa_gi_px.z > 0.5f;\n        bool _9332;\n        if (_9326)\n        {\n            _9332 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _9332 = _9326;\n        }\n        if (_9332)\n        {\n            float3 param_11 = _9320;\n            float3 param_12 = _9260;\n            fa_pv_apply(param_11, param_12);\n        }\n        _9825 = _9320;\n        float3 param_13 = _9320;\n        SurfaceInput _9813 = { fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing };\n        SurfaceInput param_14 = _9813;\n        Surface _10007 = { _9823, _9824, _9825, _9826, _9827, _9828, _9829, _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848 };\n        Surface param_15 = _10007;\n        float3 param_16 = fa_indirect_diffuse(param_13);\n        float3 lit = ambient(param_14, param_15, param_16);\n        int _9355 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9355; ln++)\n        {\n            int param_17 = ln;\n            int _9368 = fa_cl_light(param_17);\n            int param_18 = _9368;\n            if (fa_baked_keep(param_18) <= 0.0f)\n            {\n                continue;\n            }\n            int param_19 = _9368;\n            float3 param_20 = fa_world_pos;\n            float3 param_21 = _9784;\n            float3 param_22 = _9784;\n            float3 param_23 = _9784;\n            bool param_24 = true;\n            LightSample _9389 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput _9821 = { fa_world_pos, _9784, fa_world_tangent, _9232, fa_vertex_color, _9260, gl_FrontFacing };\n            SurfaceInput param_25 = _9821;\n            Surface _10034 = { _9823, _9824, _9825, _9826, _9827, _9828, _9829, _9830, _9831, _9832, _9833, _9834, _9835, _9836, _9837, _9838, _9839, _9840, _9841, _9842, _9843, _9844, _9845, _9846, _9847, _9848 };\n            Surface param_26 = _10034;\n            LightSample param_27 = _9389;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    float3 _9404 = result;\n    float3 _9405 = _9404 + _9829;\n    result = _9405;\n    float3 param_28 = _9405;\n    float3 param_29 = fa_world_pos;\n    float3 _9411 = fa_shadow_debug(param_28, param_29);\n    result = _9411;\n    float3 param_30 = _9411;\n    result = fa_pv_debug(param_30);\n    bool _9417 = _652_fa_fog.w > 0.0f;\n    bool _9424;\n    if (!_9417)\n    {\n        _9424 = _652_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9424 = _9417;\n    }\n    if (_9424)\n    {\n        bool _9440;\n        if (_9239)\n        {\n            _9440 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n        }\n        else\n        {\n            _9440 = _9239;\n        }\n        float4 _9441;\n        if (_9440)\n        {\n            _9441 = _652_fa_camera_pos_r;\n        }\n        else\n        {\n            _9441 = _652_fa_camera_pos;\n        }\n        float3 _9451 = fa_world_pos - _9441.xyz;\n        float _9457 = dot(_9451, _652_fa_fog_c.xyz);\n        bool _9461 = _652_fa_fog_c.w > 0.5f;\n        float _9462;\n        if (_9461)\n        {\n            _9462 = _9457;\n        }\n        else\n        {\n            _9462 = length(_9451);\n        }\n        float _9474 = _9462 - _652_fa_fog_b.x;\n        if (_9474 > 0.0f)\n        {\n            float _9483 = _652_fa_fog.w * _9474;\n            float tau = _9483 * _9483;\n            if (_652_fa_fog_b.y > 0.0f)\n            {\n                float _9499;\n                if (_9461)\n                {\n                    _9499 = fa_world_pos.y - (_652_fa_fog_c.y * _9457);\n                }\n                else\n                {\n                    bool _9519;\n                    if (_9239)\n                    {\n                        _9519 = gl_FragCoord.x >= _652_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9519 = _9239;\n                    }\n                    float4 _9520;\n                    if (_9519)\n                    {\n                        _9520 = _652_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9520 = _652_fa_camera_pos;\n                    }\n                    _9499 = _9520.y;\n                }\n                float _9539 = lerp(_9499, fa_world_pos.y, clamp(_652_fa_fog_b.x / _9462, 0.0f, 1.0f));\n                float _9543 = fa_world_pos.y - _9539;\n                float _9548 = _9539 - _652_fa_fog_b.z;\n                float _9553 = fa_world_pos.y - _652_fa_fog_b.z;\n                bool _9556 = _9548 <= 0.0f;\n                bool _9557 = !_9556;\n                bool _9563;\n                if (_9557)\n                {\n                    _9563 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9563 = _9556;\n                }\n                float _9564;\n                if (_9563)\n                {\n                    _9564 = _652_fa_fog_b.y;\n                }\n                else\n                {\n                    _9564 = _652_fa_fog_b.y * exp(-min(_652_fa_fog_b.w * _9548, 80.0f));\n                }\n                bool _9591;\n                if (_9557)\n                {\n                    _9591 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9591 = _9556;\n                }\n                float _9592;\n                if (_9591)\n                {\n                    _9592 = _652_fa_fog_b.y * _9548;\n                }\n                else\n                {\n                    _9592 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9548, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                bool _9617 = _9553 <= 0.0f;\n                bool _9624;\n                if (!_9617)\n                {\n                    _9624 = _652_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9624 = _9617;\n                }\n                float _9625;\n                if (_9624)\n                {\n                    _9625 = _652_fa_fog_b.y * _9553;\n                }\n                else\n                {\n                    _9625 = (_652_fa_fog_b.y * (1.0f - exp(-min(_652_fa_fog_b.w * _9553, 80.0f)))) / _652_fa_fog_b.w;\n                }\n                float _9652;\n                if (abs(_9543) < 0.001000000047497451305389404296875f)\n                {\n                    _9652 = _9564;\n                }\n                else\n                {\n                    _9652 = (_9625 - _9592) / _9543;\n                }\n                tau += (_9474 * max(_9652, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_652_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9462 - _652_fa_retro_b.x) / max(_652_fa_retro_b.y - _652_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _652_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_652_fa_retro.x > 0.0f)\n    {\n        float3 param_31 = result;\n        float3 _9722 = fa_retro_depth(param_31);\n        result = _9722;\n    }\n    fa_frag_color = float4(result, _9824);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2339",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _93_fa_view_proj : packoffset(c0);\n    row_major float4x4 _93_fa_light_vp : packoffset(c4);\n    float4 _93_fa_uv_scale : packoffset(c8);\n    float4 _93_fa_time : packoffset(c9);\n    float4 _93_fa_lm_so : packoffset(c10);\n    float4 _93_fa_retro : packoffset(c11);\n    float4 _93_fa_weather : packoffset(c12);\n    float4 _93_fa_weather2 : packoffset(c13);\n    float4 _93_fa_wind_a : packoffset(c14);\n    float4 _93_fa_wind_b : packoffset(c15);\n    row_major float4x4 _93_fa_view_proj_r : packoffset(c16);\n    float4 _93_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _364_fa_skin_info : packoffset(c0);\n    float4 _364_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _367 = int(_364_fa_skin_info.y);\n    return (_367 == (-2)) ? fa_anim_header : _367;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _377 = fa_morph_header();\n    if (_377 < 0)\n    {\n        return;\n    }\n    int param = _377;\n    float4 _386 = fa_pal_texel(param);\n    int _392 = min(int(_386.x), 64);\n    int _396 = int(_386.y);\n    int _401 = max(int(_386.z), 1);\n    int _405 = int(_386.w);\n    int _408 = _405 & 1;\n    int _409 = 1 + _408;\n    int _413 = _409 + ((_405 >> 1) & 1);\n    if (gl_VertexIndex >= _396)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _452;\n    for (int i = 0; i < _392; i++)\n    {\n        int param_1 = (_377 + 1) + (i >> 1);\n        float4 _447 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _452 = _447.xy;\n        }\n        else\n        {\n            _452 = _447.zw;\n        }\n        int _470 = ((int(_452.x) * _396) + gl_VertexIndex) * _413;\n        int param_2 = _470;\n        int param_3 = _401;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _452.y);\n        if (shading)\n        {\n            if (_408 != 0)\n            {\n                int param_4 = _470 + 1;\n                int param_5 = _401;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _452.y);\n            }\n            if ((_405 & 2) != 0)\n            {\n                int param_6 = _470 + _409;\n                int param_7 = _401;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _452.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _529 = tangent;\n    float3 _531 = _529.xyz + dt;\n    tangent.x = _531.x;\n    tangent.y = _531.y;\n    tangent.z = _531.z;\n    bool _545;\n    if (shading)\n    {\n        _545 = int(_364_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _545 = shading;\n    }\n    if (_545)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_405 & 2) != 0)\n        {\n            float4 _561 = tangent;\n            float4 _563 = tangent;\n            float4 _568 = tangent;\n            float3 _570 = _568.xyz * rsqrt(max(dot(_561.xyz, _563.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _570.x;\n            tangent.y = _570.y;\n            tangent.z = _570.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _783 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _93_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _783;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _101 = _93_fa_stereo.x > 0.5f;\n    bool _111;\n    if (_101)\n    {\n        _111 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _111 = _101;\n    }\n    float4x4 _113;\n    if (_111)\n    {\n        _113 = _93_fa_view_proj_r;\n    }\n    else\n    {\n        _113 = _93_fa_view_proj;\n    }\n    return _113;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _130 = _93_fa_retro.x > 0.0f;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0f;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        float2 _150 = float2(_93_fa_retro.x * _93_fa_retro.y, _93_fa_retro.x) * 0.5f;\n        float4 _151 = p;\n        float _154 = p.w;\n        float _165 = p.w;\n        float2 _166 = (floor(((_151.xy / _154.xx) * _150) + 0.5f.xx) / _150) * _165;\n        p.x = _166.x;\n        p.y = _166.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _178;\n    if (_93_fa_retro.z > 0.5f)\n    {\n        _178 = uv * p.w;\n    }\n    else\n    {\n        _178 = uv;\n    }\n    return _178;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _602 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _790 = _602.world_pos;\n    fa_world_pos = _790;\n    fa_world_normal = _602.world_normal;\n    fa_world_tangent = _602.world_tangent;\n    fa_vertex_color = _602.color;\n    float4 _627 = mul(float4(_790, 1.0f), fa_view_proj_eye());\n    float4 clip = _627;\n    float4 param_6 = _627;\n    float4 _630 = fa_retro_snap(param_6);\n    clip = _630;\n    float2 param_7 = _602.uv;\n    float4 param_8 = _630;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_93_fa_stereo.x > 0.5f)\n    {\n        float _649 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _803 = clip;\n        inside = _803.w + (_649 * _803.x);\n        _803.x = (0.5f * _803.x) + ((0.5f * _649) * _803.w);\n        clip = _803;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2339",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2339",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _401_fa_skin_info : packoffset(c0);\n    float4 _401_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _215 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_215 >> 16) & 255), float((_215 >> 8) & 255), float(_215 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _626 = int(_401_fa_skin_info.y);\n    return (_626 == (-2)) ? fa_anim_header : _626;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _636 = fa_morph_header();\n    if (_636 < 0)\n    {\n        return;\n    }\n    int param = _636;\n    float4 _645 = fa_pal_texel(param);\n    int _651 = min(int(_645.x), 64);\n    int _655 = int(_645.y);\n    int _660 = max(int(_645.z), 1);\n    int _664 = int(_645.w);\n    int _667 = _664 & 1;\n    int _668 = 1 + _667;\n    int _672 = _668 + ((_664 >> 1) & 1);\n    if (gl_VertexIndex >= _655)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _711;\n    for (int i = 0; i < _651; i++)\n    {\n        int param_1 = (_636 + 1) + (i >> 1);\n        float4 _706 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _711 = _706.xy;\n        }\n        else\n        {\n            _711 = _706.zw;\n        }\n        int _729 = ((int(_711.x) * _655) + gl_VertexIndex) * _672;\n        int param_2 = _729;\n        int param_3 = _660;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _711.y);\n        if (shading)\n        {\n            if (_667 != 0)\n            {\n                int param_4 = _729 + 1;\n                int param_5 = _660;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _711.y);\n            }\n            if ((_664 & 2) != 0)\n            {\n                int param_6 = _729 + _668;\n                int param_7 = _660;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _711.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _788 = tangent;\n    float3 _790 = _788.xyz + dt;\n    tangent.x = _790.x;\n    tangent.y = _790.y;\n    tangent.z = _790.z;\n    bool _804;\n    if (shading)\n    {\n        _804 = int(_401_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _804 = shading;\n    }\n    if (_804)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_664 & 2) != 0)\n        {\n            float4 _820 = tangent;\n            float4 _822 = tangent;\n            float4 _827 = tangent;\n            float3 _829 = _827.xyz * rsqrt(max(dot(_820.xyz, _822.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _829.x;\n            tangent.y = _829.y;\n            tangent.z = _829.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _367 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _367) & 65535u);\n    return float((weights[i >> 1] >> _367) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_401_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _414 = int(_401_fa_skin_layout.x);\n    if (_414 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _431 = asfloat(weights[i]);\n            int _444 = base + ((int(joints[i]) + ((_431 < 0.0f) ? 256 : 0)) * 3);\n            float _447 = abs(_431);\n            int param = _444;\n            r0 += (fa_pal_texel(param) * _447);\n            int param_1 = _444 + 1;\n            r1 += (fa_pal_texel(param_1) * _447);\n            int param_2 = _444 + 2;\n            r2 += (fa_pal_texel(param_2) * _447);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _414)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _498 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_498 == 0.0f)\n            {\n                break;\n            }\n            int _509 = base + (param_6 * 3);\n            total += _498;\n            int param_7 = _509;\n            r0 += (fa_pal_texel(param_7) * _498);\n            int param_8 = _509 + 1;\n            r1 += (fa_pal_texel(param_8) * _498);\n            int param_9 = _509 + 2;\n            r2 += (fa_pal_texel(param_9) * _498);\n        }\n        if ((_414 < 8) && (total > 0.0f))\n        {\n            float4 _547 = total.xxxx;\n            r0 /= _547;\n            r1 /= _547;\n            r2 /= _547;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1052 = { mul(float4(position, 1.0f), model).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1052;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _116 = _109_fa_stereo.x > 0.5f;\n    bool _126;\n    if (_116)\n    {\n        _126 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _126 = _116;\n    }\n    float4x4 _128;\n    if (_126)\n    {\n        _128 = _109_fa_view_proj_r;\n    }\n    else\n    {\n        _128 = _109_fa_view_proj;\n    }\n    return _128;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _145 = _109_fa_retro.x > 0.0f;\n    bool _152;\n    if (_145)\n    {\n        _152 = p.w > 0.0f;\n    }\n    else\n    {\n        _152 = _145;\n    }\n    if (_152)\n    {\n        float2 _165 = float2(_109_fa_retro.x * _109_fa_retro.y, _109_fa_retro.x) * 0.5f;\n        float4 _166 = p;\n        float _169 = p.w;\n        float _180 = p.w;\n        float2 _181 = (floor(((_166.xy / _169.xx) * _165) + 0.5f.xx) / _165) * _180;\n        p.x = _181.x;\n        p.y = _181.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _193;\n    if (_109_fa_retro.z > 0.5f)\n    {\n        _193 = uv * p.w;\n    }\n    else\n    {\n        _193 = uv;\n    }\n    return _193;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _861 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1059 = _861.world_pos;\n    fa_world_pos = _1059;\n    fa_world_normal = _861.world_normal;\n    fa_world_tangent = _861.world_tangent;\n    fa_vertex_color = _861.color;\n    float4 _886 = mul(float4(_1059, 1.0f), fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_6 = _886;\n    float4 _889 = fa_retro_snap(param_6);\n    clip = _889;\n    float2 param_7 = _861.uv;\n    float4 param_8 = _889;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_109_fa_stereo.x > 0.5f)\n    {\n        float _908 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1084 = clip;\n        inside = _1084.w + (_908 * _1084.x);\n        _1084.x = (0.5f * _1084.x) + ((0.5f * _908) * _1084.w);\n        clip = _1084;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1022 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1022, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_652",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2339",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _203_fa_camera_pos : packoffset(c0);\n    float4 _203_fa_ambient : packoffset(c1);\n    float4 _203_fa_base_color : packoffset(c2);\n    float4 _203_fa_emissive : packoffset(c3);\n    float4 _203_fa_model_emissive : packoffset(c4);\n    float4 _203_fa_pbr : packoffset(c5);\n    float4 _203_fa_maps : packoffset(c6);\n    float4 _203_fa_fog : packoffset(c7);\n    float4 _203_fa_fog_b : packoffset(c8);\n    float4 _203_fa_fog_c : packoffset(c9);\n    float4 _203_fa_counts : packoffset(c10);\n    float4 _203_fa_env_sky : packoffset(c11);\n    float4 _203_fa_env_horizon : packoffset(c12);\n    float4 _203_fa_time : packoffset(c13);\n    float4 _203_fa_cl_vpx : packoffset(c14);\n    float4 _203_fa_cl_vpy : packoffset(c15);\n    float4 _203_fa_cl_vpw : packoffset(c16);\n    float4 _203_fa_cl_fwd : packoffset(c17);\n    float4 _203_fa_cl_grid : packoffset(c18);\n    float4 _203_fa_cl_info : packoffset(c19);\n    float4 _203_fa_layers_a : packoffset(c20);\n    float4 _203_fa_layers_b : packoffset(c21);\n    float4 _203_fa_layers_c : packoffset(c22);\n    float4 _203_fa_layers_d : packoffset(c23);\n    float4 _203_fa_ct_a : packoffset(c24);\n    float4 _203_fa_ct_b : packoffset(c25);\n    float4 _203_fa_ct_vpx : packoffset(c26);\n    float4 _203_fa_ct_vpy : packoffset(c27);\n    float4 _203_fa_ct_vpw : packoffset(c28);\n    float4 _203_fa_ct_fwd : packoffset(c29);\n    float4 _203_fa_tr_a : packoffset(c30);\n    float4 _203_fa_tr_b : packoffset(c31);\n    float4 _203_fa_probe_sh[9] : packoffset(c32);\n    float4 _203_fa_atlas : packoffset(c41);\n    float4 _203_fa_rpa_tile : packoffset(c42);\n    float4 _203_fa_rpa_pos : packoffset(c43);\n    float4 _203_fa_rpa_bx : packoffset(c44);\n    float4 _203_fa_rpa_by : packoffset(c45);\n    float4 _203_fa_rpa_bz : packoffset(c46);\n    float4 _203_fa_rpb_tile : packoffset(c47);\n    float4 _203_fa_rpb_pos : packoffset(c48);\n    float4 _203_fa_rpb_bx : packoffset(c49);\n    float4 _203_fa_rpb_by : packoffset(c50);\n    float4 _203_fa_rpb_bz : packoffset(c51);\n    float4 _203_fa_gi : packoffset(c52);\n    float4 _203_fa_gi_px : packoffset(c53);\n    float4 _203_fa_retro : packoffset(c54);\n    float4 _203_fa_retro_b : packoffset(c55);\n    float4 _203_fa_layers_e : packoffset(c56);\n    float4 _203_fa_layers_f : packoffset(c57);\n    float4 _203_fa_leaf_a : packoffset(c58);\n    float4 _203_fa_leaf_b : packoffset(c59);\n    float4 _203_fa_weather : packoffset(c60);\n    float4 _203_fa_weather2 : packoffset(c61);\n    float4 _203_fa_weather3 : packoffset(c62);\n    float4 _203_fa_weather4 : packoffset(c63);\n    float4 _203_fa_camera_pos_r : packoffset(c64);\n    float4 _203_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _209;\n    if (_203_fa_retro_b.z > 0.5f)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param = _203_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _262 = fa_tex_fix(param_2, param_3);\n    float4 _1024 = base_t;\n    _1024.x = _262.x;\n    _1024.y = _262.y;\n    _1024.z = _262.z;\n    base_t = _1024;\n    float4 _278 = (_1024 * _203_fa_base_color) * i.vertex_color;\n    float3 _967 = i.world_normal;\n    float2 _990 = 0.0f.xx;\n    if (_203_fa_maps.z > 0.5f)\n    {\n        float param_4 = _203_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _317 = fa_tex_fix(param_6, param_7);\n        float3 m = (_317 * 2.0f) - 1.0f.xxx;\n        bool _325 = _203_fa_layers_f.w > 0.5f;\n        bool _332;\n        if (_325)\n        {\n            _332 = _203_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _990 = m.xy;\n        }\n        else\n        {\n            float3 _341 = m;\n            float2 _343 = _341.xy * _203_fa_maps.x;\n            float3 _1032 = _341;\n            _1032.x = _343.x;\n            _1032.y = _343.y;\n            m = _1032;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1032;\n            _967 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_10 = _203_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _374 = fa_tex_fix(param_12, param_13);\n    float4 _1035 = mrt;\n    _1035.x = _374.x;\n    _1035.y = _374.y;\n    _1035.z = _374.z;\n    mrt = _1035;\n    float4 _406 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_14 = _203_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = _203_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _450 = fa_tex_fix(param_20, param_21);\n    float _972 = _203_fa_layers_a.x;\n    float _973 = _203_fa_layers_a.y;\n    float _976 = _203_fa_layers_a.z;\n    float _975 = _203_fa_layers_b.w;\n    float _978 = _203_fa_layers_c.x;\n    if (_203_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_203_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _972 *= _418.y;\n            _973 *= _418.z;\n            _975 *= _406.w;\n        }\n        if (_203_fa_layers_c.z > 1.5f)\n        {\n            _976 *= mrt.x;\n            _978 *= mrt.w;\n        }\n    }\n    Surface _1017 = { _278.xyz, _278.w, _967, clamp(_203_fa_pbr.x * _374.z, 0.0f, 1.0f), clamp(_203_fa_pbr.y * _374.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_203_fa_maps.y * (_418.x - 1.0f)), _203_fa_emissive.xyz + (_203_fa_model_emissive.xyz * _450), _972, _973, _203_fa_layers_b.xyz, _975, _976, _203_fa_layers_a.w, _978, _203_fa_layers_c.y, _203_fa_layers_d.xyz, _203_fa_tr_a.x, _203_fa_tr_a.y, _203_fa_tr_b.xyz, _203_fa_tr_a.z, _203_fa_layers_e.x, _203_fa_layers_e.y, _203_fa_layers_e.z, _203_fa_layers_f.xyz, _203_fa_layers_e.w, _990 };\n    return _1017;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _838 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _838 = -_838;\n    }\n    float2 param = fa_uv;\n    float2 _620 = fa_retro_uv(param);\n    bool _628 = _203_fa_stereo_px.x > 0.0f;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= _203_fa_stereo_px.x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    float4 _637;\n    if (_636)\n    {\n        _637 = _203_fa_camera_pos_r;\n    }\n    else\n    {\n        _637 = _203_fa_camera_pos;\n    }\n    float3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput _851 = { fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_1 = _851;\n    SurfaceInput _859 = { fa_world_pos, _838, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_2 = _859;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _665 = normalize(param_3.normal);\n    float3 _680 = normalize(float3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    float2 e = _680.xy / ((abs(_680.x) + abs(_680.y)) + abs(_692)).xx;\n    if (_692 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _115_fa_view_proj : packoffset(c0);\n    row_major float4x4 _115_fa_light_vp : packoffset(c4);\n    float4 _115_fa_uv_scale : packoffset(c8);\n    float4 _115_fa_time : packoffset(c9);\n    float4 _115_fa_lm_so : packoffset(c10);\n    float4 _115_fa_retro : packoffset(c11);\n    float4 _115_fa_weather : packoffset(c12);\n    float4 _115_fa_weather2 : packoffset(c13);\n    float4 _115_fa_wind_a : packoffset(c14);\n    float4 _115_fa_wind_b : packoffset(c15);\n    row_major float4x4 _115_fa_view_proj_r : packoffset(c16);\n    float4 _115_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _389_fa_skin_info : packoffset(c0);\n    float4 _389_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _824_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _824_fa_vel_prev_vp : packoffset(c4);\n    float4 _824_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _392 = int(_389_fa_skin_info.y);\n    return (_392 == (-2)) ? fa_anim_header : _392;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _402 = fa_morph_header();\n    if (_402 < 0)\n    {\n        return;\n    }\n    int param = _402;\n    float4 _411 = fa_pal_texel(param);\n    int _417 = min(int(_411.x), 64);\n    int _421 = int(_411.y);\n    int _426 = max(int(_411.z), 1);\n    int _430 = int(_411.w);\n    int _433 = _430 & 1;\n    int _434 = 1 + _433;\n    int _438 = _434 + ((_430 >> 1) & 1);\n    if (gl_VertexIndex >= _421)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _477;\n    for (int i = 0; i < _417; i++)\n    {\n        int param_1 = (_402 + 1) + (i >> 1);\n        float4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _421) + gl_VertexIndex) * _438;\n        int param_2 = _495;\n        int param_3 = _426;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_433 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _426;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_430 & 2) != 0)\n            {\n                int param_6 = _495 + _434;\n                int param_7 = _426;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _554 = tangent;\n    float3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n    bool _570;\n    if (shading)\n    {\n        _570 = int(_389_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _570 = shading;\n    }\n    if (_570)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_430 & 2) != 0)\n        {\n            float4 _586 = tangent;\n            float4 _588 = tangent;\n            float4 _593 = tangent;\n            float3 _595 = _593.xyz * rsqrt(max(dot(_586.xyz, _588.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _595.x;\n            tangent.y = _595.y;\n            tangent.z = _595.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _115_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1106 = { mul(float4(position, 1.0f), model).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * _115_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1106;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _123 = _115_fa_stereo.x > 0.5f;\n    bool _133;\n    if (_123)\n    {\n        _133 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _133 = _123;\n    }\n    float4x4 _135;\n    if (_133)\n    {\n        _135 = _115_fa_view_proj_r;\n    }\n    else\n    {\n        _135 = _115_fa_view_proj;\n    }\n    return _135;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _151 = _115_fa_retro.x > 0.0f;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0f;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        float2 _171 = float2(_115_fa_retro.x * _115_fa_retro.y, _115_fa_retro.x) * 0.5f;\n        float4 _172 = p;\n        float _175 = p.w;\n        float _186 = p.w;\n        float2 _187 = (floor(((_172.xy / _175.xx) * _171) + 0.5f.xx) / _171) * _186;\n        p.x = _187.x;\n        p.y = _187.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _199;\n    if (_115_fa_retro.z > 0.5f)\n    {\n        _199 = uv * p.w;\n    }\n    else\n    {\n        _199 = uv;\n    }\n    return _199;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _622 = fa_pal_texel(param);\n    int _627 = min(int(_622.x), 64);\n    int _631 = int(_622.y);\n    int _636 = max(int(_622.z), 1);\n    int _640 = int(_622.w);\n    int _648 = (1 + (_640 & 1)) + ((_640 >> 1) & 1);\n    if (gl_VertexIndex >= _631)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _679;\n    for (int i = 0; i < _627; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _674 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _679 = _674.xy;\n        }\n        else\n        {\n            _679 = _674.zw;\n        }\n        int param_2 = ((int(_679.x) * _631) + gl_VertexIndex) * _648;\n        int param_3 = _636;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _679.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _715 = int(_389_fa_skin_info.z);\n    int hp = _715;\n    if (_715 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = _824_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1113 = _843.world_pos;\n    float4 _853 = float4(_1113, 1.0f);\n    fa_world_pos = _1113;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    float4 _871 = mul(_853, fa_view_proj_eye());\n    float4 clip = _871;\n    float4 param_6 = _871;\n    float4 _877 = fa_retro_snap(param_6);\n    clip = _877;\n    float2 param_7 = _843.uv;\n    float4 param_8 = _877;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_853, _115_fa_light_vp).z;\n    fa_pre_r0 = float3(_115_fa_light_vp[0].x, _115_fa_light_vp[1].x, _115_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_115_fa_light_vp[0].y, _115_fa_light_vp[1].y, _115_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_115_fa_light_vp[0].z, _115_fa_light_vp[1].z, _115_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_828)\n    {\n        float4 _940 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_853, _824_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1113 + mul(_940, fa_prev_model()).xyz) - mul(_940, model).xyz, 1.0f), _824_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _139_fa_view_proj : packoffset(c0);\n    row_major float4x4 _139_fa_light_vp : packoffset(c4);\n    float4 _139_fa_uv_scale : packoffset(c8);\n    float4 _139_fa_time : packoffset(c9);\n    float4 _139_fa_lm_so : packoffset(c10);\n    float4 _139_fa_retro : packoffset(c11);\n    float4 _139_fa_weather : packoffset(c12);\n    float4 _139_fa_weather2 : packoffset(c13);\n    float4 _139_fa_wind_a : packoffset(c14);\n    float4 _139_fa_wind_b : packoffset(c15);\n    row_major float4x4 _139_fa_view_proj_r : packoffset(c16);\n    float4 _139_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _434_fa_skin_info : packoffset(c0);\n    float4 _434_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1302_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1302_fa_vel_prev_vp : packoffset(c4);\n    float4 _1302_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _244 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_244 >> 16) & 255), float((_244 >> 8) & 255), float(_244 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _875 = int(_434_fa_skin_info.y);\n    return (_875 == (-2)) ? fa_anim_header : _875;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _885 = fa_morph_header();\n    if (_885 < 0)\n    {\n        return;\n    }\n    int param = _885;\n    float4 _894 = fa_pal_texel(param);\n    int _900 = min(int(_894.x), 64);\n    int _904 = int(_894.y);\n    int _909 = max(int(_894.z), 1);\n    int _913 = int(_894.w);\n    int _916 = _913 & 1;\n    int _917 = 1 + _916;\n    int _921 = _917 + ((_913 >> 1) & 1);\n    if (gl_VertexIndex >= _904)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _960;\n    for (int i = 0; i < _900; i++)\n    {\n        int param_1 = (_885 + 1) + (i >> 1);\n        float4 _955 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _960 = _955.xy;\n        }\n        else\n        {\n            _960 = _955.zw;\n        }\n        int _978 = ((int(_960.x) * _904) + gl_VertexIndex) * _921;\n        int param_2 = _978;\n        int param_3 = _909;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _960.y);\n        if (shading)\n        {\n            if (_916 != 0)\n            {\n                int param_4 = _978 + 1;\n                int param_5 = _909;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _960.y);\n            }\n            if ((_913 & 2) != 0)\n            {\n                int param_6 = _978 + _917;\n                int param_7 = _909;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _960.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1037 = tangent;\n    float3 _1039 = _1037.xyz + dt;\n    tangent.x = _1039.x;\n    tangent.y = _1039.y;\n    tangent.z = _1039.z;\n    bool _1053;\n    if (shading)\n    {\n        _1053 = int(_434_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1053 = shading;\n    }\n    if (_1053)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_913 & 2) != 0)\n        {\n            float4 _1069 = tangent;\n            float4 _1071 = tangent;\n            float4 _1076 = tangent;\n            float3 _1078 = _1076.xyz * rsqrt(max(dot(_1069.xyz, _1071.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1078.x;\n            tangent.y = _1078.y;\n            tangent.z = _1078.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _400 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _400) & 65535u);\n    return float((weights[i >> 1] >> _400) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _446 = int(_434_fa_skin_layout.x);\n    if (_446 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _463 = asfloat(weights[i]);\n            int _476 = base + ((int(joints[i]) + ((_463 < 0.0f) ? 256 : 0)) * 3);\n            float _479 = abs(_463);\n            int param = _476;\n            r0 += (fa_pal_texel(param) * _479);\n            int param_1 = _476 + 1;\n            r1 += (fa_pal_texel(param_1) * _479);\n            int param_2 = _476 + 2;\n            r2 += (fa_pal_texel(param_2) * _479);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _446)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _530 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_530 == 0.0f)\n            {\n                break;\n            }\n            int _541 = base + (param_6 * 3);\n            total += _530;\n            int param_7 = _541;\n            r0 += (fa_pal_texel(param_7) * _530);\n            int param_8 = _541 + 1;\n            r1 += (fa_pal_texel(param_8) * _530);\n            int param_9 = _541 + 2;\n            r2 += (fa_pal_texel(param_9) * _530);\n        }\n        if ((_446 < 8) && (total > 0.0f))\n        {\n            float4 _579 = total.xxxx;\n            r0 /= _579;\n            r1 /= _579;\n            r2 /= _579;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _139_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _299 = cross(model[1].xyz, model[2].xyz);\n    float _303 = (dot(model[0].xyz, _299) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1605 = { mul(float4(position, 1.0f), model).xyz, (((_299 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _303, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _303), texcoord0 * _139_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1605;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _146 = _139_fa_stereo.x > 0.5f;\n    bool _156;\n    if (_146)\n    {\n        _156 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _156 = _146;\n    }\n    float4x4 _158;\n    if (_156)\n    {\n        _158 = _139_fa_view_proj_r;\n    }\n    else\n    {\n        _158 = _139_fa_view_proj;\n    }\n    return _158;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _174 = _139_fa_retro.x > 0.0f;\n    bool _181;\n    if (_174)\n    {\n        _181 = p.w > 0.0f;\n    }\n    else\n    {\n        _181 = _174;\n    }\n    if (_181)\n    {\n        float2 _194 = float2(_139_fa_retro.x * _139_fa_retro.y, _139_fa_retro.x) * 0.5f;\n        float4 _195 = p;\n        float _198 = p.w;\n        float _209 = p.w;\n        float2 _210 = (floor(((_195.xy / _198.xx) * _194) + 0.5f.xx) / _194) * _209;\n        p.x = _210.x;\n        p.y = _210.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _222;\n    if (_139_fa_retro.z > 0.5f)\n    {\n        _222 = uv * p.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_434_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _664 = int(_434_fa_skin_layout.x);\n    if (_664 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _681 = asfloat(weights[i]);\n            int _693 = base + ((int(joints[i]) + ((_681 < 0.0f) ? 256 : 0)) * 3);\n            float _696 = abs(_681);\n            int param = _693;\n            r0 += (fa_prev_pal_texel(param) * _696);\n            int param_1 = _693 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _696);\n            int param_2 = _693 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _696);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _664)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _747 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_747 == 0.0f)\n            {\n                break;\n            }\n            int _758 = base + (param_6 * 3);\n            total += _747;\n            int param_7 = _758;\n            r0 += (fa_prev_pal_texel(param_7) * _747);\n            int param_8 = _758 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _747);\n            int param_9 = _758 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _747);\n        }\n        if ((_664 < 8) && (total > 0.0f))\n        {\n            float4 _796 = total.xxxx;\n            r0 /= _796;\n            r1 /= _796;\n            r2 /= _796;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1105 = fa_pal_texel(param);\n    int _1110 = min(int(_1105.x), 64);\n    int _1114 = int(_1105.y);\n    int _1119 = max(int(_1105.z), 1);\n    int _1123 = int(_1105.w);\n    int _1131 = (1 + (_1123 & 1)) + ((_1123 >> 1) & 1);\n    if (gl_VertexIndex >= _1114)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1162;\n    for (int i = 0; i < _1110; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1157 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1162 = _1157.xy;\n        }\n        else\n        {\n            _1162 = _1157.zw;\n        }\n        int param_2 = ((int(_1162.x) * _1114) + gl_VertexIndex) * _1131;\n        int param_3 = _1119;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1162.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1198 = int(_434_fa_skin_info.z);\n    int hp = _1198;\n    if (_1198 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1489 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1489, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = _1302_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1612 = _1321.world_pos;\n    float4 _1331 = float4(_1612, 1.0f);\n    fa_world_pos = _1612;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    float4 _1349 = mul(_1331, fa_view_proj_eye());\n    float4 clip = _1349;\n    float4 param_6 = _1349;\n    float4 _1355 = fa_retro_snap(param_6);\n    clip = _1355;\n    float2 param_7 = _1321.uv;\n    float4 param_8 = _1355;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_1331, _139_fa_light_vp).z;\n    fa_pre_r0 = float3(_139_fa_light_vp[0].x, _139_fa_light_vp[1].x, _139_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_139_fa_light_vp[0].y, _139_fa_light_vp[1].y, _139_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_139_fa_light_vp[0].z, _139_fa_light_vp[1].z, _139_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1306)\n    {\n        float4 _1418 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_1331, _1302_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_1612 + mul(_1418, fa_prev_model()).xyz) - mul(_1418, model).xyz, 1.0f), _1302_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1571 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1571, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
