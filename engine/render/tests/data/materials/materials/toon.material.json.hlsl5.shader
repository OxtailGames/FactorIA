{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "4de4dc1943ee9575bb673d1c1fc47fdf863931344619976e7577d26804311d2a",
  "slang": "hlsl5",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _626_fa_camera_pos : packoffset(c0);\n    float4 _626_fa_ambient : packoffset(c1);\n    float4 _626_fa_base_color : packoffset(c2);\n    float4 _626_fa_emissive : packoffset(c3);\n    float4 _626_fa_model_emissive : packoffset(c4);\n    float4 _626_fa_pbr : packoffset(c5);\n    float4 _626_fa_maps : packoffset(c6);\n    float4 _626_fa_fog : packoffset(c7);\n    float4 _626_fa_fog_b : packoffset(c8);\n    float4 _626_fa_fog_c : packoffset(c9);\n    float4 _626_fa_counts : packoffset(c10);\n    float4 _626_fa_env_sky : packoffset(c11);\n    float4 _626_fa_env_horizon : packoffset(c12);\n    float4 _626_fa_time : packoffset(c13);\n    float4 _626_fa_cl_vpx : packoffset(c14);\n    float4 _626_fa_cl_vpy : packoffset(c15);\n    float4 _626_fa_cl_vpw : packoffset(c16);\n    float4 _626_fa_cl_fwd : packoffset(c17);\n    float4 _626_fa_cl_grid : packoffset(c18);\n    float4 _626_fa_cl_info : packoffset(c19);\n    float4 _626_fa_layers_a : packoffset(c20);\n    float4 _626_fa_layers_b : packoffset(c21);\n    float4 _626_fa_layers_c : packoffset(c22);\n    float4 _626_fa_layers_d : packoffset(c23);\n    float4 _626_fa_ct_a : packoffset(c24);\n    float4 _626_fa_ct_b : packoffset(c25);\n    float4 _626_fa_ct_vpx : packoffset(c26);\n    float4 _626_fa_ct_vpy : packoffset(c27);\n    float4 _626_fa_ct_vpw : packoffset(c28);\n    float4 _626_fa_ct_fwd : packoffset(c29);\n    float4 _626_fa_tr_a : packoffset(c30);\n    float4 _626_fa_tr_b : packoffset(c31);\n    float4 _626_fa_probe_sh[9] : packoffset(c32);\n    float4 _626_fa_atlas : packoffset(c41);\n    float4 _626_fa_rpa_tile : packoffset(c42);\n    float4 _626_fa_rpa_pos : packoffset(c43);\n    float4 _626_fa_rpa_bx : packoffset(c44);\n    float4 _626_fa_rpa_by : packoffset(c45);\n    float4 _626_fa_rpa_bz : packoffset(c46);\n    float4 _626_fa_rpb_tile : packoffset(c47);\n    float4 _626_fa_rpb_pos : packoffset(c48);\n    float4 _626_fa_rpb_bx : packoffset(c49);\n    float4 _626_fa_rpb_by : packoffset(c50);\n    float4 _626_fa_rpb_bz : packoffset(c51);\n    float4 _626_fa_gi : packoffset(c52);\n    float4 _626_fa_gi_px : packoffset(c53);\n    float4 _626_fa_retro : packoffset(c54);\n    float4 _626_fa_retro_b : packoffset(c55);\n    float4 _626_fa_layers_e : packoffset(c56);\n    float4 _626_fa_layers_f : packoffset(c57);\n    float4 _626_fa_leaf_a : packoffset(c58);\n    float4 _626_fa_leaf_b : packoffset(c59);\n    float4 _626_fa_weather : packoffset(c60);\n    float4 _626_fa_weather2 : packoffset(c61);\n    float4 _626_fa_weather3 : packoffset(c62);\n    float4 _626_fa_weather4 : packoffset(c63);\n    float4 _626_fa_camera_pos_r : packoffset(c64);\n    float4 _626_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2302_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2302_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2302_fa_shadow_info[4] : packoffset(c20);\n    float4 _2302_fa_shadow_split : packoffset(c24);\n    float4 _2302_fa_shadow_cfg : packoffset(c25);\n    float4 _2302_fa_shadow_bias : packoffset(c26);\n    float4 _2302_fa_shadow_eye : packoffset(c27);\n    float4 _2302_fa_shadow_fwd : packoffset(c28);\n    float4 _2302_fa_shadow_lcfg : packoffset(c29);\n    float4 _2302_fa_vsm_win[12] : packoffset(c30);\n    float4 _2302_fa_vsm_ax : packoffset(c42);\n    float4 _2302_fa_vsm_ay : packoffset(c43);\n    float4 _2302_fa_vsm_az : packoffset(c44);\n    float4 _2302_fa_vsm_sel : packoffset(c45);\n    float4 _2302_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6306_dark : packoffset(c0);\n    float _6306_fa_pad0 : packoffset(c0.y);\n    float _6306_fa_pad1 : packoffset(c0.z);\n    float _6306_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6371;\n    if (_626_fa_retro_b.z > 0.5f)\n    {\n        _6371 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6371 = uv;\n    }\n    return _6371;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1564 = _626_fa_cl_info.x < 0.0f;\n    bool _1571;\n    if (!_1564)\n    {\n        _1571 = _626_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1571 = _1564;\n    }\n    bool _1579;\n    if (!_1571)\n    {\n        _1579 = _626_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1579 = _1571;\n    }\n    bool _1586;\n    if (!_1579)\n    {\n        _1586 = _626_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1586 = _1579;\n    }\n    bool _1593;\n    if (!_1586)\n    {\n        _1593 = _626_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1593 = _1586;\n    }\n    if (_1593)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1603 = float4(world_pos, 1.0f);\n    float _1609 = dot(_626_fa_cl_vpw, _1603);\n    if (!(_1609 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1631 = float2(dot(_626_fa_cl_vpx, _1603), dot(_626_fa_cl_vpy, _1603)) / _1609.xx;\n    int _1635 = int(_626_fa_cl_grid.x);\n    int _1639 = int(_626_fa_cl_grid.y);\n    int param = (int(_626_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_626_fa_cl_fwd.xyz, world_pos) + _626_fa_cl_fwd.w, _626_fa_cl_grid.w) / _626_fa_cl_grid.w) * _626_fa_cl_grid.z)), 0, int(_626_fa_cl_info.y) - 1) * _1639) + clamp(int(floor(((_1631.y * 0.5f) + 0.5f) * _626_fa_cl_grid.y)), 0, _1639 - 1)) * _1635)) + clamp(int(floor(((_1631.x * 0.5f) + 0.5f) * _626_fa_cl_grid.x)), 0, _1635 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1715 = fa_cluster_texel(param);\n    return int2(int(_1715.x), int(_1715.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6048 = dot(_626_fa_ct_fwd.xyz, world_pos) + _626_fa_ct_fwd.w;\n    float _6051 = fwidth(_6048);\n    bool _6054 = _626_fa_ct_b.y > 0.5f;\n    bool _6061;\n    if (!_6054)\n    {\n        _6061 = _626_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6061 = _6054;\n    }\n    if (_6061)\n    {\n        fa_rt_slope = min(1.5f * _6051, 0.100000001490116119384765625f * _6048);\n    }\n    fa_cl_ndir = int(_626_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6076 = fa_cluster_lookup(param);\n    fa_cl_slot = _6076.x;\n    fa_cl_local = _6076.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6355 = fa_linear_to_srgb(param);\n        c = _6355;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6363 = fa_srgb_to_linear(param_1);\n            c = _6363;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _435;\n    if (i.front_facing)\n    {\n        _435 = i.world_normal;\n    }\n    else\n    {\n        _435 = -i.world_normal;\n    }\n    float3 _459 = normalize(i.world_tangent.xyz - (_435 * dot(_435, i.world_tangent.xyz)));\n    float3 _486 = normalize(((_459 * m.x) + ((cross(_435, _459) * i.world_tangent.w) * m.y)) + (_435 * m.z));\n    float3 _489;\n    if (i.front_facing)\n    {\n        _489 = _486;\n    }\n    else\n    {\n        _489 = -_486;\n    }\n    return _489;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _626_fa_env_horizon.w);\n    float param = _626_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _6517 = fa_tex_fix(param_2, param_3);\n    float4 _9391 = base_t;\n    _9391.x = _6517.x;\n    _9391.y = _6517.y;\n    _9391.z = _6517.z;\n    base_t = _9391;\n    float4 _6531 = (_9391 * _626_fa_base_color) * i.vertex_color;\n    float3 _9127 = i.world_normal;\n    float2 _9150 = 0.0f.xx;\n    if (_626_fa_maps.z > 0.5f)\n    {\n        float param_4 = _626_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _626_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _6566 = fa_tex_fix(param_6, param_7);\n        float3 m = (_6566 * 2.0f) - 1.0f.xxx;\n        bool _6573 = _626_fa_layers_f.w > 0.5f;\n        bool _6580;\n        if (_6573)\n        {\n            _6580 = _626_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _6580 = _6573;\n        }\n        if (_6580)\n        {\n            _9150 = m.xy;\n        }\n        else\n        {\n            float3 _6589 = m;\n            float2 _6591 = _6589.xy * _626_fa_maps.x;\n            float3 _9399 = _6589;\n            _9399.x = _6591.x;\n            _9399.y = _6591.y;\n            m = _9399;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _9399;\n            _9127 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _626_fa_env_horizon.w);\n    float param_10 = _626_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _6621 = fa_tex_fix(param_12, param_13);\n    float4 _9402 = mrt;\n    _9402.x = _6621.x;\n    _9402.y = _6621.y;\n    _9402.z = _6621.z;\n    mrt = _9402;\n    float4 _6651 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _626_fa_env_horizon.w);\n    float param_14 = _626_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _6651.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _6662 = fa_tex_fix(param_16, param_17);\n    float param_18 = _626_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _626_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _6694 = fa_tex_fix(param_20, param_21);\n    float _9132 = _626_fa_layers_a.x;\n    float _9133 = _626_fa_layers_a.y;\n    float _9136 = _626_fa_layers_a.z;\n    float _9135 = _626_fa_layers_b.w;\n    float _9138 = _626_fa_layers_c.x;\n    if (_626_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_626_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9132 *= _6662.y;\n            _9133 *= _6662.z;\n            _9135 *= _6651.w;\n        }\n        if (_626_fa_layers_c.z > 1.5f)\n        {\n            _9136 *= mrt.x;\n            _9138 *= mrt.w;\n        }\n    }\n    Surface _9177 = { _6531.xyz, _6531.w, _9127, clamp(_626_fa_pbr.x * _6621.z, 0.0f, 1.0f), clamp(_626_fa_pbr.y * _6621.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_626_fa_maps.y * (_6662.x - 1.0f)), _626_fa_emissive.xyz + (_626_fa_model_emissive.xyz * _6694), _9132, _9133, _626_fa_layers_b.xyz, _9135, _9136, _626_fa_layers_a.w, _9138, _626_fa_layers_c.y, _626_fa_layers_d.xyz, _626_fa_tr_a.x, _626_fa_tr_a.y, _626_fa_tr_b.xyz, _626_fa_tr_a.z, _626_fa_layers_e.x, _626_fa_layers_e.y, _626_fa_layers_e.z, _626_fa_layers_f.xyz, _626_fa_layers_e.w, _9150 };\n    return _9177;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1795 = rect.zw - rect.xy;\n    float2 _1799 = _1795 * atlas;\n    float2 _1803 = ddx * _1799;\n    float2 _1807 = ddy * _1799;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1795), clamp(0.5f * log2(max(max(dot(_1803, _1803), dot(_1807, _1807)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1840 = _626_fa_counts.y < 0.5f;\n    bool _1847;\n    if (!_1840)\n    {\n        _1847 = _626_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1847 = _1840;\n    }\n    if (_1847)\n    {\n        return;\n    }\n    float3 _1853 = ddx(world_pos);\n    float3 _1856 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1860 = fa_cluster_texel(param);\n    int _1864 = int(_1860.w);\n    if (_1864 < 1)\n    {\n        return;\n    }\n    int _1874 = int(_626_fa_counts.y + 0.5f);\n    int param_1 = _1874;\n    float4 _1878 = fa_light_texel(param_1);\n    float2 _1881 = _1878.yz;\n    int _1885 = int(_1878.w);\n    int param_2 = _1874 + 1;\n    float4 _1890 = fa_light_texel(param_2);\n    float _1891 = _1890.x;\n    int _1897 = int(_626_fa_counts.w + 0.5f) - 1;\n    int _1901 = int(_1860.z);\n    float3 _2166;\n    for (int k = 0; k < _1864; k++)\n    {\n        int _1914 = _1901 + k;\n        int param_3 = _1885 + (_1914 >> 2);\n        int _1931 = (_1874 + 2) + (int(fa_light_texel(param_3)[_1914 & 3]) * 7);\n        int param_4 = _1931 + 6;\n        float4 _1936 = fa_light_texel(param_4);\n        if (((int(_1936.w + 0.5f) >> _1897) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1931;\n        float4 _1951 = fa_light_texel(param_5);\n        int param_6 = _1931 + 1;\n        float4 _1956 = fa_light_texel(param_6);\n        int param_7 = _1931 + 2;\n        float4 _1961 = fa_light_texel(param_7);\n        float3 _1964 = _1951.xyz;\n        float _1969 = dot(_1964, world_pos) + _1951.w;\n        float3 _1971 = _1956.xyz;\n        float _1976 = dot(_1971, world_pos) + _1956.w;\n        float3 _1978 = _1961.xyz;\n        float _1983 = dot(_1978, world_pos) + _1961.w;\n        bool _1988 = abs(_1969) > 0.5f;\n        bool _1996;\n        if (!_1988)\n        {\n            _1996 = abs(_1976) > 0.5f;\n        }\n        else\n        {\n            _1996 = _1988;\n        }\n        bool _2004;\n        if (!_1996)\n        {\n            _2004 = abs(_1983) > 0.5f;\n        }\n        else\n        {\n            _2004 = _1996;\n        }\n        if (_2004)\n        {\n            continue;\n        }\n        float _2019 = clamp(dot(geo_normal, normalize(_1978)) * _1936.z, 0.0f, 1.0f);\n        if (_2019 <= 0.0f)\n        {\n            continue;\n        }\n        float _2039 = (clamp((0.5f - abs(_1983)) * 10.0f, 0.0f, 1.0f) * _2019) * _1936.x;\n        float2 _2047 = float2(_1969 + 0.5f, 0.5f - _1976);\n        float2 _2057 = float2(dot(_1964, _1853), dot(_1971, _1853));\n        float2 _2067 = float2(dot(_1964, _1856), dot(_1971, _1856));\n        int param_8 = _1931 + 5;\n        float4 _2072 = fa_light_texel(param_8);\n        int param_9 = _1931 + 3;\n        float4 _2077 = fa_light_texel(param_9);\n        int param_10 = _1931 + 4;\n        float4 _2082 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2072.xyz;\n        bool _2092 = _2077.z > _2077.x;\n        if (_2092)\n        {\n            float4 param_11 = _2077;\n            float2 param_12 = _2047;\n            float2 param_13 = _1881;\n            float2 param_14 = _2057;\n            float2 param_15 = _2067;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1891 > 0.5f) && (_1891 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2118 = fa_dc_to_linear(param_16);\n                float4 _9228 = tx;\n                _9228.x = _2118.x;\n                _9228.y = _2118.y;\n                _9228.z = _2118.z;\n                tx = _9228;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2039 * tex_a) * _2072.w, 0.0f, 1.0f).xxx);\n        if (_2082.z > _2082.x)\n        {\n            float4 param_17 = _2082;\n            float2 param_18 = _2047;\n            float2 param_19 = _1881;\n            float2 param_20 = _2057;\n            float2 param_21 = _2067;\n            float4 _2162 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1891 > 1.5f)\n            {\n                float3 param_22 = _2162.xyz;\n                float3 _2172 = fa_dc_to_srgb(param_22);\n                _2166 = _2172;\n            }\n            else\n            {\n                _2166 = _2162.xyz;\n            }\n            float3 _2181 = (_2166 * 2.0f) - 1.0f.xxx;\n            float2 _2186 = _2181.xy * _1936.y;\n            float3 _2208 = (normalize(_1964) * _2186.x) + (normalize(_1971) * _2186.y);\n            float3 _2211 = normalize(normal);\n            normal = normalize(lerp(_2211, normalize((_2211 * max(_2181.z, 0.0500000007450580596923828125f)) + (_2208 - (_2211 * dot(_2211, _2208)))), clamp(_2039 * (_2092 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7029 = ix < org.x;\n    bool _7038;\n    if (!_7029)\n    {\n        _7038 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7038 = _7029;\n    }\n    bool _7046;\n    if (!_7038)\n    {\n        _7046 = iz < org.y;\n    }\n    else\n    {\n        _7046 = _7038;\n    }\n    bool _7055;\n    if (!_7046)\n    {\n        _7055 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7055 = _7046;\n    }\n    if (_7055)\n    {\n        return 0.0f;\n    }\n    int _7065 = ((ix & 31) * 32) + (iz & 31);\n    int _7070 = base + (_7065 >> 2);\n    float4 _7081 = fa_light_tex.Load(int3(int2(_7070 & 1023, _7070 >> 10), 0));\n    int _7084 = _7065 & 3;\n    float _7088;\n    if (_7084 == 0)\n    {\n        _7088 = _7081.x;\n    }\n    else\n    {\n        float _7096;\n        if (_7084 == 1)\n        {\n            _7096 = _7081.y;\n        }\n        else\n        {\n            float _7104;\n            if (_7084 == 2)\n            {\n                _7104 = _7081.z;\n            }\n            else\n            {\n                _7104 = _7081.w;\n            }\n            _7096 = _7104;\n        }\n        _7088 = _7096;\n    }\n    return float(y < (_7088 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_626_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7134 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7139 = _7134.xz - 0.5f.xx;\n    float2 _7142 = floor(_7139);\n    float2 _7146 = _7139 - _7142;\n    int _7150 = int(_7142.x);\n    int _7154 = int(_7142.y);\n    int _7158 = int(_626_fa_weather3.x);\n    int2 _7166 = int2(int(_626_fa_weather3.y), int(_626_fa_weather3.z));\n    int param = _7150;\n    int param_1 = _7154;\n    float _7174 = _7134.y;\n    float param_2 = _7174;\n    int param_3 = _7158;\n    int2 param_4 = _7166;\n    int _7182 = _7150 + 1;\n    int param_5 = _7182;\n    int param_6 = _7154;\n    float param_7 = _7174;\n    int param_8 = _7158;\n    int2 param_9 = _7166;\n    int _7196 = _7154 + 1;\n    int param_10 = _7150;\n    int param_11 = _7196;\n    float param_12 = _7174;\n    int param_13 = _7158;\n    int2 param_14 = _7166;\n    int param_15 = _7182;\n    int param_16 = _7196;\n    float param_17 = _7174;\n    int param_18 = _7158;\n    int2 param_19 = _7166;\n    float _7226 = _7146.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _7226), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _7226), _7146.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _626_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _6816 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _6826 = _6816 + dot(_6816, _6816.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_6826.x + _6826.y) * _6826.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _6840 = floor(p);\n    float2 _6843 = frac(p);\n    float2 _6851 = (_6843 * _6843) * (3.0f.xx - (_6843 * 2.0f));\n    float2 _6856 = mod(_6840, period.xx);\n    float2 _6863 = mod(_6840 + 1.0f.xx, period.xx);\n    float2 param = _6856;\n    float2 param_1 = float2(_6863.x, _6856.y);\n    float _6875 = _6851.x;\n    float2 param_2 = float2(_6856.x, _6863.y);\n    float2 param_3 = _6863;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _6875), lerp(fa_hash21(param_2), fa_hash21(param_3), _6875), _6851.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _6918 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_6918 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _6926 = xz * 3.0f;\n    float2 _6932 = mod(floor(_6926), 3840.0f.xx);\n    float2 param = _6932 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _6950 = frac(_6926) - 0.5f.xx;\n    float2 param_1 = _6932 + 3.0f.xx;\n    float2 param_2 = _6932 + 29.0f.xx;\n    float2 _6968 = _6950 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _6932 + 17.0f.xx;\n    float _6980 = frac((_626_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _6983 = length(_6968);\n    float _6988 = _6983 - (_6980 * 0.3499999940395355224609375f);\n    return (_6968 / max(_6983, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_6988 * 70.0f) * (((1.0f - _6980) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_6988)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_6950.x), abs(_6950.y))))) * _6918);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _7242 = clamp(_626_fa_weather.x, 0.0f, 1.0f);\n    float wet = _7242;\n    float _7246 = clamp(_626_fa_weather.y, 0.0f, 1.0f);\n    float snow = _7246;\n    float _7250 = clamp(_626_fa_weather.w, 0.0f, 1.0f);\n    float pud = _7250;\n    if (((_7242 <= 0.0f) && (_7246 <= 0.0f)) && (_7250 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _7268 = 1.0f - fa_shelter(param);\n    float _7270 = wet;\n    float _7271 = _7270 * _7268;\n    wet = _7271;\n    float _7273 = snow;\n    float _7274 = _7273 * _7268;\n    snow = _7274;\n    float _7276 = pud;\n    float _7277 = _7276 * _7268;\n    pud = _7277;\n    if (((_7271 <= 0.0f) && (_7274 <= 0.0f)) && (_7277 <= 0.0f))\n    {\n        return;\n    }\n    float3 _7292 = s.normal;\n    float _7296 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_7292).y);\n    float _7299 = s.metallic;\n    float _7301 = 1.0f - clamp(_7299, 0.0f, 1.0f);\n    float _7305 = 1.0f - _7296;\n    float _7306 = wet * _7305;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _7306) * _7301));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _7306);\n    float _7329 = (0.300000011920928955078125f * _7306) * _7301;\n    if (_7329 > s.clearcoat)\n    {\n        s.clearcoat = _7329;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _7342;\n    if (pud > 0.0f)\n    {\n        _7342 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _7342 = 0.0f;\n    }\n    if (_7342 > 0.0f)\n    {\n        float2 _7360 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _7360 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_7360 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _7394 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _7342) * _7305;\n        if (_7394 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _7394.xxx);\n            float _7409 = clamp(_626_fa_weather2.x, 0.0f, 1.0f);\n            if (_7409 > 0.0f)\n            {\n                float2 param_5 = _7360;\n                float param_6 = _7409;\n                float param_7 = fa_footprint;\n                float2 _7421 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_7421.x, 0.0f, _7421.y) * _7394);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _7394));\n            s.metallic *= (1.0f - _7394);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _7394);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _7394);\n            s.clearcoat = max(s.clearcoat, _7394);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_626_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_7296 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _7305;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _7296);\n    s.clearcoat *= _7305;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5510_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5510_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_626_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5451 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5451;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_626_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5567 = (1.0f - _626_fa_rpa_tile.w) - _626_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5572 = _626_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5567 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5572)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _626_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5567;\n            }\n        }\n        else\n        {\n            amb = _626_fa_ambient.xyz * _5567;\n        }\n    }\n    bool _5623 = _626_fa_rpa_tile.w > 0.0f;\n    if (_5623)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _626_fa_rpa_tile.xy;\n            float param_4 = _626_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _626_fa_rpa_tile.w);\n        }\n    }\n    bool _5654 = _626_fa_rpb_tile.w > 0.0f;\n    if (_5654)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _626_fa_rpb_tile.xy;\n            float param_7 = _626_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _626_fa_rpb_tile.w);\n        }\n    }\n    if ((_5572 || _5623) || _5654)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5471 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5474 = _5471.x;\n    float _5476 = _5471.z;\n    float2 e = float2(_5474, _5476);\n    if (_5471.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5476)) * ((_5474 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5474)) * ((_5476 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _7510 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _7515 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _7520 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _7525 = fa_light_texel(param_3);\n    bool _7528 = _7525.z < 0.5f;\n    bool _7536;\n    if (!_7528)\n    {\n        _7536 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _7536 = _7528;\n    }\n    if (_7536)\n    {\n        return 0.0f.xxx;\n    }\n    float _7543 = max(_7510.w, 9.9999997473787516355514526367188e-05f);\n    float3 _7546 = _7515.xyz;\n    float3 _7550 = _7510.xyz;\n    float3 _7554 = (fa_world_pos - _7550) / _7543.xxx;\n    float3 _7563 = min(_7554 + 0.5f.xxx, (_7546 - 0.5f.xxx) - _7554);\n    float _7572 = min(_7563.x, min(_7563.y, _7563.z));\n    if (!(_7572 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7587 = _7546 - 1.0f.xxx;\n    float3 _7588 = clamp(_7554, 0.0f.xxx, _7587);\n    float3 _7596 = min(floor(_7588), max(_7546 - 2.0f.xxx, 0.0f.xxx));\n    float3 _7600 = _7588 - _7596;\n    float3 _7612 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _7543));\n    int _7617 = int(_7520.y + 0.5f);\n    float _7622 = 0.3257350027561187744140625f * n.y;\n    float _7626 = 0.3257350027561187744140625f * n.z;\n    float _7630 = 0.3257350027561187744140625f * n.x;\n    float _7637 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _7644 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _7653 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _7660 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _7673 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _7680 = 8 + int(_7525.w);\n    float _7707;\n    float _7720;\n    float _7734;\n    for (int k = 0; k < _7680; k++)\n    {\n        float _7693 = float(k & 1);\n        float _7697 = float((k >> 1) & 1);\n        float _7701 = float((k >> 2) & 1);\n        if (_7693 > 0.5f)\n        {\n            _7707 = _7600.x;\n        }\n        else\n        {\n            _7707 = 1.0f - _7600.x;\n        }\n        if (_7697 > 0.5f)\n        {\n            _7720 = _7600.y;\n        }\n        else\n        {\n            _7720 = 1.0f - _7600.y;\n        }\n        if (_7701 > 0.5f)\n        {\n            _7734 = _7600.z;\n        }\n        else\n        {\n            _7734 = 1.0f - _7600.z;\n        }\n        float _7744 = (_7707 * _7720) * _7734;\n        if (!(_7744 > 0.0f))\n        {\n            continue;\n        }\n        float3 _7757 = min(_7596 + float3(_7693, _7697, _7701), _7587);\n        int _7777 = int(((_7520.x + _7757.x) + (_7515.x * (_7757.y + (_7515.y * _7757.z)))) + 0.5f);\n        float2 _7791 = float2(float(_7777 % _7617) * 10.0f, 1024.0f + (float(_7777 / _7617) * 11.0f));\n        float2 param_4 = _7791 + float2(9.5f, 10.5f);\n        float4 _7799 = fa_gi_fetch(param_4);\n        bool _7802 = _7799.y < 0.5f;\n        bool _7811;\n        if (!_7802)\n        {\n            _7811 = _7799.x > _7525.y;\n        }\n        else\n        {\n            _7811 = _7802;\n        }\n        if (_7811)\n        {\n            continue;\n        }\n        float3 _7823 = _7612 - (_7550 + (_7757 * _7543));\n        float _7826 = length(_7823);\n        float3 _7832 = _7823 / max(_7826, 9.9999997473787516355514526367188e-05f).xxx;\n        float _7842 = max(9.9999997473787516355514526367188e-05f, (dot(-_7832, n) + 1.0f) * 0.5f);\n        float w = _7744 * (_7842 * _7842);\n        float3 param_5 = _7832;\n        float2 param_6 = (_7791 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _7862 = fa_gi_fetch(param_6);\n        float _7869 = _7826 / max(_7520.z, 9.9999997473787516355514526367188e-05f);\n        float _7872 = _7862.x;\n        if (_7869 > _7872)\n        {\n            float _7885 = max(_7862.y - (_7872 * _7872), 0.0f);\n            float _7890 = _7869 - _7872;\n            float _7899 = _7885 / max(_7885 + (_7890 * _7890), 9.9999999600419720025001879548654e-13f);\n            w *= ((_7899 * _7899) * _7899);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _7791 + float2(0.5f, 10.5f);\n        float2 param_8 = _7791 + float2(1.5f, 10.5f);\n        float2 param_9 = _7791 + float2(2.5f, 10.5f);\n        float2 param_10 = _7791 + float2(3.5f, 10.5f);\n        float2 param_11 = _7791 + float2(4.5f, 10.5f);\n        float2 param_12 = _7791 + float2(5.5f, 10.5f);\n        float2 param_13 = _7791 + float2(6.5f, 10.5f);\n        float2 param_14 = _7791 + float2(7.5f, 10.5f);\n        float2 param_15 = _7791 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _7622)) + (fa_gi_fetch(param_9).xyz * _7626)) + (fa_gi_fetch(param_10).xyz * _7630)) + (fa_gi_fetch(param_11).xyz * _7637)) + (fa_gi_fetch(param_12).xyz * _7644)) + (fa_gi_fetch(param_13).xyz * _7653)) + (fa_gi_fetch(param_14).xyz * _7660)) + (fa_gi_fetch(param_15).xyz * _7673)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_7572 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8026;\n    if (_626_fa_gi.z > 0.5f)\n    {\n        _8026 = _7525.x;\n    }\n    else\n    {\n        _8026 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_7520.w * _8026);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _8047 = _626_fa_stereo_px.x > 0.0f;\n    bool _8055;\n    if (_8047)\n    {\n        _8055 = gl_FragCoord.x >= _626_fa_stereo_px.x;\n    }\n    else\n    {\n        _8055 = _8047;\n    }\n    float4 _8056;\n    if (_8055)\n    {\n        _8056 = _626_fa_camera_pos_r;\n    }\n    else\n    {\n        _8056 = _626_fa_camera_pos;\n    }\n    float3 _8068 = normalize(_8056.xyz - fa_world_pos);\n    int _8073 = int(_626_fa_gi.x + 0.5f);\n    int _8078 = int(_626_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _8078) && (k < 8); k++)\n    {\n        int param = _8073 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _8068;\n        float3 _8103 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8108 = param_3 * left;\n        acc += (_8103 * _8108);\n        left -= _8108;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_626_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8137 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8137;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_626_fa_gi_px.x > 0.5f)\n    {\n        float4 _8178 = float4(fa_world_pos, 1.0f);\n        float2 _8197 = float2(dot(_626_fa_ct_vpx, _8178), dot(_626_fa_ct_vpy, _8178)) / max(dot(_626_fa_ct_vpw, _8178), 9.9999997473787516355514526367188e-05f).xx;\n        float _8206;\n        if (_626_fa_ct_a.y > 0.5f)\n        {\n            _8206 = (_8197.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8206 = 0.5f - (_8197.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_8197.x * 0.5f) + 0.5f, _8206) * _626_fa_ct_a.zw), int2(0, 0), int2(_626_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_626_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _626_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_626_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_626_fa_cl_info.x) + int(_626_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_626_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5981;\n    if (fa_lm.z > 0.5f)\n    {\n        _5981 = 0.0f;\n    }\n    else\n    {\n        _5981 = 1.0f - clamp(_626_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5994 = _626_fa_gi_px.y > 0.5f;\n    if ((_5981 >= 1.0f) && (!_5994))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6009 = fa_light_texel(param_1);\n    bool _6024;\n    if (_5994)\n    {\n        _6024 = (int(_6009.y + 0.5f) & (int(_626_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6024 = _5994;\n    }\n    if (_6024)\n    {\n        return 0.0f;\n    }\n    bool _6029 = _5981 < 1.0f;\n    bool _6035;\n    if (_6029)\n    {\n        _6035 = _6009.w > 0.5f;\n    }\n    else\n    {\n        _6035 = _6029;\n    }\n    return _6035 ? _5981 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _793 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _806 = (c - (ru * hx)) - p;\n        float3 _812 = ru * (2.0f * hx);\n        float _818 = max(dot(_812, _812), 9.9999999392252902907785028219223e-09f);\n        float _822 = dot(_806, _812);\n        float t = clamp((-_822) / _818, 0.0f, 1.0f);\n        if (_793)\n        {\n            float _837 = dot(r, _812);\n            float _843 = _818 - (_837 * _837);\n            if (abs(_843) > (9.9999997473787516355514526367188e-06f * _818))\n            {\n                t = clamp(((dot(r, _806) * _837) - _822) / _843, 0.0f, 1.0f);\n            }\n        }\n        return (p + _806) + (_812 * t);\n    }\n    float3 q = p;\n    float _875 = dot(r, axis);\n    bool _883;\n    if (_793)\n    {\n        _883 = abs(_875) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _883 = _793;\n    }\n    if (_883)\n    {\n        float _893 = dot(c - p, axis) / _875;\n        if (_893 > 0.0f)\n        {\n            q = p + (r * _893);\n        }\n    }\n    float3 _906 = q - c;\n    float2 xy = float2(dot(_906, ru), dot(_906, uu));\n    if (shape > 0.5f)\n    {\n        float _921 = length(xy);\n        if (_921 > hx)\n        {\n            xy *= (hx / _921);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _674_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _674_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _712 = dot(d, right);\n    float _716 = dot(d, up);\n    float _727;\n    if (((_712 * _712) + (_716 * _716)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _727 = atan2(_716, _712) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _727 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_727 - floor(_727)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _501 = abs(d);\n    float _503 = _501.x;\n    float _505 = _501.y;\n    bool _506 = _503 >= _505;\n    bool _514;\n    if (_506)\n    {\n        _514 = _503 >= _501.z;\n    }\n    else\n    {\n        _514 = _506;\n    }\n    int _515;\n    if (_514)\n    {\n        _515 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _528;\n        if (_505 >= _501.z)\n        {\n            _528 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _528 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _515 = _528;\n    }\n    return _515;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _959 = fa_light_base(param);\n    bool _963 = _626_fa_ambient.w > 4.5f;\n    int param_1 = _959;\n    float4 _967 = fa_light_texel(param_1);\n    int param_2 = _959 + 1;\n    float4 _972 = fa_light_texel(param_2);\n    float _975 = _972.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _985 = _963 && (_975 > 2.5f);\n    fa_light_is_area = _985;\n    bool _987 = _975 < 0.5f;\n    float3 l;\n    if (_987)\n    {\n        l = normalize(_967.xyz);\n        if (_963)\n        {\n            int param_3 = _959 + 6;\n            float4 _1001 = fa_light_texel(param_3);\n            if (_1001.z > 0.5f)\n            {\n                int param_4 = _959 + 4;\n                float4 _1011 = fa_light_texel(param_4);\n                int param_5 = _959 + 5;\n                float4 _1016 = fa_light_texel(param_5);\n                float2 param_6 = _1001.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1011.xyz) * _1011.w, (-dot(world_pos, _1016.xyz)) * _1016.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1046 = _967.xyz;\n        float3 _1048 = _1046 - world_pos;\n        float3 to_light = _1048;\n        float _1051 = length(_1048);\n        float reach = _1051;\n        bool front = true;\n        if (_985)\n        {\n            int param_8 = _959 + 7;\n            reach = max(_1051 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _959 + 4;\n            float4 _1075 = fa_light_texel(param_9);\n            int param_10 = _959 + 5;\n            float4 _1080 = fa_light_texel(param_10);\n            int param_11 = _959 + 6;\n            float4 _1085 = fa_light_texel(param_11);\n            float _1086 = _1085.w;\n            int param_12 = _959 + 2;\n            float3 _1093 = normalize(fa_light_texel(param_12).xyz);\n            bool _1095 = _1086 > 1.5f;\n            bool _1103;\n            if (!_1095)\n            {\n                _1103 = dot(_1093, to_light) < 0.0f;\n            }\n            else\n            {\n                _1103 = _1095;\n            }\n            front = _1103;\n            float3 r = 0.0f.xxx;\n            bool _1110 = _626_fa_stereo_px.x > 0.0f;\n            bool _1121;\n            if (_1110)\n            {\n                _1121 = gl_FragCoord.x >= _626_fa_stereo_px.x;\n            }\n            else\n            {\n                _1121 = _1110;\n            }\n            float4 _1122;\n            if (_1121)\n            {\n                _1122 = _626_fa_camera_pos_r;\n            }\n            else\n            {\n                _1122 = _626_fa_camera_pos;\n            }\n            float3 _1135 = _1122.xyz - world_pos;\n            bool _1139 = dot(n, n) > 0.5f;\n            bool _1147;\n            if (_1139)\n            {\n                _1147 = dot(_1135, _1135) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1147 = _1139;\n            }\n            if (_1147)\n            {\n                r = reflect(-normalize(_1135), normalize(n));\n            }\n            float3 param_13 = _1046;\n            float3 param_14 = _1093;\n            float3 param_15 = _1075.xyz;\n            float3 param_16 = _1080.xyz;\n            float param_17 = _1075.w;\n            float param_18 = _1080.w;\n            float param_19 = _1086;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1183 = length(to_light);\n        dist = _1183;\n        l = to_light / max(_1183, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1197 = reach / max(_967.w, 0.001000000047497451305389404296875f);\n        float _1203 = clamp(1.0f - (_1197 * _1197), 0.0f, 1.0f);\n        float _1205;\n        if (front)\n        {\n            _1205 = _1203 * _1203;\n        }\n        else\n        {\n            _1205 = 0.0f;\n        }\n        atten = _1205;\n        bool _1216 = _975 < 2.5f;\n        if ((_975 > 1.5f) && _1216)\n        {\n            int param_22 = _959 + 2;\n            float4 _1224 = fa_light_texel(param_22);\n            float _1234 = _1224.w;\n            int param_23 = _959 + 3;\n            float4 _1239 = fa_light_texel(param_23);\n            float _1240 = _1239.x;\n            float cos_inner = _1240;\n            if (_1240 > 1.5f)\n            {\n                cos_inner = lerp(_1234, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1234, cos_inner, dot(-l, normalize(_1224.xyz)));\n        }\n        if (_963 && (_975 < 1.5f))\n        {\n            int param_24 = _959 + 6;\n            float4 _1264 = fa_light_texel(param_24);\n            if (_1264.z > 0.5f)\n            {\n                float3 _1272 = -to_light;\n                int param_25 = _959 + 4;\n                int param_26 = _959 + 5;\n                float3 _1286 = fa_light_texel(param_25).xyz;\n                float3 _1290 = fa_light_texel(param_26).xyz;\n                float3 _1299 = float3(dot(_1272, _1286), dot(_1272, _1290), dot(_1272, cross(_1286, _1290)));\n                float3 param_27 = _1299;\n                int _1303 = fa_cube_face(param_27);\n                int param_28 = _1303;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1330 = float2(dot(_1299, cross(param_29, param_30)), dot(_1299, param_30)) / max(dot(_1299, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1334 = _1303 / 3;\n                float2 param_31 = _1264.xy + (float2(float(_1303 - (_1334 * 3)), float(_1334)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1330.x), 0.5f - (0.5f * _1330.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _959 + 7;\n            float4 _1364 = fa_light_texel(param_33);\n            if (_1364.z > 0.5f)\n            {\n                int param_34 = _959 + 2;\n                int param_35 = _959 + 4;\n                int param_36 = _959 + 5;\n                float2 param_37 = _1364.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_963 && _1216)\n            {\n                int param_42 = _959 + 6;\n                float4 _1411 = fa_light_texel(param_42);\n                int param_43 = _959 + 7;\n                float4 _1416 = fa_light_texel(param_43);\n                bool _1419 = _1411.z > 0.5f;\n                bool _1426;\n                if (!_1419)\n                {\n                    _1426 = _1416.z > 0.5f;\n                }\n                else\n                {\n                    _1426 = _1419;\n                }\n                if (_1426)\n                {\n                    int param_44 = _959 + 2;\n                    float4 _1433 = fa_light_texel(param_44);\n                    float3 _1437 = normalize(_1433.xyz);\n                    int param_45 = _959 + 4;\n                    float4 _1442 = fa_light_texel(param_45);\n                    int param_46 = _959 + 5;\n                    float4 _1447 = fa_light_texel(param_46);\n                    if (_1419)\n                    {\n                        float3 _1455 = -to_light;\n                        float _1462 = _1433.w;\n                        float _1478 = 0.5f / max(dot(_1455, _1437) * (sqrt(max(1.0f - (_1462 * _1462), 0.0f)) / max(_1462, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1411.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1455, _1442.xyz) * _1478), 0.5f - (dot(_1455, _1447.xyz) * _1478));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1416.z > 0.5f)\n                    {\n                        float2 param_49 = _1416.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1437;\n                        float3 param_52 = _1442.xyz;\n                        float3 param_53 = _1447.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9081 = _972.xyz * atten;\n    if (_963)\n    {\n        _9081 *= fa_light_tint;\n    }\n    int _1546;\n    if (_987)\n    {\n        _1546 = 0;\n    }\n    else\n    {\n        _1546 = ((_975 > 1.5f) && (_975 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9092 = { l, _9081, atten, 1.0f, dist, _1546 };\n    return _9092;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _4941 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _4948 = fa_screen_tex.Load(int3(_4941, 0));\n    bool _4951 = _4948.w > 0.5f;\n    bool _4961;\n    if (_4951)\n    {\n        _4961 = abs(d - _4948.x) <= tol;\n    }\n    else\n    {\n        _4961 = _4951;\n    }\n    if (_4961)\n    {\n        best = min(best, mod(floor(_4948.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _4941;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3137 = int(face.y + 0.5f);\n    int _3148 = 32 >> _3137;\n    int _3151 = 32 >> ((want < _3137) ? _3137 : want);\n    int n = _3151;\n    float2 _3163 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3175 = int2(clamp(floor(_3163 * float(_3151)), 0.0f.xx, float(_3151 - 1).xx));\n    int2 page = _3175;\n    int _3193 = (((((_3148 * _3148) - (_3151 * _3151)) * 4) / 3) + (_3175.y * _3151)) + _3175.x;\n    int param = int(face.x + 0.5f) + (_3193 >> 2);\n    float4 _3203 = fa_light_texel(param);\n    int _3206 = _3193 & 3;\n    float _3210;\n    if (_3206 == 0)\n    {\n        _3210 = _3203.x;\n    }\n    else\n    {\n        float _3218;\n        if (_3206 == 1)\n        {\n            _3218 = _3203.y;\n        }\n        else\n        {\n            float _3226;\n            if (_3206 == 2)\n            {\n                _3226 = _3203.z;\n            }\n            else\n            {\n                _3226 = _3203.w;\n            }\n            _3218 = _3226;\n        }\n        _3210 = _3218;\n    }\n    if (_3210 < 0.5f)\n    {\n        return -1;\n    }\n    int _3245 = int(_3210 + 0.5f);\n    int _3249 = (_3245 >> 14) & 15;\n    int _3251 = 32 >> _3249;\n    n = _3251;\n    float _3254 = float(_3251);\n    page = int2(clamp(floor(_3163 * _3254), 0.0f.xx, float(_3251 - 1).xx));\n    int _3266 = (_3245 & 16383) - 1;\n    int _3271 = int(_2302_fa_vsm_az.w + 0.5f);\n    float _3282 = ((2.0f * face.z) * q.z) / (_3254 * 128.0f);\n    float _3287;\n    if (biases.y > 0.0f)\n    {\n        _3287 = biases.y;\n    }\n    else\n    {\n        _3287 = 1.5f * _3282;\n    }\n    float3 _3301 = q + (dq * _3287);\n    float _3309 = _3301.z;\n    int _3329 = _3266 / _3271;\n    float2 _3339 = float2(float(_3266 - (_3329 * _3271)), float(_3329)) * 136.0f;\n    uv = ((_3339 + 4.0f.xx) + clamp(((((_3301.xy / ((2.0f * face.z) * max(_3309, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2302_fa_vsm_atlas.xy;\n    rect = float4((_3339 + 0.5f.xx) / _2302_fa_vsm_atlas.xy, (_3339 + 135.5f.xx) / _2302_fa_vsm_atlas.xy);\n    float _3369;\n    if (biases.x > 0.0f)\n    {\n        _3369 = biases.x;\n    }\n    else\n    {\n        _3369 = 1.5f * _3282;\n    }\n    z = float4(_3309 - (_3369 * (1.0f + (0.5f * biases.z))), _3282, (_3282 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3245 >> 18);\n    return _3249;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2349 = fa_shadow_depth(param, param_1);\n    float _2353;\n    if (conv.x < 0.5f)\n    {\n        _2353 = _2349;\n    }\n    else\n    {\n        _2353 = (conv.y * conv.z) / (conv.z - (_2349 * (conv.z - conv.y)));\n    }\n    return _2353;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2251;\n    if (gl_FragCoord.x >= _626_fa_stereo_px.x)\n    {\n        _2251 = _626_fa_stereo_px.x;\n    }\n    else\n    {\n        _2251 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2251, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2399 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2405 = float2(cos(_2399), sin(_2399));\n    float2 dir = _2405;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2414;\n        if (k < 0.0f)\n        {\n            _2414 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2414 = k;\n        }\n        float _2437 = clamp((_2414 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2455 = sqrt((float(i) + 0.5f) * 0.0625f) * _2437;\n            float2 param_3 = uv + (dir * (_2302_fa_shadow_bias.zw * _2455));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2469 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2469 < (zr - (_2455 * plane)))\n            {\n                sum += _2469;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2497 = sum / cnt;\n        float _2507;\n        if (k < 0.0f)\n        {\n            _2507 = (-k) / max(_2497, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2507 = k;\n        }\n        fa_shadow_want = ((max(zr - _2497, 0.0f) * unit) * _2507) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2405;\n    }\n    float lit = 0.0f;\n    int _2541 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2541; i_1++)\n    {\n        float _2560 = sqrt((float(i_1) + 0.5f) / float(_2541)) * radius;\n        float2 param_7 = uv + (dir * (_2302_fa_shadow_bias.zw * _2560));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2560 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2541);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3403 = _626_fa_pbr.z < 0.5f;\n    bool _3410;\n    if (!_3403)\n    {\n        _3410 = _2302_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3410 = _3403;\n    }\n    if (_3410)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2302_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3423 = fa_light_texel(param);\n    float _3424 = _3423.x;\n    if (_3424 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3433 = int(_3424 + 0.5f);\n    int param_1 = _3433;\n    float4 _3437 = fa_light_texel(param_1);\n    int param_2 = _3433 + 1;\n    float4 _3442 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3445 = _3437.y;\n    if (_3445 > 0.0f)\n    {\n        float _3462 = 1.0f - smoothstep(0.75f * _3445, _3445, length(world - _2302_fa_shadow_eye.xyz));\n        fade = _3462;\n        if (_3462 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3470 = _3437.x;\n    bool _3471 = _3470 > 2.5f;\n    int face = 0;\n    bool _3475 = _3470 > 3.5f;\n    bool _3487;\n    if (!_3475)\n    {\n        bool _3480 = !_3471;\n        bool _3486;\n        if (_3480)\n        {\n            _3486 = _3470 > 1.5f;\n        }\n        else\n        {\n            _3486 = _3480;\n        }\n        _3487 = _3486;\n    }\n    else\n    {\n        _3487 = _3475;\n    }\n    if (_3487)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3501 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3507 = sqrt(1.0f - (_3501 * _3501));\n    int _3512 = int(_3437.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3471)\n    {\n        int param_4 = _3433 + 2;\n        float4 _3531 = fa_light_texel(param_4);\n        int param_5 = (_3433 + 3) + face;\n        float4 _3538 = fa_light_texel(param_5);\n        if (_3538.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3549 = world - lpos;\n        float3 axis;\n        if (_3475)\n        {\n            int param_6 = face;\n            float3 param_7 = _3549;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3507;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3433 + 4;\n            float3 _3579 = fa_light_texel(param_12).xyz;\n            int param_13 = _3433 + 5;\n            float3 _3585 = fa_light_texel(param_13).xyz;\n            int param_14 = _3433 + 6;\n            float3 _3591 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3549, _3579), dot(_3549, _3585), dot(_3549, _3591));\n            float3 _3611 = float3(dot(n, _3579), dot(n, _3585), dot(n, _3591));\n            axis = _3611;\n            dq = _3611 * _3507;\n        }\n        planes = _3531.xy;\n        bool _3621 = q.z < _3531.x;\n        bool _3630;\n        if (!_3621)\n        {\n            _3630 = q.z > planes.y;\n        }\n        else\n        {\n            _3630 = _3621;\n        }\n        bool _3643;\n        if (!_3630)\n        {\n            _3643 = abs(q.x) > (_3531.w * q.z);\n        }\n        else\n        {\n            _3643 = _3630;\n        }\n        bool _3656;\n        if (!_3643)\n        {\n            _3656 = abs(q.y) > (_3531.w * q.z);\n        }\n        else\n        {\n            _3656 = _3643;\n        }\n        if (_3656)\n        {\n            return 1.0f;\n        }\n        float _3663 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3442.xy, min(sqrt(1.0f - (_3663 * _3663)) / max(abs(dot(n, _3549)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3538.xy, _3531.w, 0.0f);\n        int _3736 = clamp(int(floor(log2(max(max((_2302_fa_vsm_sel.x * dot(world - _2302_fa_shadow_eye.xyz, _2302_fa_shadow_fwd.xyz)) + _2302_fa_vsm_sel.y, 0.0f) / max(_3531.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3442.z)), int(_3538.z + 0.5f), 5);\n        own = _3736;\n        bool _3741 = (_3512 == 2) && (_3736 < 5);\n        wide = _3741;\n        tries = _3741 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3750 = (_3433 + 2) + (face * 6);\n        int param_15 = _3750;\n        int param_16 = _3750 + 1;\n        int param_17 = _3750 + 3;\n        float4 _3764 = fa_light_texel(param_17);\n        int param_18 = _3750 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3750 + 5;\n        float4 _3773 = fa_light_texel(param_19);\n        float _3785 = _3773.x * max(dot(_3764, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3802 = clamp(dot(n, _3764.xyz), -1.0f, 1.0f);\n        float _3821 = min(sqrt(1.0f - (_3802 * _3802)) / max(abs(dot(n, world - lpos)) / max(dot(_3764, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3824 = _3442.y;\n        float _3826;\n        if (_3824 > 0.0f)\n        {\n            _3826 = _3824;\n        }\n        else\n        {\n            _3826 = 1.5f * _3785;\n        }\n        float4 _3846 = float4(world + (n * (_3826 * _3507)), 1.0f);\n        float _3850 = dot(_3764, _3846);\n        if (_3850 < _3773.y)\n        {\n            return 1.0f;\n        }\n        float2 _3867 = float2(dot(fa_light_texel(param_15), _3846), dot(fa_light_texel(param_16), _3846)) / _3850.xx;\n        uv = _3867;\n        bool _3872 = _3867.x < rect.x;\n        bool _3881;\n        if (!_3872)\n        {\n            _3881 = uv.x > rect.z;\n        }\n        else\n        {\n            _3881 = _3872;\n        }\n        bool _3890;\n        if (!_3881)\n        {\n            _3890 = uv.y < rect.y;\n        }\n        else\n        {\n            _3890 = _3881;\n        }\n        bool _3899;\n        if (!_3890)\n        {\n            _3899 = uv.y > rect.w;\n        }\n        else\n        {\n            _3899 = _3890;\n        }\n        if (_3899)\n        {\n            return 1.0f;\n        }\n        float _3905 = _3442.x;\n        float _3907;\n        if (_3905 > 0.0f)\n        {\n            _3907 = _3905;\n        }\n        else\n        {\n            _3907 = 1.5f * _3785;\n        }\n        z = float4(_3850 - (_3907 * (1.0f + (0.5f * _3821))), _3785, (_3785 * min(_3821, 3.0f)) * 0.5f, 0.0f);\n        planes = _3773.yz;\n    }\n    float s = -1.0f;\n    int _3947;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _3979;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3471)\n        {\n            if (wide)\n            {\n                _3947 = min((own + 2), 5);\n            }\n            else\n            {\n                _3947 = own;\n            }\n            int param_20 = _3947;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3968 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3968;\n            if (_3968 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _3979 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _3979 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3512;\n        float param_37 = _3437.w;\n        float param_38 = _3979;\n        float _4022 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4022 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4022;\n        if (_3471)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4042;\n    if (s < 0.0f)\n    {\n        _4042 = 1.0f;\n    }\n    else\n    {\n        _4042 = lerp(1.0f, s, fade);\n    }\n    return _4042;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4981 = _626_fa_ct_b.w > 0.5f;\n    bool _4987;\n    if (_4981)\n    {\n        _4987 = _626_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4987 = _4981;\n    }\n    bool _4993;\n    if (_4987)\n    {\n        _4993 = _2302_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4993 = _4987;\n    }\n    if (_4993)\n    {\n        int param = (int(_2302_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5005 = fa_light_texel(param);\n        float _5006 = _5005.z;\n        if (_5006 > 0.5f)\n        {\n            traced = true;\n            float _5019 = dot(_626_fa_ct_fwd.xyz, world) + _626_fa_ct_fwd.w;\n            float _5024 = fa_rt_slope;\n            float _5025 = ((0.00200000009499490261077880859375f * _5019) + 0.00999999977648258209228515625f) + _5024;\n            float4 _5031 = float4(world, 1.0f);\n            float _5036 = dot(_626_fa_ct_vpw, _5031);\n            if (_5036 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5053 = float2(dot(_626_fa_ct_vpx, _5031), dot(_626_fa_ct_vpy, _5031)) / _5036.xx;\n                float _5058 = (_5053.x * 0.5f) + 0.5f;\n                float _5062;\n                if (_626_fa_ct_a.y > 0.5f)\n                {\n                    _5062 = (_5053.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5062 = 0.5f - (_5053.y * 0.5f);\n                }\n                bool _5078 = _5058 >= 0.0f;\n                bool _5084;\n                if (_5078)\n                {\n                    _5084 = _5058 < 1.0f;\n                }\n                else\n                {\n                    _5084 = _5078;\n                }\n                bool _5090;\n                if (_5084)\n                {\n                    _5090 = _5062 >= 0.0f;\n                }\n                else\n                {\n                    _5090 = _5084;\n                }\n                bool _5096;\n                if (_5090)\n                {\n                    _5096 = _5062 < 1.0f;\n                }\n                else\n                {\n                    _5096 = _5090;\n                }\n                if (_5096)\n                {\n                    int2 _5103 = int2(_626_fa_ct_a.zw);\n                    int2 _5114 = clamp(int2(float2(_5058, _5062) * _626_fa_ct_a.zw), int2(0, 0), _5103 - int2(1, 1));\n                    bool _5117 = _5006 < 1.5f;\n                    float _5118;\n                    if (_5117)\n                    {\n                        _5118 = 1.0f;\n                    }\n                    else\n                    {\n                        _5118 = (_5006 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5132 = fa_screen_tex.Load(int3(_5114, 0));\n                    bool _5135 = _5132.w > 0.5f;\n                    bool _5145;\n                    if (_5135)\n                    {\n                        _5145 = abs(_5019 - _5132.x) <= _5025;\n                    }\n                    else\n                    {\n                        _5145 = _5135;\n                    }\n                    if (_5145)\n                    {\n                        best = mod(floor(_5132.z / _5118), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5114;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5114 + int2(-1, -1);\n                        int2 param_2 = _5103;\n                        float param_3 = _5019;\n                        float param_4 = _5025;\n                        float param_5 = _5118;\n                        float param_6 = best;\n                        float _5170 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5170;\n                        int2 param_7 = _5114 + int2(0, -1);\n                        int2 param_8 = _5103;\n                        float param_9 = _5019;\n                        float param_10 = _5025;\n                        float param_11 = _5118;\n                        float param_12 = _5170;\n                        float _5185 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5185;\n                        int2 param_13 = _5114 + int2(1, -1);\n                        int2 param_14 = _5103;\n                        float param_15 = _5019;\n                        float param_16 = _5025;\n                        float param_17 = _5118;\n                        float param_18 = _5185;\n                        float _5200 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5200;\n                        int2 param_19 = _5114 + int2(-1, 0);\n                        int2 param_20 = _5103;\n                        float param_21 = _5019;\n                        float param_22 = _5025;\n                        float param_23 = _5118;\n                        float param_24 = _5200;\n                        float _5215 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5215;\n                        int2 param_25 = _5114 + int2(1, 0);\n                        int2 param_26 = _5103;\n                        float param_27 = _5019;\n                        float param_28 = _5025;\n                        float param_29 = _5118;\n                        float param_30 = _5215;\n                        float _5230 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5230;\n                        int2 param_31 = _5114 + int2(-1, 1);\n                        int2 param_32 = _5103;\n                        float param_33 = _5019;\n                        float param_34 = _5025;\n                        float param_35 = _5118;\n                        float param_36 = _5230;\n                        float _5245 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5245;\n                        int2 param_37 = _5114 + int2(0, 1);\n                        int2 param_38 = _5103;\n                        float param_39 = _5019;\n                        float param_40 = _5025;\n                        float param_41 = _5118;\n                        float param_42 = _5245;\n                        float _5260 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5260;\n                        int2 param_43 = _5114 + int2(1, 1);\n                        int2 param_44 = _5103;\n                        float param_45 = _5019;\n                        float param_46 = _5025;\n                        float param_47 = _5118;\n                        float param_48 = _5260;\n                        float _5275 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5275;\n                    }\n                    if ((_626_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5294 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5103.x, 0), 0));\n                        float _5298;\n                        if (_5117)\n                        {\n                            _5298 = _5294.y;\n                        }\n                        else\n                        {\n                            float _5306;\n                            if (_5006 < 2.5f)\n                            {\n                                _5306 = _5294.z;\n                            }\n                            else\n                            {\n                                _5306 = _5294.w;\n                            }\n                            _5298 = _5306;\n                        }\n                        if (_5298 < 16777214.0f)\n                        {\n                            float param_49 = _5298;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5325 = !traced;\n    bool _5332;\n    if (!_5325)\n    {\n        _5332 = _626_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5332 = _5325;\n    }\n    if (_5332)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5345 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5345;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2290;\n    if (i == 0)\n    {\n        _2290 = _2302_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2308;\n        if (i == 1)\n        {\n            _2308 = _2302_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2316;\n            if (i == 2)\n            {\n                _2316 = _2302_fa_shadow_split.z;\n            }\n            else\n            {\n                _2316 = _2302_fa_shadow_split.w;\n            }\n            _2308 = _2316;\n        }\n        _2290 = _2308;\n    }\n    return _2290;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2606 = max(_2302_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2611 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2617 = sqrt(1.0f - (_2611 * _2611));\n    float _2625 = min(_2617 / max(_2611, 0.20000000298023223876953125f), 4.0f);\n    float _2630;\n    if (_2302_fa_shadow_bias.y > 0.0f)\n    {\n        _2630 = _2302_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2630 = 1.5f * _2302_fa_shadow_info[ci].x;\n    }\n    float4 _2655 = mul(float4(world + (n * (_2630 * _2617)), 1.0f), _2302_fa_shadow_mat[ci]);\n    rect = _2302_fa_shadow_rect[ci];\n    uv = _2655.xy;\n    z = 0.0f.xxxx;\n    float _2663 = _2655.x;\n    bool _2666 = _2663 < rect.x;\n    bool _2675;\n    if (!_2666)\n    {\n        _2675 = _2663 > rect.z;\n    }\n    else\n    {\n        _2675 = _2666;\n    }\n    bool _2684;\n    if (!_2675)\n    {\n        _2684 = _2655.y < rect.y;\n    }\n    else\n    {\n        _2684 = _2675;\n    }\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2655.y > rect.w;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2700;\n    if (!_2693)\n    {\n        _2700 = _2655.z > 1.0f;\n    }\n    else\n    {\n        _2700 = _2693;\n    }\n    if (_2700)\n    {\n        return false;\n    }\n    float _2709;\n    if (_2302_fa_shadow_bias.x > 0.0f)\n    {\n        _2709 = _2302_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2709 = 1.5f * _2302_fa_shadow_info[ci].x;\n    }\n    z = float4(_2655.z - ((_2709 * (1.0f + (0.5f * _2625))) / _2606), _2302_fa_shadow_info[ci].x, _2606, ((_2302_fa_shadow_info[ci].x * min(_2625, 3.0f)) * 0.5f) / _2606);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2302_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2759 = fa_vsm_texel(param);\n    int _2762 = entry & 3;\n    float _2765;\n    if (_2762 == 0)\n    {\n        _2765 = _2759.x;\n    }\n    else\n    {\n        float _2773;\n        if (_2762 == 1)\n        {\n            _2773 = _2759.y;\n        }\n        else\n        {\n            float _2781;\n            if (_2762 == 2)\n            {\n                _2781 = _2759.z;\n            }\n            else\n            {\n                _2781 = _2759.w;\n            }\n            _2773 = _2781;\n        }\n        _2765 = _2773;\n    }\n    return _2765;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2808 = 0.125f * exp2(float(level));\n    float _2814 = exp2(float(got - level));\n    float _2837 = _2808 * _2814;\n    return float4(_2302_fa_vsm_win[got].xy + (floor((page + floor(((_2302_fa_vsm_win[level].xy - _2302_fa_vsm_win[got].xy) / _2808.xx) + 0.5f.xx)) / _2814.xx) * _2837), _2837, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2856 = 0.125f * exp2(float(level));\n    float2 _2865 = floor((at - _2302_fa_vsm_win[level].xy) / _2856.xx);\n    float _2867 = _2865.x;\n    bool _2868 = _2867 < 0.0f;\n    bool _2875;\n    if (!_2868)\n    {\n        _2875 = _2865.y < 0.0f;\n    }\n    else\n    {\n        _2875 = _2868;\n    }\n    bool _2882;\n    if (!_2875)\n    {\n        _2882 = _2867 >= 64.0f;\n    }\n    else\n    {\n        _2882 = _2875;\n    }\n    bool _2889;\n    if (!_2882)\n    {\n        _2889 = _2865.y >= 64.0f;\n    }\n    else\n    {\n        _2889 = _2882;\n    }\n    if (_2889)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2905 = (int2(_2302_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2865)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2905.y * 64) + _2905.x;\n    float _2917 = fa_vsm_entry(param, param_1);\n    if (_2917 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2929 = (int(_2917 + 0.5f) >> 14) & 15;\n    if (_2929 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2929;\n        float2 param_4 = _2865;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2917);\n    }\n    return float4(_2302_fa_vsm_win[level].xy + (_2865 * _2856), _2856, _2917);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2966 = int(found.w + 0.5f);\n    int _2974 = (_2966 & 16383) - 1;\n    int _2980 = int(_2302_fa_vsm_az.w + 0.5f);\n    float _2984 = found.z * 0.0078125f;\n    float _2989;\n    if (_2302_fa_shadow_bias.y > 0.0f)\n    {\n        _2989 = _2302_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2989 = found.z * 0.01171875f;\n    }\n    float _3002 = _2989 * b.z;\n    int _3028 = _2974 / _2980;\n    float2 _3039 = float2(float(_2974 - (_3028 * _2980)), float(_3028)) * 136.0f;\n    uv = ((_3039 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3002)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2302_fa_vsm_atlas.xy;\n    rect = float4((_3039 + 0.5f.xx) / _2302_fa_vsm_atlas.xy, (_3039 + 135.5f.xx) / _2302_fa_vsm_atlas.xy);\n    float _3073 = max(_2302_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3078;\n    if (_2302_fa_shadow_bias.x > 0.0f)\n    {\n        _3078 = _2302_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3078 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3002)) - _2302_fa_vsm_ax.w) * _2302_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3078 * (1.0f + (0.5f * b.w))) / _3073), _2984, _3073, ((_2984 * min(b.w, 3.0f)) * 0.5f) / _3073);\n    fa_vsm_fresh = float(_2966 >> 18);\n    return (_2966 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_626_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4062 = int(_2302_fa_shadow_cfg.x + 0.5f);\n    if (_4062 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4071 = _2302_fa_shadow_lcfg.y > 0.5f;\n    float _4081 = dot(world - _2302_fa_shadow_eye.xyz, _2302_fa_shadow_fwd.xyz);\n    float _4084;\n    if (_4071)\n    {\n        _4084 = _2302_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4062 - 1;\n        _4084 = fa_shadow_split_at(param);\n    }\n    if (_4081 > _4084)\n    {\n        return 1.0f;\n    }\n    int _4106 = int(_2302_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4071)\n    {\n        int _4123 = int(_2302_fa_vsm_sel.w + 0.5f);\n        float _4138 = log2(max(((_2302_fa_vsm_sel.x * _4081) + _2302_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2302_fa_vsm_sel.z;\n        int _4143 = clamp(int(floor(_4138)), 0, _4123);\n        own = _4143;\n        if (((_2302_fa_shadow_cfg.y > 0.0f) && (_4138 > 0.0f)) && (_4143 < _4123))\n        {\n            t = clamp((frac(_4138) - (1.0f - _2302_fa_shadow_cfg.y)) / _2302_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4168 = (_4106 == 2) && (own < _4123);\n        wide = _4168;\n        int _4170;\n        if (_4168)\n        {\n            _4170 = min((own + 2), _4123);\n        }\n        else\n        {\n            _4170 = own;\n        }\n        m = _4170;\n        end = _4123 + 1;\n        tries = _4123 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4186 = _4062 > 1;\n        bool _4193;\n        if (_4186)\n        {\n            _4193 = _4081 > _2302_fa_shadow_split.x;\n        }\n        else\n        {\n            _4193 = _4186;\n        }\n        if (_4193)\n        {\n            m = 1;\n        }\n        bool _4197 = _4062 > 2;\n        bool _4204;\n        if (_4197)\n        {\n            _4204 = _4081 > _2302_fa_shadow_split.y;\n        }\n        else\n        {\n            _4204 = _4197;\n        }\n        if (_4204)\n        {\n            m = 2;\n        }\n        bool _4208 = _4062 > 3;\n        bool _4215;\n        if (_4208)\n        {\n            _4215 = _4081 > _2302_fa_shadow_split.z;\n        }\n        else\n        {\n            _4215 = _4208;\n        }\n        if (_4215)\n        {\n            m = 3;\n        }\n        int _4219 = min(_4062, 4);\n        end = _4219;\n        tries = _4219;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4071)\n    {\n        pa = float4(dot(world, _2302_fa_vsm_ax.xyz), dot(world, _2302_fa_vsm_ay.xyz), dot(n, _2302_fa_vsm_ax.xyz), dot(n, _2302_fa_vsm_ay.xyz));\n        float _4255 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4261 = sqrt(1.0f - (_4255 * _4255));\n        pb = float4(dot(world, _2302_fa_vsm_az.xyz), dot(n, _2302_fa_vsm_az.xyz), _4261, min(_4261 / max(_4255, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4354;\n    int _4425;\n    float _4453;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4071)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4308 = fa_vsm_page_at(param_1, param_2);\n            float _4310 = _4308.w;\n            bool _4311 = _4310 >= 0.0f;\n            has = _4311;\n            none = (_4310 > (-1.5f)) && (!_4311);\n            if (_4311)\n            {\n                float4 param_3 = _4308;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4331 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4331;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4347 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4347;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4354 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4354 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4106;\n            float param_25 = _2302_fa_shadow_cfg.w;\n            float param_26 = _4354;\n            float _4396 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4396;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4425 = end;\n            }\n            else\n            {\n                _4425 = m + 1;\n            }\n            m = _4425;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4071)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2302_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4453 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4453 = _2302_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4472 = _2302_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4453, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4081 - (fa_shadow_split_at(param_29) - _4472)) / _4472, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4071)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4071)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4521 = max(_2302_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2302_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4081 - (_2302_fa_shadow_split.x - _4521)) / _4521, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4542;\n        if ((found + 1) < _4062)\n        {\n            _4542 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4542 = 1.0f;\n        }\n        s = lerp(s, _4542, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4732 = _626_fa_ct_b.y > 0.5f;\n    bool _4738;\n    if (_4732)\n    {\n        _4738 = _626_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4738 = _4732;\n    }\n    if (_4738)\n    {\n        float _4752 = dot(_626_fa_ct_fwd.xyz, fa_world_pos) + _626_fa_ct_fwd.w;\n        float4 _4760 = float4(fa_world_pos, 1.0f);\n        float _4766 = dot(_626_fa_ct_vpw, _4760);\n        if (_4766 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4785 = float2(dot(_626_fa_ct_vpx, _4760), dot(_626_fa_ct_vpy, _4760)) / _4766.xx;\n            float _4790 = (_4785.x * 0.5f) + 0.5f;\n            float _4794;\n            if (_626_fa_ct_a.y > 0.5f)\n            {\n                _4794 = (_4785.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4794 = 0.5f - (_4785.y * 0.5f);\n            }\n            bool _4810 = _4790 >= 0.0f;\n            bool _4816;\n            if (_4810)\n            {\n                _4816 = _4790 < 1.0f;\n            }\n            else\n            {\n                _4816 = _4810;\n            }\n            bool _4822;\n            if (_4816)\n            {\n                _4822 = _4794 >= 0.0f;\n            }\n            else\n            {\n                _4822 = _4816;\n            }\n            bool _4828;\n            if (_4822)\n            {\n                _4828 = _4794 < 1.0f;\n            }\n            else\n            {\n                _4828 = _4822;\n            }\n            if (_4828)\n            {\n                int2 _4844 = clamp(int2(float2(_4790, _4794) * _626_fa_ct_a.zw), int2(0, 0), int2(_626_fa_ct_a.zw) - int2(1, 1));\n                float4 _4852 = fa_screen_tex.Load(int3(_4844, 0));\n                bool _4855 = _4852.w > 0.5f;\n                bool _4871;\n                if (_4855)\n                {\n                    _4871 = abs(_4752 - _4852.x) <= (((0.00200000009499490261077880859375f * _4752) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4871 = _4855;\n                }\n                if (_4871)\n                {\n                    rt_hit = true;\n                    rt_vis = _4852.y;\n                    if (_626_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4891 = fa_screen_tex.Load(int3(_4844 + int2(int(_626_fa_ct_a.z), 0), 0));\n                        float _4892 = _4891.x;\n                        if (_4892 < 16777214.0f)\n                        {\n                            float param = _4892;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4905 = _626_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _4905)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _4918 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _4918;\n    }\n    if (rt_hit)\n    {\n        float _4923;\n        if (_4905)\n        {\n            _4923 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4923 = rt_vis;\n        }\n        return _4923;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5707 = _626_fa_ct_a.x < 0.5f;\n    bool _5714;\n    if (!_5707)\n    {\n        _5714 = _2302_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5714 = _5707;\n    }\n    if (_5714)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2302_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5727 = fa_light_texel(param);\n    float _5728 = _5727.y;\n    float len = _5728;\n    if (_5728 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5738 = _626_fa_stereo_px.x > 0.0f;\n    bool _5746;\n    if (_5738)\n    {\n        _5746 = gl_FragCoord.x >= _626_fa_stereo_px.x;\n    }\n    else\n    {\n        _5746 = _5738;\n    }\n    float4 _5747;\n    if (_5746)\n    {\n        _5747 = _626_fa_camera_pos_r;\n    }\n    else\n    {\n        _5747 = _626_fa_camera_pos;\n    }\n    float _5758 = length(world - _5747.xyz);\n    float _5767 = 1.0f - smoothstep(0.5f * _626_fa_ct_b.x, _626_fa_ct_b.x, _5758);\n    if (_5767 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5773 = len;\n    float _5776 = min(_5773, 0.89999997615814208984375f * dist);\n    len = _5776;\n    float _5782 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5758);\n    float _5787 = _5782 + (0.5f * _5776);\n    float3 _5793 = world + (gn * _5782);\n    float _5795 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5856;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5810 = (float(k) + _5795) * 0.083333335816860198974609375f;\n        float3 _5818 = _5793 + (l * (_5810 * len));\n        float4 _5824 = float4(_5818, 1.0f);\n        float _5829 = dot(_626_fa_ct_vpw, _5824);\n        if (_5829 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5847 = float2(dot(_626_fa_ct_vpx, _5824), dot(_626_fa_ct_vpy, _5824)) / _5829.xx;\n        float _5851 = _5847.x * 0.5f;\n        float _5852 = _5851 + 0.5f;\n        if (_626_fa_ct_a.y > 0.5f)\n        {\n            _5856 = (_5847.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5856 = 0.5f - (_5847.y * 0.5f);\n        }\n        bool _5872 = _5852 < 0.0f;\n        bool _5879;\n        if (!_5872)\n        {\n            _5879 = _5852 >= 1.0f;\n        }\n        else\n        {\n            _5879 = _5872;\n        }\n        bool _5886;\n        if (!_5879)\n        {\n            _5886 = _5856 < 0.0f;\n        }\n        else\n        {\n            _5886 = _5879;\n        }\n        bool _5893;\n        if (!_5886)\n        {\n            _5893 = _5856 >= 1.0f;\n        }\n        else\n        {\n            _5893 = _5886;\n        }\n        if (_5893)\n        {\n            break;\n        }\n        float4 _5917 = fa_screen_tex.Load(int3(clamp(int2(float2(_5852, _5856) * _626_fa_ct_a.zw), int2(0, 0), int2(_626_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5917.w < 0.5f)\n        {\n            continue;\n        }\n        float _5935 = (dot(_626_fa_ct_fwd.xyz, _5818) + _626_fa_ct_fwd.w) - _5917.x;\n        if ((_5935 > _5782) && (_5935 < _5787))\n        {\n            occ = max(occ, (1.0f - (_5810 * _5810)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5852, 0.5f - _5851), min(_5856, 1.0f - _5856))));\n        }\n    }\n    return 1.0f - (occ * _5767);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6102 = fa_baked_keep(param);\n    if (_6102 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9105 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9105;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6128 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9107 = _6128.color;\n    float _9108 = _6128.attenuation;\n    float _9109 = _6128.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6132 = shadow_always || fa_light_is_area;\n    bool _6139;\n    if (!_6132)\n    {\n        _6139 = _2302_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6139 = _6132;\n    }\n    bool _6148;\n    if (!_6139)\n    {\n        _6148 = dot(seen, _6128.direction) > 0.0f;\n    }\n    else\n    {\n        _6148 = _6139;\n    }\n    bool _6157;\n    if (!_6148)\n    {\n        _6157 = dot(coat, _6128.direction) > 0.0f;\n    }\n    else\n    {\n        _6157 = _6148;\n    }\n    bool _6164;\n    if (_6157)\n    {\n        _6164 = _6128.type == 0;\n    }\n    else\n    {\n        _6164 = _6157;\n    }\n    if (_6164 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6128.direction;\n        float _6175 = fa_shadow_factor(param_5, param_6);\n        _9109 = _6175;\n        _9107 = (_9107 * _6175) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6192;\n        if (_6157)\n        {\n            _6192 = _6128.type != 0;\n        }\n        else\n        {\n            _6192 = _6157;\n        }\n        bool _6198;\n        if (_6192)\n        {\n            _6198 = _9108 > 0.0f;\n        }\n        else\n        {\n            _6198 = _6192;\n        }\n        if (_6198)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6128.direction;\n            float _6217 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9109 = _6217;\n            _9107 = (_9107 * _6217) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6236;\n    if (_6157)\n    {\n        _6236 = _626_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6236 = _6157;\n    }\n    bool _6242;\n    if (_6236)\n    {\n        _6242 = _9108 > 0.0f;\n    }\n    else\n    {\n        _6242 = _6236;\n    }\n    if (_6242)\n    {\n        float _6249;\n        if (_6128.type == 0)\n        {\n            _6249 = 1000000000.0f;\n        }\n        else\n        {\n            _6249 = _6128._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6128.direction;\n        float param_18 = _6249;\n        float _6267 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9109 *= _6267;\n        _9107 *= _6267;\n    }\n    float _6280 = _9108;\n    float _6281 = _6280 * _6102;\n    _9108 = _6281;\n    float3 _6285 = _9107;\n    float3 _6286 = _6285 * _6102;\n    _9107 = _6286;\n    LightSample _9124 = { _6128.direction, _6286, _6281, _9109, _6128._distance, _6128.type };\n    return _9124;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6300;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _6300 = 1.0f;\n    }\n    else\n    {\n        _6300 = _6306_dark;\n    }\n    return (s.albedo * l.color) * _6300;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2302_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2302_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4586 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4589;\n            if (_4586 == 0)\n            {\n                _4589 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4597;\n                if (_4586 == 1)\n                {\n                    _4597 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4605;\n                    if (_4586 == 2)\n                    {\n                        _4605 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4613;\n                        if (_4586 == 3)\n                        {\n                            _4613 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4623 = (_4586 == 4).xxx;\n                            _4613 = float3(_4623.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4623.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4623.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4605 = _4613;\n                    }\n                    _4597 = _4605;\n                }\n                _4589 = _4597;\n            }\n            paint = lerp(_4589, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4645 = int(_2302_fa_shadow_cfg.x + 0.5f);\n    float _4655 = dot(world - _2302_fa_shadow_eye.xyz, _2302_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4658 = _4645 > 0;\n    bool _4667;\n    if (_4658)\n    {\n        int param = _4645 - 1;\n        _4667 = _4655 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4667 = _4658;\n    }\n    if (_4667)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4671 = _4645 > 1;\n        bool _4678;\n        if (_4671)\n        {\n            _4678 = _4655 > _2302_fa_shadow_split.x;\n        }\n        else\n        {\n            _4678 = _4671;\n        }\n        if (_4678)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4682 = _4645 > 2;\n        bool _4689;\n        if (_4682)\n        {\n            _4689 = _4655 > _2302_fa_shadow_split.y;\n        }\n        else\n        {\n            _4689 = _4682;\n        }\n        if (_4689)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4693 = _4645 > 3;\n        bool _4700;\n        if (_4693)\n        {\n            _4700 = _4655 > _2302_fa_shadow_split.z;\n        }\n        else\n        {\n            _4700 = _4693;\n        }\n        if (_4700)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6387 = int2(frag) & int2(3, 3);\n    int _6390 = _6387.x;\n    int _6393 = _6387.y;\n    int _6394 = _6393 & 1;\n    int _6407 = _6393 >> 1;\n    return (float((4 * ((2 * ((_6390 & 1) ^ _6394)) + _6394)) + ((2 * ((_6390 >> 1) ^ _6407)) + _6407)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6430 = _626_fa_retro.z > 0.5f;\n    if (_6430)\n    {\n        float3 param = c;\n        float3 _6435 = fa_linear_to_srgb(param);\n        c = _6435;\n    }\n    float _6440 = exp2(_626_fa_retro.x) - 1.0f;\n    float _6445;\n    if (_626_fa_retro.y > 0.5f)\n    {\n        float _6455;\n        if (gl_FragCoord.x >= _626_fa_stereo_px.x)\n        {\n            _6455 = _626_fa_stereo_px.x;\n        }\n        else\n        {\n            _6455 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6455, 0.0f);\n        _6445 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6445 = 0.5f;\n    }\n    c = floor((c * _6440) + _6445.xxx) / _6440.xxx;\n    if (_6430)\n    {\n        float3 param_2 = c;\n        float3 _6485 = fa_srgb_to_linear(param_2);\n        c = _6485;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _8845 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _8845 = -_8845;\n    }\n    float2 param = fa_uv;\n    float2 _8312 = fa_retro_uv(param);\n    bool _8319 = _626_fa_stereo_px.x > 0.0f;\n    bool _8327;\n    if (_8319)\n    {\n        _8327 = gl_FragCoord.x >= _626_fa_stereo_px.x;\n    }\n    else\n    {\n        _8327 = _8319;\n    }\n    float4 _8328;\n    if (_8327)\n    {\n        _8328 = _626_fa_camera_pos_r;\n    }\n    else\n    {\n        _8328 = _626_fa_camera_pos;\n    }\n    float3 _8340 = normalize(_8328.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _8858 = { fa_world_pos, _8845, fa_world_tangent, _8312, fa_vertex_color, _8340, gl_FrontFacing };\n    SurfaceInput param_2 = _8858;\n    Surface _8348 = fa_standard_surface(param_2);\n    float3 _8876 = _8348.albedo;\n    float _8877 = _8348.alpha;\n    float3 _8878 = _8348.normal;\n    float _8879 = _8348.metallic;\n    float _8880 = _8348.roughness;\n    float _8881 = _8348.occlusion;\n    float3 _8882 = _8348.emission;\n    float _8883 = _8348.clearcoat;\n    float _8884 = _8348.clearcoat_roughness;\n    float3 _8885 = _8348.sheen_color;\n    float _8886 = _8348.sheen_roughness;\n    float _8887 = _8348.anisotropy;\n    float _8888 = _8348.anisotropy_rotation;\n    float _8889 = _8348.specular;\n    float _8890 = _8348.ior;\n    float3 _8891 = _8348.specular_color;\n    float _8892 = _8348.transmission;\n    float _8893 = _8348.thickness;\n    float3 _8894 = _8348.attenuation_color;\n    float _8895 = _8348.attenuation_distance;\n    float _8896 = _8348.hair;\n    float _8897 = _8348.hair_shift;\n    float _8898 = _8348.hair_secondary_shift;\n    float3 _8899 = _8348.hair_secondary_color;\n    float _8900 = _8348.hair_wrap;\n    float2 _8901 = _8348.hair_flow;\n    SurfaceInput _8866 = { fa_world_pos, _8845, fa_world_tangent, _8312, fa_vertex_color, _8340, gl_FrontFacing };\n    SurfaceInput param_3 = _8866;\n    Surface param_4 = _8348;\n    surface(param_3, param_4);\n    _8876 = param_4.albedo;\n    _8877 = param_4.alpha;\n    _8878 = param_4.normal;\n    _8879 = param_4.metallic;\n    _8880 = param_4.roughness;\n    _8881 = param_4.occlusion;\n    _8882 = param_4.emission;\n    _8883 = param_4.clearcoat;\n    _8884 = param_4.clearcoat_roughness;\n    _8885 = param_4.sheen_color;\n    _8886 = param_4.sheen_roughness;\n    _8887 = param_4.anisotropy;\n    _8888 = param_4.anisotropy_rotation;\n    _8889 = param_4.specular;\n    _8890 = param_4.ior;\n    _8891 = param_4.specular_color;\n    _8892 = param_4.transmission;\n    _8893 = param_4.thickness;\n    _8894 = param_4.attenuation_color;\n    _8895 = param_4.attenuation_distance;\n    _8896 = param_4.hair;\n    _8897 = param_4.hair_shift;\n    _8898 = param_4.hair_secondary_shift;\n    _8899 = param_4.hair_secondary_color;\n    _8900 = param_4.hair_wrap;\n    _8901 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _8845;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _8876 = param_7;\n    _8878 = param_8;\n    if (_626_fa_emissive.w < 0.5f)\n    {\n        Surface _9007 = { _8876, _8877, _8878, _8879, _8880, _8881, _8882, _8883, _8884, _8885, _8886, _8887, _8888, _8889, _8890, _8891, _8892, _8893, _8894, _8895, _8896, _8897, _8898, _8899, _8900, _8901 };\n        Surface param_9 = _9007;\n        float3 param_10 = _8845;\n        fa_apply_weather(param_9, param_10);\n        _8876 = param_9.albedo;\n        _8877 = param_9.alpha;\n        _8878 = param_9.normal;\n        _8879 = param_9.metallic;\n        _8880 = param_9.roughness;\n        _8881 = param_9.occlusion;\n        _8882 = param_9.emission;\n        _8883 = param_9.clearcoat;\n        _8884 = param_9.clearcoat_roughness;\n        _8885 = param_9.sheen_color;\n        _8886 = param_9.sheen_roughness;\n        _8887 = param_9.anisotropy;\n        _8888 = param_9.anisotropy_rotation;\n        _8889 = param_9.specular;\n        _8890 = param_9.ior;\n        _8891 = param_9.specular_color;\n        _8892 = param_9.transmission;\n        _8893 = param_9.thickness;\n        _8894 = param_9.attenuation_color;\n        _8895 = param_9.attenuation_distance;\n        _8896 = param_9.hair;\n        _8897 = param_9.hair_shift;\n        _8898 = param_9.hair_secondary_shift;\n        _8899 = param_9.hair_secondary_color;\n        _8900 = param_9.hair_wrap;\n        _8901 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_626_fa_emissive.w > 0.5f)\n    {\n        result = _8876;\n    }\n    else\n    {\n        float3 _8399 = _8878;\n        float3 _8400 = normalize(_8399);\n        _8878 = _8400;\n        float3 param_11 = _8400;\n        float3 lit = (fa_indirect_diffuse(param_11) * _8876) * _8881;\n        int _8419 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _8419; ln++)\n        {\n            int param_12 = ln;\n            int _8432 = fa_cl_light(param_12);\n            int param_13 = _8432;\n            if (fa_baked_keep(param_13) <= 0.0f)\n            {\n                continue;\n            }\n            int param_14 = _8432;\n            float3 param_15 = fa_world_pos;\n            float3 param_16 = _8845;\n            float3 param_17 = _8845;\n            float3 param_18 = _8845;\n            bool param_19 = true;\n            LightSample _8453 = fa_light_shadowed(param_14, param_15, param_16, param_17, param_18, param_19);\n            SurfaceInput _8874 = { fa_world_pos, _8845, fa_world_tangent, _8312, fa_vertex_color, _8340, gl_FrontFacing };\n            SurfaceInput param_20 = _8874;\n            Surface _9060 = { _8876, _8877, _8878, _8879, _8880, _8881, _8882, _8883, _8884, _8885, _8886, _8887, _8888, _8889, _8890, _8891, _8892, _8893, _8894, _8895, _8896, _8897, _8898, _8899, _8900, _8901 };\n            Surface param_21 = _9060;\n            LightSample param_22 = _8453;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _8468 = result;\n    float3 _8469 = _8468 + _8882;\n    result = _8469;\n    float3 param_23 = _8469;\n    float3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _8478 = _626_fa_fog.w > 0.0f;\n    bool _8485;\n    if (!_8478)\n    {\n        _8485 = _626_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _8485 = _8478;\n    }\n    if (_8485)\n    {\n        bool _8501;\n        if (_8319)\n        {\n            _8501 = gl_FragCoord.x >= _626_fa_stereo_px.x;\n        }\n        else\n        {\n            _8501 = _8319;\n        }\n        float4 _8502;\n        if (_8501)\n        {\n            _8502 = _626_fa_camera_pos_r;\n        }\n        else\n        {\n            _8502 = _626_fa_camera_pos;\n        }\n        float3 _8512 = fa_world_pos - _8502.xyz;\n        float _8518 = dot(_8512, _626_fa_fog_c.xyz);\n        bool _8522 = _626_fa_fog_c.w > 0.5f;\n        float _8523;\n        if (_8522)\n        {\n            _8523 = _8518;\n        }\n        else\n        {\n            _8523 = length(_8512);\n        }\n        float _8535 = _8523 - _626_fa_fog_b.x;\n        if (_8535 > 0.0f)\n        {\n            float _8544 = _626_fa_fog.w * _8535;\n            float tau = _8544 * _8544;\n            if (_626_fa_fog_b.y > 0.0f)\n            {\n                float _8560;\n                if (_8522)\n                {\n                    _8560 = fa_world_pos.y - (_626_fa_fog_c.y * _8518);\n                }\n                else\n                {\n                    bool _8580;\n                    if (_8319)\n                    {\n                        _8580 = gl_FragCoord.x >= _626_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _8580 = _8319;\n                    }\n                    float4 _8581;\n                    if (_8580)\n                    {\n                        _8581 = _626_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _8581 = _626_fa_camera_pos;\n                    }\n                    _8560 = _8581.y;\n                }\n                float _8600 = lerp(_8560, fa_world_pos.y, clamp(_626_fa_fog_b.x / _8523, 0.0f, 1.0f));\n                float _8604 = fa_world_pos.y - _8600;\n                float _8609 = _8600 - _626_fa_fog_b.z;\n                float _8614 = fa_world_pos.y - _626_fa_fog_b.z;\n                bool _8617 = _8609 <= 0.0f;\n                bool _8618 = !_8617;\n                bool _8624;\n                if (_8618)\n                {\n                    _8624 = _626_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8624 = _8617;\n                }\n                float _8625;\n                if (_8624)\n                {\n                    _8625 = _626_fa_fog_b.y;\n                }\n                else\n                {\n                    _8625 = _626_fa_fog_b.y * exp(-min(_626_fa_fog_b.w * _8609, 80.0f));\n                }\n                bool _8652;\n                if (_8618)\n                {\n                    _8652 = _626_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8652 = _8617;\n                }\n                float _8653;\n                if (_8652)\n                {\n                    _8653 = _626_fa_fog_b.y * _8609;\n                }\n                else\n                {\n                    _8653 = (_626_fa_fog_b.y * (1.0f - exp(-min(_626_fa_fog_b.w * _8609, 80.0f)))) / _626_fa_fog_b.w;\n                }\n                bool _8678 = _8614 <= 0.0f;\n                bool _8685;\n                if (!_8678)\n                {\n                    _8685 = _626_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _8685 = _8678;\n                }\n                float _8686;\n                if (_8685)\n                {\n                    _8686 = _626_fa_fog_b.y * _8614;\n                }\n                else\n                {\n                    _8686 = (_626_fa_fog_b.y * (1.0f - exp(-min(_626_fa_fog_b.w * _8614, 80.0f)))) / _626_fa_fog_b.w;\n                }\n                float _8713;\n                if (abs(_8604) < 0.001000000047497451305389404296875f)\n                {\n                    _8713 = _8625;\n                }\n                else\n                {\n                    _8713 = (_8686 - _8653) / _8604;\n                }\n                tau += (_8535 * max(_8713, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_626_fa_retro.w > 0.5f)\n            {\n                f = clamp((_8523 - _626_fa_retro_b.x) / max(_626_fa_retro_b.y - _626_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _626_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_626_fa_retro.x > 0.0f)\n    {\n        float3 param_25 = result;\n        float3 _8783 = fa_retro_depth(param_25);\n        result = _8783;\n    }\n    fa_frag_color = float4(result, _8877);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_626",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2302",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6306",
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
            "inst_name": "_626",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2302",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6306",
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
            "inst_name": "_626",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2302",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6306",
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
            "inst_name": "_626",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2302",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6306",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _78_fa_view_proj : packoffset(c0);\n    row_major float4x4 _78_fa_light_vp : packoffset(c4);\n    float4 _78_fa_uv_scale : packoffset(c8);\n    float4 _78_fa_time : packoffset(c9);\n    float4 _78_fa_lm_so : packoffset(c10);\n    float4 _78_fa_retro : packoffset(c11);\n    float4 _78_fa_weather : packoffset(c12);\n    float4 _78_fa_weather2 : packoffset(c13);\n    float4 _78_fa_wind_a : packoffset(c14);\n    float4 _78_fa_wind_b : packoffset(c15);\n    row_major float4x4 _78_fa_view_proj_r : packoffset(c16);\n    float4 _78_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _372_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _372_fa_vel_prev_vp : packoffset(c4);\n    float4 _372_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _186 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_186 >> 16) & 255), float((_186 >> 8) & 255), float(_186 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _78_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _635 = { mul(float4(position, 1.0f), model).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * _78_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _635;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _87 = _78_fa_stereo.x > 0.5f;\n    bool _97;\n    if (_87)\n    {\n        _97 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _97 = _87;\n    }\n    float4x4 _99;\n    if (_97)\n    {\n        _99 = _78_fa_view_proj_r;\n    }\n    else\n    {\n        _99 = _78_fa_view_proj;\n    }\n    return _99;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _115 = _78_fa_retro.x > 0.0f;\n    bool _122;\n    if (_115)\n    {\n        _122 = p.w > 0.0f;\n    }\n    else\n    {\n        _122 = _115;\n    }\n    if (_122)\n    {\n        float2 _135 = float2(_78_fa_retro.x * _78_fa_retro.y, _78_fa_retro.x) * 0.5f;\n        float4 _136 = p;\n        float _139 = p.w;\n        float _150 = p.w;\n        float2 _151 = (floor(((_136.xy / _139.xx) * _135) + 0.5f.xx) / _135) * _150;\n        p.x = _151.x;\n        p.y = _151.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _163;\n    if (_78_fa_retro.z > 0.5f)\n    {\n        _163 = uv * p.w;\n    }\n    else\n    {\n        _163 = uv;\n    }\n    return _163;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _376;\n    if (has_prev)\n    {\n        _376 = _372_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _376 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _391 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _642 = _391.world_pos;\n    float4 _401 = float4(_642, 1.0f);\n    fa_world_pos = _642;\n    fa_world_normal = _391.world_normal;\n    fa_world_tangent = _391.world_tangent;\n    fa_vertex_color = _391.color;\n    float4 _419 = mul(_401, fa_view_proj_eye());\n    float4 clip = _419;\n    float4 param_6 = _419;\n    float4 _425 = fa_retro_snap(param_6);\n    clip = _425;\n    float2 param_7 = _391.uv;\n    float4 param_8 = _425;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -mul(_401, _78_fa_light_vp).z;\n    fa_pre_r0 = float3(_78_fa_light_vp[0].x, _78_fa_light_vp[1].x, _78_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_78_fa_light_vp[0].y, _78_fa_light_vp[1].y, _78_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_78_fa_light_vp[0].z, _78_fa_light_vp[1].z, _78_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_376)\n    {\n        float4 _489 = float4(position, 1.0f);\n        fa_vel_cur = float3(mul(_401, _372_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4((_642 + mul(_489, fa_prev_model()).xyz) - mul(_489, model).xyz, 1.0f), _372_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _199_fa_camera_pos : packoffset(c0);\n    float4 _199_fa_ambient : packoffset(c1);\n    float4 _199_fa_base_color : packoffset(c2);\n    float4 _199_fa_emissive : packoffset(c3);\n    float4 _199_fa_model_emissive : packoffset(c4);\n    float4 _199_fa_pbr : packoffset(c5);\n    float4 _199_fa_maps : packoffset(c6);\n    float4 _199_fa_fog : packoffset(c7);\n    float4 _199_fa_fog_b : packoffset(c8);\n    float4 _199_fa_fog_c : packoffset(c9);\n    float4 _199_fa_counts : packoffset(c10);\n    float4 _199_fa_env_sky : packoffset(c11);\n    float4 _199_fa_env_horizon : packoffset(c12);\n    float4 _199_fa_time : packoffset(c13);\n    float4 _199_fa_cl_vpx : packoffset(c14);\n    float4 _199_fa_cl_vpy : packoffset(c15);\n    float4 _199_fa_cl_vpw : packoffset(c16);\n    float4 _199_fa_cl_fwd : packoffset(c17);\n    float4 _199_fa_cl_grid : packoffset(c18);\n    float4 _199_fa_cl_info : packoffset(c19);\n    float4 _199_fa_layers_a : packoffset(c20);\n    float4 _199_fa_layers_b : packoffset(c21);\n    float4 _199_fa_layers_c : packoffset(c22);\n    float4 _199_fa_layers_d : packoffset(c23);\n    float4 _199_fa_ct_a : packoffset(c24);\n    float4 _199_fa_ct_b : packoffset(c25);\n    float4 _199_fa_ct_vpx : packoffset(c26);\n    float4 _199_fa_ct_vpy : packoffset(c27);\n    float4 _199_fa_ct_vpw : packoffset(c28);\n    float4 _199_fa_ct_fwd : packoffset(c29);\n    float4 _199_fa_tr_a : packoffset(c30);\n    float4 _199_fa_tr_b : packoffset(c31);\n    float4 _199_fa_probe_sh[9] : packoffset(c32);\n    float4 _199_fa_atlas : packoffset(c41);\n    float4 _199_fa_rpa_tile : packoffset(c42);\n    float4 _199_fa_rpa_pos : packoffset(c43);\n    float4 _199_fa_rpa_bx : packoffset(c44);\n    float4 _199_fa_rpa_by : packoffset(c45);\n    float4 _199_fa_rpa_bz : packoffset(c46);\n    float4 _199_fa_rpb_tile : packoffset(c47);\n    float4 _199_fa_rpb_pos : packoffset(c48);\n    float4 _199_fa_rpb_bx : packoffset(c49);\n    float4 _199_fa_rpb_by : packoffset(c50);\n    float4 _199_fa_rpb_bz : packoffset(c51);\n    float4 _199_fa_gi : packoffset(c52);\n    float4 _199_fa_gi_px : packoffset(c53);\n    float4 _199_fa_retro : packoffset(c54);\n    float4 _199_fa_retro_b : packoffset(c55);\n    float4 _199_fa_layers_e : packoffset(c56);\n    float4 _199_fa_layers_f : packoffset(c57);\n    float4 _199_fa_leaf_a : packoffset(c58);\n    float4 _199_fa_leaf_b : packoffset(c59);\n    float4 _199_fa_weather : packoffset(c60);\n    float4 _199_fa_weather2 : packoffset(c61);\n    float4 _199_fa_weather3 : packoffset(c62);\n    float4 _199_fa_weather4 : packoffset(c63);\n    float4 _199_fa_camera_pos_r : packoffset(c64);\n    float4 _199_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _205;\n    if (_199_fa_retro_b.z > 0.5f)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param = _199_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _1023 = base_t;\n    _1023.x = _258.x;\n    _1023.y = _258.y;\n    _1023.z = _258.z;\n    base_t = _1023;\n    float4 _274 = (_1023 * _199_fa_base_color) * i.vertex_color;\n    float3 _966 = i.world_normal;\n    float2 _989 = 0.0f.xx;\n    if (_199_fa_maps.z > 0.5f)\n    {\n        float param_4 = _199_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0f) - 1.0f.xxx;\n        bool _321 = _199_fa_layers_f.w > 0.5f;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _989 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199_fa_maps.x;\n            float3 _1031 = _337;\n            _1031.x = _339.x;\n            _1031.y = _339.y;\n            m = _1031;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _1031;\n            _966 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_10 = _199_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _1034 = mrt;\n    _1034.x = _370.x;\n    _1034.y = _370.y;\n    _1034.z = _370.z;\n    mrt = _1034;\n    float4 _402 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_14 = _199_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _971 = _199_fa_layers_a.x;\n    float _972 = _199_fa_layers_a.y;\n    float _975 = _199_fa_layers_a.z;\n    float _974 = _199_fa_layers_b.w;\n    float _977 = _199_fa_layers_c.x;\n    if (_199_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_199_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _971 *= _414.y;\n            _972 *= _414.z;\n            _974 *= _402.w;\n        }\n        if (_199_fa_layers_c.z > 1.5f)\n        {\n            _975 *= mrt.x;\n            _977 *= mrt.w;\n        }\n    }\n    Surface _1016 = { _274.xyz, _274.w, _966, clamp(_199_fa_pbr.x * _370.z, 0.0f, 1.0f), clamp(_199_fa_pbr.y * _370.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_199_fa_maps.y * (_414.x - 1.0f)), _199_fa_emissive.xyz + (_199_fa_model_emissive.xyz * _446), _971, _972, _199_fa_layers_b.xyz, _974, _975, _199_fa_layers_a.w, _977, _199_fa_layers_c.y, _199_fa_layers_d.xyz, _199_fa_tr_a.x, _199_fa_tr_a.y, _199_fa_tr_b.xyz, _199_fa_tr_a.z, _199_fa_layers_e.x, _199_fa_layers_e.y, _199_fa_layers_e.z, _199_fa_layers_f.xyz, _199_fa_layers_e.w, _989 };\n    return _1016;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _837 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _837 = -_837;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    bool _624 = _199_fa_stereo_px.x > 0.0f;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199_fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199_fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199_fa_camera_pos;\n    }\n    float3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput _850 = { fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_1 = _850;\n    SurfaceInput _858 = { fa_world_pos, _837, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_2 = _858;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _661 = normalize(param_3.normal);\n    float3 _676 = normalize(float3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / ((abs(_676.x) + abs(_676.y)) + abs(_688)).xx;\n    if (_688 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_199",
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
            "inst_name": "_199",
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
            "inst_name": "_199",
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
            "inst_name": "_199",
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
