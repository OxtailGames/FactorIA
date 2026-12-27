{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
  "slang": "hlsl5",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _660_fa_camera_pos : packoffset(c0);\n    float4 _660_fa_ambient : packoffset(c1);\n    float4 _660_fa_base_color : packoffset(c2);\n    float4 _660_fa_emissive : packoffset(c3);\n    float4 _660_fa_model_emissive : packoffset(c4);\n    float4 _660_fa_pbr : packoffset(c5);\n    float4 _660_fa_maps : packoffset(c6);\n    float4 _660_fa_fog : packoffset(c7);\n    float4 _660_fa_fog_b : packoffset(c8);\n    float4 _660_fa_fog_c : packoffset(c9);\n    float4 _660_fa_counts : packoffset(c10);\n    float4 _660_fa_env_sky : packoffset(c11);\n    float4 _660_fa_env_horizon : packoffset(c12);\n    float4 _660_fa_time : packoffset(c13);\n    float4 _660_fa_cl_vpx : packoffset(c14);\n    float4 _660_fa_cl_vpy : packoffset(c15);\n    float4 _660_fa_cl_vpw : packoffset(c16);\n    float4 _660_fa_cl_fwd : packoffset(c17);\n    float4 _660_fa_cl_grid : packoffset(c18);\n    float4 _660_fa_cl_info : packoffset(c19);\n    float4 _660_fa_layers_a : packoffset(c20);\n    float4 _660_fa_layers_b : packoffset(c21);\n    float4 _660_fa_layers_c : packoffset(c22);\n    float4 _660_fa_layers_d : packoffset(c23);\n    float4 _660_fa_ct_a : packoffset(c24);\n    float4 _660_fa_ct_b : packoffset(c25);\n    float4 _660_fa_ct_vpx : packoffset(c26);\n    float4 _660_fa_ct_vpy : packoffset(c27);\n    float4 _660_fa_ct_vpw : packoffset(c28);\n    float4 _660_fa_ct_fwd : packoffset(c29);\n    float4 _660_fa_tr_a : packoffset(c30);\n    float4 _660_fa_tr_b : packoffset(c31);\n    float4 _660_fa_probe_sh[9] : packoffset(c32);\n    float4 _660_fa_atlas : packoffset(c41);\n    float4 _660_fa_rpa_tile : packoffset(c42);\n    float4 _660_fa_rpa_pos : packoffset(c43);\n    float4 _660_fa_rpa_bx : packoffset(c44);\n    float4 _660_fa_rpa_by : packoffset(c45);\n    float4 _660_fa_rpa_bz : packoffset(c46);\n    float4 _660_fa_rpb_tile : packoffset(c47);\n    float4 _660_fa_rpb_pos : packoffset(c48);\n    float4 _660_fa_rpb_bx : packoffset(c49);\n    float4 _660_fa_rpb_by : packoffset(c50);\n    float4 _660_fa_rpb_bz : packoffset(c51);\n    float4 _660_fa_gi : packoffset(c52);\n    float4 _660_fa_gi_px : packoffset(c53);\n    float4 _660_fa_retro : packoffset(c54);\n    float4 _660_fa_retro_b : packoffset(c55);\n    float4 _660_fa_layers_e : packoffset(c56);\n    float4 _660_fa_layers_f : packoffset(c57);\n    float4 _660_fa_leaf_a : packoffset(c58);\n    float4 _660_fa_leaf_b : packoffset(c59);\n    float4 _660_fa_weather : packoffset(c60);\n    float4 _660_fa_weather2 : packoffset(c61);\n    float4 _660_fa_weather3 : packoffset(c62);\n    float4 _660_fa_weather4 : packoffset(c63);\n    float4 _660_fa_camera_pos_r : packoffset(c64);\n    float4 _660_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2347_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2347_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2347_fa_shadow_info[4] : packoffset(c20);\n    float4 _2347_fa_shadow_split : packoffset(c24);\n    float4 _2347_fa_shadow_cfg : packoffset(c25);\n    float4 _2347_fa_shadow_bias : packoffset(c26);\n    float4 _2347_fa_shadow_eye : packoffset(c27);\n    float4 _2347_fa_shadow_fwd : packoffset(c28);\n    float4 _2347_fa_shadow_lcfg : packoffset(c29);\n    float4 _2347_fa_vsm_win[12] : packoffset(c30);\n    float4 _2347_fa_vsm_ax : packoffset(c42);\n    float4 _2347_fa_vsm_ay : packoffset(c43);\n    float4 _2347_fa_vsm_az : packoffset(c44);\n    float4 _2347_fa_vsm_sel : packoffset(c45);\n    float4 _2347_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6222_dark : packoffset(c0);\n    float _6222_fa_pad0 : packoffset(c0.y);\n    float _6222_fa_pad1 : packoffset(c0.z);\n    float _6222_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6287;\n    if (_660_fa_retro_b.z > 0.5f)\n    {\n        _6287 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6287 = uv;\n    }\n    return _6287;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1609 = _660_fa_cl_info.x < 0.0f;\n    bool _1616;\n    if (!_1609)\n    {\n        _1616 = _660_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1616 = _1609;\n    }\n    bool _1624;\n    if (!_1616)\n    {\n        _1624 = _660_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1624 = _1616;\n    }\n    bool _1631;\n    if (!_1624)\n    {\n        _1631 = _660_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1631 = _1624;\n    }\n    bool _1638;\n    if (!_1631)\n    {\n        _1638 = _660_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1638 = _1631;\n    }\n    if (_1638)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1648 = float4(world_pos, 1.0f);\n    float _1654 = dot(_660_fa_cl_vpw, _1648);\n    if (!(_1654 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1676 = float2(dot(_660_fa_cl_vpx, _1648), dot(_660_fa_cl_vpy, _1648)) / _1654.xx;\n    int _1680 = int(_660_fa_cl_grid.x);\n    int _1684 = int(_660_fa_cl_grid.y);\n    int param = (int(_660_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_660_fa_cl_fwd.xyz, world_pos) + _660_fa_cl_fwd.w, _660_fa_cl_grid.w) / _660_fa_cl_grid.w) * _660_fa_cl_grid.z)), 0, int(_660_fa_cl_info.y) - 1) * _1684) + clamp(int(floor(((_1676.y * 0.5f) + 0.5f) * _660_fa_cl_grid.y)), 0, _1684 - 1)) * _1680)) + clamp(int(floor(((_1676.x * 0.5f) + 0.5f) * _660_fa_cl_grid.x)), 0, _1680 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1760 = fa_cluster_texel(param);\n    return int2(int(_1760.x), int(_1760.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5971 = dot(_660_fa_ct_fwd.xyz, world_pos) + _660_fa_ct_fwd.w;\n    float _5974 = fwidth(_5971);\n    bool _5977 = _660_fa_ct_b.y > 0.5f;\n    bool _5984;\n    if (!_5977)\n    {\n        _5984 = _660_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5984 = _5977;\n    }\n    if (_5984)\n    {\n        fa_rt_slope = min(1.5f * _5974, 0.100000001490116119384765625f * _5971);\n    }\n    fa_cl_ndir = int(_660_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _5999 = fa_cluster_lookup(param);\n    fa_cl_slot = _5999.x;\n    fa_cl_local = _5999.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6271 = fa_linear_to_srgb(param);\n        c = _6271;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6279 = fa_srgb_to_linear(param_1);\n            c = _6279;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _468;\n    if (i.front_facing)\n    {\n        _468 = i.world_normal;\n    }\n    else\n    {\n        _468 = -i.world_normal;\n    }\n    float3 _492 = normalize(i.world_tangent.xyz - (_468 * dot(_468, i.world_tangent.xyz)));\n    float3 _519 = normalize(((_492 * m.x) + ((cross(_468, _492) * i.world_tangent.w) * m.y)) + (_468 * m.z));\n    float3 _522;\n    if (i.front_facing)\n    {\n        _522 = _519;\n    }\n    else\n    {\n        _522 = -_519;\n    }\n    return _522;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _660_fa_env_horizon.w);\n    float param = _660_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6433 = fa_tex_fix(param_2, param_3);\n    float4 _10595 = base_t;\n    _10595.x = _6433.x;\n    _10595.y = _6433.y;\n    _10595.z = _6433.z;\n    base_t = _10595;\n    float4 _6447 = (_10595 * _660_fa_base_color) * i.vertex_color;\n    float3 _10337 = i.world_normal;\n    float2 _10360 = 0.0f.xx;\n    if (_660_fa_maps.z > 0.5f)\n    {\n        float param_4 = _660_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _660_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6482 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6482 * 2.0f) - 1.0f.xxx;\n        bool _6489 = _660_fa_layers_f.w > 0.5f;\n        bool _6496;\n        if (_6489)\n        {\n            _6496 = _660_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6496 = _6489;\n        }\n        if (_6496)\n        {\n            _10360 = m.xy;\n        }\n        else\n        {\n            float3 _6505 = m;\n            float2 _6507 = _6505.xy * _660_fa_maps.x;\n            float3 _10603 = _6505;\n            _10603.x = _6507.x;\n            _10603.y = _6507.y;\n            m = _10603;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10603;\n            _10337 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _660_fa_env_horizon.w);\n    float param_10 = _660_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6537 = fa_tex_fix(param_12, param_13);\n    float4 _10606 = mrt;\n    _10606.x = _6537.x;\n    _10606.y = _6537.y;\n    _10606.z = _6537.z;\n    mrt = _10606;\n    float4 _6567 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _660_fa_env_horizon.w);\n    float param_14 = _660_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6567.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6578 = fa_tex_fix(param_16, param_17);\n    float param_18 = _660_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _660_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6610 = fa_tex_fix(param_20, param_21);\n    float _10342 = _660_fa_layers_a.x;\n    float _10343 = _660_fa_layers_a.y;\n    float _10346 = _660_fa_layers_a.z;\n    float _10345 = _660_fa_layers_b.w;\n    float _10348 = _660_fa_layers_c.x;\n    if (_660_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_660_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10342 *= _6578.y;\n            _10343 *= _6578.z;\n            _10345 *= _6567.w;\n        }\n        if (_660_fa_layers_c.z > 1.5f)\n        {\n            _10346 *= mrt.x;\n            _10348 *= mrt.w;\n        }\n    }\n    Surface _10387 = { _6447.xyz, _6447.w, _10337, clamp(_660_fa_pbr.x * _6537.z, 0.0f, 1.0f), clamp(_660_fa_pbr.y * _6537.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_660_fa_maps.y * (_6578.x - 1.0f)), _660_fa_emissive.xyz + (_660_fa_model_emissive.xyz * _6610), _10342, _10343, _660_fa_layers_b.xyz, _10345, _10346, _660_fa_layers_a.w, _10348, _660_fa_layers_c.y, _660_fa_layers_d.xyz, _660_fa_tr_a.x, _660_fa_tr_a.y, _660_fa_tr_b.xyz, _660_fa_tr_a.z, _660_fa_layers_e.x, _660_fa_layers_e.y, _660_fa_layers_e.z, _660_fa_layers_f.xyz, _660_fa_layers_e.w, _10360 };\n    return _10387;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1840 = rect.zw - rect.xy;\n    float2 _1844 = _1840 * atlas;\n    float2 _1848 = ddx * _1844;\n    float2 _1852 = ddy * _1844;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1840), clamp(0.5f * log2(max(max(dot(_1848, _1848), dot(_1852, _1852)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1885 = _660_fa_counts.y < 0.5f;\n    bool _1892;\n    if (!_1885)\n    {\n        _1892 = _660_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1892 = _1885;\n    }\n    if (_1892)\n    {\n        return;\n    }\n    float3 _1898 = ddx(world_pos);\n    float3 _1901 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1905 = fa_cluster_texel(param);\n    int _1909 = int(_1905.w);\n    if (_1909 < 1)\n    {\n        return;\n    }\n    int _1919 = int(_660_fa_counts.y + 0.5f);\n    int param_1 = _1919;\n    float4 _1923 = fa_light_texel(param_1);\n    float2 _1926 = _1923.yz;\n    int _1930 = int(_1923.w);\n    int param_2 = _1919 + 1;\n    float4 _1935 = fa_light_texel(param_2);\n    float _1936 = _1935.x;\n    int _1942 = int(_660_fa_counts.w + 0.5f) - 1;\n    int _1946 = int(_1905.z);\n    float3 _2211;\n    for (int k = 0; k < _1909; k++)\n    {\n        int _1959 = _1946 + k;\n        int param_3 = _1930 + (_1959 >> 2);\n        int _1976 = (_1919 + 2) + (int(fa_light_texel(param_3)[_1959 & 3]) * 7);\n        int param_4 = _1976 + 6;\n        float4 _1981 = fa_light_texel(param_4);\n        if (((int(_1981.w + 0.5f) >> _1942) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1976;\n        float4 _1996 = fa_light_texel(param_5);\n        int param_6 = _1976 + 1;\n        float4 _2001 = fa_light_texel(param_6);\n        int param_7 = _1976 + 2;\n        float4 _2006 = fa_light_texel(param_7);\n        float3 _2009 = _1996.xyz;\n        float _2014 = dot(_2009, world_pos) + _1996.w;\n        float3 _2016 = _2001.xyz;\n        float _2021 = dot(_2016, world_pos) + _2001.w;\n        float3 _2023 = _2006.xyz;\n        float _2028 = dot(_2023, world_pos) + _2006.w;\n        bool _2033 = abs(_2014) > 0.5f;\n        bool _2041;\n        if (!_2033)\n        {\n            _2041 = abs(_2021) > 0.5f;\n        }\n        else\n        {\n            _2041 = _2033;\n        }\n        bool _2049;\n        if (!_2041)\n        {\n            _2049 = abs(_2028) > 0.5f;\n        }\n        else\n        {\n            _2049 = _2041;\n        }\n        if (_2049)\n        {\n            continue;\n        }\n        float _2064 = clamp(dot(geo_normal, normalize(_2023)) * _1981.z, 0.0f, 1.0f);\n        if (_2064 <= 0.0f)\n        {\n            continue;\n        }\n        float _2084 = (clamp((0.5f - abs(_2028)) * 10.0f, 0.0f, 1.0f) * _2064) * _1981.x;\n        float2 _2092 = float2(_2014 + 0.5f, 0.5f - _2021);\n        float2 _2102 = float2(dot(_2009, _1898), dot(_2016, _1898));\n        float2 _2112 = float2(dot(_2009, _1901), dot(_2016, _1901));\n        int param_8 = _1976 + 5;\n        float4 _2117 = fa_light_texel(param_8);\n        int param_9 = _1976 + 3;\n        float4 _2122 = fa_light_texel(param_9);\n        int param_10 = _1976 + 4;\n        float4 _2127 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2117.xyz;\n        bool _2137 = _2122.z > _2122.x;\n        if (_2137)\n        {\n            float4 param_11 = _2122;\n            float2 param_12 = _2092;\n            float2 param_13 = _1926;\n            float2 param_14 = _2102;\n            float2 param_15 = _2112;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1936 > 0.5f) && (_1936 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2163 = fa_dc_to_linear(param_16);\n                float4 _10438 = tx;\n                _10438.x = _2163.x;\n                _10438.y = _2163.y;\n                _10438.z = _2163.z;\n                tx = _10438;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2084 * tex_a) * _2117.w, 0.0f, 1.0f).xxx);\n        if (_2127.z > _2127.x)\n        {\n            float4 param_17 = _2127;\n            float2 param_18 = _2092;\n            float2 param_19 = _1926;\n            float2 param_20 = _2102;\n            float2 param_21 = _2112;\n            float4 _2207 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1936 > 1.5f)\n            {\n                float3 param_22 = _2207.xyz;\n                float3 _2217 = fa_dc_to_srgb(param_22);\n                _2211 = _2217;\n            }\n            else\n            {\n                _2211 = _2207.xyz;\n            }\n            float3 _2226 = (_2211 * 2.0f) - 1.0f.xxx;\n            float2 _2231 = _2226.xy * _1981.y;\n            float3 _2253 = (normalize(_2009) * _2231.x) + (normalize(_2016) * _2231.y);\n            float3 _2256 = normalize(normal);\n            normal = normalize(lerp(_2256, normalize((_2256 * max(_2226.z, 0.0500000007450580596923828125f)) + (_2253 - (_2256 * dot(_2256, _2253)))), clamp(_2084 * (_2137 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _6945 = ix < org.x;\n    bool _6954;\n    if (!_6945)\n    {\n        _6954 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _6954 = _6945;\n    }\n    bool _6962;\n    if (!_6954)\n    {\n        _6962 = iz < org.y;\n    }\n    else\n    {\n        _6962 = _6954;\n    }\n    bool _6971;\n    if (!_6962)\n    {\n        _6971 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _6971 = _6962;\n    }\n    if (_6971)\n    {\n        return 0.0f;\n    }\n    int _6981 = ((ix & 31) * 32) + (iz & 31);\n    int _6986 = base + (_6981 >> 2);\n    float4 _6997 = fa_light_tex.Load(int3(int2(_6986 & 1023, _6986 >> 10), 0));\n    int _7000 = _6981 & 3;\n    float _7004;\n    if (_7000 == 0)\n    {\n        _7004 = _6997.x;\n    }\n    else\n    {\n        float _7012;\n        if (_7000 == 1)\n        {\n            _7012 = _6997.y;\n        }\n        else\n        {\n            float _7020;\n            if (_7000 == 2)\n            {\n                _7020 = _6997.z;\n            }\n            else\n            {\n                _7020 = _6997.w;\n            }\n            _7012 = _7020;\n        }\n        _7004 = _7012;\n    }\n    return float(y < (_7004 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_660_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7050 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7055 = _7050.xz - 0.5f.xx;\n    float2 _7058 = floor(_7055);\n    float2 _7062 = _7055 - _7058;\n    int _7066 = int(_7058.x);\n    int _7070 = int(_7058.y);\n    int _7074 = int(_660_fa_weather3.x);\n    int2 _7082 = int2(int(_660_fa_weather3.y), int(_660_fa_weather3.z));\n    int param = _7066;\n    int param_1 = _7070;\n    float _7090 = _7050.y;\n    float param_2 = _7090;\n    int param_3 = _7074;\n    int2 param_4 = _7082;\n    int _7098 = _7066 + 1;\n    int param_5 = _7098;\n    int param_6 = _7070;\n    float param_7 = _7090;\n    int param_8 = _7074;\n    int2 param_9 = _7082;\n    int _7112 = _7070 + 1;\n    int param_10 = _7066;\n    int param_11 = _7112;\n    float param_12 = _7090;\n    int param_13 = _7074;\n    int2 param_14 = _7082;\n    int param_15 = _7098;\n    int param_16 = _7112;\n    float param_17 = _7090;\n    int param_18 = _7074;\n    int2 param_19 = _7082;\n    float _7142 = _7062.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7142), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7142), _7062.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _660_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6732 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6742 = _6732 + dot(_6732, _6732.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6742.x + _6742.y) * _6742.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6756 = floor(p);\n    float2 _6759 = frac(p);\n    float2 _6767 = (_6759 * _6759) * (3.0f.xx - (_6759 * 2.0f));\n    float2 _6772 = mod(_6756, period.xx);\n    float2 _6779 = mod(_6756 + 1.0f.xx, period.xx);\n    float2 param = _6772;\n    float2 param_1 = float2(_6779.x, _6772.y);\n    float _6791 = _6767.x;\n    float2 param_2 = float2(_6772.x, _6779.y);\n    float2 param_3 = _6779;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6791), lerp(fa_hash21(param_2), fa_hash21(param_3), _6791), _6767.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6834 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6834 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6842 = xz * 3.0f;\n    float2 _6848 = mod(floor(_6842), 3840.0f.xx);\n    float2 param = _6848 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6866 = frac(_6842) - 0.5f.xx;\n    float2 param_1 = _6848 + 3.0f.xx;\n    float2 param_2 = _6848 + 29.0f.xx;\n    float2 _6884 = _6866 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6848 + 17.0f.xx;\n    float _6896 = frac((_660_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _6899 = length(_6884);\n    float _6904 = _6899 - (_6896 * 0.3499999940395355224609375f);\n    return (_6884 / max(_6899, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_6904 * 70.0f) * (((1.0f - _6896) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_6904)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6866.x), abs(_6866.y))))) * _6834);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _7158 = clamp(_660_fa_weather.x, 0.0f, 1.0f);\n    float wet = _7158;\n    float _7162 = clamp(_660_fa_weather.y, 0.0f, 1.0f);\n    float snow = _7162;\n    float _7166 = clamp(_660_fa_weather.w, 0.0f, 1.0f);\n    float pud = _7166;\n    if (((_7158 <= 0.0f) && (_7162 <= 0.0f)) && (_7166 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7184 = 1.0f - fa_shelter(param);\n    float _7186 = wet;\n    float _7187 = _7186 * _7184;\n    wet = _7187;\n    float _7189 = snow;\n    float _7190 = _7189 * _7184;\n    snow = _7190;\n    float _7192 = pud;\n    float _7193 = _7192 * _7184;\n    pud = _7193;\n    if (((_7187 <= 0.0f) && (_7190 <= 0.0f)) && (_7193 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7208 = s.normal;\n    float _7212 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7208).y);\n    float _7215 = s.metallic;\n    float _7217 = 1.0f - clamp(_7215, 0.0f, 1.0f);\n    float _7221 = 1.0f - _7212;\n    float _7222 = wet * _7221;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7222) * _7217));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7222);\n    float _7245 = (0.300000011920928955078125f * _7222) * _7217;\n    if (_7245 > s.clearcoat)\n    {\n        s.clearcoat = _7245;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7258;\n    if (pud > 0.0f)\n    {\n        _7258 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7258 = 0.0f;\n    }\n    if (_7258 > 0.0f)\n    {\n        float2 _7276 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7276 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7276 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7310 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7258) * _7221;\n        if (_7310 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7310.xxx);\n            float _7325 = clamp(_660_fa_weather2.x, 0.0f, 1.0f);\n            if (_7325 > 0.0f)\n            {\n                float2 param_5 = _7276;\n                float param_6 = _7325;\n                float param_7 = fa_footprint;\n                float2 _7337 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7337.x, 0.0f, _7337.y) * _7310);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7310));\n            s.metallic *= (1.0f - _7310);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7310);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7310);\n            s.clearcoat = max(s.clearcoat, _7310);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_660_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7212 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7221;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7212);\n    s.clearcoat *= _7221;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _8045 = float(3 << rootLevel);\n    float span = _8045;\n    float3 _8051 = floor(rel / _8045.xxx);\n    bool _8054 = any(bool3(_8051.x < 0.0f.xxx.x, _8051.y < 0.0f.xxx.y, _8051.z < 0.0f.xxx.z));\n    bool _8062;\n    if (!_8054)\n    {\n        _8062 = any(bool3(_8051.x >= dims.x, _8051.y >= dims.y, _8051.z >= dims.z));\n    }\n    else\n    {\n        _8062 = _8054;\n    }\n    if (_8062)\n    {\n        return 0;\n    }\n    int _8082 = int((_8051.x + (dims.x * (_8051.y + (dims.y * _8051.z)))) + 0.5f);\n    int param = base + (_8082 / 4);\n    int code = int(fa_light_texel(param)[_8082 & 3]);\n    float3 org = _8051 * span;\n    int _8100 = rootLevel + 2;\n    for (int k = 0; (k < _8100) && (code > 0); k++)\n    {\n        float _8113 = span;\n        float _8114 = _8113 * 0.5f;\n        span = _8114;\n        float3 _8116 = org;\n        float3 _8121 = step(_8116 + _8114.xxx, rel);\n        org = _8116 + (_8121 * _8114);\n        int _8139 = int(((_8121.x + (2.0f * _8121.y)) + (4.0f * _8121.z)) + 0.5f);\n        int param_1 = (base + code) + (_8139 / 4);\n        code = int(fa_light_texel(param_1)[_8139 & 3]);\n    }\n    int _8156;\n    if (code < 0)\n    {\n        _8156 = -code;\n    }\n    else\n    {\n        _8156 = 0;\n    }\n    return _8156;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5468_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5468_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5429 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5432 = _5429.x;\n    float _5434 = _5429.z;\n    float2 e = float2(_5432, _5434);\n    if (_5429.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5434)) * ((_5432 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5432)) * ((_5434 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _8171 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8179 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8187 = fa_light_texel(param_2);\n    float _8191 = max(_8171.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8199 = (fa_world_pos - _8171.xyz) / _8191.xxx;\n    int _8206 = region + int(_8187.x + 0.5f);\n    int param_3 = _8206;\n    float3 param_4 = _8199;\n    float3 param_5 = _8179.xyz;\n    int param_6 = int(_8179.w + 0.5f);\n    int _8220 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8220 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _8234 = _8199 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _8238 = _8206 + _8220;\n    int param_7 = _8238;\n    float4 _8240 = fa_light_texel(param_7);\n    bool _8244 = _8240.x < 0.0f;\n    int _8247;\n    if (_8244)\n    {\n        _8247 = min(int(_8240.y + 0.5f), 8);\n    }\n    else\n    {\n        _8247 = 1;\n    }\n    float _8261 = 0.3257350027561187744140625f * n.y;\n    float _8265 = 0.3257350027561187744140625f * n.z;\n    float _8269 = 0.3257350027561187744140625f * n.x;\n    float _8276 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8283 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8292 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8299 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8312 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _8322 = 8 + int(_8187.w);\n    int _8334;\n    float _8490;\n    float _8503;\n    float _8517;\n    for (int i = 0; i < _8247; i++)\n    {\n        if (_8244)\n        {\n            int param_8 = (_8238 + 1) + (i / 4);\n            _8334 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8334 = _8220;\n        }\n        float4 brick = _8240;\n        if (_8244)\n        {\n            int param_9 = _8206 + _8334;\n            brick = fa_light_texel(param_9);\n        }\n        int _8367 = int(brick.x + 0.5f);\n        int _8370 = _8367 & 15;\n        float _8374 = float(1 << _8370);\n        bool _8377 = !_8244;\n        bool _8383;\n        if (_8377)\n        {\n            _8383 = (_8367 & 16) != 0;\n        }\n        else\n        {\n            _8383 = _8377;\n        }\n        bool _8387 = (_8367 & 32) != 0;\n        float3 spot = _8199;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_8244)\n        {\n            float3 _8396 = spot;\n            float3 _8405 = clamp(_8396, brick.yzw, brick.yzw + (3.0f * _8374).xxx);\n            float _8412 = 1.0f - (length(_8396 - _8405) / _8374);\n            within = _8412;\n            spot = _8405;\n            if (!(_8412 > 0.0f))\n            {\n                continue;\n            }\n            float _8422 = 1.0f - within;\n            pull = within / max(_8422 * _8422, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _8191 * _8374;\n            info.x = float(_8370);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _8449 = (spot - brick.yzw) / _8374.xxx;\n        float3 _8452 = floor(_8449);\n        float3 _8453 = clamp(_8452, 0.0f.xxx, 2.0f.xxx);\n        float3 _8458 = clamp(_8449 - _8453, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _8322; k++)\n        {\n            float _8476 = float(k & 1);\n            float _8480 = float((k >> 1) & 1);\n            float _8484 = float((k >> 2) & 1);\n            if (_8476 > 0.5f)\n            {\n                _8490 = _8458.x;\n            }\n            else\n            {\n                _8490 = 1.0f - _8458.x;\n            }\n            if (_8480 > 0.5f)\n            {\n                _8503 = _8458.y;\n            }\n            else\n            {\n                _8503 = 1.0f - _8458.y;\n            }\n            if (_8484 > 0.5f)\n            {\n                _8517 = _8458.z;\n            }\n            else\n            {\n                _8517 = 1.0f - _8458.z;\n            }\n            float w = (_8490 * _8503) * _8517;\n            float3 _8531 = _8453 + float3(_8476, _8480, _8484);\n            int _8544 = int(((_8531.x + (4.0f * _8531.y)) + (16.0f * _8531.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_8206 + _8334) + 1) + (_8544 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _8564 = int(blocks[_8544 & 3]);\n            if (_8564 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_8564 < 0))\n            {\n                continue;\n            }\n            float2 _8591 = float2(float(_8564 % 102) * 10.0f, 1024.0f + (float(_8564 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_8387)\n            {\n                float2 param_11 = _8591 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _8614 = ((_8234 - (brick.yzw + (_8531 * _8374))) * _8191) - moved;\n            float _8617 = length(_8614);\n            if (_8617 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _8626 = _8614 / _8617.xxx;\n                float _8633 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_8626, n)) * 0.5f);\n                w *= (_8633 * _8633);\n                if (!_8383)\n                {\n                    float3 param_12 = _8626;\n                    float2 param_13 = (_8591 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _8654 = fa_gi_fetch(param_13);\n                    float _8661 = min(_8617 / _8187.y, 1.0f);\n                    float _8664 = _8654.x;\n                    if (_8661 > _8664)\n                    {\n                        float _8677 = max(_8654.y - (_8664 * _8664), 0.0f);\n                        float _8682 = _8661 - _8664;\n                        float _8691 = _8677 / max(_8677 + (_8682 * _8682), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_8691 * _8691) * _8691);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _8591 + float2(0.5f, 10.5f);\n            float4 _8711 = fa_gi_fetch(param_14);\n            float2 param_15 = _8591 + float2(1.5f, 10.5f);\n            float4 _8716 = fa_gi_fetch(param_15);\n            float2 param_16 = _8591 + float2(2.5f, 10.5f);\n            float4 _8721 = fa_gi_fetch(param_16);\n            float2 param_17 = _8591 + float2(3.5f, 10.5f);\n            float4 _8726 = fa_gi_fetch(param_17);\n            float2 param_18 = _8591 + float2(4.5f, 10.5f);\n            float4 _8731 = fa_gi_fetch(param_18);\n            float2 param_19 = _8591 + float2(5.5f, 10.5f);\n            float4 _8736 = fa_gi_fetch(param_19);\n            float2 param_20 = _8591 + float2(6.5f, 10.5f);\n            here += ((((((((((_8711.xyz * 0.2820948064327239990234375f) + (float3(_8711.w, _8716.xy) * _8261)) + (float3(_8716.zw, _8721.x) * _8265)) + (_8721.yzw * _8269)) + (_8726.xyz * _8276)) + (float3(_8726.w, _8731.xy) * _8283)) + (float3(_8731.zw, _8736.x) * _8292)) + (_8736.yzw * _8299)) + (fa_gi_fetch(param_20).xyz * _8312)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _8827 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_8827 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_8827 / total));\n        weights += _8827;\n        if (_8377 || (_8827 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_8452, 1.0f.xxx), 2.0f);\n        }\n        if (_8244 && (_8827 > strongest))\n        {\n            strongest = _8827;\n            spacing = _8191 * _8374;\n            info.x = float(_8370);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _8187.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _8901 = !moving;\n    bool _8908;\n    if (_8901)\n    {\n        _8908 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _8908 = _8901;\n    }\n    if (_8908)\n    {\n        return;\n    }\n    float4 _8913 = slot;\n    float _8915 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _8913;\n    spacing = _8915;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _8924 = left * layer.w;\n    bool _8927 = !(left > 0.001000000047497451305389404296875f);\n    bool _8934;\n    if (!_8927)\n    {\n        _8934 = !(_8924 > 0.0f);\n    }\n    else\n    {\n        _8934 = _8927;\n    }\n    if (_8934)\n    {\n        return;\n    }\n    acc += (layer.xyz * _8924);\n    left -= _8924;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _8952 = int(_660_fa_gi_px.y + 0.5f);\n    int _8957 = int(_660_fa_gi_px.z + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _8957) && (i < 8); i++)\n    {\n        int param = _8952;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _9000 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _9000;\n        if (!(_9000.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_8957 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_660_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5409 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5409;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_660_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5525 = (1.0f - _660_fa_rpa_tile.w) - _660_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5530 = _660_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5525 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5530)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _660_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5525;\n            }\n        }\n        else\n        {\n            amb = _660_fa_ambient.xyz * _5525;\n        }\n    }\n    bool _5581 = _660_fa_rpa_tile.w > 0.0f;\n    if (_5581)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _660_fa_rpa_tile.xy;\n            float param_4 = _660_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _660_fa_rpa_tile.w);\n        }\n    }\n    bool _5612 = _660_fa_rpb_tile.w > 0.0f;\n    if (_5612)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _660_fa_rpb_tile.xy;\n            float param_7 = _660_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _660_fa_rpb_tile.w);\n        }\n    }\n    if ((_5530 || _5581) || _5612)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _7426 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _7431 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _7436 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _7441 = fa_light_texel(param_3);\n    bool _7444 = _7441.z < 0.5f;\n    bool _7452;\n    if (!_7444)\n    {\n        _7452 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _7452 = _7444;\n    }\n    if (_7452)\n    {\n        return 0.0f.xxx;\n    }\n    float _7459 = max(_7426.w, 9.9999997473787516355514526367188e-05f);\n    float3 _7462 = _7431.xyz;\n    float3 _7466 = _7426.xyz;\n    float3 _7470 = (fa_world_pos - _7466) / _7459.xxx;\n    float3 _7479 = min(_7470 + 0.5f.xxx, (_7462 - 0.5f.xxx) - _7470);\n    float _7488 = min(_7479.x, min(_7479.y, _7479.z));\n    if (!(_7488 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7503 = _7462 - 1.0f.xxx;\n    float3 _7504 = clamp(_7470, 0.0f.xxx, _7503);\n    float3 _7512 = min(floor(_7504), max(_7462 - 2.0f.xxx, 0.0f.xxx));\n    float3 _7516 = _7504 - _7512;\n    float3 _7528 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _7459));\n    int _7533 = int(_7436.y + 0.5f);\n    float _7538 = 0.3257350027561187744140625f * n.y;\n    float _7542 = 0.3257350027561187744140625f * n.z;\n    float _7546 = 0.3257350027561187744140625f * n.x;\n    float _7553 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _7560 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _7569 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _7576 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _7589 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _7596 = 8 + int(_7441.w);\n    float _7623;\n    float _7636;\n    float _7650;\n    for (int k = 0; k < _7596; k++)\n    {\n        float _7609 = float(k & 1);\n        float _7613 = float((k >> 1) & 1);\n        float _7617 = float((k >> 2) & 1);\n        if (_7609 > 0.5f)\n        {\n            _7623 = _7516.x;\n        }\n        else\n        {\n            _7623 = 1.0f - _7516.x;\n        }\n        if (_7613 > 0.5f)\n        {\n            _7636 = _7516.y;\n        }\n        else\n        {\n            _7636 = 1.0f - _7516.y;\n        }\n        if (_7617 > 0.5f)\n        {\n            _7650 = _7516.z;\n        }\n        else\n        {\n            _7650 = 1.0f - _7516.z;\n        }\n        float _7660 = (_7623 * _7636) * _7650;\n        if (!(_7660 > 0.0f))\n        {\n            continue;\n        }\n        float3 _7673 = min(_7512 + float3(_7609, _7613, _7617), _7503);\n        int _7693 = int(((_7436.x + _7673.x) + (_7431.x * (_7673.y + (_7431.y * _7673.z)))) + 0.5f);\n        float2 _7707 = float2(float(_7693 % _7533) * 10.0f, 1024.0f + (float(_7693 / _7533) * 11.0f));\n        float2 param_4 = _7707 + float2(9.5f, 10.5f);\n        float4 _7715 = fa_gi_fetch(param_4);\n        bool _7718 = _7715.y < 0.5f;\n        bool _7727;\n        if (!_7718)\n        {\n            _7727 = _7715.x > _7441.y;\n        }\n        else\n        {\n            _7727 = _7718;\n        }\n        if (_7727)\n        {\n            continue;\n        }\n        float3 _7739 = _7528 - (_7466 + (_7673 * _7459));\n        float _7742 = length(_7739);\n        float3 _7748 = _7739 / max(_7742, 9.9999997473787516355514526367188e-05f).xxx;\n        float _7758 = max(9.9999997473787516355514526367188e-05f, (dot(-_7748, n) + 1.0f) * 0.5f);\n        float w = _7660 * (_7758 * _7758);\n        float3 param_5 = _7748;\n        float2 param_6 = (_7707 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _7778 = fa_gi_fetch(param_6);\n        float _7785 = _7742 / max(_7436.z, 9.9999997473787516355514526367188e-05f);\n        float _7788 = _7778.x;\n        if (_7785 > _7788)\n        {\n            float _7801 = max(_7778.y - (_7788 * _7788), 0.0f);\n            float _7806 = _7785 - _7788;\n            float _7815 = _7801 / max(_7801 + (_7806 * _7806), 9.9999999600419720025001879548654e-13f);\n            w *= ((_7815 * _7815) * _7815);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _7707 + float2(0.5f, 10.5f);\n        float2 param_8 = _7707 + float2(1.5f, 10.5f);\n        float2 param_9 = _7707 + float2(2.5f, 10.5f);\n        float2 param_10 = _7707 + float2(3.5f, 10.5f);\n        float2 param_11 = _7707 + float2(4.5f, 10.5f);\n        float2 param_12 = _7707 + float2(5.5f, 10.5f);\n        float2 param_13 = _7707 + float2(6.5f, 10.5f);\n        float2 param_14 = _7707 + float2(7.5f, 10.5f);\n        float2 param_15 = _7707 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _7538)) + (fa_gi_fetch(param_9).xyz * _7542)) + (fa_gi_fetch(param_10).xyz * _7546)) + (fa_gi_fetch(param_11).xyz * _7553)) + (fa_gi_fetch(param_12).xyz * _7560)) + (fa_gi_fetch(param_13).xyz * _7569)) + (fa_gi_fetch(param_14).xyz * _7576)) + (fa_gi_fetch(param_15).xyz * _7589)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_7488 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _7942;\n    if (_660_fa_gi.z > 0.5f)\n    {\n        _7942 = _7441.x;\n    }\n    else\n    {\n        _7942 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_7436.w * _7942);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _7962 = _660_fa_stereo_px.x > 0.0f;\n    bool _7970;\n    if (_7962)\n    {\n        _7970 = gl_FragCoord.x >= _660_fa_stereo_px.x;\n    }\n    else\n    {\n        _7970 = _7962;\n    }\n    float4 _7971;\n    if (_7970)\n    {\n        _7971 = _660_fa_camera_pos_r;\n    }\n    else\n    {\n        _7971 = _660_fa_camera_pos;\n    }\n    float3 _7983 = normalize(_7971.xyz - fa_world_pos);\n    int _7988 = int(_660_fa_gi.x + 0.5f);\n    int _7993 = int(_660_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _7993) && (k < 8); k++)\n    {\n        int param = _7988 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _7983;\n        float3 _8018 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8023 = param_3 * left;\n        acc += (_8018 * _8023);\n        left -= _8023;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _9301 = 1.0f - fa_pv_cover;\n    float left = _9301;\n    if ((_660_fa_gi.y > 0.5f) && (_9301 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _9316 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _9316;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_660_fa_gi_px.x > 0.5f)\n    {\n        float4 _9357 = float4(fa_world_pos, 1.0f);\n        float2 _9376 = float2(dot(_660_fa_ct_vpx, _9357), dot(_660_fa_ct_vpy, _9357)) / max(dot(_660_fa_ct_vpw, _9357), 9.9999997473787516355514526367188e-05f).xx;\n        float _9385;\n        if (_660_fa_ct_a.y > 0.5f)\n        {\n            _9385 = (_9376.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9385 = 0.5f - (_9376.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_9376.x * 0.5f) + 0.5f, _9385) * _660_fa_ct_a.zw), int2(0, 0), int2(_660_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_660_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _660_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_660_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_660_fa_cl_info.x) + int(_660_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_660_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5939;\n    if (fa_lm.z > 0.5f)\n    {\n        _5939 = 0.0f;\n    }\n    else\n    {\n        _5939 = (1.0f - clamp(_660_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _5952 = _5939 < 1.0f;\n    bool _5958;\n    if (_5952)\n    {\n        int param = li;\n        _5958 = fa_light_baked(param);\n    }\n    else\n    {\n        _5958 = _5952;\n    }\n    return _5958 ? _5939 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _838 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _851 = (c - (ru * hx)) - p;\n        float3 _857 = ru * (2.0f * hx);\n        float _863 = max(dot(_857, _857), 9.9999999392252902907785028219223e-09f);\n        float _867 = dot(_851, _857);\n        float t = clamp((-_867) / _863, 0.0f, 1.0f);\n        if (_838)\n        {\n            float _882 = dot(r, _857);\n            float _888 = _863 - (_882 * _882);\n            if (abs(_888) > (9.9999997473787516355514526367188e-06f * _863))\n            {\n                t = clamp(((dot(r, _851) * _882) - _867) / _888, 0.0f, 1.0f);\n            }\n        }\n        return (p + _851) + (_857 * t);\n    }\n    float3 q = p;\n    float _920 = dot(r, axis);\n    bool _928;\n    if (_838)\n    {\n        _928 = abs(_920) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _928 = _838;\n    }\n    if (_928)\n    {\n        float _938 = dot(c - p, axis) / _920;\n        if (_938 > 0.0f)\n        {\n            q = p + (r * _938);\n        }\n    }\n    float3 _951 = q - c;\n    float2 xy = float2(dot(_951, ru), dot(_951, uu));\n    if (shape > 0.5f)\n    {\n        float _966 = length(xy);\n        if (_966 > hx)\n        {\n            xy *= (hx / _966);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _719_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _719_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _758 = dot(d, right);\n    float _762 = dot(d, up);\n    float _773;\n    if (((_758 * _758) + (_762 * _762)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _773 = atan2(_762, _758) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _773 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_773 - floor(_773)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _534 = abs(d);\n    float _536 = _534.x;\n    float _538 = _534.y;\n    bool _539 = _536 >= _538;\n    bool _547;\n    if (_539)\n    {\n        _547 = _536 >= _534.z;\n    }\n    else\n    {\n        _547 = _539;\n    }\n    int _548;\n    if (_547)\n    {\n        _548 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _562;\n        if (_538 >= _534.z)\n        {\n            _562 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _562 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _548 = _562;\n    }\n    return _548;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1004 = fa_light_base(param);\n    bool _1008 = _660_fa_ambient.w > 4.5f;\n    int param_1 = _1004;\n    float4 _1012 = fa_light_texel(param_1);\n    int param_2 = _1004 + 1;\n    float4 _1017 = fa_light_texel(param_2);\n    float _1020 = _1017.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1031 = _1008 && (_1020 > 2.5f);\n    fa_light_is_area = _1031;\n    bool _1033 = _1020 < 0.5f;\n    float3 l;\n    if (_1033)\n    {\n        l = normalize(_1012.xyz);\n        if (_1008)\n        {\n            int param_3 = _1004 + 6;\n            float4 _1047 = fa_light_texel(param_3);\n            if (_1047.z > 0.5f)\n            {\n                int param_4 = _1004 + 4;\n                float4 _1057 = fa_light_texel(param_4);\n                int param_5 = _1004 + 5;\n                float4 _1062 = fa_light_texel(param_5);\n                float2 param_6 = _1047.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1057.xyz) * _1057.w, (-dot(world_pos, _1062.xyz)) * _1062.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1092 = _1012.xyz;\n        float3 _1094 = _1092 - world_pos;\n        float3 to_light = _1094;\n        float _1097 = length(_1094);\n        float reach = _1097;\n        bool front = true;\n        if (_1031)\n        {\n            int param_8 = _1004 + 7;\n            reach = max(_1097 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1004 + 4;\n            float4 _1121 = fa_light_texel(param_9);\n            int param_10 = _1004 + 5;\n            float4 _1126 = fa_light_texel(param_10);\n            int param_11 = _1004 + 6;\n            float4 _1131 = fa_light_texel(param_11);\n            float _1132 = _1131.w;\n            int param_12 = _1004 + 2;\n            float3 _1139 = normalize(fa_light_texel(param_12).xyz);\n            bool _1141 = _1132 > 1.5f;\n            bool _1149;\n            if (!_1141)\n            {\n                _1149 = dot(_1139, to_light) < 0.0f;\n            }\n            else\n            {\n                _1149 = _1141;\n            }\n            front = _1149;\n            float3 r = 0.0f.xxx;\n            bool _1155 = _660_fa_stereo_px.x > 0.0f;\n            bool _1166;\n            if (_1155)\n            {\n                _1166 = gl_FragCoord.x >= _660_fa_stereo_px.x;\n            }\n            else\n            {\n                _1166 = _1155;\n            }\n            float4 _1167;\n            if (_1166)\n            {\n                _1167 = _660_fa_camera_pos_r;\n            }\n            else\n            {\n                _1167 = _660_fa_camera_pos;\n            }\n            float3 _1180 = _1167.xyz - world_pos;\n            bool _1184 = dot(n, n) > 0.5f;\n            bool _1192;\n            if (_1184)\n            {\n                _1192 = dot(_1180, _1180) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1192 = _1184;\n            }\n            if (_1192)\n            {\n                r = reflect(-normalize(_1180), normalize(n));\n            }\n            float3 param_13 = _1092;\n            float3 param_14 = _1139;\n            float3 param_15 = _1121.xyz;\n            float3 param_16 = _1126.xyz;\n            float param_17 = _1121.w;\n            float param_18 = _1126.w;\n            float param_19 = _1132;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1228 = length(to_light);\n        dist = _1228;\n        l = to_light / max(_1228, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1242 = reach / max(_1012.w, 0.001000000047497451305389404296875f);\n        float _1248 = clamp(1.0f - (_1242 * _1242), 0.0f, 1.0f);\n        float _1250;\n        if (front)\n        {\n            _1250 = _1248 * _1248;\n        }\n        else\n        {\n            _1250 = 0.0f;\n        }\n        atten = _1250;\n        bool _1261 = _1020 < 2.5f;\n        if ((_1020 > 1.5f) && _1261)\n        {\n            int param_22 = _1004 + 2;\n            float4 _1269 = fa_light_texel(param_22);\n            float _1279 = _1269.w;\n            int param_23 = _1004 + 3;\n            float4 _1284 = fa_light_texel(param_23);\n            float _1285 = _1284.x;\n            float cos_inner = _1285;\n            if (_1285 > 1.5f)\n            {\n                cos_inner = lerp(_1279, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1279, cos_inner, dot(-l, normalize(_1269.xyz)));\n        }\n        if (_1008 && (_1020 < 1.5f))\n        {\n            int param_24 = _1004 + 6;\n            float4 _1309 = fa_light_texel(param_24);\n            if (_1309.z > 0.5f)\n            {\n                float3 _1317 = -to_light;\n                int param_25 = _1004 + 4;\n                int param_26 = _1004 + 5;\n                float3 _1331 = fa_light_texel(param_25).xyz;\n                float3 _1335 = fa_light_texel(param_26).xyz;\n                float3 _1344 = float3(dot(_1317, _1331), dot(_1317, _1335), dot(_1317, cross(_1331, _1335)));\n                float3 param_27 = _1344;\n                int _1348 = fa_cube_face(param_27);\n                int param_28 = _1348;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1375 = float2(dot(_1344, cross(param_29, param_30)), dot(_1344, param_30)) / max(dot(_1344, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1379 = _1348 / 3;\n                float2 param_31 = _1309.xy + (float2(float(_1348 - (_1379 * 3)), float(_1379)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1375.x), 0.5f - (0.5f * _1375.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1004 + 7;\n            float4 _1409 = fa_light_texel(param_33);\n            if (_1409.z > 0.5f)\n            {\n                int param_34 = _1004 + 2;\n                int param_35 = _1004 + 4;\n                int param_36 = _1004 + 5;\n                float2 param_37 = _1409.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1008 && _1261)\n            {\n                int param_42 = _1004 + 6;\n                float4 _1456 = fa_light_texel(param_42);\n                int param_43 = _1004 + 7;\n                float4 _1461 = fa_light_texel(param_43);\n                bool _1464 = _1456.z > 0.5f;\n                bool _1471;\n                if (!_1464)\n                {\n                    _1471 = _1461.z > 0.5f;\n                }\n                else\n                {\n                    _1471 = _1464;\n                }\n                if (_1471)\n                {\n                    int param_44 = _1004 + 2;\n                    float4 _1478 = fa_light_texel(param_44);\n                    float3 _1482 = normalize(_1478.xyz);\n                    int param_45 = _1004 + 4;\n                    float4 _1487 = fa_light_texel(param_45);\n                    int param_46 = _1004 + 5;\n                    float4 _1492 = fa_light_texel(param_46);\n                    if (_1464)\n                    {\n                        float3 _1500 = -to_light;\n                        float _1507 = _1478.w;\n                        float _1523 = 0.5f / max(dot(_1500, _1482) * (sqrt(max(1.0f - (_1507 * _1507), 0.0f)) / max(_1507, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1456.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1500, _1487.xyz) * _1523), 0.5f - (dot(_1500, _1492.xyz) * _1523));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1461.z > 0.5f)\n                    {\n                        float2 param_49 = _1461.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1482;\n                        float3 param_52 = _1487.xyz;\n                        float3 param_53 = _1492.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10291 = _1017.xyz * atten;\n    if (_1008)\n    {\n        _10291 *= fa_light_tint;\n    }\n    int _1591;\n    if (_1033)\n    {\n        _1591 = 0;\n    }\n    else\n    {\n        _1591 = ((_1020 > 1.5f) && (_1020 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10302 = { l, _10291, atten, 1.0f, dist, _1591 };\n    return _10302;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4952 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4955 = _4952.w > 0.5f;\n    bool _4965;\n    if (_4955)\n    {\n        _4965 = abs(d - _4952.x) <= tol;\n    }\n    else\n    {\n        _4965 = _4955;\n    }\n    if (_4965)\n    {\n        best = min(best, mod(floor(_4952.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3182 = int(face.y + 0.5f);\n    int _3193 = 32 >> _3182;\n    int _3196 = 32 >> ((want < _3182) ? _3182 : want);\n    int n = _3196;\n    float2 _3208 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3220 = int2(clamp(floor(_3208 * float(_3196)), 0.0f.xx, float(_3196 - 1).xx));\n    int2 page = _3220;\n    int _3238 = (((((_3193 * _3193) - (_3196 * _3196)) * 4) / 3) + (_3220.y * _3196)) + _3220.x;\n    int param = int(face.x + 0.5f) + (_3238 >> 2);\n    float4 _3248 = fa_light_texel(param);\n    int _3251 = _3238 & 3;\n    float _3255;\n    if (_3251 == 0)\n    {\n        _3255 = _3248.x;\n    }\n    else\n    {\n        float _3263;\n        if (_3251 == 1)\n        {\n            _3263 = _3248.y;\n        }\n        else\n        {\n            float _3271;\n            if (_3251 == 2)\n            {\n                _3271 = _3248.z;\n            }\n            else\n            {\n                _3271 = _3248.w;\n            }\n            _3263 = _3271;\n        }\n        _3255 = _3263;\n    }\n    if (_3255 < 0.5f)\n    {\n        return -1;\n    }\n    int _3290 = int(_3255 + 0.5f);\n    int _3294 = (_3290 >> 14) & 15;\n    int _3296 = 32 >> _3294;\n    n = _3296;\n    float _3299 = float(_3296);\n    page = int2(clamp(floor(_3208 * _3299), 0.0f.xx, float(_3296 - 1).xx));\n    int _3311 = (_3290 & 16383) - 1;\n    int _3316 = int(_2347_fa_vsm_az.w + 0.5f);\n    float _3327 = ((2.0f * face.z) * q.z) / (_3299 * 128.0f);\n    float _3332;\n    if (biases.y > 0.0f)\n    {\n        _3332 = biases.y;\n    }\n    else\n    {\n        _3332 = 1.5f * _3327;\n    }\n    float3 _3346 = q + (dq * _3332);\n    float _3354 = _3346.z;\n    int _3374 = _3311 / _3316;\n    float2 _3384 = float2(float(_3311 - (_3374 * _3316)), float(_3374)) * 136.0f;\n    uv = ((_3384 + 4.0f.xx) + clamp(((((_3346.xy / ((2.0f * face.z) * max(_3354, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2347_fa_vsm_atlas.xy;\n    rect = float4((_3384 + 0.5f.xx) / _2347_fa_vsm_atlas.xy, (_3384 + 135.5f.xx) / _2347_fa_vsm_atlas.xy);\n    float _3414;\n    if (biases.x > 0.0f)\n    {\n        _3414 = biases.x;\n    }\n    else\n    {\n        _3414 = 1.5f * _3327;\n    }\n    z = float4(_3354 - (_3414 * (1.0f + (0.5f * biases.z))), _3327, (_3327 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3290 >> 18);\n    return _3294;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2394 = fa_shadow_depth(param, param_1);\n    float _2398;\n    if (conv.x < 0.5f)\n    {\n        _2398 = _2394;\n    }\n    else\n    {\n        _2398 = (conv.y * conv.z) / (conv.z - (_2394 * (conv.z - conv.y)));\n    }\n    return _2398;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2296;\n    if (gl_FragCoord.x >= _660_fa_stereo_px.x)\n    {\n        _2296 = _660_fa_stereo_px.x;\n    }\n    else\n    {\n        _2296 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2296, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2444 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2450 = float2(cos(_2444), sin(_2444));\n    float2 dir = _2450;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2459;\n        if (k < 0.0f)\n        {\n            _2459 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2459 = k;\n        }\n        float _2482 = clamp((_2459 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2500 = sqrt((float(i) + 0.5f) * 0.0625f) * _2482;\n            float2 param_3 = uv + (dir * (_2347_fa_shadow_bias.zw * _2500));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2514 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2514 < (zr - (_2500 * plane)))\n            {\n                sum += _2514;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2542 = sum / cnt;\n        float _2552;\n        if (k < 0.0f)\n        {\n            _2552 = (-k) / max(_2542, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2552 = k;\n        }\n        fa_shadow_want = ((max(zr - _2542, 0.0f) * unit) * _2552) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2450;\n    }\n    float lit = 0.0f;\n    int _2586 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2586; i_1++)\n    {\n        float _2605 = sqrt((float(i_1) + 0.5f) / float(_2586)) * radius;\n        float2 param_7 = uv + (dir * (_2347_fa_shadow_bias.zw * _2605));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2605 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2586);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3448 = _660_fa_pbr.z < 0.5f;\n    bool _3455;\n    if (!_3448)\n    {\n        _3455 = _2347_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3455 = _3448;\n    }\n    if (_3455)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2347_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3468 = fa_light_texel(param);\n    float _3469 = _3468.x;\n    if (_3469 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3478 = int(_3469 + 0.5f);\n    int param_1 = _3478;\n    float4 _3482 = fa_light_texel(param_1);\n    int param_2 = _3478 + 1;\n    float4 _3487 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3490 = _3482.y;\n    if (_3490 > 0.0f)\n    {\n        float _3507 = 1.0f - smoothstep(0.75f * _3490, _3490, length(world - _2347_fa_shadow_eye.xyz));\n        fade = _3507;\n        if (_3507 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3515 = _3482.x;\n    bool _3516 = _3515 > 2.5f;\n    int face = 0;\n    bool _3520 = _3515 > 3.5f;\n    bool _3532;\n    if (!_3520)\n    {\n        bool _3525 = !_3516;\n        bool _3531;\n        if (_3525)\n        {\n            _3531 = _3515 > 1.5f;\n        }\n        else\n        {\n            _3531 = _3525;\n        }\n        _3532 = _3531;\n    }\n    else\n    {\n        _3532 = _3520;\n    }\n    if (_3532)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3546 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3552 = sqrt(1.0f - (_3546 * _3546));\n    int _3557 = int(_3482.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3516)\n    {\n        int param_4 = _3478 + 2;\n        float4 _3576 = fa_light_texel(param_4);\n        int param_5 = (_3478 + 3) + face;\n        float4 _3583 = fa_light_texel(param_5);\n        if (_3583.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3594 = world - lpos;\n        float3 axis;\n        if (_3520)\n        {\n            int param_6 = face;\n            float3 param_7 = _3594;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3552;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3478 + 4;\n            float3 _3624 = fa_light_texel(param_12).xyz;\n            int param_13 = _3478 + 5;\n            float3 _3630 = fa_light_texel(param_13).xyz;\n            int param_14 = _3478 + 6;\n            float3 _3636 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3594, _3624), dot(_3594, _3630), dot(_3594, _3636));\n            float3 _3656 = float3(dot(n, _3624), dot(n, _3630), dot(n, _3636));\n            axis = _3656;\n            dq = _3656 * _3552;\n        }\n        planes = _3576.xy;\n        bool _3666 = q.z < _3576.x;\n        bool _3675;\n        if (!_3666)\n        {\n            _3675 = q.z > planes.y;\n        }\n        else\n        {\n            _3675 = _3666;\n        }\n        bool _3688;\n        if (!_3675)\n        {\n            _3688 = abs(q.x) > (_3576.w * q.z);\n        }\n        else\n        {\n            _3688 = _3675;\n        }\n        bool _3701;\n        if (!_3688)\n        {\n            _3701 = abs(q.y) > (_3576.w * q.z);\n        }\n        else\n        {\n            _3701 = _3688;\n        }\n        if (_3701)\n        {\n            return 1.0f;\n        }\n        float _3708 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3487.xy, min(sqrt(1.0f - (_3708 * _3708)) / max(abs(dot(n, _3594)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3583.xy, _3576.w, 0.0f);\n        int _3781 = clamp(int(floor(log2(max(max((_2347_fa_vsm_sel.x * dot(world - _2347_fa_shadow_eye.xyz, _2347_fa_shadow_fwd.xyz)) + _2347_fa_vsm_sel.y, 0.0f) / max(_3576.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3487.z)), int(_3583.z + 0.5f), 5);\n        own = _3781;\n        bool _3786 = (_3557 == 2) && (_3781 < 5);\n        wide = _3786;\n        tries = _3786 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3795 = (_3478 + 2) + (face * 6);\n        int param_15 = _3795;\n        int param_16 = _3795 + 1;\n        int param_17 = _3795 + 3;\n        float4 _3809 = fa_light_texel(param_17);\n        int param_18 = _3795 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3795 + 5;\n        float4 _3818 = fa_light_texel(param_19);\n        float _3830 = _3818.x * max(dot(_3809, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3847 = clamp(dot(n, _3809.xyz), -1.0f, 1.0f);\n        float _3866 = min(sqrt(1.0f - (_3847 * _3847)) / max(abs(dot(n, world - lpos)) / max(dot(_3809, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3869 = _3487.y;\n        float _3871;\n        if (_3869 > 0.0f)\n        {\n            _3871 = _3869;\n        }\n        else\n        {\n            _3871 = 1.5f * _3830;\n        }\n        float4 _3891 = float4(world + (n * (_3871 * _3552)), 1.0f);\n        float _3895 = dot(_3809, _3891);\n        if (_3895 < _3818.y)\n        {\n            return 1.0f;\n        }\n        float2 _3912 = float2(dot(fa_light_texel(param_15), _3891), dot(fa_light_texel(param_16), _3891)) / _3895.xx;\n        uv = _3912;\n        bool _3917 = _3912.x < rect.x;\n        bool _3926;\n        if (!_3917)\n        {\n            _3926 = uv.x > rect.z;\n        }\n        else\n        {\n            _3926 = _3917;\n        }\n        bool _3935;\n        if (!_3926)\n        {\n            _3935 = uv.y < rect.y;\n        }\n        else\n        {\n            _3935 = _3926;\n        }\n        bool _3944;\n        if (!_3935)\n        {\n            _3944 = uv.y > rect.w;\n        }\n        else\n        {\n            _3944 = _3935;\n        }\n        if (_3944)\n        {\n            return 1.0f;\n        }\n        float _3950 = _3487.x;\n        float _3952;\n        if (_3950 > 0.0f)\n        {\n            _3952 = _3950;\n        }\n        else\n        {\n            _3952 = 1.5f * _3830;\n        }\n        z = float4(_3895 - (_3952 * (1.0f + (0.5f * _3866))), _3830, (_3830 * min(_3866, 3.0f)) * 0.5f, 0.0f);\n        planes = _3818.yz;\n    }\n    float s = -1.0f;\n    int _3992;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4024;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3516)\n        {\n            if (wide)\n            {\n                _3992 = min((own + 2), 5);\n            }\n            else\n            {\n                _3992 = own;\n            }\n            int param_20 = _3992;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4013 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4013;\n            if (_4013 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4024 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4024 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3557;\n        float param_37 = _3482.w;\n        float param_38 = _4024;\n        float _4067 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4067 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4067;\n        if (_3516)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4087;\n    if (s < 0.0f)\n    {\n        _4087 = 1.0f;\n    }\n    else\n    {\n        _4087 = lerp(1.0f, s, fade);\n    }\n    return _4087;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4985 = _660_fa_ct_b.w > 0.5f;\n    bool _4991;\n    if (_4985)\n    {\n        _4991 = _660_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4991 = _4985;\n    }\n    bool _4997;\n    if (_4991)\n    {\n        _4997 = _2347_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4997 = _4991;\n    }\n    if (_4997)\n    {\n        int param = (int(_2347_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5009 = fa_light_texel(param);\n        float _5010 = _5009.z;\n        if (_5010 > 0.5f)\n        {\n            traced = true;\n            float _5023 = dot(_660_fa_ct_fwd.xyz, world) + _660_fa_ct_fwd.w;\n            float _5029 = ((0.00200000009499490261077880859375f * _5023) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5035 = float4(world, 1.0f);\n            float _5040 = dot(_660_fa_ct_vpw, _5035);\n            if (_5040 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5057 = float2(dot(_660_fa_ct_vpx, _5035), dot(_660_fa_ct_vpy, _5035)) / _5040.xx;\n                float _5062 = (_5057.x * 0.5f) + 0.5f;\n                float _5066;\n                if (_660_fa_ct_a.y > 0.5f)\n                {\n                    _5066 = (_5057.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5066 = 0.5f - (_5057.y * 0.5f);\n                }\n                bool _5082 = _5062 >= 0.0f;\n                bool _5088;\n                if (_5082)\n                {\n                    _5088 = _5062 < 1.0f;\n                }\n                else\n                {\n                    _5088 = _5082;\n                }\n                bool _5094;\n                if (_5088)\n                {\n                    _5094 = _5066 >= 0.0f;\n                }\n                else\n                {\n                    _5094 = _5088;\n                }\n                bool _5100;\n                if (_5094)\n                {\n                    _5100 = _5066 < 1.0f;\n                }\n                else\n                {\n                    _5100 = _5094;\n                }\n                if (_5100)\n                {\n                    int2 _5107 = int2(_660_fa_ct_a.zw);\n                    int2 _5118 = clamp(int2(float2(_5062, _5066) * _660_fa_ct_a.zw), int2(0, 0), _5107 - int2(1, 1));\n                    float _5122;\n                    if (_5010 < 1.5f)\n                    {\n                        _5122 = 1.0f;\n                    }\n                    else\n                    {\n                        _5122 = (_5010 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5137 = fa_screen_tex.Load(int3(_5118, 0));\n                    bool _5140 = _5137.w > 0.5f;\n                    bool _5150;\n                    if (_5140)\n                    {\n                        _5150 = abs(_5023 - _5137.x) <= _5029;\n                    }\n                    else\n                    {\n                        _5150 = _5140;\n                    }\n                    if (_5150)\n                    {\n                        best = mod(floor(_5137.z / _5122), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5118 + int2(-1, -1);\n                        int2 param_2 = _5107;\n                        float param_3 = _5023;\n                        float param_4 = _5029;\n                        float param_5 = _5122;\n                        float param_6 = best;\n                        float _5175 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5175;\n                        int2 param_7 = _5118 + int2(0, -1);\n                        int2 param_8 = _5107;\n                        float param_9 = _5023;\n                        float param_10 = _5029;\n                        float param_11 = _5122;\n                        float param_12 = _5175;\n                        float _5190 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5190;\n                        int2 param_13 = _5118 + int2(1, -1);\n                        int2 param_14 = _5107;\n                        float param_15 = _5023;\n                        float param_16 = _5029;\n                        float param_17 = _5122;\n                        float param_18 = _5190;\n                        float _5205 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5205;\n                        int2 param_19 = _5118 + int2(-1, 0);\n                        int2 param_20 = _5107;\n                        float param_21 = _5023;\n                        float param_22 = _5029;\n                        float param_23 = _5122;\n                        float param_24 = _5205;\n                        float _5220 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5220;\n                        int2 param_25 = _5118 + int2(1, 0);\n                        int2 param_26 = _5107;\n                        float param_27 = _5023;\n                        float param_28 = _5029;\n                        float param_29 = _5122;\n                        float param_30 = _5220;\n                        float _5235 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5235;\n                        int2 param_31 = _5118 + int2(-1, 1);\n                        int2 param_32 = _5107;\n                        float param_33 = _5023;\n                        float param_34 = _5029;\n                        float param_35 = _5122;\n                        float param_36 = _5235;\n                        float _5250 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5250;\n                        int2 param_37 = _5118 + int2(0, 1);\n                        int2 param_38 = _5107;\n                        float param_39 = _5023;\n                        float param_40 = _5029;\n                        float param_41 = _5122;\n                        float param_42 = _5250;\n                        float _5265 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5265;\n                        int2 param_43 = _5118 + int2(1, 1);\n                        int2 param_44 = _5107;\n                        float param_45 = _5023;\n                        float param_46 = _5029;\n                        float param_47 = _5122;\n                        float param_48 = _5265;\n                        float _5280 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5280;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5283 = !traced;\n    bool _5290;\n    if (!_5283)\n    {\n        _5290 = _660_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5290 = _5283;\n    }\n    if (_5290)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5303 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5303;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2335;\n    if (i == 0)\n    {\n        _2335 = _2347_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2353;\n        if (i == 1)\n        {\n            _2353 = _2347_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2361;\n            if (i == 2)\n            {\n                _2361 = _2347_fa_shadow_split.z;\n            }\n            else\n            {\n                _2361 = _2347_fa_shadow_split.w;\n            }\n            _2353 = _2361;\n        }\n        _2335 = _2353;\n    }\n    return _2335;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2651 = max(_2347_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2656 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2662 = sqrt(1.0f - (_2656 * _2656));\n    float _2670 = min(_2662 / max(_2656, 0.20000000298023223876953125f), 4.0f);\n    float _2675;\n    if (_2347_fa_shadow_bias.y > 0.0f)\n    {\n        _2675 = _2347_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2675 = 1.5f * _2347_fa_shadow_info[ci].x;\n    }\n    float4 _2700 = mul(float4(world + (n * (_2675 * _2662)), 1.0f), _2347_fa_shadow_mat[ci]);\n    rect = _2347_fa_shadow_rect[ci];\n    uv = _2700.xy;\n    z = 0.0f.xxxx;\n    float _2708 = _2700.x;\n    bool _2711 = _2708 < rect.x;\n    bool _2720;\n    if (!_2711)\n    {\n        _2720 = _2708 > rect.z;\n    }\n    else\n    {\n        _2720 = _2711;\n    }\n    bool _2729;\n    if (!_2720)\n    {\n        _2729 = _2700.y < rect.y;\n    }\n    else\n    {\n        _2729 = _2720;\n    }\n    bool _2738;\n    if (!_2729)\n    {\n        _2738 = _2700.y > rect.w;\n    }\n    else\n    {\n        _2738 = _2729;\n    }\n    bool _2745;\n    if (!_2738)\n    {\n        _2745 = _2700.z > 1.0f;\n    }\n    else\n    {\n        _2745 = _2738;\n    }\n    if (_2745)\n    {\n        return false;\n    }\n    float _2754;\n    if (_2347_fa_shadow_bias.x > 0.0f)\n    {\n        _2754 = _2347_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2754 = 1.5f * _2347_fa_shadow_info[ci].x;\n    }\n    z = float4(_2700.z - ((_2754 * (1.0f + (0.5f * _2670))) / _2651), _2347_fa_shadow_info[ci].x, _2651, ((_2347_fa_shadow_info[ci].x * min(_2670, 3.0f)) * 0.5f) / _2651);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2347_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2804 = fa_vsm_texel(param);\n    int _2807 = entry & 3;\n    float _2810;\n    if (_2807 == 0)\n    {\n        _2810 = _2804.x;\n    }\n    else\n    {\n        float _2818;\n        if (_2807 == 1)\n        {\n            _2818 = _2804.y;\n        }\n        else\n        {\n            float _2826;\n            if (_2807 == 2)\n            {\n                _2826 = _2804.z;\n            }\n            else\n            {\n                _2826 = _2804.w;\n            }\n            _2818 = _2826;\n        }\n        _2810 = _2818;\n    }\n    return _2810;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2853 = 0.125f * exp2(float(level));\n    float _2859 = exp2(float(got - level));\n    float _2882 = _2853 * _2859;\n    return float4(_2347_fa_vsm_win[got].xy + (floor((page + floor(((_2347_fa_vsm_win[level].xy - _2347_fa_vsm_win[got].xy) / _2853.xx) + 0.5f.xx)) / _2859.xx) * _2882), _2882, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2901 = 0.125f * exp2(float(level));\n    float2 _2910 = floor((at - _2347_fa_vsm_win[level].xy) / _2901.xx);\n    float _2912 = _2910.x;\n    bool _2913 = _2912 < 0.0f;\n    bool _2920;\n    if (!_2913)\n    {\n        _2920 = _2910.y < 0.0f;\n    }\n    else\n    {\n        _2920 = _2913;\n    }\n    bool _2927;\n    if (!_2920)\n    {\n        _2927 = _2912 >= 64.0f;\n    }\n    else\n    {\n        _2927 = _2920;\n    }\n    bool _2934;\n    if (!_2927)\n    {\n        _2934 = _2910.y >= 64.0f;\n    }\n    else\n    {\n        _2934 = _2927;\n    }\n    if (_2934)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2950 = (int2(_2347_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2910)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2950.y * 64) + _2950.x;\n    float _2962 = fa_vsm_entry(param, param_1);\n    if (_2962 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2974 = (int(_2962 + 0.5f) >> 14) & 15;\n    if (_2974 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2974;\n        float2 param_4 = _2910;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2962);\n    }\n    return float4(_2347_fa_vsm_win[level].xy + (_2910 * _2901), _2901, _2962);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3011 = int(found.w + 0.5f);\n    int _3019 = (_3011 & 16383) - 1;\n    int _3025 = int(_2347_fa_vsm_az.w + 0.5f);\n    float _3029 = found.z * 0.0078125f;\n    float _3034;\n    if (_2347_fa_shadow_bias.y > 0.0f)\n    {\n        _3034 = _2347_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3034 = found.z * 0.01171875f;\n    }\n    float _3047 = _3034 * b.z;\n    int _3073 = _3019 / _3025;\n    float2 _3084 = float2(float(_3019 - (_3073 * _3025)), float(_3073)) * 136.0f;\n    uv = ((_3084 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3047)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2347_fa_vsm_atlas.xy;\n    rect = float4((_3084 + 0.5f.xx) / _2347_fa_vsm_atlas.xy, (_3084 + 135.5f.xx) / _2347_fa_vsm_atlas.xy);\n    float _3118 = max(_2347_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3123;\n    if (_2347_fa_shadow_bias.x > 0.0f)\n    {\n        _3123 = _2347_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3123 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3047)) - _2347_fa_vsm_ax.w) * _2347_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3123 * (1.0f + (0.5f * b.w))) / _3118), _3029, _3118, ((_3029 * min(b.w, 3.0f)) * 0.5f) / _3118);\n    fa_vsm_fresh = float(_3011 >> 18);\n    return (_3011 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_660_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4107 = int(_2347_fa_shadow_cfg.x + 0.5f);\n    if (_4107 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4116 = _2347_fa_shadow_lcfg.y > 0.5f;\n    float _4126 = dot(world - _2347_fa_shadow_eye.xyz, _2347_fa_shadow_fwd.xyz);\n    float _4129;\n    if (_4116)\n    {\n        _4129 = _2347_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4107 - 1;\n        _4129 = fa_shadow_split_at(param);\n    }\n    if (_4126 > _4129)\n    {\n        return 1.0f;\n    }\n    int _4151 = int(_2347_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4116)\n    {\n        int _4168 = int(_2347_fa_vsm_sel.w + 0.5f);\n        float _4183 = log2(max(((_2347_fa_vsm_sel.x * _4126) + _2347_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2347_fa_vsm_sel.z;\n        int _4188 = clamp(int(floor(_4183)), 0, _4168);\n        own = _4188;\n        if (((_2347_fa_shadow_cfg.y > 0.0f) && (_4183 > 0.0f)) && (_4188 < _4168))\n        {\n            t = clamp((frac(_4183) - (1.0f - _2347_fa_shadow_cfg.y)) / _2347_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4213 = (_4151 == 2) && (own < _4168);\n        wide = _4213;\n        int _4215;\n        if (_4213)\n        {\n            _4215 = min((own + 2), _4168);\n        }\n        else\n        {\n            _4215 = own;\n        }\n        m = _4215;\n        end = _4168 + 1;\n        tries = _4168 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4231 = _4107 > 1;\n        bool _4238;\n        if (_4231)\n        {\n            _4238 = _4126 > _2347_fa_shadow_split.x;\n        }\n        else\n        {\n            _4238 = _4231;\n        }\n        if (_4238)\n        {\n            m = 1;\n        }\n        bool _4242 = _4107 > 2;\n        bool _4249;\n        if (_4242)\n        {\n            _4249 = _4126 > _2347_fa_shadow_split.y;\n        }\n        else\n        {\n            _4249 = _4242;\n        }\n        if (_4249)\n        {\n            m = 2;\n        }\n        bool _4253 = _4107 > 3;\n        bool _4260;\n        if (_4253)\n        {\n            _4260 = _4126 > _2347_fa_shadow_split.z;\n        }\n        else\n        {\n            _4260 = _4253;\n        }\n        if (_4260)\n        {\n            m = 3;\n        }\n        int _4264 = min(_4107, 4);\n        end = _4264;\n        tries = _4264;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4116)\n    {\n        pa = float4(dot(world, _2347_fa_vsm_ax.xyz), dot(world, _2347_fa_vsm_ay.xyz), dot(n, _2347_fa_vsm_ax.xyz), dot(n, _2347_fa_vsm_ay.xyz));\n        float _4300 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4306 = sqrt(1.0f - (_4300 * _4300));\n        pb = float4(dot(world, _2347_fa_vsm_az.xyz), dot(n, _2347_fa_vsm_az.xyz), _4306, min(_4306 / max(_4300, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4399;\n    int _4470;\n    float _4498;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4116)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4353 = fa_vsm_page_at(param_1, param_2);\n            float _4355 = _4353.w;\n            bool _4356 = _4355 >= 0.0f;\n            has = _4356;\n            none = (_4355 > (-1.5f)) && (!_4356);\n            if (_4356)\n            {\n                float4 param_3 = _4353;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4376 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4376;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4392 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4392;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4399 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4399 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4151;\n            float param_25 = _2347_fa_shadow_cfg.w;\n            float param_26 = _4399;\n            float _4441 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4441;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4470 = end;\n            }\n            else\n            {\n                _4470 = m + 1;\n            }\n            m = _4470;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4116)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2347_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4498 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4498 = _2347_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4517 = _2347_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4498, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4126 - (fa_shadow_split_at(param_29) - _4517)) / _4517, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4116)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4116)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4566 = max(_2347_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2347_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4126 - (_2347_fa_shadow_split.x - _4566)) / _4566, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4587;\n        if ((found + 1) < _4107)\n        {\n            _4587 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4587 = 1.0f;\n        }\n        s = lerp(s, _4587, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4759 = _660_fa_ct_b.y > 0.5f;\n    bool _4765;\n    if (_4759)\n    {\n        _4765 = _660_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4765 = _4759;\n    }\n    if (_4765)\n    {\n        float _4779 = dot(_660_fa_ct_fwd.xyz, fa_world_pos) + _660_fa_ct_fwd.w;\n        float4 _4787 = float4(fa_world_pos, 1.0f);\n        float _4793 = dot(_660_fa_ct_vpw, _4787);\n        if (_4793 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4812 = float2(dot(_660_fa_ct_vpx, _4787), dot(_660_fa_ct_vpy, _4787)) / _4793.xx;\n            float _4817 = (_4812.x * 0.5f) + 0.5f;\n            float _4821;\n            if (_660_fa_ct_a.y > 0.5f)\n            {\n                _4821 = (_4812.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4821 = 0.5f - (_4812.y * 0.5f);\n            }\n            bool _4837 = _4817 >= 0.0f;\n            bool _4843;\n            if (_4837)\n            {\n                _4843 = _4817 < 1.0f;\n            }\n            else\n            {\n                _4843 = _4837;\n            }\n            bool _4849;\n            if (_4843)\n            {\n                _4849 = _4821 >= 0.0f;\n            }\n            else\n            {\n                _4849 = _4843;\n            }\n            bool _4855;\n            if (_4849)\n            {\n                _4855 = _4821 < 1.0f;\n            }\n            else\n            {\n                _4855 = _4849;\n            }\n            if (_4855)\n            {\n                float4 _4880 = fa_screen_tex.Load(int3(clamp(int2(float2(_4817, _4821) * _660_fa_ct_a.zw), int2(0, 0), int2(_660_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4883 = _4880.w > 0.5f;\n                bool _4899;\n                if (_4883)\n                {\n                    _4899 = abs(_4779 - _4880.x) <= (((0.00200000009499490261077880859375f * _4779) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4899 = _4883;\n                }\n                if (_4899)\n                {\n                    rt_hit = true;\n                    rt_vis = _4880.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4906 = !rt_hit;\n    bool _4913;\n    if (!_4906)\n    {\n        _4913 = _660_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4913 = _4906;\n    }\n    if (_4913)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4922 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4922;\n    }\n    if (rt_hit)\n    {\n        float _4929;\n        if (_660_fa_ct_b.z > 0.5f)\n        {\n            _4929 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4929 = rt_vis;\n        }\n        return _4929;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5665 = _660_fa_ct_a.x < 0.5f;\n    bool _5672;\n    if (!_5665)\n    {\n        _5672 = _2347_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5672 = _5665;\n    }\n    if (_5672)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2347_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5685 = fa_light_texel(param);\n    float _5686 = _5685.y;\n    float len = _5686;\n    if (_5686 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5696 = _660_fa_stereo_px.x > 0.0f;\n    bool _5704;\n    if (_5696)\n    {\n        _5704 = gl_FragCoord.x >= _660_fa_stereo_px.x;\n    }\n    else\n    {\n        _5704 = _5696;\n    }\n    float4 _5705;\n    if (_5704)\n    {\n        _5705 = _660_fa_camera_pos_r;\n    }\n    else\n    {\n        _5705 = _660_fa_camera_pos;\n    }\n    float _5716 = length(world - _5705.xyz);\n    float _5725 = 1.0f - smoothstep(0.5f * _660_fa_ct_b.x, _660_fa_ct_b.x, _5716);\n    if (_5725 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5731 = len;\n    float _5734 = min(_5731, 0.89999997615814208984375f * dist);\n    len = _5734;\n    float _5740 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5716);\n    float _5745 = _5740 + (0.5f * _5734);\n    float3 _5751 = world + (gn * _5740);\n    float _5753 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5814;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5768 = (float(k) + _5753) * 0.083333335816860198974609375f;\n        float3 _5776 = _5751 + (l * (_5768 * len));\n        float4 _5782 = float4(_5776, 1.0f);\n        float _5787 = dot(_660_fa_ct_vpw, _5782);\n        if (_5787 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5805 = float2(dot(_660_fa_ct_vpx, _5782), dot(_660_fa_ct_vpy, _5782)) / _5787.xx;\n        float _5809 = _5805.x * 0.5f;\n        float _5810 = _5809 + 0.5f;\n        if (_660_fa_ct_a.y > 0.5f)\n        {\n            _5814 = (_5805.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5814 = 0.5f - (_5805.y * 0.5f);\n        }\n        bool _5830 = _5810 < 0.0f;\n        bool _5837;\n        if (!_5830)\n        {\n            _5837 = _5810 >= 1.0f;\n        }\n        else\n        {\n            _5837 = _5830;\n        }\n        bool _5844;\n        if (!_5837)\n        {\n            _5844 = _5814 < 0.0f;\n        }\n        else\n        {\n            _5844 = _5837;\n        }\n        bool _5851;\n        if (!_5844)\n        {\n            _5851 = _5814 >= 1.0f;\n        }\n        else\n        {\n            _5851 = _5844;\n        }\n        if (_5851)\n        {\n            break;\n        }\n        float4 _5875 = fa_screen_tex.Load(int3(clamp(int2(float2(_5810, _5814) * _660_fa_ct_a.zw), int2(0, 0), int2(_660_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5875.w < 0.5f)\n        {\n            continue;\n        }\n        float _5893 = (dot(_660_fa_ct_fwd.xyz, _5776) + _660_fa_ct_fwd.w) - _5875.x;\n        if ((_5893 > _5740) && (_5893 < _5745))\n        {\n            occ = max(occ, (1.0f - (_5768 * _5768)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5810, 0.5f - _5809), min(_5814, 1.0f - _5814))));\n        }\n    }\n    return 1.0f - (occ * _5725);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6025 = fa_baked_keep(param);\n    if (_6025 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10315 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10315;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6051 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10317 = _6051.color;\n    float _10318 = _6051.attenuation;\n    float _10319 = _6051.shadow;\n    bool _6055 = shadow_always || fa_light_is_area;\n    bool _6062;\n    if (!_6055)\n    {\n        _6062 = _2347_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6062 = _6055;\n    }\n    bool _6071;\n    if (!_6062)\n    {\n        _6071 = dot(seen, _6051.direction) > 0.0f;\n    }\n    else\n    {\n        _6071 = _6062;\n    }\n    bool _6080;\n    if (!_6071)\n    {\n        _6080 = dot(coat, _6051.direction) > 0.0f;\n    }\n    else\n    {\n        _6080 = _6071;\n    }\n    bool _6087;\n    if (_6080)\n    {\n        _6087 = _6051.type == 0;\n    }\n    else\n    {\n        _6087 = _6080;\n    }\n    if (_6087 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6051.direction;\n        float _6098 = fa_shadow_factor(param_5, param_6);\n        _10319 = _6098;\n        _10317 *= _6098;\n    }\n    else\n    {\n        bool _6113;\n        if (_6080)\n        {\n            _6113 = _6051.type != 0;\n        }\n        else\n        {\n            _6113 = _6080;\n        }\n        bool _6119;\n        if (_6113)\n        {\n            _6119 = _10318 > 0.0f;\n        }\n        else\n        {\n            _6119 = _6113;\n        }\n        if (_6119)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6051.direction;\n            float _6138 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10319 = _6138;\n            _10317 *= _6138;\n        }\n    }\n    bool _6152;\n    if (_6080)\n    {\n        _6152 = _660_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6152 = _6080;\n    }\n    bool _6158;\n    if (_6152)\n    {\n        _6158 = _10318 > 0.0f;\n    }\n    else\n    {\n        _6158 = _6152;\n    }\n    if (_6158)\n    {\n        float _6165;\n        if (_6051.type == 0)\n        {\n            _6165 = 1000000000.0f;\n        }\n        else\n        {\n            _6165 = _6051._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6051.direction;\n        float param_18 = _6165;\n        float _6183 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10319 *= _6183;\n        _10317 *= _6183;\n    }\n    float _6196 = _10318;\n    float _6197 = _6196 * _6025;\n    _10318 = _6197;\n    float3 _6201 = _10317;\n    float3 _6202 = _6201 * _6025;\n    _10317 = _6202;\n    LightSample _10334 = { _6051.direction, _6202, _6197, _10319, _6051._distance, _6051.type };\n    return _10334;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6216;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _6216 = 1.0f;\n    }\n    else\n    {\n        _6216 = _6222_dark;\n    }\n    return (s.albedo * l.color) * _6216;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2347_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2347_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4631 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4634;\n            if (_4631 == 0)\n            {\n                _4634 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4642;\n                if (_4631 == 1)\n                {\n                    _4642 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4650;\n                    if (_4631 == 2)\n                    {\n                        _4650 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4658;\n                        if (_4631 == 3)\n                        {\n                            _4658 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4668 = (_4631 == 4).xxx;\n                            _4658 = float3(_4668.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4668.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4668.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4650 = _4658;\n                    }\n                    _4642 = _4650;\n                }\n                _4634 = _4642;\n            }\n            paint = lerp(_4634, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4690 = int(_2347_fa_shadow_cfg.x + 0.5f);\n    float _4700 = dot(world - _2347_fa_shadow_eye.xyz, _2347_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4703 = _4690 > 0;\n    bool _4712;\n    if (_4703)\n    {\n        int param = _4690 - 1;\n        _4712 = _4700 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4712 = _4703;\n    }\n    if (_4712)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4716 = _4690 > 1;\n        bool _4723;\n        if (_4716)\n        {\n            _4723 = _4700 > _2347_fa_shadow_split.x;\n        }\n        else\n        {\n            _4723 = _4716;\n        }\n        if (_4723)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4727 = _4690 > 2;\n        bool _4734;\n        if (_4727)\n        {\n            _4734 = _4700 > _2347_fa_shadow_split.y;\n        }\n        else\n        {\n            _4734 = _4727;\n        }\n        if (_4734)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4738 = _4690 > 3;\n        bool _4745;\n        if (_4738)\n        {\n            _4745 = _4700 > _2347_fa_shadow_split.z;\n        }\n        else\n        {\n            _4745 = _4738;\n        }\n        if (_4745)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_660_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _9249 = int(fa_pv_info.x + 0.5f);\n    float3 _9253;\n    if (_9249 == 0)\n    {\n        _9253 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _9260;\n        if (_9249 == 1)\n        {\n            _9260 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _9270 = (_9249 == 2).xxx;\n            _9260 = float3(_9270.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _9270.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _9270.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _9253 = _9260;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _9253 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6303 = int2(frag) & int2(3, 3);\n    int _6306 = _6303.x;\n    int _6309 = _6303.y;\n    int _6310 = _6309 & 1;\n    int _6323 = _6309 >> 1;\n    return (float((4 * ((2 * ((_6306 & 1) ^ _6310)) + _6310)) + ((2 * ((_6306 >> 1) ^ _6323)) + _6323)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6346 = _660_fa_retro.z > 0.5f;\n    if (_6346)\n    {\n        float3 param = c;\n        float3 _6351 = fa_linear_to_srgb(param);\n        c = _6351;\n    }\n    float _6356 = exp2(_660_fa_retro.x) - 1.0f;\n    float _6361;\n    if (_660_fa_retro.y > 0.5f)\n    {\n        float _6371;\n        if (gl_FragCoord.x >= _660_fa_stereo_px.x)\n        {\n            _6371 = _660_fa_stereo_px.x;\n        }\n        else\n        {\n            _6371 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6371, 0.0f);\n        _6361 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6361 = 0.5f;\n    }\n    c = floor((c * _6356) + _6361.xxx) / _6356.xxx;\n    if (_6346)\n    {\n        float3 param_2 = c;\n        float3 _6401 = fa_srgb_to_linear(param_2);\n        c = _6401;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10055 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10055 = -_10055;\n    }\n    float2 param = fa_uv;\n    float2 _9503 = fa_retro_uv(param);\n    bool _9510 = _660_fa_stereo_px.x > 0.0f;\n    bool _9518;\n    if (_9510)\n    {\n        _9518 = gl_FragCoord.x >= _660_fa_stereo_px.x;\n    }\n    else\n    {\n        _9518 = _9510;\n    }\n    float4 _9519;\n    if (_9518)\n    {\n        _9519 = _660_fa_camera_pos_r;\n    }\n    else\n    {\n        _9519 = _660_fa_camera_pos;\n    }\n    float3 _9531 = normalize(_9519.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10068 = { fa_world_pos, _10055, fa_world_tangent, _9503, fa_vertex_color, _9531, gl_FrontFacing };\n    SurfaceInput param_2 = _10068;\n    Surface _9539 = fa_standard_surface(param_2);\n    float3 _10086 = _9539.albedo;\n    float _10087 = _9539.alpha;\n    float3 _10088 = _9539.normal;\n    float _10089 = _9539.metallic;\n    float _10090 = _9539.roughness;\n    float _10091 = _9539.occlusion;\n    float3 _10092 = _9539.emission;\n    float _10093 = _9539.clearcoat;\n    float _10094 = _9539.clearcoat_roughness;\n    float3 _10095 = _9539.sheen_color;\n    float _10096 = _9539.sheen_roughness;\n    float _10097 = _9539.anisotropy;\n    float _10098 = _9539.anisotropy_rotation;\n    float _10099 = _9539.specular;\n    float _10100 = _9539.ior;\n    float3 _10101 = _9539.specular_color;\n    float _10102 = _9539.transmission;\n    float _10103 = _9539.thickness;\n    float3 _10104 = _9539.attenuation_color;\n    float _10105 = _9539.attenuation_distance;\n    float _10106 = _9539.hair;\n    float _10107 = _9539.hair_shift;\n    float _10108 = _9539.hair_secondary_shift;\n    float3 _10109 = _9539.hair_secondary_color;\n    float _10110 = _9539.hair_wrap;\n    float2 _10111 = _9539.hair_flow;\n    SurfaceInput _10076 = { fa_world_pos, _10055, fa_world_tangent, _9503, fa_vertex_color, _9531, gl_FrontFacing };\n    SurfaceInput param_3 = _10076;\n    Surface param_4 = _9539;\n    surface(param_3, param_4);\n    _10086 = param_4.albedo;\n    _10087 = param_4.alpha;\n    _10088 = param_4.normal;\n    _10089 = param_4.metallic;\n    _10090 = param_4.roughness;\n    _10091 = param_4.occlusion;\n    _10092 = param_4.emission;\n    _10093 = param_4.clearcoat;\n    _10094 = param_4.clearcoat_roughness;\n    _10095 = param_4.sheen_color;\n    _10096 = param_4.sheen_roughness;\n    _10097 = param_4.anisotropy;\n    _10098 = param_4.anisotropy_rotation;\n    _10099 = param_4.specular;\n    _10100 = param_4.ior;\n    _10101 = param_4.specular_color;\n    _10102 = param_4.transmission;\n    _10103 = param_4.thickness;\n    _10104 = param_4.attenuation_color;\n    _10105 = param_4.attenuation_distance;\n    _10106 = param_4.hair;\n    _10107 = param_4.hair_shift;\n    _10108 = param_4.hair_secondary_shift;\n    _10109 = param_4.hair_secondary_color;\n    _10110 = param_4.hair_wrap;\n    _10111 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10055;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10086 = param_7;\n    _10088 = param_8;\n    if (_660_fa_emissive.w < 0.5f)\n    {\n        Surface _10217 = { _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111 };\n        Surface param_9 = _10217;\n        float3 param_10 = _10055;\n        fa_apply_weather(param_9, param_10);\n        _10086 = param_9.albedo;\n        _10087 = param_9.alpha;\n        _10088 = param_9.normal;\n        _10089 = param_9.metallic;\n        _10090 = param_9.roughness;\n        _10091 = param_9.occlusion;\n        _10092 = param_9.emission;\n        _10093 = param_9.clearcoat;\n        _10094 = param_9.clearcoat_roughness;\n        _10095 = param_9.sheen_color;\n        _10096 = param_9.sheen_roughness;\n        _10097 = param_9.anisotropy;\n        _10098 = param_9.anisotropy_rotation;\n        _10099 = param_9.specular;\n        _10100 = param_9.ior;\n        _10101 = param_9.specular_color;\n        _10102 = param_9.transmission;\n        _10103 = param_9.thickness;\n        _10104 = param_9.attenuation_color;\n        _10105 = param_9.attenuation_distance;\n        _10106 = param_9.hair;\n        _10107 = param_9.hair_shift;\n        _10108 = param_9.hair_secondary_shift;\n        _10109 = param_9.hair_secondary_color;\n        _10110 = param_9.hair_wrap;\n        _10111 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_660_fa_emissive.w > 0.5f)\n    {\n        result = _10086;\n    }\n    else\n    {\n        float3 _9590 = _10088;\n        float3 _9591 = normalize(_9590);\n        bool _9597 = _660_fa_gi_px.z > 0.5f;\n        bool _9603;\n        if (_9597)\n        {\n            _9603 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _9603 = _9597;\n        }\n        if (_9603)\n        {\n            float3 param_11 = _9591;\n            float3 param_12 = _9531;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10088 = _9591;\n        float3 param_13 = _9591;\n        float3 lit = (fa_indirect_diffuse(param_13) * _10086) * _10091;\n        int _9626 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9626; ln++)\n        {\n            int param_14 = ln;\n            int _9639 = fa_cl_light(param_14);\n            int param_15 = _9639;\n            if (fa_baked_keep(param_15) <= 0.0f)\n            {\n                continue;\n            }\n            int param_16 = _9639;\n            float3 param_17 = fa_world_pos;\n            float3 param_18 = _10055;\n            float3 param_19 = _10055;\n            float3 param_20 = _10055;\n            bool param_21 = true;\n            LightSample _9660 = fa_light_shadowed(param_16, param_17, param_18, param_19, param_20, param_21);\n            SurfaceInput _10084 = { fa_world_pos, _10055, fa_world_tangent, _9503, fa_vertex_color, _9531, gl_FrontFacing };\n            SurfaceInput param_22 = _10084;\n            Surface _10270 = { _10086, _10087, _10088, _10089, _10090, _10091, _10092, _10093, _10094, _10095, _10096, _10097, _10098, _10099, _10100, _10101, _10102, _10103, _10104, _10105, _10106, _10107, _10108, _10109, _10110, _10111 };\n            Surface param_23 = _10270;\n            LightSample param_24 = _9660;\n            lit += light(param_22, param_23, param_24);\n        }\n        result = lit;\n    }\n    float3 _9675 = result;\n    float3 _9676 = _9675 + _10092;\n    result = _9676;\n    float3 param_25 = _9676;\n    float3 param_26 = fa_world_pos;\n    float3 _9682 = fa_shadow_debug(param_25, param_26);\n    result = _9682;\n    float3 param_27 = _9682;\n    result = fa_pv_debug(param_27);\n    bool _9688 = _660_fa_fog.w > 0.0f;\n    bool _9695;\n    if (!_9688)\n    {\n        _9695 = _660_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9695 = _9688;\n    }\n    if (_9695)\n    {\n        bool _9711;\n        if (_9510)\n        {\n            _9711 = gl_FragCoord.x >= _660_fa_stereo_px.x;\n        }\n        else\n        {\n            _9711 = _9510;\n        }\n        float4 _9712;\n        if (_9711)\n        {\n            _9712 = _660_fa_camera_pos_r;\n        }\n        else\n        {\n            _9712 = _660_fa_camera_pos;\n        }\n        float3 _9722 = fa_world_pos - _9712.xyz;\n        float _9728 = dot(_9722, _660_fa_fog_c.xyz);\n        bool _9732 = _660_fa_fog_c.w > 0.5f;\n        float _9733;\n        if (_9732)\n        {\n            _9733 = _9728;\n        }\n        else\n        {\n            _9733 = length(_9722);\n        }\n        float _9745 = _9733 - _660_fa_fog_b.x;\n        if (_9745 > 0.0f)\n        {\n            float _9754 = _660_fa_fog.w * _9745;\n            float tau = _9754 * _9754;\n            if (_660_fa_fog_b.y > 0.0f)\n            {\n                float _9770;\n                if (_9732)\n                {\n                    _9770 = fa_world_pos.y - (_660_fa_fog_c.y * _9728);\n                }\n                else\n                {\n                    bool _9790;\n                    if (_9510)\n                    {\n                        _9790 = gl_FragCoord.x >= _660_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9790 = _9510;\n                    }\n                    float4 _9791;\n                    if (_9790)\n                    {\n                        _9791 = _660_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9791 = _660_fa_camera_pos;\n                    }\n                    _9770 = _9791.y;\n                }\n                float _9810 = lerp(_9770, fa_world_pos.y, clamp(_660_fa_fog_b.x / _9733, 0.0f, 1.0f));\n                float _9814 = fa_world_pos.y - _9810;\n                float _9819 = _9810 - _660_fa_fog_b.z;\n                float _9824 = fa_world_pos.y - _660_fa_fog_b.z;\n                bool _9827 = _9819 <= 0.0f;\n                bool _9828 = !_9827;\n                bool _9834;\n                if (_9828)\n                {\n                    _9834 = _660_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9834 = _9827;\n                }\n                float _9835;\n                if (_9834)\n                {\n                    _9835 = _660_fa_fog_b.y;\n                }\n                else\n                {\n                    _9835 = _660_fa_fog_b.y * exp(-min(_660_fa_fog_b.w * _9819, 80.0f));\n                }\n                bool _9862;\n                if (_9828)\n                {\n                    _9862 = _660_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9862 = _9827;\n                }\n                float _9863;\n                if (_9862)\n                {\n                    _9863 = _660_fa_fog_b.y * _9819;\n                }\n                else\n                {\n                    _9863 = (_660_fa_fog_b.y * (1.0f - exp(-min(_660_fa_fog_b.w * _9819, 80.0f)))) / _660_fa_fog_b.w;\n                }\n                bool _9888 = _9824 <= 0.0f;\n                bool _9895;\n                if (!_9888)\n                {\n                    _9895 = _660_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9895 = _9888;\n                }\n                float _9896;\n                if (_9895)\n                {\n                    _9896 = _660_fa_fog_b.y * _9824;\n                }\n                else\n                {\n                    _9896 = (_660_fa_fog_b.y * (1.0f - exp(-min(_660_fa_fog_b.w * _9824, 80.0f)))) / _660_fa_fog_b.w;\n                }\n                float _9923;\n                if (abs(_9814) < 0.001000000047497451305389404296875f)\n                {\n                    _9923 = _9835;\n                }\n                else\n                {\n                    _9923 = (_9896 - _9863) / _9814;\n                }\n                tau += (_9745 * max(_9923, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_660_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9733 - _660_fa_retro_b.x) / max(_660_fa_retro_b.y - _660_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _660_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_660_fa_retro.x > 0.0f)\n    {\n        float3 param_28 = result;\n        float3 _9993 = fa_retro_depth(param_28);\n        result = _9993;\n    }\n    fa_frag_color = float4(result, _10087);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_660",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2347",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6222",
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
            "inst_name": "_660",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2347",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6222",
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
            "inst_name": "_660",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2347",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6222",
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
            "inst_name": "_660",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2347",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6222",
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
