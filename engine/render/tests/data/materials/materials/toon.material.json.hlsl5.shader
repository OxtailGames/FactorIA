{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "hlsl5",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _646_fa_camera_pos : packoffset(c0);\n    float4 _646_fa_ambient : packoffset(c1);\n    float4 _646_fa_base_color : packoffset(c2);\n    float4 _646_fa_emissive : packoffset(c3);\n    float4 _646_fa_model_emissive : packoffset(c4);\n    float4 _646_fa_pbr : packoffset(c5);\n    float4 _646_fa_maps : packoffset(c6);\n    float4 _646_fa_fog : packoffset(c7);\n    float4 _646_fa_fog_b : packoffset(c8);\n    float4 _646_fa_fog_c : packoffset(c9);\n    float4 _646_fa_counts : packoffset(c10);\n    float4 _646_fa_env_sky : packoffset(c11);\n    float4 _646_fa_env_horizon : packoffset(c12);\n    float4 _646_fa_time : packoffset(c13);\n    float4 _646_fa_cl_vpx : packoffset(c14);\n    float4 _646_fa_cl_vpy : packoffset(c15);\n    float4 _646_fa_cl_vpw : packoffset(c16);\n    float4 _646_fa_cl_fwd : packoffset(c17);\n    float4 _646_fa_cl_grid : packoffset(c18);\n    float4 _646_fa_cl_info : packoffset(c19);\n    float4 _646_fa_layers_a : packoffset(c20);\n    float4 _646_fa_layers_b : packoffset(c21);\n    float4 _646_fa_layers_c : packoffset(c22);\n    float4 _646_fa_layers_d : packoffset(c23);\n    float4 _646_fa_ct_a : packoffset(c24);\n    float4 _646_fa_ct_b : packoffset(c25);\n    float4 _646_fa_ct_vpx : packoffset(c26);\n    float4 _646_fa_ct_vpy : packoffset(c27);\n    float4 _646_fa_ct_vpw : packoffset(c28);\n    float4 _646_fa_ct_fwd : packoffset(c29);\n    float4 _646_fa_tr_a : packoffset(c30);\n    float4 _646_fa_tr_b : packoffset(c31);\n    float4 _646_fa_probe_sh[9] : packoffset(c32);\n    float4 _646_fa_atlas : packoffset(c41);\n    float4 _646_fa_rpa_tile : packoffset(c42);\n    float4 _646_fa_rpa_pos : packoffset(c43);\n    float4 _646_fa_rpa_bx : packoffset(c44);\n    float4 _646_fa_rpa_by : packoffset(c45);\n    float4 _646_fa_rpa_bz : packoffset(c46);\n    float4 _646_fa_rpb_tile : packoffset(c47);\n    float4 _646_fa_rpb_pos : packoffset(c48);\n    float4 _646_fa_rpb_bx : packoffset(c49);\n    float4 _646_fa_rpb_by : packoffset(c50);\n    float4 _646_fa_rpb_bz : packoffset(c51);\n    float4 _646_fa_gi : packoffset(c52);\n    float4 _646_fa_gi_px : packoffset(c53);\n    float4 _646_fa_retro : packoffset(c54);\n    float4 _646_fa_retro_b : packoffset(c55);\n    float4 _646_fa_layers_e : packoffset(c56);\n    float4 _646_fa_layers_f : packoffset(c57);\n    float4 _646_fa_leaf_a : packoffset(c58);\n    float4 _646_fa_leaf_b : packoffset(c59);\n    float4 _646_fa_weather : packoffset(c60);\n    float4 _646_fa_weather2 : packoffset(c61);\n    float4 _646_fa_vt[5] : packoffset(c62);\n    float4 _646_fa_weather3 : packoffset(c67);\n    float4 _646_fa_weather4 : packoffset(c68);\n    float4 _646_fa_camera_pos_r : packoffset(c69);\n    float4 _646_fa_stereo_px : packoffset(c70);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2325_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2325_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2325_fa_shadow_info[4] : packoffset(c20);\n    float4 _2325_fa_shadow_split : packoffset(c24);\n    float4 _2325_fa_shadow_cfg : packoffset(c25);\n    float4 _2325_fa_shadow_bias : packoffset(c26);\n    float4 _2325_fa_shadow_eye : packoffset(c27);\n    float4 _2325_fa_shadow_fwd : packoffset(c28);\n    float4 _2325_fa_shadow_lcfg : packoffset(c29);\n    float4 _2325_fa_vsm_win[12] : packoffset(c30);\n    float4 _2325_fa_vsm_ax : packoffset(c42);\n    float4 _2325_fa_vsm_ay : packoffset(c43);\n    float4 _2325_fa_vsm_az : packoffset(c44);\n    float4 _2325_fa_vsm_sel : packoffset(c45);\n    float4 _2325_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6235_dark : packoffset(c0);\n    float _6235_fa_pad0 : packoffset(c0.y);\n    float _6235_fa_pad1 : packoffset(c0.z);\n    float _6235_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6687;\n    if (_646_fa_retro_b.z > 0.5f)\n    {\n        _6687 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6687 = uv;\n    }\n    return _6687;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1587 = _646_fa_cl_info.x < 0.0f;\n    bool _1594;\n    if (!_1587)\n    {\n        _1594 = _646_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1594 = _1587;\n    }\n    bool _1602;\n    if (!_1594)\n    {\n        _1602 = _646_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1602 = _1594;\n    }\n    bool _1609;\n    if (!_1602)\n    {\n        _1609 = _646_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1609 = _1602;\n    }\n    bool _1616;\n    if (!_1609)\n    {\n        _1616 = _646_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1616 = _1609;\n    }\n    if (_1616)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1626 = float4(world_pos, 1.0f);\n    float _1632 = dot(_646_fa_cl_vpw, _1626);\n    if (!(_1632 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1654 = float2(dot(_646_fa_cl_vpx, _1626), dot(_646_fa_cl_vpy, _1626)) / _1632.xx;\n    int _1658 = int(_646_fa_cl_grid.x);\n    int _1662 = int(_646_fa_cl_grid.y);\n    int param = (int(_646_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_646_fa_cl_fwd.xyz, world_pos) + _646_fa_cl_fwd.w, _646_fa_cl_grid.w) / _646_fa_cl_grid.w) * _646_fa_cl_grid.z)), 0, int(_646_fa_cl_info.y) - 1) * _1662) + clamp(int(floor(((_1654.y * 0.5f) + 0.5f) * _646_fa_cl_grid.y)), 0, _1662 - 1)) * _1658)) + clamp(int(floor(((_1654.x * 0.5f) + 0.5f) * _646_fa_cl_grid.x)), 0, _1658 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1738 = fa_cluster_texel(param);\n    return int2(int(_1738.x), int(_1738.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _5984 = dot(_646_fa_ct_fwd.xyz, world_pos) + _646_fa_ct_fwd.w;\n    float _5987 = fwidth(_5984);\n    bool _5990 = _646_fa_ct_b.y > 0.5f;\n    bool _5997;\n    if (!_5990)\n    {\n        _5997 = _646_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _5997 = _5990;\n    }\n    if (_5997)\n    {\n        fa_rt_slope = min(1.5f * _5987, 0.100000001490116119384765625f * _5984);\n    }\n    fa_cl_ndir = int(_646_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6012 = fa_cluster_lookup(param);\n    fa_cl_slot = _6012.x;\n    fa_cl_local = _6012.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6264;\n    if (info.x < 0.0f)\n    {\n        _6264 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6264 = info.x;\n    }\n    int _6275 = int(_6264);\n    int param = _6275 + (level >> 1);\n    float4 _6282 = fa_vt_texel(param);\n    float2 _6287;\n    if ((level & 1) == 0)\n    {\n        _6287 = _6282.xy;\n    }\n    else\n    {\n        _6287 = _6282.zw;\n    }\n    float2 _6305 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6308 = frac(uv);\n    float2 _6322 = min(floor((_6308 * _6305) * 0.0078125f.xx), ceil(_6305 * 0.0078125f.xx) - 1.0f.xx);\n    int _6338 = (int(_6287.x) + (int(_6322.y) * int(_6287.y))) + int(_6322.x);\n    int param_1 = (_6275 + 8) + (_6338 >> 2);\n    float4 _6346 = fa_vt_texel(param_1);\n    int _6349 = _6338 & 3;\n    float _6353;\n    if (_6349 == 0)\n    {\n        _6353 = _6346.x;\n    }\n    else\n    {\n        float _6361;\n        if (_6349 == 1)\n        {\n            _6361 = _6346.y;\n        }\n        else\n        {\n            float _6369;\n            if (_6349 == 2)\n            {\n                _6369 = _6346.z;\n            }\n            else\n            {\n                _6369 = _6346.w;\n            }\n            _6361 = _6369;\n        }\n        _6353 = _6361;\n    }\n    float _6383 = max(_6353 - 1.0f, 0.0f);\n    float _6388 = floor(_6383 * 0.000244140625f);\n    float _6393 = _6383 - (_6388 * 4096.0f);\n    float _6397 = floor(_6393 * 0.015625f);\n    float2 _6413 = max(floor(info.yz * exp2(-_6388)), 1.0f.xx);\n    return float4((((float2(_6393 - (_6397 * 64.0f), _6397) * 136.0f) + 4.0f.xx) + clamp((_6308 * _6413) - (min(floor(_6322 * exp2(float(level) - _6388)), ceil(_6413 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6413 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6466 = dx * info.yz;\n    float2 _6471 = dy * info.yz;\n    float _6475 = dot(_6466, _6466);\n    float _6479 = dot(_6471, _6471);\n    float _6500 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6509 = clamp((0.5f * log2(max(max(min(_6475, _6479), max(_6475, _6479) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6500);\n    float _6512 = floor(_6509);\n    weight = _6509 - _6512;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6512);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6512 + 1.0f, _6500));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6539 = dx * tap.zw;\n    float2 _6544 = dy * tap.zw;\n    float _6552 = max(length(_6539), length(_6544)) * side;\n    float _6556;\n    if (_6552 > 4.0f)\n    {\n        _6556 = 4.0f / _6552;\n    }\n    else\n    {\n        _6556 = 1.0f;\n    }\n    return float4(_6539 * _6556, _6544 * _6556);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6598 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6604 = min(_6598, 128.0f.xx - _6598);\n    float3 _6618 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6626 = (min(_6604.x, _6604.y) < 2.0f).xxx;\n    return float4(float3(_6626.x ? 0.0f.xxx.x : _6618.x, _6626.y ? 0.0f.xxx.y : _6618.y, _6626.z ? 0.0f.xxx.z : _6618.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6671 = fa_linear_to_srgb(param);\n        c = _6671;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6679 = fa_srgb_to_linear(param_1);\n            c = _6679;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _452;\n    if (i.front_facing)\n    {\n        _452 = i.world_normal;\n    }\n    else\n    {\n        _452 = -i.world_normal;\n    }\n    float3 _476 = normalize(i.world_tangent.xyz - (_452 * dot(_452, i.world_tangent.xyz)));\n    float3 _503 = normalize(((_476 * m.x) + ((cross(_452, _476) * i.world_tangent.w) * m.y)) + (_452 * m.z));\n    float3 _506;\n    if (i.front_facing)\n    {\n        _506 = _503;\n    }\n    else\n    {\n        _506 = -_503;\n    }\n    return _506;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _6816 = ddx(i.uv);\n    float2 _6820 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_646_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _646_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6816;\n        float2 param_3 = _6820;\n        float param_4 = _646_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _6816;\n        float2 param_9 = _6820;\n        float4 param_10 = param_5;\n        float param_11 = _646_fa_vt[0].w;\n        float4 _6860 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6816;\n        float2 param_13 = _6820;\n        float4 param_14 = param_6;\n        float param_15 = _646_fa_vt[0].w;\n        float4 _6871 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _6860.xy, _6860.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _6871.xy, _6871.zw), param_7.xxxx);\n        if (_646_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _646_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n    }\n    float param_19 = _646_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _6930 = fa_tex_fix(param_21, param_22);\n    float4 _10198 = base_t;\n    _10198.x = _6930.x;\n    _10198.y = _6930.y;\n    _10198.z = _6930.z;\n    base_t = _10198;\n    float4 _6944 = (_10198 * _646_fa_base_color) * i.vertex_color;\n    float3 _9927 = i.world_normal;\n    float2 _9950 = 0.0f.xx;\n    if (_646_fa_maps.z > 0.5f)\n    {\n        float2 _6964 = ddx(i.uv);\n        float2 _6968 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_646_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _646_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _6964;\n            float2 param_26 = _6968;\n            float param_27 = _646_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _6964;\n            float2 param_32 = _6968;\n            float4 param_33 = param_28;\n            float param_34 = _646_fa_vt[1].w;\n            float4 _7007 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _6964;\n            float2 param_36 = _6968;\n            float4 param_37 = param_29;\n            float param_38 = _646_fa_vt[1].w;\n            float4 _7018 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7007.xy, _7007.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7018.xy, _7018.zw), param_30.xxxx);\n            if (_646_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _646_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n        }\n        float param_42 = _646_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7077 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7077 * 2.0f) - 1.0f.xxx;\n        bool _7084 = _646_fa_layers_f.w > 0.5f;\n        bool _7091;\n        if (_7084)\n        {\n            _7091 = _646_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7091 = _7084;\n        }\n        if (_7091)\n        {\n            _9950 = m.xy;\n        }\n        else\n        {\n            float3 _7100 = m;\n            float2 _7102 = _7100.xy * _646_fa_maps.x;\n            float3 _10207 = _7100;\n            _10207.x = _7102.x;\n            _10207.y = _7102.y;\n            m = _10207;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _10207;\n            _9927 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7116 = ddx(i.uv);\n    float2 _7120 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_646_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _646_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7116;\n        float2 param_51 = _7120;\n        float param_52 = _646_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7116;\n        float2 param_57 = _7120;\n        float4 param_58 = param_53;\n        float param_59 = _646_fa_vt[2].w;\n        float4 _7159 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7116;\n        float2 param_61 = _7120;\n        float4 param_62 = param_54;\n        float param_63 = _646_fa_vt[2].w;\n        float4 _7170 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7159.xy, _7159.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7170.xy, _7170.zw), param_55.xxxx);\n        if (_646_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _646_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n    }\n    float param_67 = _646_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7228 = fa_tex_fix(param_69, param_70);\n    float4 _10211 = mrt;\n    _10211.x = _7228.x;\n    _10211.y = _7228.y;\n    _10211.z = _7228.z;\n    mrt = _10211;\n    float2 _7252 = ddx(i.uv);\n    float2 _7256 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_646_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _646_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7252;\n        float2 param_74 = _7256;\n        float param_75 = _646_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7252;\n        float2 param_80 = _7256;\n        float4 param_81 = param_76;\n        float param_82 = _646_fa_vt[3].w;\n        float4 _7295 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7252;\n        float2 param_84 = _7256;\n        float4 param_85 = param_77;\n        float param_86 = _646_fa_vt[3].w;\n        float4 _7306 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7295.xy, _7295.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7306.xy, _7306.zw), param_78.xxxx);\n        if (_646_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _646_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n    }\n    float param_90 = _646_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7365 = fa_tex_fix(param_92, param_93);\n    float2 _7377 = ddx(i.uv);\n    float2 _7381 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_646_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _646_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7377;\n        float2 param_97 = _7381;\n        float param_98 = _646_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7377;\n        float2 param_103 = _7381;\n        float4 param_104 = param_99;\n        float param_105 = _646_fa_vt[4].w;\n        float4 _7420 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7377;\n        float2 param_107 = _7381;\n        float4 param_108 = param_100;\n        float param_109 = _646_fa_vt[4].w;\n        float4 _7431 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7420.xy, _7420.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7431.xy, _7431.zw), param_101.xxxx);\n        if (_646_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _646_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _646_fa_env_horizon.w);\n    }\n    float param_113 = _646_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7495 = fa_tex_fix(param_115, param_116);\n    float _9932 = _646_fa_layers_a.x;\n    float _9933 = _646_fa_layers_a.y;\n    float _9936 = _646_fa_layers_a.z;\n    float _9935 = _646_fa_layers_b.w;\n    float _9938 = _646_fa_layers_c.x;\n    if (_646_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_646_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _9932 *= _7365.y;\n            _9933 *= _7365.z;\n            _9935 *= occ_t.w;\n        }\n        if (_646_fa_layers_c.z > 1.5f)\n        {\n            _9936 *= mrt.x;\n            _9938 *= mrt.w;\n        }\n    }\n    Surface _9977 = { _6944.xyz, _6944.w, _9927, clamp(_646_fa_pbr.x * _7228.z, 0.0f, 1.0f), clamp(_646_fa_pbr.y * _7228.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_646_fa_maps.y * (_7365.x - 1.0f)), _646_fa_emissive.xyz + (_646_fa_model_emissive.xyz * _7495), _9932, _9933, _646_fa_layers_b.xyz, _9935, _9936, _646_fa_layers_a.w, _9938, _646_fa_layers_c.y, _646_fa_layers_d.xyz, _646_fa_tr_a.x, _646_fa_tr_a.y, _646_fa_tr_b.xyz, _646_fa_tr_a.z, _646_fa_layers_e.x, _646_fa_layers_e.y, _646_fa_layers_e.z, _646_fa_layers_f.xyz, _646_fa_layers_e.w, _9950 };\n    return _9977;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1818 = rect.zw - rect.xy;\n    float2 _1822 = _1818 * atlas;\n    float2 _1826 = ddx * _1822;\n    float2 _1830 = ddy * _1822;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1818), clamp(0.5f * log2(max(max(dot(_1826, _1826), dot(_1830, _1830)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1863 = _646_fa_counts.y < 0.5f;\n    bool _1870;\n    if (!_1863)\n    {\n        _1870 = _646_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1870 = _1863;\n    }\n    if (_1870)\n    {\n        return;\n    }\n    float3 _1876 = ddx(world_pos);\n    float3 _1879 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1883 = fa_cluster_texel(param);\n    int _1887 = int(_1883.w);\n    if (_1887 < 1)\n    {\n        return;\n    }\n    int _1897 = int(_646_fa_counts.y + 0.5f);\n    int param_1 = _1897;\n    float4 _1901 = fa_light_texel(param_1);\n    float2 _1904 = _1901.yz;\n    int _1908 = int(_1901.w);\n    int param_2 = _1897 + 1;\n    float4 _1913 = fa_light_texel(param_2);\n    float _1914 = _1913.x;\n    int _1920 = int(_646_fa_counts.w + 0.5f) - 1;\n    int _1924 = int(_1883.z);\n    float3 _2189;\n    for (int k = 0; k < _1887; k++)\n    {\n        int _1937 = _1924 + k;\n        int param_3 = _1908 + (_1937 >> 2);\n        int _1954 = (_1897 + 2) + (int(fa_light_texel(param_3)[_1937 & 3]) * 7);\n        int param_4 = _1954 + 6;\n        float4 _1959 = fa_light_texel(param_4);\n        if (((int(_1959.w + 0.5f) >> _1920) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1954;\n        float4 _1974 = fa_light_texel(param_5);\n        int param_6 = _1954 + 1;\n        float4 _1979 = fa_light_texel(param_6);\n        int param_7 = _1954 + 2;\n        float4 _1984 = fa_light_texel(param_7);\n        float3 _1987 = _1974.xyz;\n        float _1992 = dot(_1987, world_pos) + _1974.w;\n        float3 _1994 = _1979.xyz;\n        float _1999 = dot(_1994, world_pos) + _1979.w;\n        float3 _2001 = _1984.xyz;\n        float _2006 = dot(_2001, world_pos) + _1984.w;\n        bool _2011 = abs(_1992) > 0.5f;\n        bool _2019;\n        if (!_2011)\n        {\n            _2019 = abs(_1999) > 0.5f;\n        }\n        else\n        {\n            _2019 = _2011;\n        }\n        bool _2027;\n        if (!_2019)\n        {\n            _2027 = abs(_2006) > 0.5f;\n        }\n        else\n        {\n            _2027 = _2019;\n        }\n        if (_2027)\n        {\n            continue;\n        }\n        float _2042 = clamp(dot(geo_normal, normalize(_2001)) * _1959.z, 0.0f, 1.0f);\n        if (_2042 <= 0.0f)\n        {\n            continue;\n        }\n        float _2062 = (clamp((0.5f - abs(_2006)) * 10.0f, 0.0f, 1.0f) * _2042) * _1959.x;\n        float2 _2070 = float2(_1992 + 0.5f, 0.5f - _1999);\n        float2 _2080 = float2(dot(_1987, _1876), dot(_1994, _1876));\n        float2 _2090 = float2(dot(_1987, _1879), dot(_1994, _1879));\n        int param_8 = _1954 + 5;\n        float4 _2095 = fa_light_texel(param_8);\n        int param_9 = _1954 + 3;\n        float4 _2100 = fa_light_texel(param_9);\n        int param_10 = _1954 + 4;\n        float4 _2105 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2095.xyz;\n        bool _2115 = _2100.z > _2100.x;\n        if (_2115)\n        {\n            float4 param_11 = _2100;\n            float2 param_12 = _2070;\n            float2 param_13 = _1904;\n            float2 param_14 = _2080;\n            float2 param_15 = _2090;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1914 > 0.5f) && (_1914 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2141 = fa_dc_to_linear(param_16);\n                float4 _10028 = tx;\n                _10028.x = _2141.x;\n                _10028.y = _2141.y;\n                _10028.z = _2141.z;\n                tx = _10028;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2062 * tex_a) * _2095.w, 0.0f, 1.0f).xxx);\n        if (_2105.z > _2105.x)\n        {\n            float4 param_17 = _2105;\n            float2 param_18 = _2070;\n            float2 param_19 = _1904;\n            float2 param_20 = _2080;\n            float2 param_21 = _2090;\n            float4 _2185 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1914 > 1.5f)\n            {\n                float3 param_22 = _2185.xyz;\n                float3 _2195 = fa_dc_to_srgb(param_22);\n                _2189 = _2195;\n            }\n            else\n            {\n                _2189 = _2185.xyz;\n            }\n            float3 _2204 = (_2189 * 2.0f) - 1.0f.xxx;\n            float2 _2209 = _2204.xy * _1959.y;\n            float3 _2231 = (normalize(_1987) * _2209.x) + (normalize(_1994) * _2209.y);\n            float3 _2234 = normalize(normal);\n            normal = normalize(lerp(_2234, normalize((_2234 * max(_2204.z, 0.0500000007450580596923828125f)) + (_2231 - (_2234 * dot(_2234, _2231)))), clamp(_2062 * (_2115 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _7830 = ix < org.x;\n    bool _7839;\n    if (!_7830)\n    {\n        _7839 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _7839 = _7830;\n    }\n    bool _7847;\n    if (!_7839)\n    {\n        _7847 = iz < org.y;\n    }\n    else\n    {\n        _7847 = _7839;\n    }\n    bool _7856;\n    if (!_7847)\n    {\n        _7856 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _7856 = _7847;\n    }\n    if (_7856)\n    {\n        return 0.0f;\n    }\n    int _7866 = ((ix & 31) * 32) + (iz & 31);\n    int _7871 = base + (_7866 >> 2);\n    float4 _7882 = fa_light_tex.Load(int3(int2(_7871 & 1023, _7871 >> 10), 0));\n    int _7885 = _7866 & 3;\n    float _7889;\n    if (_7885 == 0)\n    {\n        _7889 = _7882.x;\n    }\n    else\n    {\n        float _7897;\n        if (_7885 == 1)\n        {\n            _7897 = _7882.y;\n        }\n        else\n        {\n            float _7905;\n            if (_7885 == 2)\n            {\n                _7905 = _7882.z;\n            }\n            else\n            {\n                _7905 = _7882.w;\n            }\n            _7897 = _7905;\n        }\n        _7889 = _7897;\n    }\n    return float(y < (_7889 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_646_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _7935 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _7940 = _7935.xz - 0.5f.xx;\n    float2 _7943 = floor(_7940);\n    float2 _7947 = _7940 - _7943;\n    int _7951 = int(_7943.x);\n    int _7955 = int(_7943.y);\n    int _7959 = int(_646_fa_weather3.x);\n    int2 _7967 = int2(int(_646_fa_weather3.y), int(_646_fa_weather3.z));\n    int param = _7951;\n    int param_1 = _7955;\n    float _7975 = _7935.y;\n    float param_2 = _7975;\n    int param_3 = _7959;\n    int2 param_4 = _7967;\n    int _7983 = _7951 + 1;\n    int param_5 = _7983;\n    int param_6 = _7955;\n    float param_7 = _7975;\n    int param_8 = _7959;\n    int2 param_9 = _7967;\n    int _7997 = _7955 + 1;\n    int param_10 = _7951;\n    int param_11 = _7997;\n    float param_12 = _7975;\n    int param_13 = _7959;\n    int2 param_14 = _7967;\n    int param_15 = _7983;\n    int param_16 = _7997;\n    float param_17 = _7975;\n    int param_18 = _7959;\n    int2 param_19 = _7967;\n    float _8027 = _7947.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8027), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8027), _7947.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _646_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7617 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7627 = _7617 + dot(_7617, _7617.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7627.x + _7627.y) * _7627.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7641 = floor(p);\n    float2 _7644 = frac(p);\n    float2 _7652 = (_7644 * _7644) * (3.0f.xx - (_7644 * 2.0f));\n    float2 _7657 = mod(_7641, period.xx);\n    float2 _7664 = mod(_7641 + 1.0f.xx, period.xx);\n    float2 param = _7657;\n    float2 param_1 = float2(_7664.x, _7657.y);\n    float _7676 = _7652.x;\n    float2 param_2 = float2(_7657.x, _7664.y);\n    float2 param_3 = _7664;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7676), lerp(fa_hash21(param_2), fa_hash21(param_3), _7676), _7652.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7719 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7719 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7727 = xz * 3.0f;\n    float2 _7733 = mod(floor(_7727), 3840.0f.xx);\n    float2 param = _7733 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7751 = frac(_7727) - 0.5f.xx;\n    float2 param_1 = _7733 + 3.0f.xx;\n    float2 param_2 = _7733 + 29.0f.xx;\n    float2 _7769 = _7751 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7733 + 17.0f.xx;\n    float _7781 = frac((_646_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7784 = length(_7769);\n    float _7789 = _7784 - (_7781 * 0.3499999940395355224609375f);\n    return (_7769 / max(_7784, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7789 * 70.0f) * (((1.0f - _7781) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7789)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7751.x), abs(_7751.y))))) * _7719);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8043 = clamp(_646_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8043;\n    float _8047 = clamp(_646_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8047;\n    float _8051 = clamp(_646_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8051;\n    if (((_8043 <= 0.0f) && (_8047 <= 0.0f)) && (_8051 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8069 = 1.0f - fa_shelter(param);\n    float _8071 = wet;\n    float _8072 = _8071 * _8069;\n    wet = _8072;\n    float _8074 = snow;\n    float _8075 = _8074 * _8069;\n    snow = _8075;\n    float _8077 = pud;\n    float _8078 = _8077 * _8069;\n    pud = _8078;\n    if (((_8072 <= 0.0f) && (_8075 <= 0.0f)) && (_8078 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8093 = s.normal;\n    float _8097 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8093).y);\n    float _8100 = s.metallic;\n    float _8102 = 1.0f - clamp(_8100, 0.0f, 1.0f);\n    float _8106 = 1.0f - _8097;\n    float _8107 = wet * _8106;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8107) * _8102));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8107);\n    float _8130 = (0.300000011920928955078125f * _8107) * _8102;\n    if (_8130 > s.clearcoat)\n    {\n        s.clearcoat = _8130;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8143;\n    if (pud > 0.0f)\n    {\n        _8143 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8143 = 0.0f;\n    }\n    if (_8143 > 0.0f)\n    {\n        float2 _8161 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8161 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8161 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8195 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8143) * _8106;\n        if (_8195 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8195.xxx);\n            float _8210 = clamp(_646_fa_weather2.x, 0.0f, 1.0f);\n            if (_8210 > 0.0f)\n            {\n                float2 param_5 = _8161;\n                float param_6 = _8210;\n                float param_7 = fa_footprint;\n                float2 _8222 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8222.x, 0.0f, _8222.y) * _8195);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8195));\n            s.metallic *= (1.0f - _8195);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8195);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8195);\n            s.clearcoat = max(s.clearcoat, _8195);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_646_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8097 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8106;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8097);\n    s.clearcoat *= _8106;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5446_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5446_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_646_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5387 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5387;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_646_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5503 = (1.0f - _646_fa_rpa_tile.w) - _646_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5508 = _646_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5503 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5508)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _646_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5503;\n            }\n        }\n        else\n        {\n            amb = _646_fa_ambient.xyz * _5503;\n        }\n    }\n    bool _5559 = _646_fa_rpa_tile.w > 0.0f;\n    if (_5559)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _646_fa_rpa_tile.xy;\n            float param_4 = _646_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _646_fa_rpa_tile.w);\n        }\n    }\n    bool _5590 = _646_fa_rpb_tile.w > 0.0f;\n    if (_5590)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _646_fa_rpb_tile.xy;\n            float param_7 = _646_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _646_fa_rpb_tile.w);\n        }\n    }\n    if ((_5508 || _5559) || _5590)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5407 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5410 = _5407.x;\n    float _5412 = _5407.z;\n    float2 e = float2(_5410, _5412);\n    if (_5407.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5412)) * ((_5410 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5410)) * ((_5412 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8311 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8316 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8321 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8326 = fa_light_texel(param_3);\n    bool _8329 = _8326.z < 0.5f;\n    bool _8337;\n    if (!_8329)\n    {\n        _8337 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8337 = _8329;\n    }\n    if (_8337)\n    {\n        return 0.0f.xxx;\n    }\n    float _8344 = max(_8311.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8347 = _8316.xyz;\n    float3 _8351 = _8311.xyz;\n    float3 _8355 = (fa_world_pos - _8351) / _8344.xxx;\n    float3 _8364 = min(_8355 + 0.5f.xxx, (_8347 - 0.5f.xxx) - _8355);\n    float _8373 = min(_8364.x, min(_8364.y, _8364.z));\n    if (!(_8373 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8388 = _8347 - 1.0f.xxx;\n    float3 _8389 = clamp(_8355, 0.0f.xxx, _8388);\n    float3 _8397 = min(floor(_8389), max(_8347 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8401 = _8389 - _8397;\n    float3 _8413 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8344));\n    int _8418 = int(_8321.y + 0.5f);\n    float _8423 = 0.3257350027561187744140625f * n.y;\n    float _8427 = 0.3257350027561187744140625f * n.z;\n    float _8431 = 0.3257350027561187744140625f * n.x;\n    float _8438 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8445 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8454 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8461 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8474 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8481 = 8 + int(_8326.w);\n    float _8508;\n    float _8521;\n    float _8535;\n    for (int k = 0; k < _8481; k++)\n    {\n        float _8494 = float(k & 1);\n        float _8498 = float((k >> 1) & 1);\n        float _8502 = float((k >> 2) & 1);\n        if (_8494 > 0.5f)\n        {\n            _8508 = _8401.x;\n        }\n        else\n        {\n            _8508 = 1.0f - _8401.x;\n        }\n        if (_8498 > 0.5f)\n        {\n            _8521 = _8401.y;\n        }\n        else\n        {\n            _8521 = 1.0f - _8401.y;\n        }\n        if (_8502 > 0.5f)\n        {\n            _8535 = _8401.z;\n        }\n        else\n        {\n            _8535 = 1.0f - _8401.z;\n        }\n        float _8545 = (_8508 * _8521) * _8535;\n        if (!(_8545 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8558 = min(_8397 + float3(_8494, _8498, _8502), _8388);\n        int _8578 = int(((_8321.x + _8558.x) + (_8316.x * (_8558.y + (_8316.y * _8558.z)))) + 0.5f);\n        float2 _8592 = float2(float(_8578 % _8418) * 10.0f, 1024.0f + (float(_8578 / _8418) * 11.0f));\n        float2 param_4 = _8592 + float2(9.5f, 10.5f);\n        float4 _8600 = fa_gi_fetch(param_4);\n        bool _8603 = _8600.y < 0.5f;\n        bool _8612;\n        if (!_8603)\n        {\n            _8612 = _8600.x > _8326.y;\n        }\n        else\n        {\n            _8612 = _8603;\n        }\n        if (_8612)\n        {\n            continue;\n        }\n        float3 _8624 = _8413 - (_8351 + (_8558 * _8344));\n        float _8627 = length(_8624);\n        float3 _8633 = _8624 / max(_8627, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8643 = max(9.9999997473787516355514526367188e-05f, (dot(-_8633, n) + 1.0f) * 0.5f);\n        float w = _8545 * (_8643 * _8643);\n        float3 param_5 = _8633;\n        float2 param_6 = (_8592 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8663 = fa_gi_fetch(param_6);\n        float _8670 = _8627 / max(_8321.z, 9.9999997473787516355514526367188e-05f);\n        float _8673 = _8663.x;\n        if (_8670 > _8673)\n        {\n            float _8686 = max(_8663.y - (_8673 * _8673), 0.0f);\n            float _8691 = _8670 - _8673;\n            float _8700 = _8686 / max(_8686 + (_8691 * _8691), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8700 * _8700) * _8700);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8592 + float2(0.5f, 10.5f);\n        float2 param_8 = _8592 + float2(1.5f, 10.5f);\n        float2 param_9 = _8592 + float2(2.5f, 10.5f);\n        float2 param_10 = _8592 + float2(3.5f, 10.5f);\n        float2 param_11 = _8592 + float2(4.5f, 10.5f);\n        float2 param_12 = _8592 + float2(5.5f, 10.5f);\n        float2 param_13 = _8592 + float2(6.5f, 10.5f);\n        float2 param_14 = _8592 + float2(7.5f, 10.5f);\n        float2 param_15 = _8592 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8423)) + (fa_gi_fetch(param_9).xyz * _8427)) + (fa_gi_fetch(param_10).xyz * _8431)) + (fa_gi_fetch(param_11).xyz * _8438)) + (fa_gi_fetch(param_12).xyz * _8445)) + (fa_gi_fetch(param_13).xyz * _8454)) + (fa_gi_fetch(param_14).xyz * _8461)) + (fa_gi_fetch(param_15).xyz * _8474)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8373 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8827;\n    if (_646_fa_gi.z > 0.5f)\n    {\n        _8827 = _8326.x;\n    }\n    else\n    {\n        _8827 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8321.w * _8827);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _8848 = _646_fa_stereo_px.x > 0.0f;\n    bool _8856;\n    if (_8848)\n    {\n        _8856 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _8856 = _8848;\n    }\n    float4 _8857;\n    if (_8856)\n    {\n        _8857 = _646_fa_camera_pos_r;\n    }\n    else\n    {\n        _8857 = _646_fa_camera_pos;\n    }\n    float3 _8869 = normalize(_8857.xyz - fa_world_pos);\n    int _8874 = int(_646_fa_gi.x + 0.5f);\n    int _8879 = int(_646_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _8879) && (k < 8); k++)\n    {\n        int param = _8874 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _8869;\n        float3 _8904 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _8909 = param_3 * left;\n        acc += (_8904 * _8909);\n        left -= _8909;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_646_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _8938 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _8938;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_646_fa_gi_px.x > 0.5f)\n    {\n        float4 _8979 = float4(fa_world_pos, 1.0f);\n        float2 _8998 = float2(dot(_646_fa_ct_vpx, _8979), dot(_646_fa_ct_vpy, _8979)) / max(dot(_646_fa_ct_vpw, _8979), 9.9999997473787516355514526367188e-05f).xx;\n        float _9007;\n        if (_646_fa_ct_a.y > 0.5f)\n        {\n            _9007 = (_8998.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9007 = 0.5f - (_8998.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_8998.x * 0.5f) + 0.5f, _9007) * _646_fa_ct_a.zw), int2(0, 0), int2(_646_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_646_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _646_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_646_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_646_fa_cl_info.x) + int(_646_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_646_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _5917;\n    if (fa_lm.z > 0.5f)\n    {\n        _5917 = 0.0f;\n    }\n    else\n    {\n        _5917 = 1.0f - clamp(_646_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _5930 = _646_fa_gi_px.y > 0.5f;\n    if ((_5917 >= 1.0f) && (!_5930))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _5945 = fa_light_texel(param_1);\n    bool _5960;\n    if (_5930)\n    {\n        _5960 = (int(_5945.y + 0.5f) & (int(_646_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _5960 = _5930;\n    }\n    if (_5960)\n    {\n        return 0.0f;\n    }\n    bool _5965 = _5917 < 1.0f;\n    bool _5971;\n    if (_5965)\n    {\n        _5971 = _5945.w > 0.5f;\n    }\n    else\n    {\n        _5971 = _5965;\n    }\n    return _5971 ? _5917 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _814 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _827 = (c - (ru * hx)) - p;\n        float3 _833 = ru * (2.0f * hx);\n        float _839 = max(dot(_833, _833), 9.9999999392252902907785028219223e-09f);\n        float _843 = dot(_827, _833);\n        float t = clamp((-_843) / _839, 0.0f, 1.0f);\n        if (_814)\n        {\n            float _858 = dot(r, _833);\n            float _864 = _839 - (_858 * _858);\n            if (abs(_864) > (9.9999997473787516355514526367188e-06f * _839))\n            {\n                t = clamp(((dot(r, _827) * _858) - _843) / _864, 0.0f, 1.0f);\n            }\n        }\n        return (p + _827) + (_833 * t);\n    }\n    float3 q = p;\n    float _896 = dot(r, axis);\n    bool _904;\n    if (_814)\n    {\n        _904 = abs(_896) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _904 = _814;\n    }\n    if (_904)\n    {\n        float _914 = dot(c - p, axis) / _896;\n        if (_914 > 0.0f)\n        {\n            q = p + (r * _914);\n        }\n    }\n    float3 _927 = q - c;\n    float2 xy = float2(dot(_927, ru), dot(_927, uu));\n    if (shape > 0.5f)\n    {\n        float _942 = length(xy);\n        if (_942 > hx)\n        {\n            xy *= (hx / _942);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _694_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _694_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _733 = dot(d, right);\n    float _737 = dot(d, up);\n    float _748;\n    if (((_733 * _733) + (_737 * _737)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _748 = atan2(_737, _733) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _748 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_748 - floor(_748)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _518 = abs(d);\n    float _520 = _518.x;\n    float _522 = _518.y;\n    bool _523 = _520 >= _522;\n    bool _531;\n    if (_523)\n    {\n        _531 = _520 >= _518.z;\n    }\n    else\n    {\n        _531 = _523;\n    }\n    int _532;\n    if (_531)\n    {\n        _532 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _546;\n        if (_522 >= _518.z)\n        {\n            _546 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _546 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _532 = _546;\n    }\n    return _532;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _980 = fa_light_base(param);\n    bool _984 = _646_fa_ambient.w > 4.5f;\n    int param_1 = _980;\n    float4 _988 = fa_light_texel(param_1);\n    int param_2 = _980 + 1;\n    float4 _993 = fa_light_texel(param_2);\n    float _996 = _993.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1008 = _984 && (_996 > 2.5f);\n    fa_light_is_area = _1008;\n    bool _1010 = _996 < 0.5f;\n    float3 l;\n    if (_1010)\n    {\n        l = normalize(_988.xyz);\n        if (_984)\n        {\n            int param_3 = _980 + 6;\n            float4 _1024 = fa_light_texel(param_3);\n            if (_1024.z > 0.5f)\n            {\n                int param_4 = _980 + 4;\n                float4 _1034 = fa_light_texel(param_4);\n                int param_5 = _980 + 5;\n                float4 _1039 = fa_light_texel(param_5);\n                float2 param_6 = _1024.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1034.xyz) * _1034.w, (-dot(world_pos, _1039.xyz)) * _1039.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1069 = _988.xyz;\n        float3 _1071 = _1069 - world_pos;\n        float3 to_light = _1071;\n        float _1074 = length(_1071);\n        float reach = _1074;\n        bool front = true;\n        if (_1008)\n        {\n            int param_8 = _980 + 7;\n            reach = max(_1074 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _980 + 4;\n            float4 _1098 = fa_light_texel(param_9);\n            int param_10 = _980 + 5;\n            float4 _1103 = fa_light_texel(param_10);\n            int param_11 = _980 + 6;\n            float4 _1108 = fa_light_texel(param_11);\n            float _1109 = _1108.w;\n            int param_12 = _980 + 2;\n            float3 _1116 = normalize(fa_light_texel(param_12).xyz);\n            bool _1118 = _1109 > 1.5f;\n            bool _1126;\n            if (!_1118)\n            {\n                _1126 = dot(_1116, to_light) < 0.0f;\n            }\n            else\n            {\n                _1126 = _1118;\n            }\n            front = _1126;\n            float3 r = 0.0f.xxx;\n            bool _1133 = _646_fa_stereo_px.x > 0.0f;\n            bool _1144;\n            if (_1133)\n            {\n                _1144 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n            }\n            else\n            {\n                _1144 = _1133;\n            }\n            float4 _1145;\n            if (_1144)\n            {\n                _1145 = _646_fa_camera_pos_r;\n            }\n            else\n            {\n                _1145 = _646_fa_camera_pos;\n            }\n            float3 _1158 = _1145.xyz - world_pos;\n            bool _1162 = dot(n, n) > 0.5f;\n            bool _1170;\n            if (_1162)\n            {\n                _1170 = dot(_1158, _1158) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1170 = _1162;\n            }\n            if (_1170)\n            {\n                r = reflect(-normalize(_1158), normalize(n));\n            }\n            float3 param_13 = _1069;\n            float3 param_14 = _1116;\n            float3 param_15 = _1098.xyz;\n            float3 param_16 = _1103.xyz;\n            float param_17 = _1098.w;\n            float param_18 = _1103.w;\n            float param_19 = _1109;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1206 = length(to_light);\n        dist = _1206;\n        l = to_light / max(_1206, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1220 = reach / max(_988.w, 0.001000000047497451305389404296875f);\n        float _1226 = clamp(1.0f - (_1220 * _1220), 0.0f, 1.0f);\n        float _1228;\n        if (front)\n        {\n            _1228 = _1226 * _1226;\n        }\n        else\n        {\n            _1228 = 0.0f;\n        }\n        atten = _1228;\n        bool _1239 = _996 < 2.5f;\n        if ((_996 > 1.5f) && _1239)\n        {\n            int param_22 = _980 + 2;\n            float4 _1247 = fa_light_texel(param_22);\n            float _1257 = _1247.w;\n            int param_23 = _980 + 3;\n            float4 _1262 = fa_light_texel(param_23);\n            float _1263 = _1262.x;\n            float cos_inner = _1263;\n            if (_1263 > 1.5f)\n            {\n                cos_inner = lerp(_1257, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1257, cos_inner, dot(-l, normalize(_1247.xyz)));\n        }\n        if (_984 && (_996 < 1.5f))\n        {\n            int param_24 = _980 + 6;\n            float4 _1287 = fa_light_texel(param_24);\n            if (_1287.z > 0.5f)\n            {\n                float3 _1295 = -to_light;\n                int param_25 = _980 + 4;\n                int param_26 = _980 + 5;\n                float3 _1309 = fa_light_texel(param_25).xyz;\n                float3 _1313 = fa_light_texel(param_26).xyz;\n                float3 _1322 = float3(dot(_1295, _1309), dot(_1295, _1313), dot(_1295, cross(_1309, _1313)));\n                float3 param_27 = _1322;\n                int _1326 = fa_cube_face(param_27);\n                int param_28 = _1326;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1353 = float2(dot(_1322, cross(param_29, param_30)), dot(_1322, param_30)) / max(dot(_1322, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1357 = _1326 / 3;\n                float2 param_31 = _1287.xy + (float2(float(_1326 - (_1357 * 3)), float(_1357)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1353.x), 0.5f - (0.5f * _1353.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _980 + 7;\n            float4 _1387 = fa_light_texel(param_33);\n            if (_1387.z > 0.5f)\n            {\n                int param_34 = _980 + 2;\n                int param_35 = _980 + 4;\n                int param_36 = _980 + 5;\n                float2 param_37 = _1387.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_984 && _1239)\n            {\n                int param_42 = _980 + 6;\n                float4 _1434 = fa_light_texel(param_42);\n                int param_43 = _980 + 7;\n                float4 _1439 = fa_light_texel(param_43);\n                bool _1442 = _1434.z > 0.5f;\n                bool _1449;\n                if (!_1442)\n                {\n                    _1449 = _1439.z > 0.5f;\n                }\n                else\n                {\n                    _1449 = _1442;\n                }\n                if (_1449)\n                {\n                    int param_44 = _980 + 2;\n                    float4 _1456 = fa_light_texel(param_44);\n                    float3 _1460 = normalize(_1456.xyz);\n                    int param_45 = _980 + 4;\n                    float4 _1465 = fa_light_texel(param_45);\n                    int param_46 = _980 + 5;\n                    float4 _1470 = fa_light_texel(param_46);\n                    if (_1442)\n                    {\n                        float3 _1478 = -to_light;\n                        float _1485 = _1456.w;\n                        float _1501 = 0.5f / max(dot(_1478, _1460) * (sqrt(max(1.0f - (_1485 * _1485), 0.0f)) / max(_1485, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1434.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1478, _1465.xyz) * _1501), 0.5f - (dot(_1478, _1470.xyz) * _1501));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1439.z > 0.5f)\n                    {\n                        float2 param_49 = _1439.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1460;\n                        float3 param_52 = _1465.xyz;\n                        float3 param_53 = _1470.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _9881 = _993.xyz * atten;\n    if (_984)\n    {\n        _9881 *= fa_light_tint;\n    }\n    int _1569;\n    if (_1010)\n    {\n        _1569 = 0;\n    }\n    else\n    {\n        _1569 = ((_996 > 1.5f) && (_996 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _9892 = { l, _9881, atten, 1.0f, dist, _1569 };\n    return _9892;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4930 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4933 = _4930.w > 0.5f;\n    bool _4943;\n    if (_4933)\n    {\n        _4943 = abs(d - _4930.x) <= tol;\n    }\n    else\n    {\n        _4943 = _4933;\n    }\n    if (_4943)\n    {\n        best = min(best, mod(floor(_4930.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3160 = int(face.y + 0.5f);\n    int _3171 = 32 >> _3160;\n    int _3174 = 32 >> ((want < _3160) ? _3160 : want);\n    int n = _3174;\n    float2 _3186 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3198 = int2(clamp(floor(_3186 * float(_3174)), 0.0f.xx, float(_3174 - 1).xx));\n    int2 page = _3198;\n    int _3216 = (((((_3171 * _3171) - (_3174 * _3174)) * 4) / 3) + (_3198.y * _3174)) + _3198.x;\n    int param = int(face.x + 0.5f) + (_3216 >> 2);\n    float4 _3226 = fa_light_texel(param);\n    int _3229 = _3216 & 3;\n    float _3233;\n    if (_3229 == 0)\n    {\n        _3233 = _3226.x;\n    }\n    else\n    {\n        float _3241;\n        if (_3229 == 1)\n        {\n            _3241 = _3226.y;\n        }\n        else\n        {\n            float _3249;\n            if (_3229 == 2)\n            {\n                _3249 = _3226.z;\n            }\n            else\n            {\n                _3249 = _3226.w;\n            }\n            _3241 = _3249;\n        }\n        _3233 = _3241;\n    }\n    if (_3233 < 0.5f)\n    {\n        return -1;\n    }\n    int _3268 = int(_3233 + 0.5f);\n    int _3272 = (_3268 >> 14) & 15;\n    int _3274 = 32 >> _3272;\n    n = _3274;\n    float _3277 = float(_3274);\n    page = int2(clamp(floor(_3186 * _3277), 0.0f.xx, float(_3274 - 1).xx));\n    int _3289 = (_3268 & 16383) - 1;\n    int _3294 = int(_2325_fa_vsm_az.w + 0.5f);\n    float _3305 = ((2.0f * face.z) * q.z) / (_3277 * 128.0f);\n    float _3310;\n    if (biases.y > 0.0f)\n    {\n        _3310 = biases.y;\n    }\n    else\n    {\n        _3310 = 1.5f * _3305;\n    }\n    float3 _3324 = q + (dq * _3310);\n    float _3332 = _3324.z;\n    int _3352 = _3289 / _3294;\n    float2 _3362 = float2(float(_3289 - (_3352 * _3294)), float(_3352)) * 136.0f;\n    uv = ((_3362 + 4.0f.xx) + clamp(((((_3324.xy / ((2.0f * face.z) * max(_3332, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2325_fa_vsm_atlas.xy;\n    rect = float4((_3362 + 0.5f.xx) / _2325_fa_vsm_atlas.xy, (_3362 + 135.5f.xx) / _2325_fa_vsm_atlas.xy);\n    float _3392;\n    if (biases.x > 0.0f)\n    {\n        _3392 = biases.x;\n    }\n    else\n    {\n        _3392 = 1.5f * _3305;\n    }\n    z = float4(_3332 - (_3392 * (1.0f + (0.5f * biases.z))), _3305, (_3305 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3268 >> 18);\n    return _3272;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2372 = fa_shadow_depth(param, param_1);\n    float _2376;\n    if (conv.x < 0.5f)\n    {\n        _2376 = _2372;\n    }\n    else\n    {\n        _2376 = (conv.y * conv.z) / (conv.z - (_2372 * (conv.z - conv.y)));\n    }\n    return _2376;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2274;\n    if (gl_FragCoord.x >= _646_fa_stereo_px.x)\n    {\n        _2274 = _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _2274 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2274, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2422 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2428 = float2(cos(_2422), sin(_2422));\n    float2 dir = _2428;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2437;\n        if (k < 0.0f)\n        {\n            _2437 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2437 = k;\n        }\n        float _2460 = clamp((_2437 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2478 = sqrt((float(i) + 0.5f) * 0.0625f) * _2460;\n            float2 param_3 = uv + (dir * (_2325_fa_shadow_bias.zw * _2478));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2492 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2492 < (zr - (_2478 * plane)))\n            {\n                sum += _2492;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2520 = sum / cnt;\n        float _2530;\n        if (k < 0.0f)\n        {\n            _2530 = (-k) / max(_2520, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2530 = k;\n        }\n        fa_shadow_want = ((max(zr - _2520, 0.0f) * unit) * _2530) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2428;\n    }\n    float lit = 0.0f;\n    int _2564 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2564; i_1++)\n    {\n        float _2583 = sqrt((float(i_1) + 0.5f) / float(_2564)) * radius;\n        float2 param_7 = uv + (dir * (_2325_fa_shadow_bias.zw * _2583));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2583 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2564);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3426 = _646_fa_pbr.z < 0.5f;\n    bool _3433;\n    if (!_3426)\n    {\n        _3433 = _2325_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3433 = _3426;\n    }\n    if (_3433)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2325_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3446 = fa_light_texel(param);\n    float _3447 = _3446.x;\n    if (_3447 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3456 = int(_3447 + 0.5f);\n    int param_1 = _3456;\n    float4 _3460 = fa_light_texel(param_1);\n    int param_2 = _3456 + 1;\n    float4 _3465 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3468 = _3460.y;\n    if (_3468 > 0.0f)\n    {\n        float _3485 = 1.0f - smoothstep(0.75f * _3468, _3468, length(world - _2325_fa_shadow_eye.xyz));\n        fade = _3485;\n        if (_3485 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3493 = _3460.x;\n    bool _3494 = _3493 > 2.5f;\n    int face = 0;\n    bool _3498 = _3493 > 3.5f;\n    bool _3510;\n    if (!_3498)\n    {\n        bool _3503 = !_3494;\n        bool _3509;\n        if (_3503)\n        {\n            _3509 = _3493 > 1.5f;\n        }\n        else\n        {\n            _3509 = _3503;\n        }\n        _3510 = _3509;\n    }\n    else\n    {\n        _3510 = _3498;\n    }\n    if (_3510)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3524 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3530 = sqrt(1.0f - (_3524 * _3524));\n    int _3535 = int(_3460.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3494)\n    {\n        int param_4 = _3456 + 2;\n        float4 _3554 = fa_light_texel(param_4);\n        int param_5 = (_3456 + 3) + face;\n        float4 _3561 = fa_light_texel(param_5);\n        if (_3561.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3572 = world - lpos;\n        float3 axis;\n        if (_3498)\n        {\n            int param_6 = face;\n            float3 param_7 = _3572;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3530;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3456 + 4;\n            float3 _3602 = fa_light_texel(param_12).xyz;\n            int param_13 = _3456 + 5;\n            float3 _3608 = fa_light_texel(param_13).xyz;\n            int param_14 = _3456 + 6;\n            float3 _3614 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3572, _3602), dot(_3572, _3608), dot(_3572, _3614));\n            float3 _3634 = float3(dot(n, _3602), dot(n, _3608), dot(n, _3614));\n            axis = _3634;\n            dq = _3634 * _3530;\n        }\n        planes = _3554.xy;\n        bool _3644 = q.z < _3554.x;\n        bool _3653;\n        if (!_3644)\n        {\n            _3653 = q.z > planes.y;\n        }\n        else\n        {\n            _3653 = _3644;\n        }\n        bool _3666;\n        if (!_3653)\n        {\n            _3666 = abs(q.x) > (_3554.w * q.z);\n        }\n        else\n        {\n            _3666 = _3653;\n        }\n        bool _3679;\n        if (!_3666)\n        {\n            _3679 = abs(q.y) > (_3554.w * q.z);\n        }\n        else\n        {\n            _3679 = _3666;\n        }\n        if (_3679)\n        {\n            return 1.0f;\n        }\n        float _3686 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3465.xy, min(sqrt(1.0f - (_3686 * _3686)) / max(abs(dot(n, _3572)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3561.xy, _3554.w, 0.0f);\n        int _3759 = clamp(int(floor(log2(max(max((_2325_fa_vsm_sel.x * dot(world - _2325_fa_shadow_eye.xyz, _2325_fa_shadow_fwd.xyz)) + _2325_fa_vsm_sel.y, 0.0f) / max(_3554.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3465.z)), int(_3561.z + 0.5f), 5);\n        own = _3759;\n        bool _3764 = (_3535 == 2) && (_3759 < 5);\n        wide = _3764;\n        tries = _3764 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3773 = (_3456 + 2) + (face * 6);\n        int param_15 = _3773;\n        int param_16 = _3773 + 1;\n        int param_17 = _3773 + 3;\n        float4 _3787 = fa_light_texel(param_17);\n        int param_18 = _3773 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3773 + 5;\n        float4 _3796 = fa_light_texel(param_19);\n        float _3808 = _3796.x * max(dot(_3787, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3825 = clamp(dot(n, _3787.xyz), -1.0f, 1.0f);\n        float _3844 = min(sqrt(1.0f - (_3825 * _3825)) / max(abs(dot(n, world - lpos)) / max(dot(_3787, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3847 = _3465.y;\n        float _3849;\n        if (_3847 > 0.0f)\n        {\n            _3849 = _3847;\n        }\n        else\n        {\n            _3849 = 1.5f * _3808;\n        }\n        float4 _3869 = float4(world + (n * (_3849 * _3530)), 1.0f);\n        float _3873 = dot(_3787, _3869);\n        if (_3873 < _3796.y)\n        {\n            return 1.0f;\n        }\n        float2 _3890 = float2(dot(fa_light_texel(param_15), _3869), dot(fa_light_texel(param_16), _3869)) / _3873.xx;\n        uv = _3890;\n        bool _3895 = _3890.x < rect.x;\n        bool _3904;\n        if (!_3895)\n        {\n            _3904 = uv.x > rect.z;\n        }\n        else\n        {\n            _3904 = _3895;\n        }\n        bool _3913;\n        if (!_3904)\n        {\n            _3913 = uv.y < rect.y;\n        }\n        else\n        {\n            _3913 = _3904;\n        }\n        bool _3922;\n        if (!_3913)\n        {\n            _3922 = uv.y > rect.w;\n        }\n        else\n        {\n            _3922 = _3913;\n        }\n        if (_3922)\n        {\n            return 1.0f;\n        }\n        float _3928 = _3465.x;\n        float _3930;\n        if (_3928 > 0.0f)\n        {\n            _3930 = _3928;\n        }\n        else\n        {\n            _3930 = 1.5f * _3808;\n        }\n        z = float4(_3873 - (_3930 * (1.0f + (0.5f * _3844))), _3808, (_3808 * min(_3844, 3.0f)) * 0.5f, 0.0f);\n        planes = _3796.yz;\n    }\n    float s = -1.0f;\n    int _3970;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4002;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3494)\n        {\n            if (wide)\n            {\n                _3970 = min((own + 2), 5);\n            }\n            else\n            {\n                _3970 = own;\n            }\n            int param_20 = _3970;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _3991 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _3991;\n            if (_3991 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4002 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4002 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3535;\n        float param_37 = _3460.w;\n        float param_38 = _4002;\n        float _4045 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4045 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4045;\n        if (_3494)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4065;\n    if (s < 0.0f)\n    {\n        _4065 = 1.0f;\n    }\n    else\n    {\n        _4065 = lerp(1.0f, s, fade);\n    }\n    return _4065;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _4963 = _646_fa_ct_b.w > 0.5f;\n    bool _4969;\n    if (_4963)\n    {\n        _4969 = _646_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4969 = _4963;\n    }\n    bool _4975;\n    if (_4969)\n    {\n        _4975 = _2325_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4975 = _4969;\n    }\n    if (_4975)\n    {\n        int param = (int(_2325_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4987 = fa_light_texel(param);\n        float _4988 = _4987.z;\n        if (_4988 > 0.5f)\n        {\n            traced = true;\n            float _5001 = dot(_646_fa_ct_fwd.xyz, world) + _646_fa_ct_fwd.w;\n            float _5007 = ((0.00200000009499490261077880859375f * _5001) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5013 = float4(world, 1.0f);\n            float _5018 = dot(_646_fa_ct_vpw, _5013);\n            if (_5018 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5035 = float2(dot(_646_fa_ct_vpx, _5013), dot(_646_fa_ct_vpy, _5013)) / _5018.xx;\n                float _5040 = (_5035.x * 0.5f) + 0.5f;\n                float _5044;\n                if (_646_fa_ct_a.y > 0.5f)\n                {\n                    _5044 = (_5035.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5044 = 0.5f - (_5035.y * 0.5f);\n                }\n                bool _5060 = _5040 >= 0.0f;\n                bool _5066;\n                if (_5060)\n                {\n                    _5066 = _5040 < 1.0f;\n                }\n                else\n                {\n                    _5066 = _5060;\n                }\n                bool _5072;\n                if (_5066)\n                {\n                    _5072 = _5044 >= 0.0f;\n                }\n                else\n                {\n                    _5072 = _5066;\n                }\n                bool _5078;\n                if (_5072)\n                {\n                    _5078 = _5044 < 1.0f;\n                }\n                else\n                {\n                    _5078 = _5072;\n                }\n                if (_5078)\n                {\n                    int2 _5085 = int2(_646_fa_ct_a.zw);\n                    int2 _5096 = clamp(int2(float2(_5040, _5044) * _646_fa_ct_a.zw), int2(0, 0), _5085 - int2(1, 1));\n                    float _5100;\n                    if (_4988 < 1.5f)\n                    {\n                        _5100 = 1.0f;\n                    }\n                    else\n                    {\n                        _5100 = (_4988 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5115 = fa_screen_tex.Load(int3(_5096, 0));\n                    bool _5118 = _5115.w > 0.5f;\n                    bool _5128;\n                    if (_5118)\n                    {\n                        _5128 = abs(_5001 - _5115.x) <= _5007;\n                    }\n                    else\n                    {\n                        _5128 = _5118;\n                    }\n                    if (_5128)\n                    {\n                        best = mod(floor(_5115.z / _5100), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5096 + int2(-1, -1);\n                        int2 param_2 = _5085;\n                        float param_3 = _5001;\n                        float param_4 = _5007;\n                        float param_5 = _5100;\n                        float param_6 = best;\n                        float _5153 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5153;\n                        int2 param_7 = _5096 + int2(0, -1);\n                        int2 param_8 = _5085;\n                        float param_9 = _5001;\n                        float param_10 = _5007;\n                        float param_11 = _5100;\n                        float param_12 = _5153;\n                        float _5168 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5168;\n                        int2 param_13 = _5096 + int2(1, -1);\n                        int2 param_14 = _5085;\n                        float param_15 = _5001;\n                        float param_16 = _5007;\n                        float param_17 = _5100;\n                        float param_18 = _5168;\n                        float _5183 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5183;\n                        int2 param_19 = _5096 + int2(-1, 0);\n                        int2 param_20 = _5085;\n                        float param_21 = _5001;\n                        float param_22 = _5007;\n                        float param_23 = _5100;\n                        float param_24 = _5183;\n                        float _5198 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5198;\n                        int2 param_25 = _5096 + int2(1, 0);\n                        int2 param_26 = _5085;\n                        float param_27 = _5001;\n                        float param_28 = _5007;\n                        float param_29 = _5100;\n                        float param_30 = _5198;\n                        float _5213 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5213;\n                        int2 param_31 = _5096 + int2(-1, 1);\n                        int2 param_32 = _5085;\n                        float param_33 = _5001;\n                        float param_34 = _5007;\n                        float param_35 = _5100;\n                        float param_36 = _5213;\n                        float _5228 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5228;\n                        int2 param_37 = _5096 + int2(0, 1);\n                        int2 param_38 = _5085;\n                        float param_39 = _5001;\n                        float param_40 = _5007;\n                        float param_41 = _5100;\n                        float param_42 = _5228;\n                        float _5243 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5243;\n                        int2 param_43 = _5096 + int2(1, 1);\n                        int2 param_44 = _5085;\n                        float param_45 = _5001;\n                        float param_46 = _5007;\n                        float param_47 = _5100;\n                        float param_48 = _5243;\n                        float _5258 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5258;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5261 = !traced;\n    bool _5268;\n    if (!_5261)\n    {\n        _5268 = _646_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5268 = _5261;\n    }\n    if (_5268)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5281 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5281;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2313;\n    if (i == 0)\n    {\n        _2313 = _2325_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2331;\n        if (i == 1)\n        {\n            _2331 = _2325_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2339;\n            if (i == 2)\n            {\n                _2339 = _2325_fa_shadow_split.z;\n            }\n            else\n            {\n                _2339 = _2325_fa_shadow_split.w;\n            }\n            _2331 = _2339;\n        }\n        _2313 = _2331;\n    }\n    return _2313;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2629 = max(_2325_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2634 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2640 = sqrt(1.0f - (_2634 * _2634));\n    float _2648 = min(_2640 / max(_2634, 0.20000000298023223876953125f), 4.0f);\n    float _2653;\n    if (_2325_fa_shadow_bias.y > 0.0f)\n    {\n        _2653 = _2325_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2653 = 1.5f * _2325_fa_shadow_info[ci].x;\n    }\n    float4 _2678 = mul(float4(world + (n * (_2653 * _2640)), 1.0f), _2325_fa_shadow_mat[ci]);\n    rect = _2325_fa_shadow_rect[ci];\n    uv = _2678.xy;\n    z = 0.0f.xxxx;\n    float _2686 = _2678.x;\n    bool _2689 = _2686 < rect.x;\n    bool _2698;\n    if (!_2689)\n    {\n        _2698 = _2686 > rect.z;\n    }\n    else\n    {\n        _2698 = _2689;\n    }\n    bool _2707;\n    if (!_2698)\n    {\n        _2707 = _2678.y < rect.y;\n    }\n    else\n    {\n        _2707 = _2698;\n    }\n    bool _2716;\n    if (!_2707)\n    {\n        _2716 = _2678.y > rect.w;\n    }\n    else\n    {\n        _2716 = _2707;\n    }\n    bool _2723;\n    if (!_2716)\n    {\n        _2723 = _2678.z > 1.0f;\n    }\n    else\n    {\n        _2723 = _2716;\n    }\n    if (_2723)\n    {\n        return false;\n    }\n    float _2732;\n    if (_2325_fa_shadow_bias.x > 0.0f)\n    {\n        _2732 = _2325_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2732 = 1.5f * _2325_fa_shadow_info[ci].x;\n    }\n    z = float4(_2678.z - ((_2732 * (1.0f + (0.5f * _2648))) / _2629), _2325_fa_shadow_info[ci].x, _2629, ((_2325_fa_shadow_info[ci].x * min(_2648, 3.0f)) * 0.5f) / _2629);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2325_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2782 = fa_vsm_texel(param);\n    int _2785 = entry & 3;\n    float _2788;\n    if (_2785 == 0)\n    {\n        _2788 = _2782.x;\n    }\n    else\n    {\n        float _2796;\n        if (_2785 == 1)\n        {\n            _2796 = _2782.y;\n        }\n        else\n        {\n            float _2804;\n            if (_2785 == 2)\n            {\n                _2804 = _2782.z;\n            }\n            else\n            {\n                _2804 = _2782.w;\n            }\n            _2796 = _2804;\n        }\n        _2788 = _2796;\n    }\n    return _2788;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2831 = 0.125f * exp2(float(level));\n    float _2837 = exp2(float(got - level));\n    float _2860 = _2831 * _2837;\n    return float4(_2325_fa_vsm_win[got].xy + (floor((page + floor(((_2325_fa_vsm_win[level].xy - _2325_fa_vsm_win[got].xy) / _2831.xx) + 0.5f.xx)) / _2837.xx) * _2860), _2860, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2879 = 0.125f * exp2(float(level));\n    float2 _2888 = floor((at - _2325_fa_vsm_win[level].xy) / _2879.xx);\n    float _2890 = _2888.x;\n    bool _2891 = _2890 < 0.0f;\n    bool _2898;\n    if (!_2891)\n    {\n        _2898 = _2888.y < 0.0f;\n    }\n    else\n    {\n        _2898 = _2891;\n    }\n    bool _2905;\n    if (!_2898)\n    {\n        _2905 = _2890 >= 64.0f;\n    }\n    else\n    {\n        _2905 = _2898;\n    }\n    bool _2912;\n    if (!_2905)\n    {\n        _2912 = _2888.y >= 64.0f;\n    }\n    else\n    {\n        _2912 = _2905;\n    }\n    if (_2912)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2928 = (int2(_2325_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2888)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2928.y * 64) + _2928.x;\n    float _2940 = fa_vsm_entry(param, param_1);\n    if (_2940 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2952 = (int(_2940 + 0.5f) >> 14) & 15;\n    if (_2952 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2952;\n        float2 param_4 = _2888;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2940);\n    }\n    return float4(_2325_fa_vsm_win[level].xy + (_2888 * _2879), _2879, _2940);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _2989 = int(found.w + 0.5f);\n    int _2997 = (_2989 & 16383) - 1;\n    int _3003 = int(_2325_fa_vsm_az.w + 0.5f);\n    float _3007 = found.z * 0.0078125f;\n    float _3012;\n    if (_2325_fa_shadow_bias.y > 0.0f)\n    {\n        _3012 = _2325_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3012 = found.z * 0.01171875f;\n    }\n    float _3025 = _3012 * b.z;\n    int _3051 = _2997 / _3003;\n    float2 _3062 = float2(float(_2997 - (_3051 * _3003)), float(_3051)) * 136.0f;\n    uv = ((_3062 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3025)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2325_fa_vsm_atlas.xy;\n    rect = float4((_3062 + 0.5f.xx) / _2325_fa_vsm_atlas.xy, (_3062 + 135.5f.xx) / _2325_fa_vsm_atlas.xy);\n    float _3096 = max(_2325_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3101;\n    if (_2325_fa_shadow_bias.x > 0.0f)\n    {\n        _3101 = _2325_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3101 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3025)) - _2325_fa_vsm_ax.w) * _2325_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3101 * (1.0f + (0.5f * b.w))) / _3096), _3007, _3096, ((_3007 * min(b.w, 3.0f)) * 0.5f) / _3096);\n    fa_vsm_fresh = float(_2989 >> 18);\n    return (_2989 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_646_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4085 = int(_2325_fa_shadow_cfg.x + 0.5f);\n    if (_4085 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4094 = _2325_fa_shadow_lcfg.y > 0.5f;\n    float _4104 = dot(world - _2325_fa_shadow_eye.xyz, _2325_fa_shadow_fwd.xyz);\n    float _4107;\n    if (_4094)\n    {\n        _4107 = _2325_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4085 - 1;\n        _4107 = fa_shadow_split_at(param);\n    }\n    if (_4104 > _4107)\n    {\n        return 1.0f;\n    }\n    int _4129 = int(_2325_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4094)\n    {\n        int _4146 = int(_2325_fa_vsm_sel.w + 0.5f);\n        float _4161 = log2(max(((_2325_fa_vsm_sel.x * _4104) + _2325_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2325_fa_vsm_sel.z;\n        int _4166 = clamp(int(floor(_4161)), 0, _4146);\n        own = _4166;\n        if (((_2325_fa_shadow_cfg.y > 0.0f) && (_4161 > 0.0f)) && (_4166 < _4146))\n        {\n            t = clamp((frac(_4161) - (1.0f - _2325_fa_shadow_cfg.y)) / _2325_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4191 = (_4129 == 2) && (own < _4146);\n        wide = _4191;\n        int _4193;\n        if (_4191)\n        {\n            _4193 = min((own + 2), _4146);\n        }\n        else\n        {\n            _4193 = own;\n        }\n        m = _4193;\n        end = _4146 + 1;\n        tries = _4146 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4209 = _4085 > 1;\n        bool _4216;\n        if (_4209)\n        {\n            _4216 = _4104 > _2325_fa_shadow_split.x;\n        }\n        else\n        {\n            _4216 = _4209;\n        }\n        if (_4216)\n        {\n            m = 1;\n        }\n        bool _4220 = _4085 > 2;\n        bool _4227;\n        if (_4220)\n        {\n            _4227 = _4104 > _2325_fa_shadow_split.y;\n        }\n        else\n        {\n            _4227 = _4220;\n        }\n        if (_4227)\n        {\n            m = 2;\n        }\n        bool _4231 = _4085 > 3;\n        bool _4238;\n        if (_4231)\n        {\n            _4238 = _4104 > _2325_fa_shadow_split.z;\n        }\n        else\n        {\n            _4238 = _4231;\n        }\n        if (_4238)\n        {\n            m = 3;\n        }\n        int _4242 = min(_4085, 4);\n        end = _4242;\n        tries = _4242;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4094)\n    {\n        pa = float4(dot(world, _2325_fa_vsm_ax.xyz), dot(world, _2325_fa_vsm_ay.xyz), dot(n, _2325_fa_vsm_ax.xyz), dot(n, _2325_fa_vsm_ay.xyz));\n        float _4278 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4284 = sqrt(1.0f - (_4278 * _4278));\n        pb = float4(dot(world, _2325_fa_vsm_az.xyz), dot(n, _2325_fa_vsm_az.xyz), _4284, min(_4284 / max(_4278, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4377;\n    int _4448;\n    float _4476;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4094)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4331 = fa_vsm_page_at(param_1, param_2);\n            float _4333 = _4331.w;\n            bool _4334 = _4333 >= 0.0f;\n            has = _4334;\n            none = (_4333 > (-1.5f)) && (!_4334);\n            if (_4334)\n            {\n                float4 param_3 = _4331;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4354 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4354;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4370 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4370;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4377 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4377 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4129;\n            float param_25 = _2325_fa_shadow_cfg.w;\n            float param_26 = _4377;\n            float _4419 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4419;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4448 = end;\n            }\n            else\n            {\n                _4448 = m + 1;\n            }\n            m = _4448;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4094)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2325_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4476 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4476 = _2325_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4495 = _2325_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4476, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4104 - (fa_shadow_split_at(param_29) - _4495)) / _4495, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4094)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4094)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4544 = max(_2325_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2325_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4104 - (_2325_fa_shadow_split.x - _4544)) / _4544, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4565;\n        if ((found + 1) < _4085)\n        {\n            _4565 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4565 = 1.0f;\n        }\n        s = lerp(s, _4565, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4737 = _646_fa_ct_b.y > 0.5f;\n    bool _4743;\n    if (_4737)\n    {\n        _4743 = _646_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4743 = _4737;\n    }\n    if (_4743)\n    {\n        float _4757 = dot(_646_fa_ct_fwd.xyz, fa_world_pos) + _646_fa_ct_fwd.w;\n        float4 _4765 = float4(fa_world_pos, 1.0f);\n        float _4771 = dot(_646_fa_ct_vpw, _4765);\n        if (_4771 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4790 = float2(dot(_646_fa_ct_vpx, _4765), dot(_646_fa_ct_vpy, _4765)) / _4771.xx;\n            float _4795 = (_4790.x * 0.5f) + 0.5f;\n            float _4799;\n            if (_646_fa_ct_a.y > 0.5f)\n            {\n                _4799 = (_4790.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4799 = 0.5f - (_4790.y * 0.5f);\n            }\n            bool _4815 = _4795 >= 0.0f;\n            bool _4821;\n            if (_4815)\n            {\n                _4821 = _4795 < 1.0f;\n            }\n            else\n            {\n                _4821 = _4815;\n            }\n            bool _4827;\n            if (_4821)\n            {\n                _4827 = _4799 >= 0.0f;\n            }\n            else\n            {\n                _4827 = _4821;\n            }\n            bool _4833;\n            if (_4827)\n            {\n                _4833 = _4799 < 1.0f;\n            }\n            else\n            {\n                _4833 = _4827;\n            }\n            if (_4833)\n            {\n                float4 _4858 = fa_screen_tex.Load(int3(clamp(int2(float2(_4795, _4799) * _646_fa_ct_a.zw), int2(0, 0), int2(_646_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4861 = _4858.w > 0.5f;\n                bool _4877;\n                if (_4861)\n                {\n                    _4877 = abs(_4757 - _4858.x) <= (((0.00200000009499490261077880859375f * _4757) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4877 = _4861;\n                }\n                if (_4877)\n                {\n                    rt_hit = true;\n                    rt_vis = _4858.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4884 = !rt_hit;\n    bool _4891;\n    if (!_4884)\n    {\n        _4891 = _646_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4891 = _4884;\n    }\n    if (_4891)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4900 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4900;\n    }\n    if (rt_hit)\n    {\n        float _4907;\n        if (_646_fa_ct_b.z > 0.5f)\n        {\n            _4907 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4907 = rt_vis;\n        }\n        return _4907;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5643 = _646_fa_ct_a.x < 0.5f;\n    bool _5650;\n    if (!_5643)\n    {\n        _5650 = _2325_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5650 = _5643;\n    }\n    if (_5650)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2325_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5663 = fa_light_texel(param);\n    float _5664 = _5663.y;\n    float len = _5664;\n    if (_5664 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5674 = _646_fa_stereo_px.x > 0.0f;\n    bool _5682;\n    if (_5674)\n    {\n        _5682 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _5682 = _5674;\n    }\n    float4 _5683;\n    if (_5682)\n    {\n        _5683 = _646_fa_camera_pos_r;\n    }\n    else\n    {\n        _5683 = _646_fa_camera_pos;\n    }\n    float _5694 = length(world - _5683.xyz);\n    float _5703 = 1.0f - smoothstep(0.5f * _646_fa_ct_b.x, _646_fa_ct_b.x, _5694);\n    if (_5703 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5709 = len;\n    float _5712 = min(_5709, 0.89999997615814208984375f * dist);\n    len = _5712;\n    float _5718 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5694);\n    float _5723 = _5718 + (0.5f * _5712);\n    float3 _5729 = world + (gn * _5718);\n    float _5731 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5792;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5746 = (float(k) + _5731) * 0.083333335816860198974609375f;\n        float3 _5754 = _5729 + (l * (_5746 * len));\n        float4 _5760 = float4(_5754, 1.0f);\n        float _5765 = dot(_646_fa_ct_vpw, _5760);\n        if (_5765 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5783 = float2(dot(_646_fa_ct_vpx, _5760), dot(_646_fa_ct_vpy, _5760)) / _5765.xx;\n        float _5787 = _5783.x * 0.5f;\n        float _5788 = _5787 + 0.5f;\n        if (_646_fa_ct_a.y > 0.5f)\n        {\n            _5792 = (_5783.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5792 = 0.5f - (_5783.y * 0.5f);\n        }\n        bool _5808 = _5788 < 0.0f;\n        bool _5815;\n        if (!_5808)\n        {\n            _5815 = _5788 >= 1.0f;\n        }\n        else\n        {\n            _5815 = _5808;\n        }\n        bool _5822;\n        if (!_5815)\n        {\n            _5822 = _5792 < 0.0f;\n        }\n        else\n        {\n            _5822 = _5815;\n        }\n        bool _5829;\n        if (!_5822)\n        {\n            _5829 = _5792 >= 1.0f;\n        }\n        else\n        {\n            _5829 = _5822;\n        }\n        if (_5829)\n        {\n            break;\n        }\n        float4 _5853 = fa_screen_tex.Load(int3(clamp(int2(float2(_5788, _5792) * _646_fa_ct_a.zw), int2(0, 0), int2(_646_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_5853.w < 0.5f)\n        {\n            continue;\n        }\n        float _5871 = (dot(_646_fa_ct_fwd.xyz, _5754) + _646_fa_ct_fwd.w) - _5853.x;\n        if ((_5871 > _5718) && (_5871 < _5723))\n        {\n            occ = max(occ, (1.0f - (_5746 * _5746)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5788, 0.5f - _5787), min(_5792, 1.0f - _5792))));\n        }\n    }\n    return 1.0f - (occ * _5703);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6038 = fa_baked_keep(param);\n    if (_6038 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _9905 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _9905;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6064 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _9907 = _6064.color;\n    float _9908 = _6064.attenuation;\n    float _9909 = _6064.shadow;\n    bool _6068 = shadow_always || fa_light_is_area;\n    bool _6075;\n    if (!_6068)\n    {\n        _6075 = _2325_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6075 = _6068;\n    }\n    bool _6084;\n    if (!_6075)\n    {\n        _6084 = dot(seen, _6064.direction) > 0.0f;\n    }\n    else\n    {\n        _6084 = _6075;\n    }\n    bool _6093;\n    if (!_6084)\n    {\n        _6093 = dot(coat, _6064.direction) > 0.0f;\n    }\n    else\n    {\n        _6093 = _6084;\n    }\n    bool _6100;\n    if (_6093)\n    {\n        _6100 = _6064.type == 0;\n    }\n    else\n    {\n        _6100 = _6093;\n    }\n    if (_6100 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6064.direction;\n        float _6111 = fa_shadow_factor(param_5, param_6);\n        _9909 = _6111;\n        _9907 *= _6111;\n    }\n    else\n    {\n        bool _6126;\n        if (_6093)\n        {\n            _6126 = _6064.type != 0;\n        }\n        else\n        {\n            _6126 = _6093;\n        }\n        bool _6132;\n        if (_6126)\n        {\n            _6132 = _9908 > 0.0f;\n        }\n        else\n        {\n            _6132 = _6126;\n        }\n        if (_6132)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6064.direction;\n            float _6151 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _9909 = _6151;\n            _9907 *= _6151;\n        }\n    }\n    bool _6165;\n    if (_6093)\n    {\n        _6165 = _646_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6165 = _6093;\n    }\n    bool _6171;\n    if (_6165)\n    {\n        _6171 = _9908 > 0.0f;\n    }\n    else\n    {\n        _6171 = _6165;\n    }\n    if (_6171)\n    {\n        float _6178;\n        if (_6064.type == 0)\n        {\n            _6178 = 1000000000.0f;\n        }\n        else\n        {\n            _6178 = _6064._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6064.direction;\n        float param_18 = _6178;\n        float _6196 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _9909 *= _6196;\n        _9907 *= _6196;\n    }\n    float _6209 = _9908;\n    float _6210 = _6209 * _6038;\n    _9908 = _6210;\n    float3 _6214 = _9907;\n    float3 _6215 = _6214 * _6038;\n    _9907 = _6215;\n    LightSample _9924 = { _6064.direction, _6215, _6210, _9909, _6064._distance, _6064.type };\n    return _9924;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6229;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _6229 = 1.0f;\n    }\n    else\n    {\n        _6229 = _6235_dark;\n    }\n    return (s.albedo * l.color) * _6229;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2325_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2325_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4609 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4612;\n            if (_4609 == 0)\n            {\n                _4612 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4620;\n                if (_4609 == 1)\n                {\n                    _4620 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4628;\n                    if (_4609 == 2)\n                    {\n                        _4628 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4636;\n                        if (_4609 == 3)\n                        {\n                            _4636 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4646 = (_4609 == 4).xxx;\n                            _4636 = float3(_4646.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4646.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4646.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4628 = _4636;\n                    }\n                    _4620 = _4628;\n                }\n                _4612 = _4620;\n            }\n            paint = lerp(_4612, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4668 = int(_2325_fa_shadow_cfg.x + 0.5f);\n    float _4678 = dot(world - _2325_fa_shadow_eye.xyz, _2325_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4681 = _4668 > 0;\n    bool _4690;\n    if (_4681)\n    {\n        int param = _4668 - 1;\n        _4690 = _4678 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4690 = _4681;\n    }\n    if (_4690)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4694 = _4668 > 1;\n        bool _4701;\n        if (_4694)\n        {\n            _4701 = _4678 > _2325_fa_shadow_split.x;\n        }\n        else\n        {\n            _4701 = _4694;\n        }\n        if (_4701)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4705 = _4668 > 2;\n        bool _4712;\n        if (_4705)\n        {\n            _4712 = _4678 > _2325_fa_shadow_split.y;\n        }\n        else\n        {\n            _4712 = _4705;\n        }\n        if (_4712)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4716 = _4668 > 3;\n        bool _4723;\n        if (_4716)\n        {\n            _4723 = _4678 > _2325_fa_shadow_split.z;\n        }\n        else\n        {\n            _4723 = _4716;\n        }\n        if (_4723)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6703 = int2(frag) & int2(3, 3);\n    int _6706 = _6703.x;\n    int _6709 = _6703.y;\n    int _6710 = _6709 & 1;\n    int _6723 = _6709 >> 1;\n    return (float((4 * ((2 * ((_6706 & 1) ^ _6710)) + _6710)) + ((2 * ((_6706 >> 1) ^ _6723)) + _6723)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6746 = _646_fa_retro.z > 0.5f;\n    if (_6746)\n    {\n        float3 param = c;\n        float3 _6751 = fa_linear_to_srgb(param);\n        c = _6751;\n    }\n    float _6756 = exp2(_646_fa_retro.x) - 1.0f;\n    float _6761;\n    if (_646_fa_retro.y > 0.5f)\n    {\n        float _6771;\n        if (gl_FragCoord.x >= _646_fa_stereo_px.x)\n        {\n            _6771 = _646_fa_stereo_px.x;\n        }\n        else\n        {\n            _6771 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6771, 0.0f);\n        _6761 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6761 = 0.5f;\n    }\n    c = floor((c * _6756) + _6761.xxx) / _6756.xxx;\n    if (_6746)\n    {\n        float3 param_2 = c;\n        float3 _6801 = fa_srgb_to_linear(param_2);\n        c = _6801;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _9645 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _9645 = -_9645;\n    }\n    float2 param = fa_uv;\n    float2 _9113 = fa_retro_uv(param);\n    bool _9120 = _646_fa_stereo_px.x > 0.0f;\n    bool _9128;\n    if (_9120)\n    {\n        _9128 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n    }\n    else\n    {\n        _9128 = _9120;\n    }\n    float4 _9129;\n    if (_9128)\n    {\n        _9129 = _646_fa_camera_pos_r;\n    }\n    else\n    {\n        _9129 = _646_fa_camera_pos;\n    }\n    float3 _9141 = normalize(_9129.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _9658 = { fa_world_pos, _9645, fa_world_tangent, _9113, fa_vertex_color, _9141, gl_FrontFacing };\n    SurfaceInput param_2 = _9658;\n    Surface _9149 = fa_standard_surface(param_2);\n    float3 _9676 = _9149.albedo;\n    float _9677 = _9149.alpha;\n    float3 _9678 = _9149.normal;\n    float _9679 = _9149.metallic;\n    float _9680 = _9149.roughness;\n    float _9681 = _9149.occlusion;\n    float3 _9682 = _9149.emission;\n    float _9683 = _9149.clearcoat;\n    float _9684 = _9149.clearcoat_roughness;\n    float3 _9685 = _9149.sheen_color;\n    float _9686 = _9149.sheen_roughness;\n    float _9687 = _9149.anisotropy;\n    float _9688 = _9149.anisotropy_rotation;\n    float _9689 = _9149.specular;\n    float _9690 = _9149.ior;\n    float3 _9691 = _9149.specular_color;\n    float _9692 = _9149.transmission;\n    float _9693 = _9149.thickness;\n    float3 _9694 = _9149.attenuation_color;\n    float _9695 = _9149.attenuation_distance;\n    float _9696 = _9149.hair;\n    float _9697 = _9149.hair_shift;\n    float _9698 = _9149.hair_secondary_shift;\n    float3 _9699 = _9149.hair_secondary_color;\n    float _9700 = _9149.hair_wrap;\n    float2 _9701 = _9149.hair_flow;\n    SurfaceInput _9666 = { fa_world_pos, _9645, fa_world_tangent, _9113, fa_vertex_color, _9141, gl_FrontFacing };\n    SurfaceInput param_3 = _9666;\n    Surface param_4 = _9149;\n    surface(param_3, param_4);\n    _9676 = param_4.albedo;\n    _9677 = param_4.alpha;\n    _9678 = param_4.normal;\n    _9679 = param_4.metallic;\n    _9680 = param_4.roughness;\n    _9681 = param_4.occlusion;\n    _9682 = param_4.emission;\n    _9683 = param_4.clearcoat;\n    _9684 = param_4.clearcoat_roughness;\n    _9685 = param_4.sheen_color;\n    _9686 = param_4.sheen_roughness;\n    _9687 = param_4.anisotropy;\n    _9688 = param_4.anisotropy_rotation;\n    _9689 = param_4.specular;\n    _9690 = param_4.ior;\n    _9691 = param_4.specular_color;\n    _9692 = param_4.transmission;\n    _9693 = param_4.thickness;\n    _9694 = param_4.attenuation_color;\n    _9695 = param_4.attenuation_distance;\n    _9696 = param_4.hair;\n    _9697 = param_4.hair_shift;\n    _9698 = param_4.hair_secondary_shift;\n    _9699 = param_4.hair_secondary_color;\n    _9700 = param_4.hair_wrap;\n    _9701 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _9645;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _9676 = param_7;\n    _9678 = param_8;\n    if (_646_fa_emissive.w < 0.5f)\n    {\n        Surface _9807 = { _9676, _9677, _9678, _9679, _9680, _9681, _9682, _9683, _9684, _9685, _9686, _9687, _9688, _9689, _9690, _9691, _9692, _9693, _9694, _9695, _9696, _9697, _9698, _9699, _9700, _9701 };\n        Surface param_9 = _9807;\n        float3 param_10 = _9645;\n        fa_apply_weather(param_9, param_10);\n        _9676 = param_9.albedo;\n        _9677 = param_9.alpha;\n        _9678 = param_9.normal;\n        _9679 = param_9.metallic;\n        _9680 = param_9.roughness;\n        _9681 = param_9.occlusion;\n        _9682 = param_9.emission;\n        _9683 = param_9.clearcoat;\n        _9684 = param_9.clearcoat_roughness;\n        _9685 = param_9.sheen_color;\n        _9686 = param_9.sheen_roughness;\n        _9687 = param_9.anisotropy;\n        _9688 = param_9.anisotropy_rotation;\n        _9689 = param_9.specular;\n        _9690 = param_9.ior;\n        _9691 = param_9.specular_color;\n        _9692 = param_9.transmission;\n        _9693 = param_9.thickness;\n        _9694 = param_9.attenuation_color;\n        _9695 = param_9.attenuation_distance;\n        _9696 = param_9.hair;\n        _9697 = param_9.hair_shift;\n        _9698 = param_9.hair_secondary_shift;\n        _9699 = param_9.hair_secondary_color;\n        _9700 = param_9.hair_wrap;\n        _9701 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_646_fa_emissive.w > 0.5f)\n    {\n        result = _9676;\n    }\n    else\n    {\n        float3 _9200 = _9678;\n        float3 _9201 = normalize(_9200);\n        _9678 = _9201;\n        float3 param_11 = _9201;\n        float3 lit = (fa_indirect_diffuse(param_11) * _9676) * _9681;\n        int _9220 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9220; ln++)\n        {\n            int param_12 = ln;\n            int _9233 = fa_cl_light(param_12);\n            int param_13 = _9233;\n            if (fa_baked_keep(param_13) <= 0.0f)\n            {\n                continue;\n            }\n            int param_14 = _9233;\n            float3 param_15 = fa_world_pos;\n            float3 param_16 = _9645;\n            float3 param_17 = _9645;\n            float3 param_18 = _9645;\n            bool param_19 = true;\n            LightSample _9254 = fa_light_shadowed(param_14, param_15, param_16, param_17, param_18, param_19);\n            SurfaceInput _9674 = { fa_world_pos, _9645, fa_world_tangent, _9113, fa_vertex_color, _9141, gl_FrontFacing };\n            SurfaceInput param_20 = _9674;\n            Surface _9860 = { _9676, _9677, _9678, _9679, _9680, _9681, _9682, _9683, _9684, _9685, _9686, _9687, _9688, _9689, _9690, _9691, _9692, _9693, _9694, _9695, _9696, _9697, _9698, _9699, _9700, _9701 };\n            Surface param_21 = _9860;\n            LightSample param_22 = _9254;\n            lit += light(param_20, param_21, param_22);\n        }\n        result = lit;\n    }\n    float3 _9269 = result;\n    float3 _9270 = _9269 + _9682;\n    result = _9270;\n    float3 param_23 = _9270;\n    float3 param_24 = fa_world_pos;\n    result = fa_shadow_debug(param_23, param_24);\n    bool _9279 = _646_fa_fog.w > 0.0f;\n    bool _9286;\n    if (!_9279)\n    {\n        _9286 = _646_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9286 = _9279;\n    }\n    if (_9286)\n    {\n        bool _9302;\n        if (_9120)\n        {\n            _9302 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n        }\n        else\n        {\n            _9302 = _9120;\n        }\n        float4 _9303;\n        if (_9302)\n        {\n            _9303 = _646_fa_camera_pos_r;\n        }\n        else\n        {\n            _9303 = _646_fa_camera_pos;\n        }\n        float3 _9313 = fa_world_pos - _9303.xyz;\n        float _9319 = dot(_9313, _646_fa_fog_c.xyz);\n        bool _9323 = _646_fa_fog_c.w > 0.5f;\n        float _9324;\n        if (_9323)\n        {\n            _9324 = _9319;\n        }\n        else\n        {\n            _9324 = length(_9313);\n        }\n        float _9336 = _9324 - _646_fa_fog_b.x;\n        if (_9336 > 0.0f)\n        {\n            float _9345 = _646_fa_fog.w * _9336;\n            float tau = _9345 * _9345;\n            if (_646_fa_fog_b.y > 0.0f)\n            {\n                float _9361;\n                if (_9323)\n                {\n                    _9361 = fa_world_pos.y - (_646_fa_fog_c.y * _9319);\n                }\n                else\n                {\n                    bool _9381;\n                    if (_9120)\n                    {\n                        _9381 = gl_FragCoord.x >= _646_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9381 = _9120;\n                    }\n                    float4 _9382;\n                    if (_9381)\n                    {\n                        _9382 = _646_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9382 = _646_fa_camera_pos;\n                    }\n                    _9361 = _9382.y;\n                }\n                float _9401 = lerp(_9361, fa_world_pos.y, clamp(_646_fa_fog_b.x / _9324, 0.0f, 1.0f));\n                float _9405 = fa_world_pos.y - _9401;\n                float _9410 = _9401 - _646_fa_fog_b.z;\n                float _9415 = fa_world_pos.y - _646_fa_fog_b.z;\n                bool _9418 = _9410 <= 0.0f;\n                bool _9419 = !_9418;\n                bool _9425;\n                if (_9419)\n                {\n                    _9425 = _646_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9425 = _9418;\n                }\n                float _9426;\n                if (_9425)\n                {\n                    _9426 = _646_fa_fog_b.y;\n                }\n                else\n                {\n                    _9426 = _646_fa_fog_b.y * exp(-min(_646_fa_fog_b.w * _9410, 80.0f));\n                }\n                bool _9453;\n                if (_9419)\n                {\n                    _9453 = _646_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9453 = _9418;\n                }\n                float _9454;\n                if (_9453)\n                {\n                    _9454 = _646_fa_fog_b.y * _9410;\n                }\n                else\n                {\n                    _9454 = (_646_fa_fog_b.y * (1.0f - exp(-min(_646_fa_fog_b.w * _9410, 80.0f)))) / _646_fa_fog_b.w;\n                }\n                bool _9479 = _9415 <= 0.0f;\n                bool _9486;\n                if (!_9479)\n                {\n                    _9486 = _646_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9486 = _9479;\n                }\n                float _9487;\n                if (_9486)\n                {\n                    _9487 = _646_fa_fog_b.y * _9415;\n                }\n                else\n                {\n                    _9487 = (_646_fa_fog_b.y * (1.0f - exp(-min(_646_fa_fog_b.w * _9415, 80.0f)))) / _646_fa_fog_b.w;\n                }\n                float _9514;\n                if (abs(_9405) < 0.001000000047497451305389404296875f)\n                {\n                    _9514 = _9426;\n                }\n                else\n                {\n                    _9514 = (_9487 - _9454) / _9405;\n                }\n                tau += (_9336 * max(_9514, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_646_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9324 - _646_fa_retro_b.x) / max(_646_fa_retro_b.y - _646_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _646_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_646_fa_retro.x > 0.0f)\n    {\n        float3 param_25 = result;\n        float3 _9584 = fa_retro_depth(param_25);\n        result = _9584;\n    }\n    fa_frag_color = float4(result, _9677);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2325",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2325",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2325",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_646",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2325",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6235",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _649_fa_camera_pos : packoffset(c0);\n    float4 _649_fa_ambient : packoffset(c1);\n    float4 _649_fa_base_color : packoffset(c2);\n    float4 _649_fa_emissive : packoffset(c3);\n    float4 _649_fa_model_emissive : packoffset(c4);\n    float4 _649_fa_pbr : packoffset(c5);\n    float4 _649_fa_maps : packoffset(c6);\n    float4 _649_fa_fog : packoffset(c7);\n    float4 _649_fa_fog_b : packoffset(c8);\n    float4 _649_fa_fog_c : packoffset(c9);\n    float4 _649_fa_counts : packoffset(c10);\n    float4 _649_fa_env_sky : packoffset(c11);\n    float4 _649_fa_env_horizon : packoffset(c12);\n    float4 _649_fa_time : packoffset(c13);\n    float4 _649_fa_cl_vpx : packoffset(c14);\n    float4 _649_fa_cl_vpy : packoffset(c15);\n    float4 _649_fa_cl_vpw : packoffset(c16);\n    float4 _649_fa_cl_fwd : packoffset(c17);\n    float4 _649_fa_cl_grid : packoffset(c18);\n    float4 _649_fa_cl_info : packoffset(c19);\n    float4 _649_fa_layers_a : packoffset(c20);\n    float4 _649_fa_layers_b : packoffset(c21);\n    float4 _649_fa_layers_c : packoffset(c22);\n    float4 _649_fa_layers_d : packoffset(c23);\n    float4 _649_fa_ct_a : packoffset(c24);\n    float4 _649_fa_ct_b : packoffset(c25);\n    float4 _649_fa_ct_vpx : packoffset(c26);\n    float4 _649_fa_ct_vpy : packoffset(c27);\n    float4 _649_fa_ct_vpw : packoffset(c28);\n    float4 _649_fa_ct_fwd : packoffset(c29);\n    float4 _649_fa_tr_a : packoffset(c30);\n    float4 _649_fa_tr_b : packoffset(c31);\n    float4 _649_fa_probe_sh[9] : packoffset(c32);\n    float4 _649_fa_atlas : packoffset(c41);\n    float4 _649_fa_rpa_tile : packoffset(c42);\n    float4 _649_fa_rpa_pos : packoffset(c43);\n    float4 _649_fa_rpa_bx : packoffset(c44);\n    float4 _649_fa_rpa_by : packoffset(c45);\n    float4 _649_fa_rpa_bz : packoffset(c46);\n    float4 _649_fa_rpb_tile : packoffset(c47);\n    float4 _649_fa_rpb_pos : packoffset(c48);\n    float4 _649_fa_rpb_bx : packoffset(c49);\n    float4 _649_fa_rpb_by : packoffset(c50);\n    float4 _649_fa_rpb_bz : packoffset(c51);\n    float4 _649_fa_gi : packoffset(c52);\n    float4 _649_fa_gi_px : packoffset(c53);\n    float4 _649_fa_retro : packoffset(c54);\n    float4 _649_fa_retro_b : packoffset(c55);\n    float4 _649_fa_layers_e : packoffset(c56);\n    float4 _649_fa_layers_f : packoffset(c57);\n    float4 _649_fa_leaf_a : packoffset(c58);\n    float4 _649_fa_leaf_b : packoffset(c59);\n    float4 _649_fa_weather : packoffset(c60);\n    float4 _649_fa_weather2 : packoffset(c61);\n    float4 _649_fa_vt[5] : packoffset(c62);\n    float4 _649_fa_weather3 : packoffset(c67);\n    float4 _649_fa_weather4 : packoffset(c68);\n    float4 _649_fa_camera_pos_r : packoffset(c69);\n    float4 _649_fa_stereo_px : packoffset(c70);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _655;\n    if (_649_fa_retro_b.z > 0.5f)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _195;\n    if (info.x < 0.0f)\n    {\n        _195 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level >> 1);\n    float4 _214 = fa_vt_texel(param);\n    float2 _219;\n    if ((level & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    float2 _238 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _241 = frac(uv);\n    float2 _256 = min(floor((_241 * _238) * 0.0078125f.xx), ceil(_238 * 0.0078125f.xx) - 1.0f.xx);\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    float4 _281 = fa_vt_texel(param_1);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = max(_289 - 1.0f, 0.0f);\n    float _324 = floor(_319 * 0.000244140625f);\n    float _329 = _319 - (_324 * 4096.0f);\n    float _334 = floor(_329 * 0.015625f);\n    float2 _350 = max(floor(info.yz * exp2(-_324)), 1.0f.xx);\n    return float4((((float2(_329 - (_334 * 64.0f), _334) * 136.0f) + 4.0f.xx) + clamp((_241 * _350) - (min(floor(_256 * exp2(float(level) - _324)), ceil(_350 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _350 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _407 = dx * info.yz;\n    float2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _453 = clamp((0.5f * log2(max(max(min(_416, _420), max(_416, _420) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_456 + 1.0f, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _483 = dx * tap.zw;\n    float2 _488 = dy * tap.zw;\n    float _496 = max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0f)\n    {\n        _500 = 4.0f / _496;\n    }\n    else\n    {\n        _500 = 1.0f;\n    }\n    return float4(_483 * _500, _488 * _500);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _542 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _548 = min(_542, 128.0f.xx - _542);\n    float3 _563 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _574 = (min(_548.x, _548.y) < 2.0f).xxx;\n    return float4(float3(_574.x ? 0.0f.xxx.x : _563.x, _574.y ? 0.0f.xxx.y : _563.y, _574.z ? 0.0f.xxx.z : _563.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    float3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    float3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    float3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _682 = ddx(i.uv);\n    float2 _686 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_649_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _649_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _682;\n        float2 param_3 = _686;\n        float param_4 = _649_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _682;\n        float2 param_9 = _686;\n        float4 param_10 = param_5;\n        float param_11 = _649_fa_vt[0].w;\n        float4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _682;\n        float2 param_13 = _686;\n        float4 param_14 = param_6;\n        float param_15 = _649_fa_vt[0].w;\n        float4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _728.xy, _728.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _739.xy, _739.zw), param_7.xxxx);\n        if (_649_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _649_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_19 = _649_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _798 = fa_tex_fix(param_21, param_22);\n    float4 _1952 = base_t;\n    _1952.x = _798.x;\n    _1952.y = _798.y;\n    _1952.z = _798.z;\n    base_t = _1952;\n    float4 _813 = (_1952 * _649_fa_base_color) * i.vertex_color;\n    float3 _1884 = i.world_normal;\n    float2 _1907 = 0.0f.xx;\n    if (_649_fa_maps.z > 0.5f)\n    {\n        float2 _835 = ddx(i.uv);\n        float2 _839 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_649_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _649_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _835;\n            float2 param_26 = _839;\n            float param_27 = _649_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _835;\n            float2 param_32 = _839;\n            float4 param_33 = param_28;\n            float param_34 = _649_fa_vt[1].w;\n            float4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _835;\n            float2 param_36 = _839;\n            float4 param_37 = param_29;\n            float param_38 = _649_fa_vt[1].w;\n            float4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _878.xy, _878.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _889.xy, _889.zw), param_30.xxxx);\n            if (_649_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _649_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n        }\n        float param_42 = _649_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _948 = fa_tex_fix(param_44, param_45);\n        float3 m = (_948 * 2.0f) - 1.0f.xxx;\n        bool _955 = _649_fa_layers_f.w > 0.5f;\n        bool _962;\n        if (_955)\n        {\n            _962 = _649_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1907 = m.xy;\n        }\n        else\n        {\n            float3 _971 = m;\n            float2 _973 = _971.xy * _649_fa_maps.x;\n            float3 _1961 = _971;\n            _1961.x = _973.x;\n            _1961.y = _973.y;\n            m = _1961;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1961;\n            _1884 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _987 = ddx(i.uv);\n    float2 _991 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_649_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _649_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _987;\n        float2 param_51 = _991;\n        float param_52 = _649_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _987;\n        float2 param_57 = _991;\n        float4 param_58 = param_53;\n        float param_59 = _649_fa_vt[2].w;\n        float4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _987;\n        float2 param_61 = _991;\n        float4 param_62 = param_54;\n        float param_63 = _649_fa_vt[2].w;\n        float4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1030.xy, _1030.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1041.xy, _1041.zw), param_55.xxxx);\n        if (_649_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _649_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_67 = _649_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1099 = fa_tex_fix(param_69, param_70);\n    float4 _1965 = mrt;\n    _1965.x = _1099.x;\n    _1965.y = _1099.y;\n    _1965.z = _1099.z;\n    mrt = _1965;\n    float2 _1125 = ddx(i.uv);\n    float2 _1129 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_649_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _649_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1125;\n        float2 param_74 = _1129;\n        float param_75 = _649_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1125;\n        float2 param_80 = _1129;\n        float4 param_81 = param_76;\n        float param_82 = _649_fa_vt[3].w;\n        float4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1125;\n        float2 param_84 = _1129;\n        float4 param_85 = param_77;\n        float param_86 = _649_fa_vt[3].w;\n        float4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1168.xy, _1168.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1179.xy, _1179.zw), param_78.xxxx);\n        if (_649_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _649_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_90 = _649_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1239 = fa_tex_fix(param_92, param_93);\n    float2 _1251 = ddx(i.uv);\n    float2 _1255 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_649_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _649_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1251;\n        float2 param_97 = _1255;\n        float param_98 = _649_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1251;\n        float2 param_103 = _1255;\n        float4 param_104 = param_99;\n        float param_105 = _649_fa_vt[4].w;\n        float4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1251;\n        float2 param_107 = _1255;\n        float4 param_108 = param_100;\n        float param_109 = _649_fa_vt[4].w;\n        float4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1294.xy, _1294.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1305.xy, _1305.zw), param_101.xxxx);\n        if (_649_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _649_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _649_fa_env_horizon.w);\n    }\n    float param_113 = _649_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1889 = _649_fa_layers_a.x;\n    float _1890 = _649_fa_layers_a.y;\n    float _1893 = _649_fa_layers_a.z;\n    float _1892 = _649_fa_layers_b.w;\n    float _1895 = _649_fa_layers_c.x;\n    if (_649_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_649_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1889 *= _1239.y;\n            _1890 *= _1239.z;\n            _1892 *= occ_t.w;\n        }\n        if (_649_fa_layers_c.z > 1.5f)\n        {\n            _1893 *= mrt.x;\n            _1895 *= mrt.w;\n        }\n    }\n    Surface _1934 = { _813.xyz, _813.w, _1884, clamp(_649_fa_pbr.x * _1099.z, 0.0f, 1.0f), clamp(_649_fa_pbr.y * _1099.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_649_fa_maps.y * (_1239.x - 1.0f)), _649_fa_emissive.xyz + (_649_fa_model_emissive.xyz * _1369), _1889, _1890, _649_fa_layers_b.xyz, _1892, _1893, _649_fa_layers_a.w, _1895, _649_fa_layers_c.y, _649_fa_layers_d.xyz, _649_fa_tr_a.x, _649_fa_tr_a.y, _649_fa_tr_b.xyz, _649_fa_tr_a.z, _649_fa_layers_e.x, _649_fa_layers_e.y, _649_fa_layers_e.z, _649_fa_layers_f.xyz, _649_fa_layers_e.w, _1907 };\n    return _1934;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1755 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1755 = -_1755;\n    }\n    float2 param = fa_uv;\n    float2 _1537 = fa_retro_uv(param);\n    bool _1545 = _649_fa_stereo_px.x > 0.0f;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= _649_fa_stereo_px.x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    float4 _1554;\n    if (_1553)\n    {\n        _1554 = _649_fa_camera_pos_r;\n    }\n    else\n    {\n        _1554 = _649_fa_camera_pos;\n    }\n    float3 _1567 = normalize(_1554.xyz - fa_world_pos);\n    SurfaceInput _1768 = { fa_world_pos, _1755, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing };\n    SurfaceInput param_1 = _1768;\n    SurfaceInput _1776 = { fa_world_pos, _1755, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing };\n    SurfaceInput param_2 = _1776;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1582 = normalize(param_3.normal);\n    float3 _1597 = normalize(float3(dot(fa_pre_r0, _1582), dot(fa_pre_r1, _1582), dot(fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    float2 e = _1597.xy / ((abs(_1597.x) + abs(_1597.y)) + abs(_1609)).xx;\n    if (_1609 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1652 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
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
