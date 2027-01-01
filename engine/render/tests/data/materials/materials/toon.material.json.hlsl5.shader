{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "25d57d17909e43ba030597c2dd2fe8fbe938a6d646e5b6356b4a837676b9a541",
  "slang": "hlsl5",
  "params": [
    "dark"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _718_fa_camera_pos : packoffset(c0);\n    float4 _718_fa_ambient : packoffset(c1);\n    float4 _718_fa_base_color : packoffset(c2);\n    float4 _718_fa_emissive : packoffset(c3);\n    float4 _718_fa_model_emissive : packoffset(c4);\n    float4 _718_fa_pbr : packoffset(c5);\n    float4 _718_fa_maps : packoffset(c6);\n    float4 _718_fa_fog : packoffset(c7);\n    float4 _718_fa_fog_b : packoffset(c8);\n    float4 _718_fa_fog_c : packoffset(c9);\n    float4 _718_fa_counts : packoffset(c10);\n    float4 _718_fa_env_sky : packoffset(c11);\n    float4 _718_fa_env_horizon : packoffset(c12);\n    float4 _718_fa_time : packoffset(c13);\n    float4 _718_fa_cl_vpx : packoffset(c14);\n    float4 _718_fa_cl_vpy : packoffset(c15);\n    float4 _718_fa_cl_vpw : packoffset(c16);\n    float4 _718_fa_cl_fwd : packoffset(c17);\n    float4 _718_fa_cl_grid : packoffset(c18);\n    float4 _718_fa_cl_info : packoffset(c19);\n    float4 _718_fa_layers_a : packoffset(c20);\n    float4 _718_fa_layers_b : packoffset(c21);\n    float4 _718_fa_layers_c : packoffset(c22);\n    float4 _718_fa_layers_d : packoffset(c23);\n    float4 _718_fa_ct_a : packoffset(c24);\n    float4 _718_fa_ct_b : packoffset(c25);\n    float4 _718_fa_ct_vpx : packoffset(c26);\n    float4 _718_fa_ct_vpy : packoffset(c27);\n    float4 _718_fa_ct_vpw : packoffset(c28);\n    float4 _718_fa_ct_fwd : packoffset(c29);\n    float4 _718_fa_tr_a : packoffset(c30);\n    float4 _718_fa_tr_b : packoffset(c31);\n    float4 _718_fa_probe_sh[9] : packoffset(c32);\n    float4 _718_fa_atlas : packoffset(c41);\n    float4 _718_fa_rpa_tile : packoffset(c42);\n    float4 _718_fa_rpa_pos : packoffset(c43);\n    float4 _718_fa_rpa_bx : packoffset(c44);\n    float4 _718_fa_rpa_by : packoffset(c45);\n    float4 _718_fa_rpa_bz : packoffset(c46);\n    float4 _718_fa_rpb_tile : packoffset(c47);\n    float4 _718_fa_rpb_pos : packoffset(c48);\n    float4 _718_fa_rpb_bx : packoffset(c49);\n    float4 _718_fa_rpb_by : packoffset(c50);\n    float4 _718_fa_rpb_bz : packoffset(c51);\n    float4 _718_fa_gi : packoffset(c52);\n    float4 _718_fa_gi_px : packoffset(c53);\n    float4 _718_fa_pv : packoffset(c54);\n    float4 _718_fa_retro : packoffset(c55);\n    float4 _718_fa_retro_b : packoffset(c56);\n    float4 _718_fa_layers_e : packoffset(c57);\n    float4 _718_fa_layers_f : packoffset(c58);\n    float4 _718_fa_leaf_a : packoffset(c59);\n    float4 _718_fa_leaf_b : packoffset(c60);\n    float4 _718_fa_weather : packoffset(c61);\n    float4 _718_fa_weather2 : packoffset(c62);\n    float4 _718_fa_vt[5] : packoffset(c63);\n    float4 _718_fa_weather3 : packoffset(c68);\n    float4 _718_fa_weather4 : packoffset(c69);\n    float4 _718_fa_camera_pos_r : packoffset(c70);\n    float4 _718_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2393_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2393_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2393_fa_shadow_info[4] : packoffset(c20);\n    float4 _2393_fa_shadow_split : packoffset(c24);\n    float4 _2393_fa_shadow_cfg : packoffset(c25);\n    float4 _2393_fa_shadow_bias : packoffset(c26);\n    float4 _2393_fa_shadow_eye : packoffset(c27);\n    float4 _2393_fa_shadow_fwd : packoffset(c28);\n    float4 _2393_fa_shadow_lcfg : packoffset(c29);\n    float4 _2393_fa_vsm_win[12] : packoffset(c30);\n    float4 _2393_fa_vsm_ax : packoffset(c42);\n    float4 _2393_fa_vsm_ay : packoffset(c43);\n    float4 _2393_fa_vsm_az : packoffset(c44);\n    float4 _2393_fa_vsm_sel : packoffset(c45);\n    float4 _2393_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _6400_dark : packoffset(c0);\n    float _6400_fa_pad0 : packoffset(c0.y);\n    float _6400_fa_pad1 : packoffset(c0.z);\n    float _6400_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _6852;\n    if (_718_fa_retro_b.z > 0.5f)\n    {\n        _6852 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _6852 = uv;\n    }\n    return _6852;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1655 = _718_fa_cl_info.x < 0.0f;\n    bool _1662;\n    if (!_1655)\n    {\n        _1662 = _718_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1662 = _1655;\n    }\n    bool _1670;\n    if (!_1662)\n    {\n        _1670 = _718_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1670 = _1662;\n    }\n    bool _1677;\n    if (!_1670)\n    {\n        _1677 = _718_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    bool _1684;\n    if (!_1677)\n    {\n        _1684 = _718_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1684 = _1677;\n    }\n    if (_1684)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1694 = float4(world_pos, 1.0f);\n    float _1700 = dot(_718_fa_cl_vpw, _1694);\n    if (!(_1700 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1722 = float2(dot(_718_fa_cl_vpx, _1694), dot(_718_fa_cl_vpy, _1694)) / _1700.xx;\n    int _1726 = int(_718_fa_cl_grid.x);\n    int _1730 = int(_718_fa_cl_grid.y);\n    int param = (int(_718_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_718_fa_cl_fwd.xyz, world_pos) + _718_fa_cl_fwd.w, _718_fa_cl_grid.w) / _718_fa_cl_grid.w) * _718_fa_cl_grid.z)), 0, int(_718_fa_cl_info.y) - 1) * _1730) + clamp(int(floor(((_1722.y * 0.5f) + 0.5f) * _718_fa_cl_grid.y)), 0, _1730 - 1)) * _1726)) + clamp(int(floor(((_1722.x * 0.5f) + 0.5f) * _718_fa_cl_grid.x)), 0, _1726 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1806 = fa_cluster_texel(param);\n    return int2(int(_1806.x), int(_1806.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _6142 = dot(_718_fa_ct_fwd.xyz, world_pos) + _718_fa_ct_fwd.w;\n    float _6145 = fwidth(_6142);\n    bool _6148 = _718_fa_ct_b.y > 0.5f;\n    bool _6155;\n    if (!_6148)\n    {\n        _6155 = _718_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _6155 = _6148;\n    }\n    if (_6155)\n    {\n        fa_rt_slope = min(1.5f * _6145, 0.100000001490116119384765625f * _6142);\n    }\n    fa_cl_ndir = int(_718_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _6170 = fa_cluster_lookup(param);\n    fa_cl_slot = _6170.x;\n    fa_cl_local = _6170.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _6429;\n    if (info.x < 0.0f)\n    {\n        _6429 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _6429 = info.x;\n    }\n    int _6440 = int(_6429);\n    int param = _6440 + (level >> 1);\n    float4 _6447 = fa_vt_texel(param);\n    float2 _6452;\n    if ((level & 1) == 0)\n    {\n        _6452 = _6447.xy;\n    }\n    else\n    {\n        _6452 = _6447.zw;\n    }\n    float2 _6470 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _6473 = frac(uv);\n    float2 _6487 = min(floor((_6473 * _6470) * 0.0078125f.xx), ceil(_6470 * 0.0078125f.xx) - 1.0f.xx);\n    int _6503 = (int(_6452.x) + (int(_6487.y) * int(_6452.y))) + int(_6487.x);\n    int param_1 = (_6440 + 8) + (_6503 >> 2);\n    float4 _6511 = fa_vt_texel(param_1);\n    int _6514 = _6503 & 3;\n    float _6518;\n    if (_6514 == 0)\n    {\n        _6518 = _6511.x;\n    }\n    else\n    {\n        float _6526;\n        if (_6514 == 1)\n        {\n            _6526 = _6511.y;\n        }\n        else\n        {\n            float _6534;\n            if (_6514 == 2)\n            {\n                _6534 = _6511.z;\n            }\n            else\n            {\n                _6534 = _6511.w;\n            }\n            _6526 = _6534;\n        }\n        _6518 = _6526;\n    }\n    float _6548 = max(_6518 - 1.0f, 0.0f);\n    float _6553 = floor(_6548 * 0.000244140625f);\n    float _6558 = _6548 - (_6553 * 4096.0f);\n    float _6562 = floor(_6558 * 0.015625f);\n    float2 _6578 = max(floor(info.yz * exp2(-_6553)), 1.0f.xx);\n    return float4((((float2(_6558 - (_6562 * 64.0f), _6562) * 136.0f) + 4.0f.xx) + clamp((_6473 * _6578) - (min(floor(_6487 * exp2(float(level) - _6553)), ceil(_6578 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _6578 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _6631 = dx * info.yz;\n    float2 _6636 = dy * info.yz;\n    float _6640 = dot(_6631, _6631);\n    float _6644 = dot(_6636, _6636);\n    float _6665 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _6674 = clamp((0.5f * log2(max(max(min(_6640, _6644), max(_6640, _6644) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _6665);\n    float _6677 = floor(_6674);\n    weight = _6674 - _6677;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_6677);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_6677 + 1.0f, _6665));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _6704 = dx * tap.zw;\n    float2 _6709 = dy * tap.zw;\n    float _6717 = max(length(_6704), length(_6709)) * side;\n    float _6721;\n    if (_6717 > 4.0f)\n    {\n        _6721 = 4.0f / _6717;\n    }\n    else\n    {\n        _6721 = 1.0f;\n    }\n    return float4(_6704 * _6721, _6709 * _6721);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _6763 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _6769 = min(_6763, 128.0f.xx - _6763);\n    float3 _6783 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _6791 = (min(_6769.x, _6769.y) < 2.0f).xxx;\n    return float4(float3(_6791.x ? 0.0f.xxx.x : _6783.x, _6791.y ? 0.0f.xxx.y : _6783.y, _6791.z ? 0.0f.xxx.z : _6783.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _6836 = fa_linear_to_srgb(param);\n        c = _6836;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _6844 = fa_srgb_to_linear(param_1);\n            c = _6844;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _525;\n    if (i.front_facing)\n    {\n        _525 = i.world_normal;\n    }\n    else\n    {\n        _525 = -i.world_normal;\n    }\n    float3 _549 = normalize(i.world_tangent.xyz - (_525 * dot(_525, i.world_tangent.xyz)));\n    float3 _576 = normalize(((_549 * m.x) + ((cross(_525, _549) * i.world_tangent.w) * m.y)) + (_525 * m.z));\n    float3 _579;\n    if (i.front_facing)\n    {\n        _579 = _576;\n    }\n    else\n    {\n        _579 = -_576;\n    }\n    return _579;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _6981 = ddx(i.uv);\n    float2 _6985 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_718_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _718_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _6981;\n        float2 param_3 = _6985;\n        float param_4 = _718_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _6981;\n        float2 param_9 = _6985;\n        float4 param_10 = param_5;\n        float param_11 = _718_fa_vt[0].w;\n        float4 _7025 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _6981;\n        float2 param_13 = _6985;\n        float4 param_14 = param_6;\n        float param_15 = _718_fa_vt[0].w;\n        float4 _7036 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _7025.xy, _7025.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _7036.xy, _7036.zw), param_7.xxxx);\n        if (_718_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _718_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _718_fa_env_horizon.w);\n    }\n    float param_19 = _718_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _7095 = fa_tex_fix(param_21, param_22);\n    float4 _12391 = base_t;\n    _12391.x = _7095.x;\n    _12391.y = _7095.y;\n    _12391.z = _7095.z;\n    base_t = _12391;\n    float4 _7109 = (_12391 * _718_fa_base_color) * i.vertex_color;\n    float3 _12116 = i.world_normal;\n    float2 _12139 = 0.0f.xx;\n    if (_718_fa_maps.z > 0.5f)\n    {\n        float2 _7129 = ddx(i.uv);\n        float2 _7133 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_718_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _718_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _7129;\n            float2 param_26 = _7133;\n            float param_27 = _718_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _7129;\n            float2 param_32 = _7133;\n            float4 param_33 = param_28;\n            float param_34 = _718_fa_vt[1].w;\n            float4 _7172 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _7129;\n            float2 param_36 = _7133;\n            float4 param_37 = param_29;\n            float param_38 = _718_fa_vt[1].w;\n            float4 _7183 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _7172.xy, _7172.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _7183.xy, _7183.zw), param_30.xxxx);\n            if (_718_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _718_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _718_fa_env_horizon.w);\n        }\n        float param_42 = _718_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _7242 = fa_tex_fix(param_44, param_45);\n        float3 m = (_7242 * 2.0f) - 1.0f.xxx;\n        bool _7249 = _718_fa_layers_f.w > 0.5f;\n        bool _7256;\n        if (_7249)\n        {\n            _7256 = _718_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7256 = _7249;\n        }\n        if (_7256)\n        {\n            _12139 = m.xy;\n        }\n        else\n        {\n            float3 _7265 = m;\n            float2 _7267 = _7265.xy * _718_fa_maps.x;\n            float3 _12400 = _7265;\n            _12400.x = _7267.x;\n            _12400.y = _7267.y;\n            m = _12400;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12400;\n            _12116 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _7281 = ddx(i.uv);\n    float2 _7285 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_718_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _718_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _7281;\n        float2 param_51 = _7285;\n        float param_52 = _718_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _7281;\n        float2 param_57 = _7285;\n        float4 param_58 = param_53;\n        float param_59 = _718_fa_vt[2].w;\n        float4 _7324 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _7281;\n        float2 param_61 = _7285;\n        float4 param_62 = param_54;\n        float param_63 = _718_fa_vt[2].w;\n        float4 _7335 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _7324.xy, _7324.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _7335.xy, _7335.zw), param_55.xxxx);\n        if (_718_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _718_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _718_fa_env_horizon.w);\n    }\n    float param_67 = _718_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _7393 = fa_tex_fix(param_69, param_70);\n    float4 _12404 = mrt;\n    _12404.x = _7393.x;\n    _12404.y = _7393.y;\n    _12404.z = _7393.z;\n    mrt = _12404;\n    float2 _7417 = ddx(i.uv);\n    float2 _7421 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_718_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _718_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _7417;\n        float2 param_74 = _7421;\n        float param_75 = _718_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _7417;\n        float2 param_80 = _7421;\n        float4 param_81 = param_76;\n        float param_82 = _718_fa_vt[3].w;\n        float4 _7460 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _7417;\n        float2 param_84 = _7421;\n        float4 param_85 = param_77;\n        float param_86 = _718_fa_vt[3].w;\n        float4 _7471 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _7460.xy, _7460.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _7471.xy, _7471.zw), param_78.xxxx);\n        if (_718_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _718_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _718_fa_env_horizon.w);\n    }\n    float param_90 = _718_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _7530 = fa_tex_fix(param_92, param_93);\n    float2 _7542 = ddx(i.uv);\n    float2 _7546 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_718_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _718_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _7542;\n        float2 param_97 = _7546;\n        float param_98 = _718_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _7542;\n        float2 param_103 = _7546;\n        float4 param_104 = param_99;\n        float param_105 = _718_fa_vt[4].w;\n        float4 _7585 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _7542;\n        float2 param_107 = _7546;\n        float4 param_108 = param_100;\n        float param_109 = _718_fa_vt[4].w;\n        float4 _7596 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _7585.xy, _7585.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _7596.xy, _7596.zw), param_101.xxxx);\n        if (_718_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _718_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _718_fa_env_horizon.w);\n    }\n    if (_718_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _718_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _7666 = fa_tex_fix(param_115, param_116);\n    float _12121 = _718_fa_layers_a.x;\n    float _12122 = _718_fa_layers_a.y;\n    float _12125 = _718_fa_layers_a.z;\n    float _12124 = _718_fa_layers_b.w;\n    float _12127 = _718_fa_layers_c.x;\n    if (_718_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_718_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12121 *= _7530.y;\n            _12122 *= _7530.z;\n            _12124 *= occ_t.w;\n        }\n        if (_718_fa_layers_c.z > 1.5f)\n        {\n            _12125 *= mrt.x;\n            _12127 *= mrt.w;\n        }\n    }\n    Surface _12166 = { _7109.xyz, _7109.w, _12116, clamp(_718_fa_pbr.x * _7393.z, 0.0f, 1.0f), clamp(_718_fa_pbr.y * _7393.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_718_fa_maps.y * (_7530.x - 1.0f)), _718_fa_emissive.xyz + (_718_fa_model_emissive.xyz * _7666), _12121, _12122, _718_fa_layers_b.xyz, _12124, _12125, _718_fa_layers_a.w, _12127, _718_fa_layers_c.y, _718_fa_layers_d.xyz, _718_fa_tr_a.x, _718_fa_tr_a.y, _718_fa_tr_b.xyz, _718_fa_tr_a.z, _718_fa_layers_e.x, _718_fa_layers_e.y, _718_fa_layers_e.z, _718_fa_layers_f.xyz, _718_fa_layers_e.w, _12139 };\n    return _12166;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _10538 = fa_light_texel(param);\n    float2 _10543;\n    if ((level & 1) == 0)\n    {\n        _10543 = _10538.xy;\n    }\n    else\n    {\n        _10543 = _10538.zw;\n    }\n    float2 _10561 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10575 = min(floor((uv * _10561) * 0.0078125f.xx), ceil(_10561 * 0.0078125f.xx) - 1.0f.xx);\n    int _10591 = (int(_10543.x) + (int(_10575.y) * int(_10543.y))) + int(_10575.x);\n    int param_1 = (base_levels + 8) + (_10591 >> 2);\n    float4 _10599 = fa_light_texel(param_1);\n    int _10602 = _10591 & 3;\n    float _10606;\n    if (_10602 == 0)\n    {\n        _10606 = _10599.x;\n    }\n    else\n    {\n        float _10614;\n        if (_10602 == 1)\n        {\n            _10614 = _10599.y;\n        }\n        else\n        {\n            float _10622;\n            if (_10602 == 2)\n            {\n                _10622 = _10599.z;\n            }\n            else\n            {\n                _10622 = _10599.w;\n            }\n            _10614 = _10622;\n        }\n        _10606 = _10614;\n    }\n    float _10636 = max(_10606 - 1.0f, 0.0f);\n    float _10640 = floor(_10636 * 0.000244140625f);\n    float _10645 = _10636 - (_10640 * 4096.0f);\n    float _10649 = floor(_10645 * 0.015625f);\n    float2 _10665 = max(floor(g0.yz * exp2(-_10640)), 1.0f.xx);\n    return float4(((float2(_10645 - (_10649 * 64.0f), _10649) * 136.0f) + 4.0f.xx) + clamp((uv * _10665) - (min(floor(_10575 * exp2(float(level) - _10640)), ceil(_10665 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _10665);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _10712 = int(_718_fa_retro_b.w + 0.5f);\n    int param = _10712 - 1;\n    float4 _10717 = fa_light_texel(param);\n    int param_1 = _10712;\n    float4 _10722 = fa_light_texel(param_1);\n    int param_2 = _10712 + 1;\n    float4 _10727 = fa_light_texel(param_2);\n    int param_3 = _10712 + 2;\n    float4 _10732 = fa_light_texel(param_3);\n    int param_4 = _10712 + 3;\n    float4 _10737 = fa_light_texel(param_4);\n    int param_5 = _10712 + 4;\n    float4 _10742 = fa_light_texel(param_5);\n    float4 _10748 = float4(world, 1.0f);\n    float _10755 = dot(_10722, _10748);\n    float3 _10762 = ddx(world);\n    float3 _10765 = ddy(world);\n    float2 _10770 = _10737.xy;\n    float2 _10773 = (float3(dot(_10717, _10748), _10755, dot(_10727, _10748)).xz * _10770) + 0.5f.xx;\n    bool _10777 = any(bool2(_10773.x < 0.0f.xx.x, _10773.y < 0.0f.xx.y));\n    bool _10784;\n    if (!_10777)\n    {\n        _10784 = any(bool2(_10773.x > 1.0f.xx.x, _10773.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _10784 = _10777;\n    }\n    if (_10784)\n    {\n        return;\n    }\n    float3 _10790 = _10717.xyz;\n    float3 _10794 = _10727.xyz;\n    float2 _10802 = _10732.yz;\n    float2 _10803 = (float2(dot(_10790, _10762), dot(_10794, _10762)) * _10770) * _10802;\n    float2 _10819 = (float2(dot(_10790, _10765), dot(_10794, _10765)) * _10770) * _10802;\n    float _10823 = dot(_10803, _10803);\n    float _10827 = dot(_10819, _10819);\n    float4 param_6 = _10732;\n    int param_7 = int(_10732.x + 0.5f);\n    float2 param_8 = _10773;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_10823, _10827), max(_10823, _10827) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _10737.z - 1.0f));\n    float4 _10860 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _10865 = _10860.xy - 0.5f.xx;\n    float2 _10868 = floor(_10865);\n    int2 _10869 = int2(_10868);\n    float2 _10880 = _10865 - _10868;\n    float4 _10887 = fa_emissive_tex.Load(int3(_10869, 0));\n    float4 _10895 = fa_emissive_tex.Load(int3(_10869 + int2(1, 0), 0));\n    float4 _10903 = fa_emissive_tex.Load(int3(_10869 + int2(0, 1), 0));\n    float4 _10911 = fa_emissive_tex.Load(int3(_10869 + int2(1, 1), 0));\n    int2 _10918 = _10869 + int2(int(_10732.w + 0.5f), 0);\n    float4 _10920 = fa_emissive_tex.Load(int3(_10918, 0));\n    float4 _10930 = fa_emissive_tex.Load(int3(_10918 + int2(1, 0), 0));\n    float4 _10940 = fa_emissive_tex.Load(int3(_10918 + int2(0, 1), 0));\n    float4 _10950 = fa_emissive_tex.Load(int3(_10918 + int2(1, 1), 0));\n    float _10961 = ((_10887.w * 65280.0f) + (_10920.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10970 = ((_10895.w * 65280.0f) + (_10930.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10979 = ((_10903.w * 65280.0f) + (_10940.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10988 = ((_10911.w * 65280.0f) + (_10950.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _10995 = _10880.x;\n    float _11003 = _10880.y;\n    float _11006 = _10742.y;\n    float _11021 = 1.0f - smoothstep(0.0f, _718_fa_leaf_b.w, (_10755 - (_10742.x + (lerp(lerp(_10961, _10970, _10995), lerp(_10979, _10988, _10995), _11003) * _11006))) * _10742.z);\n    if (_11021 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11032 = _10995.xxxx;\n    float4 _11042 = _11003.xxxx;\n    float4 _11043 = lerp(lerp(_10887, _10895, _11032), lerp(_10903, _10911, _11032), _11042);\n    float4 _11060 = lerp(lerp(_10920, _10930, _11032), lerp(_10940, _10950, _11032), _11042);\n    float2 _11070 = 1.0f.xx / max(_10770 * _10860.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11108 = (_11060.xy * 2.0f) - 1.0f.xx;\n    float3 _11128 = (normalize(float3(-((lerp(_10970 - _10961, _10988 - _10979, _11003) * _11006) / _11070.x), 1.0f, -((lerp(_10979 - _10961, _10988 - _10970, _10995) * _11006) / _11070.y))) * sqrt(max(1.0f - dot(_11108, _11108), 0.0f))) + float3(_11108.x, 0.0f, _11108.y);\n    float3 _11153;\n    if (_10737.w > 0.5f)\n    {\n        float3 param_10 = _11043.xyz;\n        float param_11 = 1.0f;\n        float3 _11160 = fa_tex_fix(param_10, param_11);\n        _11153 = _11160;\n    }\n    else\n    {\n        _11153 = _11043.xyz;\n    }\n    float3 _11166 = _11021.xxx;\n    s.albedo = lerp(s.albedo, _11153, _11166);\n    s.normal = normalize(lerp(s.normal, normalize(((_10790 * _11128.x) + (_10722.xyz * _11128.y)) + (_10794 * _11128.z)), _11166));\n    s.roughness = lerp(s.roughness, _11060.z, _11021);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1886 = rect.zw - rect.xy;\n    float2 _1890 = _1886 * atlas;\n    float2 _1894 = ddx * _1890;\n    float2 _1898 = ddy * _1890;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1886), clamp(0.5f * log2(max(max(dot(_1894, _1894), dot(_1898, _1898)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1931 = _718_fa_counts.y < 0.5f;\n    bool _1938;\n    if (!_1931)\n    {\n        _1938 = _718_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1938 = _1931;\n    }\n    if (_1938)\n    {\n        return;\n    }\n    float3 _1944 = ddx(world_pos);\n    float3 _1947 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1951 = fa_cluster_texel(param);\n    int _1955 = int(_1951.w);\n    if (_1955 < 1)\n    {\n        return;\n    }\n    int _1965 = int(_718_fa_counts.y + 0.5f);\n    int param_1 = _1965;\n    float4 _1969 = fa_light_texel(param_1);\n    float2 _1972 = _1969.yz;\n    int _1976 = int(_1969.w);\n    int param_2 = _1965 + 1;\n    float4 _1981 = fa_light_texel(param_2);\n    float _1982 = _1981.x;\n    int _1988 = int(_718_fa_counts.w + 0.5f) - 1;\n    int _1992 = int(_1951.z);\n    float3 _2257;\n    for (int k = 0; k < _1955; k++)\n    {\n        int _2005 = _1992 + k;\n        int param_3 = _1976 + (_2005 >> 2);\n        int _2022 = (_1965 + 2) + (int(fa_light_texel(param_3)[_2005 & 3]) * 7);\n        int param_4 = _2022 + 6;\n        float4 _2027 = fa_light_texel(param_4);\n        if (((int(_2027.w + 0.5f) >> _1988) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2022;\n        float4 _2042 = fa_light_texel(param_5);\n        int param_6 = _2022 + 1;\n        float4 _2047 = fa_light_texel(param_6);\n        int param_7 = _2022 + 2;\n        float4 _2052 = fa_light_texel(param_7);\n        float3 _2055 = _2042.xyz;\n        float _2060 = dot(_2055, world_pos) + _2042.w;\n        float3 _2062 = _2047.xyz;\n        float _2067 = dot(_2062, world_pos) + _2047.w;\n        float3 _2069 = _2052.xyz;\n        float _2074 = dot(_2069, world_pos) + _2052.w;\n        bool _2079 = abs(_2060) > 0.5f;\n        bool _2087;\n        if (!_2079)\n        {\n            _2087 = abs(_2067) > 0.5f;\n        }\n        else\n        {\n            _2087 = _2079;\n        }\n        bool _2095;\n        if (!_2087)\n        {\n            _2095 = abs(_2074) > 0.5f;\n        }\n        else\n        {\n            _2095 = _2087;\n        }\n        if (_2095)\n        {\n            continue;\n        }\n        float _2110 = clamp(dot(geo_normal, normalize(_2069)) * _2027.z, 0.0f, 1.0f);\n        if (_2110 <= 0.0f)\n        {\n            continue;\n        }\n        float _2130 = (clamp((0.5f - abs(_2074)) * 10.0f, 0.0f, 1.0f) * _2110) * _2027.x;\n        float2 _2138 = float2(_2060 + 0.5f, 0.5f - _2067);\n        float2 _2148 = float2(dot(_2055, _1944), dot(_2062, _1944));\n        float2 _2158 = float2(dot(_2055, _1947), dot(_2062, _1947));\n        int param_8 = _2022 + 5;\n        float4 _2163 = fa_light_texel(param_8);\n        int param_9 = _2022 + 3;\n        float4 _2168 = fa_light_texel(param_9);\n        int param_10 = _2022 + 4;\n        float4 _2173 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2163.xyz;\n        bool _2183 = _2168.z > _2168.x;\n        if (_2183)\n        {\n            float4 param_11 = _2168;\n            float2 param_12 = _2138;\n            float2 param_13 = _1972;\n            float2 param_14 = _2148;\n            float2 param_15 = _2158;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1982 > 0.5f) && (_1982 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2209 = fa_dc_to_linear(param_16);\n                float4 _12217 = tx;\n                _12217.x = _2209.x;\n                _12217.y = _2209.y;\n                _12217.z = _2209.z;\n                tx = _12217;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2130 * tex_a) * _2163.w, 0.0f, 1.0f).xxx);\n        if (_2173.z > _2173.x)\n        {\n            float4 param_17 = _2173;\n            float2 param_18 = _2138;\n            float2 param_19 = _1972;\n            float2 param_20 = _2148;\n            float2 param_21 = _2158;\n            float4 _2253 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1982 > 1.5f)\n            {\n                float3 param_22 = _2253.xyz;\n                float3 _2263 = fa_dc_to_srgb(param_22);\n                _2257 = _2263;\n            }\n            else\n            {\n                _2257 = _2253.xyz;\n            }\n            float3 _2272 = (_2257 * 2.0f) - 1.0f.xxx;\n            float2 _2277 = _2272.xy * _2027.y;\n            float3 _2299 = (normalize(_2055) * _2277.x) + (normalize(_2062) * _2277.y);\n            float3 _2302 = normalize(normal);\n            normal = normalize(lerp(_2302, normalize((_2302 * max(_2272.z, 0.0500000007450580596923828125f)) + (_2299 - (_2302 * dot(_2302, _2299)))), clamp(_2130 * (_2183 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8001 = ix < org.x;\n    bool _8010;\n    if (!_8001)\n    {\n        _8010 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8010 = _8001;\n    }\n    bool _8018;\n    if (!_8010)\n    {\n        _8018 = iz < org.y;\n    }\n    else\n    {\n        _8018 = _8010;\n    }\n    bool _8027;\n    if (!_8018)\n    {\n        _8027 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8027 = _8018;\n    }\n    if (_8027)\n    {\n        return 0.0f;\n    }\n    int _8037 = ((ix & 31) * 32) + (iz & 31);\n    int _8042 = base + (_8037 >> 2);\n    float4 _8053 = fa_light_tex.Load(int3(int2(_8042 & 1023, _8042 >> 10), 0));\n    int _8056 = _8037 & 3;\n    float _8060;\n    if (_8056 == 0)\n    {\n        _8060 = _8053.x;\n    }\n    else\n    {\n        float _8068;\n        if (_8056 == 1)\n        {\n            _8068 = _8053.y;\n        }\n        else\n        {\n            float _8076;\n            if (_8056 == 2)\n            {\n                _8076 = _8053.z;\n            }\n            else\n            {\n                _8076 = _8053.w;\n            }\n            _8068 = _8076;\n        }\n        _8060 = _8068;\n    }\n    return float(y < (_8060 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_718_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8106 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8111 = _8106.xz - 0.5f.xx;\n    float2 _8114 = floor(_8111);\n    float2 _8118 = _8111 - _8114;\n    int _8122 = int(_8114.x);\n    int _8126 = int(_8114.y);\n    int _8130 = int(_718_fa_weather3.x);\n    int2 _8138 = int2(int(_718_fa_weather3.y), int(_718_fa_weather3.z));\n    int param = _8122;\n    int param_1 = _8126;\n    float _8146 = _8106.y;\n    float param_2 = _8146;\n    int param_3 = _8130;\n    int2 param_4 = _8138;\n    int _8154 = _8122 + 1;\n    int param_5 = _8154;\n    int param_6 = _8126;\n    float param_7 = _8146;\n    int param_8 = _8130;\n    int2 param_9 = _8138;\n    int _8168 = _8126 + 1;\n    int param_10 = _8122;\n    int param_11 = _8168;\n    float param_12 = _8146;\n    int param_13 = _8130;\n    int2 param_14 = _8138;\n    int param_15 = _8154;\n    int param_16 = _8168;\n    float param_17 = _8146;\n    int param_18 = _8130;\n    int2 param_19 = _8138;\n    float _8198 = _8118.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8198), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8198), _8118.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _718_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7788 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7798 = _7788 + dot(_7788, _7788.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7798.x + _7798.y) * _7798.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _7812 = floor(p);\n    float2 _7815 = frac(p);\n    float2 _7823 = (_7815 * _7815) * (3.0f.xx - (_7815 * 2.0f));\n    float2 _7828 = mod(_7812, period.xx);\n    float2 _7835 = mod(_7812 + 1.0f.xx, period.xx);\n    float2 param = _7828;\n    float2 param_1 = float2(_7835.x, _7828.y);\n    float _7847 = _7823.x;\n    float2 param_2 = float2(_7828.x, _7835.y);\n    float2 param_3 = _7835;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _7847), lerp(fa_hash21(param_2), fa_hash21(param_3), _7847), _7823.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _7890 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_7890 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _7898 = xz * 3.0f;\n    float2 _7904 = mod(floor(_7898), 3840.0f.xx);\n    float2 param = _7904 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _7922 = frac(_7898) - 0.5f.xx;\n    float2 param_1 = _7904 + 3.0f.xx;\n    float2 param_2 = _7904 + 29.0f.xx;\n    float2 _7940 = _7922 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _7904 + 17.0f.xx;\n    float _7952 = frac((_718_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _7955 = length(_7940);\n    float _7960 = _7955 - (_7952 * 0.3499999940395355224609375f);\n    return (_7940 / max(_7955, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_7960 * 70.0f) * (((1.0f - _7952) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_7960)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_7922.x), abs(_7922.y))))) * _7890);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8214 = clamp(_718_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8214;\n    float _8218 = clamp(_718_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8218;\n    float _8222 = clamp(_718_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8222;\n    if (((_8214 <= 0.0f) && (_8218 <= 0.0f)) && (_8222 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8240 = 1.0f - fa_shelter(param);\n    float _8242 = wet;\n    float _8243 = _8242 * _8240;\n    wet = _8243;\n    float _8245 = snow;\n    float _8246 = _8245 * _8240;\n    snow = _8246;\n    float _8248 = pud;\n    float _8249 = _8248 * _8240;\n    pud = _8249;\n    if (((_8243 <= 0.0f) && (_8246 <= 0.0f)) && (_8249 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8264 = s.normal;\n    float _8268 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8264).y);\n    float _8271 = s.metallic;\n    float _8273 = 1.0f - clamp(_8271, 0.0f, 1.0f);\n    float _8277 = 1.0f - _8268;\n    float _8278 = wet * _8277;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8278) * _8273));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8278);\n    float _8301 = (0.300000011920928955078125f * _8278) * _8273;\n    if (_8301 > s.clearcoat)\n    {\n        s.clearcoat = _8301;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8314;\n    if (pud > 0.0f)\n    {\n        _8314 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8314 = 0.0f;\n    }\n    if (_8314 > 0.0f)\n    {\n        float2 _8332 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8332 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8332 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8366 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8314) * _8277;\n        if (_8366 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8366.xxx);\n            float _8381 = clamp(_718_fa_weather2.x, 0.0f, 1.0f);\n            if (_8381 > 0.0f)\n            {\n                float2 param_5 = _8332;\n                float param_6 = _8381;\n                float param_7 = fa_footprint;\n                float2 _8393 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8393.x, 0.0f, _8393.y) * _8366);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8366));\n            s.metallic *= (1.0f - _8366);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8366);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8366);\n            s.clearcoat = max(s.clearcoat, _8366);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_718_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8268 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8277;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8268);\n    s.clearcoat *= _8277;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9101 = float(3 << rootLevel);\n    float span = _9101;\n    float3 _9107 = floor(rel / _9101.xxx);\n    bool _9110 = any(bool3(_9107.x < 0.0f.xxx.x, _9107.y < 0.0f.xxx.y, _9107.z < 0.0f.xxx.z));\n    bool _9118;\n    if (!_9110)\n    {\n        _9118 = any(bool3(_9107.x >= dims.x, _9107.y >= dims.y, _9107.z >= dims.z));\n    }\n    else\n    {\n        _9118 = _9110;\n    }\n    if (_9118)\n    {\n        return 0;\n    }\n    int _9138 = int((_9107.x + (dims.x * (_9107.y + (dims.y * _9107.z)))) + 0.5f);\n    int param = base + (_9138 / 4);\n    int code = int(fa_light_texel(param)[_9138 & 3]);\n    float3 org = _9107 * span;\n    int _9156 = rootLevel + 2;\n    for (int k = 0; (k < _9156) && (code > 0); k++)\n    {\n        float _9169 = span;\n        float _9170 = _9169 * 0.5f;\n        span = _9170;\n        float3 _9172 = org;\n        float3 _9177 = step(_9172 + _9170.xxx, rel);\n        org = _9172 + (_9177 * _9170);\n        int _9195 = int(((_9177.x + (2.0f * _9177.y)) + (4.0f * _9177.z)) + 0.5f);\n        int param_1 = (base + code) + (_9195 / 4);\n        code = int(fa_light_texel(param_1)[_9195 & 3]);\n    }\n    int _9212;\n    if (code < 0)\n    {\n        _9212 = -code;\n    }\n    else\n    {\n        _9212 = 0;\n    }\n    return _9212;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5601_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5601_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5562 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5565 = _5562.x;\n    float _5567 = _5562.z;\n    float2 e = float2(_5565, _5567);\n    if (_5562.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5567)) * ((_5565 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5565)) * ((_5567 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9227 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9235 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9243 = fa_light_texel(param_2);\n    float _9247 = max(_9227.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9255 = (fa_world_pos - _9227.xyz) / _9247.xxx;\n    int _9262 = region + int(_9243.x + 0.5f);\n    int param_3 = _9262;\n    float3 param_4 = _9255;\n    float3 param_5 = _9235.xyz;\n    int param_6 = int(_9235.w + 0.5f);\n    int _9276 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9276 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9290 = _9255 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9294 = _9262 + _9276;\n    int param_7 = _9294;\n    float4 _9296 = fa_light_texel(param_7);\n    bool _9300 = _9296.x < 0.0f;\n    int _9303;\n    if (_9300)\n    {\n        _9303 = min(int(_9296.y + 0.5f), 8);\n    }\n    else\n    {\n        _9303 = 1;\n    }\n    float _9317 = 0.3257350027561187744140625f * n.y;\n    float _9321 = 0.3257350027561187744140625f * n.z;\n    float _9325 = 0.3257350027561187744140625f * n.x;\n    float _9332 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9339 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9348 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9355 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9368 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _9378 = 8 + int(_9243.w);\n    int _9390;\n    float _9546;\n    float _9559;\n    float _9573;\n    for (int i = 0; i < _9303; i++)\n    {\n        if (_9300)\n        {\n            int param_8 = (_9294 + 1) + (i / 4);\n            _9390 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _9390 = _9276;\n        }\n        float4 brick = _9296;\n        if (_9300)\n        {\n            int param_9 = _9262 + _9390;\n            brick = fa_light_texel(param_9);\n        }\n        int _9423 = int(brick.x + 0.5f);\n        int _9426 = _9423 & 15;\n        float _9430 = float(1 << _9426);\n        bool _9433 = !_9300;\n        bool _9439;\n        if (_9433)\n        {\n            _9439 = (_9423 & 16) != 0;\n        }\n        else\n        {\n            _9439 = _9433;\n        }\n        bool _9443 = (_9423 & 32) != 0;\n        float3 spot = _9255;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9300)\n        {\n            float3 _9452 = spot;\n            float3 _9461 = clamp(_9452, brick.yzw, brick.yzw + (3.0f * _9430).xxx);\n            float _9468 = 1.0f - (length(_9452 - _9461) / _9430);\n            within = _9468;\n            spot = _9461;\n            if (!(_9468 > 0.0f))\n            {\n                continue;\n            }\n            float _9478 = 1.0f - within;\n            pull = within / max(_9478 * _9478, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9247 * _9430;\n            info.x = float(_9426);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9505 = (spot - brick.yzw) / _9430.xxx;\n        float3 _9508 = floor(_9505);\n        float3 _9509 = clamp(_9508, 0.0f.xxx, 2.0f.xxx);\n        float3 _9514 = clamp(_9505 - _9509, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _9378; k++)\n        {\n            float _9532 = float(k & 1);\n            float _9536 = float((k >> 1) & 1);\n            float _9540 = float((k >> 2) & 1);\n            if (_9532 > 0.5f)\n            {\n                _9546 = _9514.x;\n            }\n            else\n            {\n                _9546 = 1.0f - _9514.x;\n            }\n            if (_9536 > 0.5f)\n            {\n                _9559 = _9514.y;\n            }\n            else\n            {\n                _9559 = 1.0f - _9514.y;\n            }\n            if (_9540 > 0.5f)\n            {\n                _9573 = _9514.z;\n            }\n            else\n            {\n                _9573 = 1.0f - _9514.z;\n            }\n            float w = (_9546 * _9559) * _9573;\n            float3 _9587 = _9509 + float3(_9532, _9536, _9540);\n            int _9600 = int(((_9587.x + (4.0f * _9587.y)) + (16.0f * _9587.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9262 + _9390) + 1) + (_9600 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _9620 = int(blocks[_9600 & 3]);\n            if (_9620 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9620 < 0))\n            {\n                continue;\n            }\n            float2 _9647 = float2(float(_9620 % 102) * 10.0f, 1024.0f + (float(_9620 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_9443)\n            {\n                float2 param_11 = _9647 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _9670 = ((_9290 - (brick.yzw + (_9587 * _9430))) * _9247) - moved;\n            float _9673 = length(_9670);\n            if (_9673 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9682 = _9670 / _9673.xxx;\n                float _9689 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9682, n)) * 0.5f);\n                w *= (_9689 * _9689);\n                if (!_9439)\n                {\n                    float3 param_12 = _9682;\n                    float2 param_13 = (_9647 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _9710 = fa_gi_fetch(param_13);\n                    float _9717 = min(_9673 / _9243.y, 1.0f);\n                    float _9720 = _9710.x;\n                    if (_9717 > _9720)\n                    {\n                        float _9733 = max(_9710.y - (_9720 * _9720), 0.0f);\n                        float _9738 = _9717 - _9720;\n                        float _9747 = _9733 / max(_9733 + (_9738 * _9738), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_9747 * _9747) * _9747);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9647 + float2(0.5f, 10.5f);\n            float4 _9767 = fa_gi_fetch(param_14);\n            float2 param_15 = _9647 + float2(1.5f, 10.5f);\n            float4 _9772 = fa_gi_fetch(param_15);\n            float2 param_16 = _9647 + float2(2.5f, 10.5f);\n            float4 _9777 = fa_gi_fetch(param_16);\n            float2 param_17 = _9647 + float2(3.5f, 10.5f);\n            float4 _9782 = fa_gi_fetch(param_17);\n            float2 param_18 = _9647 + float2(4.5f, 10.5f);\n            float4 _9787 = fa_gi_fetch(param_18);\n            float2 param_19 = _9647 + float2(5.5f, 10.5f);\n            float4 _9792 = fa_gi_fetch(param_19);\n            float2 param_20 = _9647 + float2(6.5f, 10.5f);\n            here += ((((((((((_9767.xyz * 0.2820948064327239990234375f) + (float3(_9767.w, _9772.xy) * _9317)) + (float3(_9772.zw, _9777.x) * _9321)) + (_9777.yzw * _9325)) + (_9782.xyz * _9332)) + (float3(_9782.w, _9787.xy) * _9339)) + (float3(_9787.zw, _9792.x) * _9348)) + (_9792.yzw * _9355)) + (fa_gi_fetch(param_20).xyz * _9368)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9883 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9883 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9883 / total));\n        weights += _9883;\n        if (_9433 || (_9883 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9508, 1.0f.xxx), 2.0f);\n        }\n        if (_9300 && (_9883 > strongest))\n        {\n            strongest = _9883;\n            spacing = _9247 * _9430;\n            info.x = float(_9426);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9243.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _9957 = !moving;\n    bool _9964;\n    if (_9957)\n    {\n        _9964 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _9964 = _9957;\n    }\n    if (_9964)\n    {\n        return;\n    }\n    float4 _9969 = slot;\n    float _9971 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _9969;\n    spacing = _9971;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _9980 = left * layer.w;\n    bool _9983 = !(left > 0.001000000047497451305389404296875f);\n    bool _9990;\n    if (!_9983)\n    {\n        _9990 = !(_9980 > 0.0f);\n    }\n    else\n    {\n        _9990 = _9983;\n    }\n    if (_9990)\n    {\n        return;\n    }\n    acc += (layer.xyz * _9980);\n    left -= _9980;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10008 = int(_718_fa_pv.x + 0.5f);\n    int _10013 = int(_718_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10013) && (i < 8); i++)\n    {\n        int param = _10008;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10056 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10056;\n        if (!(_10056.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10013 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_718_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5542 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5542;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_718_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5658 = (1.0f - _718_fa_rpa_tile.w) - _718_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5663 = _718_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5658 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5663)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _718_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5658;\n            }\n        }\n        else\n        {\n            amb = _718_fa_ambient.xyz * _5658;\n        }\n    }\n    bool _5714 = _718_fa_rpa_tile.w > 0.0f;\n    if (_5714)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _718_fa_rpa_tile.xy;\n            float param_4 = _718_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _718_fa_rpa_tile.w);\n        }\n    }\n    bool _5745 = _718_fa_rpb_tile.w > 0.0f;\n    if (_5745)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _718_fa_rpb_tile.xy;\n            float param_7 = _718_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _718_fa_rpb_tile.w);\n        }\n    }\n    if ((_5663 || _5714) || _5745)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _8482 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _8487 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _8492 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _8497 = fa_light_texel(param_3);\n    bool _8500 = _8497.z < 0.5f;\n    bool _8508;\n    if (!_8500)\n    {\n        _8508 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _8508 = _8500;\n    }\n    if (_8508)\n    {\n        return 0.0f.xxx;\n    }\n    float _8515 = max(_8482.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8518 = _8487.xyz;\n    float3 _8522 = _8482.xyz;\n    float3 _8526 = (fa_world_pos - _8522) / _8515.xxx;\n    float3 _8535 = min(_8526 + 0.5f.xxx, (_8518 - 0.5f.xxx) - _8526);\n    float _8544 = min(_8535.x, min(_8535.y, _8535.z));\n    if (!(_8544 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8559 = _8518 - 1.0f.xxx;\n    float3 _8560 = clamp(_8526, 0.0f.xxx, _8559);\n    float3 _8568 = min(floor(_8560), max(_8518 - 2.0f.xxx, 0.0f.xxx));\n    float3 _8572 = _8560 - _8568;\n    float3 _8584 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _8515));\n    int _8589 = int(_8492.y + 0.5f);\n    float _8594 = 0.3257350027561187744140625f * n.y;\n    float _8598 = 0.3257350027561187744140625f * n.z;\n    float _8602 = 0.3257350027561187744140625f * n.x;\n    float _8609 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8616 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8625 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8632 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8645 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _8652 = 8 + int(_8497.w);\n    float _8679;\n    float _8692;\n    float _8706;\n    for (int k = 0; k < _8652; k++)\n    {\n        float _8665 = float(k & 1);\n        float _8669 = float((k >> 1) & 1);\n        float _8673 = float((k >> 2) & 1);\n        if (_8665 > 0.5f)\n        {\n            _8679 = _8572.x;\n        }\n        else\n        {\n            _8679 = 1.0f - _8572.x;\n        }\n        if (_8669 > 0.5f)\n        {\n            _8692 = _8572.y;\n        }\n        else\n        {\n            _8692 = 1.0f - _8572.y;\n        }\n        if (_8673 > 0.5f)\n        {\n            _8706 = _8572.z;\n        }\n        else\n        {\n            _8706 = 1.0f - _8572.z;\n        }\n        float _8716 = (_8679 * _8692) * _8706;\n        if (!(_8716 > 0.0f))\n        {\n            continue;\n        }\n        float3 _8729 = min(_8568 + float3(_8665, _8669, _8673), _8559);\n        int _8749 = int(((_8492.x + _8729.x) + (_8487.x * (_8729.y + (_8487.y * _8729.z)))) + 0.5f);\n        float2 _8763 = float2(float(_8749 % _8589) * 10.0f, 1024.0f + (float(_8749 / _8589) * 11.0f));\n        float2 param_4 = _8763 + float2(9.5f, 10.5f);\n        float4 _8771 = fa_gi_fetch(param_4);\n        bool _8774 = _8771.y < 0.5f;\n        bool _8783;\n        if (!_8774)\n        {\n            _8783 = _8771.x > _8497.y;\n        }\n        else\n        {\n            _8783 = _8774;\n        }\n        if (_8783)\n        {\n            continue;\n        }\n        float3 _8795 = _8584 - (_8522 + (_8729 * _8515));\n        float _8798 = length(_8795);\n        float3 _8804 = _8795 / max(_8798, 9.9999997473787516355514526367188e-05f).xxx;\n        float _8814 = max(9.9999997473787516355514526367188e-05f, (dot(-_8804, n) + 1.0f) * 0.5f);\n        float w = _8716 * (_8814 * _8814);\n        float3 param_5 = _8804;\n        float2 param_6 = (_8763 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _8834 = fa_gi_fetch(param_6);\n        float _8841 = _8798 / max(_8492.z, 9.9999997473787516355514526367188e-05f);\n        float _8844 = _8834.x;\n        if (_8841 > _8844)\n        {\n            float _8857 = max(_8834.y - (_8844 * _8844), 0.0f);\n            float _8862 = _8841 - _8844;\n            float _8871 = _8857 / max(_8857 + (_8862 * _8862), 9.9999999600419720025001879548654e-13f);\n            w *= ((_8871 * _8871) * _8871);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _8763 + float2(0.5f, 10.5f);\n        float2 param_8 = _8763 + float2(1.5f, 10.5f);\n        float2 param_9 = _8763 + float2(2.5f, 10.5f);\n        float2 param_10 = _8763 + float2(3.5f, 10.5f);\n        float2 param_11 = _8763 + float2(4.5f, 10.5f);\n        float2 param_12 = _8763 + float2(5.5f, 10.5f);\n        float2 param_13 = _8763 + float2(6.5f, 10.5f);\n        float2 param_14 = _8763 + float2(7.5f, 10.5f);\n        float2 param_15 = _8763 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _8594)) + (fa_gi_fetch(param_9).xyz * _8598)) + (fa_gi_fetch(param_10).xyz * _8602)) + (fa_gi_fetch(param_11).xyz * _8609)) + (fa_gi_fetch(param_12).xyz * _8616)) + (fa_gi_fetch(param_13).xyz * _8625)) + (fa_gi_fetch(param_14).xyz * _8632)) + (fa_gi_fetch(param_15).xyz * _8645)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_8544 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _8998;\n    if (_718_fa_gi.z > 0.5f)\n    {\n        _8998 = _8497.x;\n    }\n    else\n    {\n        _8998 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_8492.w * _8998);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _9018 = _718_fa_stereo_px.x > 0.0f;\n    bool _9026;\n    if (_9018)\n    {\n        _9026 = gl_FragCoord.x >= _718_fa_stereo_px.x;\n    }\n    else\n    {\n        _9026 = _9018;\n    }\n    float4 _9027;\n    if (_9026)\n    {\n        _9027 = _718_fa_camera_pos_r;\n    }\n    else\n    {\n        _9027 = _718_fa_camera_pos;\n    }\n    float3 _9039 = normalize(_9027.xyz - fa_world_pos);\n    int _9044 = int(_718_fa_gi.x + 0.5f);\n    int _9049 = int(_718_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _9049) && (k < 8); k++)\n    {\n        int param = _9044 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _9039;\n        float3 _9074 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9079 = param_3 * left;\n        acc += (_9074 * _9079);\n        left -= _9079;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _10357 = 1.0f - fa_pv_cover;\n    float left = _10357;\n    if ((_718_fa_gi.y > 0.5f) && (_10357 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _10372 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _10372;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_718_fa_gi_px.x > 0.5f)\n    {\n        float4 _10413 = float4(fa_world_pos, 1.0f);\n        float2 _10432 = float2(dot(_718_fa_ct_vpx, _10413), dot(_718_fa_ct_vpy, _10413)) / max(dot(_718_fa_ct_vpw, _10413), 9.9999997473787516355514526367188e-05f).xx;\n        float _10441;\n        if (_718_fa_ct_a.y > 0.5f)\n        {\n            _10441 = (_10432.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10441 = 0.5f - (_10432.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_10432.x * 0.5f) + 0.5f, _10441) * _718_fa_ct_a.zw), int2(0, 0), int2(_718_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_718_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _718_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_718_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_718_fa_cl_info.x) + int(_718_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_718_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6072;\n    if (fa_lm.z > 0.5f)\n    {\n        _6072 = 0.0f;\n    }\n    else\n    {\n        _6072 = (1.0f - clamp(_718_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _6088 = _718_fa_gi_px.y > 0.5f;\n    if ((_6072 >= 1.0f) && (!_6088))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _6103 = fa_light_texel(param_1);\n    bool _6118;\n    if (_6088)\n    {\n        _6118 = (int(_6103.y + 0.5f) & (int(_718_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _6118 = _6088;\n    }\n    if (_6118)\n    {\n        return 0.0f;\n    }\n    bool _6123 = _6072 < 1.0f;\n    bool _6129;\n    if (_6123)\n    {\n        _6129 = _6103.w > 0.5f;\n    }\n    else\n    {\n        _6129 = _6123;\n    }\n    return _6129 ? _6072 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _766_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _766_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _885 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _898 = (c - (ru * hx)) - p;\n        float3 _904 = ru * (2.0f * hx);\n        float _910 = max(dot(_904, _904), 9.9999999392252902907785028219223e-09f);\n        float _914 = dot(_898, _904);\n        float t = clamp((-_914) / _910, 0.0f, 1.0f);\n        if (_885)\n        {\n            float _929 = dot(r, _904);\n            float _935 = _910 - (_929 * _929);\n            if (abs(_935) > (9.9999997473787516355514526367188e-06f * _910))\n            {\n                t = clamp(((dot(r, _898) * _929) - _914) / _935, 0.0f, 1.0f);\n            }\n        }\n        return (p + _898) + (_904 * t);\n    }\n    float3 q = p;\n    float _967 = dot(r, axis);\n    bool _975;\n    if (_885)\n    {\n        _975 = abs(_967) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _975 = _885;\n    }\n    if (_975)\n    {\n        float _985 = dot(c - p, axis) / _967;\n        if (_985 > 0.0f)\n        {\n            q = p + (r * _985);\n        }\n    }\n    float3 _998 = q - c;\n    float2 xy = float2(dot(_998, ru), dot(_998, uu));\n    if (shape > 0.5f)\n    {\n        float _1013 = length(xy);\n        if (_1013 > hx)\n        {\n            xy *= (hx / _1013);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _591 = abs(d);\n    float _593 = _591.x;\n    float _595 = _591.y;\n    bool _596 = _593 >= _595;\n    bool _604;\n    if (_596)\n    {\n        _604 = _593 >= _591.z;\n    }\n    else\n    {\n        _604 = _596;\n    }\n    int _605;\n    if (_604)\n    {\n        _605 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _618;\n        if (_595 >= _591.z)\n        {\n            _618 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _618 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _605 = _618;\n    }\n    return _605;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _804 = dot(d, right);\n    float _808 = dot(d, up);\n    float _819;\n    if (((_804 * _804) + (_808 * _808)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _819 = atan2(_808, _804) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _819 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_819 - floor(_819)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1051 = fa_light_base(param);\n    bool _1055 = _718_fa_ambient.w > 4.5f;\n    int param_1 = _1051;\n    float4 _1059 = fa_light_texel(param_1);\n    int param_2 = _1051 + 1;\n    float4 _1064 = fa_light_texel(param_2);\n    float _1067 = _1064.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1077 = _1055 && (_1067 > 2.5f);\n    fa_light_is_area = _1077;\n    bool _1079 = _1067 < 0.5f;\n    float3 l;\n    if (_1079)\n    {\n        l = normalize(_1059.xyz);\n        if (_1055)\n        {\n            int param_3 = _1051 + 6;\n            float4 _1093 = fa_light_texel(param_3);\n            if (_1093.z > 0.5f)\n            {\n                int param_4 = _1051 + 4;\n                float4 _1103 = fa_light_texel(param_4);\n                int param_5 = _1051 + 5;\n                float4 _1108 = fa_light_texel(param_5);\n                float2 param_6 = _1093.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1103.xyz) * _1103.w, (-dot(world_pos, _1108.xyz)) * _1108.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1138 = _1059.xyz;\n        float3 _1140 = _1138 - world_pos;\n        float3 to_light = _1140;\n        float _1143 = length(_1140);\n        float reach = _1143;\n        bool front = true;\n        if (_1077)\n        {\n            int param_8 = _1051 + 7;\n            reach = max(_1143 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1051 + 4;\n            float4 _1167 = fa_light_texel(param_9);\n            int param_10 = _1051 + 5;\n            float4 _1172 = fa_light_texel(param_10);\n            int param_11 = _1051 + 6;\n            float4 _1177 = fa_light_texel(param_11);\n            float _1178 = _1177.w;\n            int param_12 = _1051 + 2;\n            float3 _1185 = normalize(fa_light_texel(param_12).xyz);\n            bool _1187 = _1178 > 1.5f;\n            bool _1195;\n            if (!_1187)\n            {\n                _1195 = dot(_1185, to_light) < 0.0f;\n            }\n            else\n            {\n                _1195 = _1187;\n            }\n            front = _1195;\n            float3 r = 0.0f.xxx;\n            bool _1201 = _718_fa_stereo_px.x > 0.0f;\n            bool _1212;\n            if (_1201)\n            {\n                _1212 = gl_FragCoord.x >= _718_fa_stereo_px.x;\n            }\n            else\n            {\n                _1212 = _1201;\n            }\n            float4 _1213;\n            if (_1212)\n            {\n                _1213 = _718_fa_camera_pos_r;\n            }\n            else\n            {\n                _1213 = _718_fa_camera_pos;\n            }\n            float3 _1226 = _1213.xyz - world_pos;\n            bool _1230 = dot(n, n) > 0.5f;\n            bool _1238;\n            if (_1230)\n            {\n                _1238 = dot(_1226, _1226) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1238 = _1230;\n            }\n            if (_1238)\n            {\n                r = reflect(-normalize(_1226), normalize(n));\n            }\n            float3 param_13 = _1138;\n            float3 param_14 = _1185;\n            float3 param_15 = _1167.xyz;\n            float3 param_16 = _1172.xyz;\n            float param_17 = _1167.w;\n            float param_18 = _1172.w;\n            float param_19 = _1178;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1274 = length(to_light);\n        dist = _1274;\n        l = to_light / max(_1274, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1288 = reach / max(_1059.w, 0.001000000047497451305389404296875f);\n        float _1294 = clamp(1.0f - (_1288 * _1288), 0.0f, 1.0f);\n        float _1296;\n        if (front)\n        {\n            _1296 = _1294 * _1294;\n        }\n        else\n        {\n            _1296 = 0.0f;\n        }\n        atten = _1296;\n        bool _1307 = _1067 < 2.5f;\n        if ((_1067 > 1.5f) && _1307)\n        {\n            int param_22 = _1051 + 2;\n            float4 _1315 = fa_light_texel(param_22);\n            float _1325 = _1315.w;\n            int param_23 = _1051 + 3;\n            float4 _1330 = fa_light_texel(param_23);\n            float _1331 = _1330.x;\n            float cos_inner = _1331;\n            if (_1331 > 1.5f)\n            {\n                cos_inner = lerp(_1325, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1325, cos_inner, dot(-l, normalize(_1315.xyz)));\n        }\n        if (_1055 && (_1067 < 1.5f))\n        {\n            int param_24 = _1051 + 6;\n            float4 _1355 = fa_light_texel(param_24);\n            if (_1355.z > 0.5f)\n            {\n                float3 _1363 = -to_light;\n                int param_25 = _1051 + 4;\n                int param_26 = _1051 + 5;\n                float3 _1377 = fa_light_texel(param_25).xyz;\n                float3 _1381 = fa_light_texel(param_26).xyz;\n                float3 _1390 = float3(dot(_1363, _1377), dot(_1363, _1381), dot(_1363, cross(_1377, _1381)));\n                float3 param_27 = _1390;\n                int _1394 = fa_cube_face(param_27);\n                int param_28 = _1394;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1421 = float2(dot(_1390, cross(param_29, param_30)), dot(_1390, param_30)) / max(dot(_1390, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1425 = _1394 / 3;\n                float2 param_31 = _1355.xy + (float2(float(_1394 - (_1425 * 3)), float(_1425)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1421.x), 0.5f - (0.5f * _1421.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1051 + 7;\n            float4 _1455 = fa_light_texel(param_33);\n            if (_1455.z > 0.5f)\n            {\n                int param_34 = _1051 + 2;\n                int param_35 = _1051 + 4;\n                int param_36 = _1051 + 5;\n                float2 param_37 = _1455.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1055 && _1307)\n            {\n                int param_42 = _1051 + 6;\n                float4 _1502 = fa_light_texel(param_42);\n                int param_43 = _1051 + 7;\n                float4 _1507 = fa_light_texel(param_43);\n                bool _1510 = _1502.z > 0.5f;\n                bool _1517;\n                if (!_1510)\n                {\n                    _1517 = _1507.z > 0.5f;\n                }\n                else\n                {\n                    _1517 = _1510;\n                }\n                if (_1517)\n                {\n                    int param_44 = _1051 + 2;\n                    float4 _1524 = fa_light_texel(param_44);\n                    float3 _1528 = normalize(_1524.xyz);\n                    int param_45 = _1051 + 4;\n                    float4 _1533 = fa_light_texel(param_45);\n                    int param_46 = _1051 + 5;\n                    float4 _1538 = fa_light_texel(param_46);\n                    if (_1510)\n                    {\n                        float3 _1546 = -to_light;\n                        float _1553 = _1524.w;\n                        float _1569 = 0.5f / max(dot(_1546, _1528) * (sqrt(max(1.0f - (_1553 * _1553), 0.0f)) / max(_1553, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1502.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1546, _1533.xyz) * _1569), 0.5f - (dot(_1546, _1538.xyz) * _1569));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1507.z > 0.5f)\n                    {\n                        float2 param_49 = _1507.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1528;\n                        float3 param_52 = _1533.xyz;\n                        float3 param_53 = _1538.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12070 = _1064.xyz * atten;\n    if (_1055)\n    {\n        _12070 *= fa_light_tint;\n    }\n    int _1637;\n    if (_1079)\n    {\n        _1637 = 0;\n    }\n    else\n    {\n        _1637 = ((_1067 > 1.5f) && (_1067 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12081 = { l, _12070, atten, 1.0f, dist, _1637 };\n    return _12081;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2381;\n    if (i == 0)\n    {\n        _2381 = _2393_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2399;\n        if (i == 1)\n        {\n            _2399 = _2393_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2407;\n            if (i == 2)\n            {\n                _2407 = _2393_fa_shadow_split.z;\n            }\n            else\n            {\n                _2407 = _2393_fa_shadow_split.w;\n            }\n            _2399 = _2407;\n        }\n        _2381 = _2399;\n    }\n    return _2381;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2393_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2850 = fa_vsm_texel(param);\n    int _2853 = entry & 3;\n    float _2856;\n    if (_2853 == 0)\n    {\n        _2856 = _2850.x;\n    }\n    else\n    {\n        float _2864;\n        if (_2853 == 1)\n        {\n            _2864 = _2850.y;\n        }\n        else\n        {\n            float _2872;\n            if (_2853 == 2)\n            {\n                _2872 = _2850.z;\n            }\n            else\n            {\n                _2872 = _2850.w;\n            }\n            _2864 = _2872;\n        }\n        _2856 = _2864;\n    }\n    return _2856;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2899 = 0.125f * exp2(float(level));\n    float _2905 = exp2(float(got - level));\n    float _2928 = _2899 * _2905;\n    return float4(_2393_fa_vsm_win[got].xy + (floor((page + floor(((_2393_fa_vsm_win[level].xy - _2393_fa_vsm_win[got].xy) / _2899.xx) + 0.5f.xx)) / _2905.xx) * _2928), _2928, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2947 = 0.125f * exp2(float(level));\n    float2 _2956 = floor((at - _2393_fa_vsm_win[level].xy) / _2947.xx);\n    float _2958 = _2956.x;\n    bool _2959 = _2958 < 0.0f;\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2956.y < 0.0f;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2958 >= 64.0f;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    bool _2980;\n    if (!_2973)\n    {\n        _2980 = _2956.y >= 64.0f;\n    }\n    else\n    {\n        _2980 = _2973;\n    }\n    if (_2980)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2996 = (int2(_2393_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2956)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2996.y * 64) + _2996.x;\n    float _3008 = fa_vsm_entry(param, param_1);\n    if (_3008 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3020 = (int(_3008 + 0.5f) >> 14) & 15;\n    if (_3020 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3020;\n        float2 param_4 = _2956;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3008);\n    }\n    return float4(_2393_fa_vsm_win[level].xy + (_2956 * _2947), _2947, _3008);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3057 = int(found.w + 0.5f);\n    int _3065 = (_3057 & 16383) - 1;\n    int _3071 = int(_2393_fa_vsm_az.w + 0.5f);\n    float _3075 = found.z * 0.0078125f;\n    float _3080;\n    if (_2393_fa_shadow_bias.y > 0.0f)\n    {\n        _3080 = _2393_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3080 = found.z * 0.01171875f;\n    }\n    float _3093 = _3080 * b.z;\n    int _3119 = _3065 / _3071;\n    float2 _3130 = float2(float(_3065 - (_3119 * _3071)), float(_3119)) * 136.0f;\n    uv = ((_3130 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3093)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2393_fa_vsm_atlas.xy;\n    rect = float4((_3130 + 0.5f.xx) / _2393_fa_vsm_atlas.xy, (_3130 + 135.5f.xx) / _2393_fa_vsm_atlas.xy);\n    float _3164 = max(_2393_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3169;\n    if (_2393_fa_shadow_bias.x > 0.0f)\n    {\n        _3169 = _2393_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3169 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3093)) - _2393_fa_vsm_ax.w) * _2393_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3169 * (1.0f + (0.5f * b.w))) / _3164), _3075, _3164, ((_3075 * min(b.w, 3.0f)) * 0.5f) / _3164);\n    fa_vsm_fresh = float(_3057 >> 18);\n    return (_3057 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2697 = max(_2393_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2702 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2708 = sqrt(1.0f - (_2702 * _2702));\n    float _2716 = min(_2708 / max(_2702, 0.20000000298023223876953125f), 4.0f);\n    float _2721;\n    if (_2393_fa_shadow_bias.y > 0.0f)\n    {\n        _2721 = _2393_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2721 = 1.5f * _2393_fa_shadow_info[ci].x;\n    }\n    float4 _2746 = mul(float4(world + (n * (_2721 * _2708)), 1.0f), _2393_fa_shadow_mat[ci]);\n    rect = _2393_fa_shadow_rect[ci];\n    uv = _2746.xy;\n    z = 0.0f.xxxx;\n    float _2754 = _2746.x;\n    bool _2757 = _2754 < rect.x;\n    bool _2766;\n    if (!_2757)\n    {\n        _2766 = _2754 > rect.z;\n    }\n    else\n    {\n        _2766 = _2757;\n    }\n    bool _2775;\n    if (!_2766)\n    {\n        _2775 = _2746.y < rect.y;\n    }\n    else\n    {\n        _2775 = _2766;\n    }\n    bool _2784;\n    if (!_2775)\n    {\n        _2784 = _2746.y > rect.w;\n    }\n    else\n    {\n        _2784 = _2775;\n    }\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = _2746.z > 1.0f;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return false;\n    }\n    float _2800;\n    if (_2393_fa_shadow_bias.x > 0.0f)\n    {\n        _2800 = _2393_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2800 = 1.5f * _2393_fa_shadow_info[ci].x;\n    }\n    z = float4(_2746.z - ((_2800 * (1.0f + (0.5f * _2716))) / _2697), _2393_fa_shadow_info[ci].x, _2697, ((_2393_fa_shadow_info[ci].x * min(_2716, 3.0f)) * 0.5f) / _2697);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2440 = fa_shadow_depth(param, param_1);\n    float _2444;\n    if (conv.x < 0.5f)\n    {\n        _2444 = _2440;\n    }\n    else\n    {\n        _2444 = (conv.y * conv.z) / (conv.z - (_2440 * (conv.z - conv.y)));\n    }\n    return _2444;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2342;\n    if (gl_FragCoord.x >= _718_fa_stereo_px.x)\n    {\n        _2342 = _718_fa_stereo_px.x;\n    }\n    else\n    {\n        _2342 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2342, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2490 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2496 = float2(cos(_2490), sin(_2490));\n    float2 dir = _2496;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2505;\n        if (k < 0.0f)\n        {\n            _2505 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2505 = k;\n        }\n        float _2528 = clamp((_2505 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2546 = sqrt((float(i) + 0.5f) * 0.0625f) * _2528;\n            float2 param_3 = uv + (dir * (_2393_fa_shadow_bias.zw * _2546));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2560 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2560 < (zr - (_2546 * plane)))\n            {\n                sum += _2560;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2588 = sum / cnt;\n        float _2598;\n        if (k < 0.0f)\n        {\n            _2598 = (-k) / max(_2588, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2598 = k;\n        }\n        fa_shadow_want = ((max(zr - _2588, 0.0f) * unit) * _2598) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2496;\n    }\n    float lit = 0.0f;\n    int _2632 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2632; i_1++)\n    {\n        float _2651 = sqrt((float(i_1) + 0.5f) / float(_2632)) * radius;\n        float2 param_7 = uv + (dir * (_2393_fa_shadow_bias.zw * _2651));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2651 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2632);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_718_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4153 = int(_2393_fa_shadow_cfg.x + 0.5f);\n    if (_4153 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4162 = _2393_fa_shadow_lcfg.y > 0.5f;\n    float _4172 = dot(world - _2393_fa_shadow_eye.xyz, _2393_fa_shadow_fwd.xyz);\n    float _4175;\n    if (_4162)\n    {\n        _4175 = _2393_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4153 - 1;\n        _4175 = fa_shadow_split_at(param);\n    }\n    if (_4172 > _4175)\n    {\n        return 1.0f;\n    }\n    int _4197 = int(_2393_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4162)\n    {\n        int _4214 = int(_2393_fa_vsm_sel.w + 0.5f);\n        float _4229 = log2(max(((_2393_fa_vsm_sel.x * _4172) + _2393_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2393_fa_vsm_sel.z;\n        int _4234 = clamp(int(floor(_4229)), 0, _4214);\n        own = _4234;\n        if (((_2393_fa_shadow_cfg.y > 0.0f) && (_4229 > 0.0f)) && (_4234 < _4214))\n        {\n            t = clamp((frac(_4229) - (1.0f - _2393_fa_shadow_cfg.y)) / _2393_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4259 = (_4197 == 2) && (own < _4214);\n        wide = _4259;\n        int _4261;\n        if (_4259)\n        {\n            _4261 = min((own + 2), _4214);\n        }\n        else\n        {\n            _4261 = own;\n        }\n        m = _4261;\n        end = _4214 + 1;\n        tries = _4214 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4277 = _4153 > 1;\n        bool _4284;\n        if (_4277)\n        {\n            _4284 = _4172 > _2393_fa_shadow_split.x;\n        }\n        else\n        {\n            _4284 = _4277;\n        }\n        if (_4284)\n        {\n            m = 1;\n        }\n        bool _4288 = _4153 > 2;\n        bool _4295;\n        if (_4288)\n        {\n            _4295 = _4172 > _2393_fa_shadow_split.y;\n        }\n        else\n        {\n            _4295 = _4288;\n        }\n        if (_4295)\n        {\n            m = 2;\n        }\n        bool _4299 = _4153 > 3;\n        bool _4306;\n        if (_4299)\n        {\n            _4306 = _4172 > _2393_fa_shadow_split.z;\n        }\n        else\n        {\n            _4306 = _4299;\n        }\n        if (_4306)\n        {\n            m = 3;\n        }\n        int _4310 = min(_4153, 4);\n        end = _4310;\n        tries = _4310;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4162)\n    {\n        pa = float4(dot(world, _2393_fa_vsm_ax.xyz), dot(world, _2393_fa_vsm_ay.xyz), dot(n, _2393_fa_vsm_ax.xyz), dot(n, _2393_fa_vsm_ay.xyz));\n        float _4346 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4352 = sqrt(1.0f - (_4346 * _4346));\n        pb = float4(dot(world, _2393_fa_vsm_az.xyz), dot(n, _2393_fa_vsm_az.xyz), _4352, min(_4352 / max(_4346, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4445;\n    int _4516;\n    float _4544;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4162)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4399 = fa_vsm_page_at(param_1, param_2);\n            float _4401 = _4399.w;\n            bool _4402 = _4401 >= 0.0f;\n            has = _4402;\n            none = (_4401 > (-1.5f)) && (!_4402);\n            if (_4402)\n            {\n                float4 param_3 = _4399;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4422 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4422;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4438 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4438;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4445 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4445 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4197;\n            float param_25 = _2393_fa_shadow_cfg.w;\n            float param_26 = _4445;\n            float _4487 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4487;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4516 = end;\n            }\n            else\n            {\n                _4516 = m + 1;\n            }\n            m = _4516;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4162)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2393_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4544 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4544 = _2393_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4563 = _2393_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4544, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4172 - (fa_shadow_split_at(param_29) - _4563)) / _4563, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4162)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4162)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4612 = max(_2393_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2393_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4172 - (_2393_fa_shadow_split.x - _4612)) / _4612, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4633;\n        if ((found + 1) < _4153)\n        {\n            _4633 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4633 = 1.0f;\n        }\n        s = lerp(s, _4633, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4823 = _718_fa_ct_b.y > 0.5f;\n    bool _4829;\n    if (_4823)\n    {\n        _4829 = _718_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4829 = _4823;\n    }\n    if (_4829)\n    {\n        float _4843 = dot(_718_fa_ct_fwd.xyz, fa_world_pos) + _718_fa_ct_fwd.w;\n        float4 _4851 = float4(fa_world_pos, 1.0f);\n        float _4857 = dot(_718_fa_ct_vpw, _4851);\n        if (_4857 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4876 = float2(dot(_718_fa_ct_vpx, _4851), dot(_718_fa_ct_vpy, _4851)) / _4857.xx;\n            float _4881 = (_4876.x * 0.5f) + 0.5f;\n            float _4885;\n            if (_718_fa_ct_a.y > 0.5f)\n            {\n                _4885 = (_4876.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4885 = 0.5f - (_4876.y * 0.5f);\n            }\n            bool _4901 = _4881 >= 0.0f;\n            bool _4907;\n            if (_4901)\n            {\n                _4907 = _4881 < 1.0f;\n            }\n            else\n            {\n                _4907 = _4901;\n            }\n            bool _4913;\n            if (_4907)\n            {\n                _4913 = _4885 >= 0.0f;\n            }\n            else\n            {\n                _4913 = _4907;\n            }\n            bool _4919;\n            if (_4913)\n            {\n                _4919 = _4885 < 1.0f;\n            }\n            else\n            {\n                _4919 = _4913;\n            }\n            if (_4919)\n            {\n                int2 _4935 = clamp(int2(float2(_4881, _4885) * _718_fa_ct_a.zw), int2(0, 0), int2(_718_fa_ct_a.zw) - int2(1, 1));\n                float4 _4943 = fa_screen_tex.Load(int3(_4935, 0));\n                bool _4946 = _4943.w > 0.5f;\n                bool _4962;\n                if (_4946)\n                {\n                    _4962 = abs(_4843 - _4943.x) <= (((0.00200000009499490261077880859375f * _4843) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4962 = _4946;\n                }\n                if (_4962)\n                {\n                    rt_hit = true;\n                    rt_vis = _4943.y;\n                    if (_718_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _4982 = fa_screen_tex.Load(int3(_4935 + int2(int(_718_fa_ct_a.z), 0), 0));\n                        float _4983 = _4982.x;\n                        if (_4983 < 16777214.0f)\n                        {\n                            float param = _4983;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4996 = _718_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _4996)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5009 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5009;\n    }\n    if (rt_hit)\n    {\n        float _5014;\n        if (_4996)\n        {\n            _5014 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5014 = rt_vis;\n        }\n        return _5014;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5032 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5039 = fa_screen_tex.Load(int3(_5032, 0));\n    bool _5042 = _5039.w > 0.5f;\n    bool _5052;\n    if (_5042)\n    {\n        _5052 = abs(d - _5039.x) <= tol;\n    }\n    else\n    {\n        _5052 = _5042;\n    }\n    if (_5052)\n    {\n        best = min(best, mod(floor(_5039.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5032;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3228 = int(face.y + 0.5f);\n    int _3239 = 32 >> _3228;\n    int _3242 = 32 >> ((want < _3228) ? _3228 : want);\n    int n = _3242;\n    float2 _3254 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3266 = int2(clamp(floor(_3254 * float(_3242)), 0.0f.xx, float(_3242 - 1).xx));\n    int2 page = _3266;\n    int _3284 = (((((_3239 * _3239) - (_3242 * _3242)) * 4) / 3) + (_3266.y * _3242)) + _3266.x;\n    int param = int(face.x + 0.5f) + (_3284 >> 2);\n    float4 _3294 = fa_light_texel(param);\n    int _3297 = _3284 & 3;\n    float _3301;\n    if (_3297 == 0)\n    {\n        _3301 = _3294.x;\n    }\n    else\n    {\n        float _3309;\n        if (_3297 == 1)\n        {\n            _3309 = _3294.y;\n        }\n        else\n        {\n            float _3317;\n            if (_3297 == 2)\n            {\n                _3317 = _3294.z;\n            }\n            else\n            {\n                _3317 = _3294.w;\n            }\n            _3309 = _3317;\n        }\n        _3301 = _3309;\n    }\n    if (_3301 < 0.5f)\n    {\n        return -1;\n    }\n    int _3336 = int(_3301 + 0.5f);\n    int _3340 = (_3336 >> 14) & 15;\n    int _3342 = 32 >> _3340;\n    n = _3342;\n    float _3345 = float(_3342);\n    page = int2(clamp(floor(_3254 * _3345), 0.0f.xx, float(_3342 - 1).xx));\n    int _3357 = (_3336 & 16383) - 1;\n    int _3362 = int(_2393_fa_vsm_az.w + 0.5f);\n    float _3373 = ((2.0f * face.z) * q.z) / (_3345 * 128.0f);\n    float _3378;\n    if (biases.y > 0.0f)\n    {\n        _3378 = biases.y;\n    }\n    else\n    {\n        _3378 = 1.5f * _3373;\n    }\n    float3 _3392 = q + (dq * _3378);\n    float _3400 = _3392.z;\n    int _3420 = _3357 / _3362;\n    float2 _3430 = float2(float(_3357 - (_3420 * _3362)), float(_3420)) * 136.0f;\n    uv = ((_3430 + 4.0f.xx) + clamp(((((_3392.xy / ((2.0f * face.z) * max(_3400, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2393_fa_vsm_atlas.xy;\n    rect = float4((_3430 + 0.5f.xx) / _2393_fa_vsm_atlas.xy, (_3430 + 135.5f.xx) / _2393_fa_vsm_atlas.xy);\n    float _3460;\n    if (biases.x > 0.0f)\n    {\n        _3460 = biases.x;\n    }\n    else\n    {\n        _3460 = 1.5f * _3373;\n    }\n    z = float4(_3400 - (_3460 * (1.0f + (0.5f * biases.z))), _3373, (_3373 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3336 >> 18);\n    return _3340;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3494 = _718_fa_pbr.z < 0.5f;\n    bool _3501;\n    if (!_3494)\n    {\n        _3501 = _2393_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3501 = _3494;\n    }\n    if (_3501)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2393_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3514 = fa_light_texel(param);\n    float _3515 = _3514.x;\n    if (_3515 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3524 = int(_3515 + 0.5f);\n    int param_1 = _3524;\n    float4 _3528 = fa_light_texel(param_1);\n    int param_2 = _3524 + 1;\n    float4 _3533 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3536 = _3528.y;\n    if (_3536 > 0.0f)\n    {\n        float _3553 = 1.0f - smoothstep(0.75f * _3536, _3536, length(world - _2393_fa_shadow_eye.xyz));\n        fade = _3553;\n        if (_3553 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3561 = _3528.x;\n    bool _3562 = _3561 > 2.5f;\n    int face = 0;\n    bool _3566 = _3561 > 3.5f;\n    bool _3578;\n    if (!_3566)\n    {\n        bool _3571 = !_3562;\n        bool _3577;\n        if (_3571)\n        {\n            _3577 = _3561 > 1.5f;\n        }\n        else\n        {\n            _3577 = _3571;\n        }\n        _3578 = _3577;\n    }\n    else\n    {\n        _3578 = _3566;\n    }\n    if (_3578)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3592 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3598 = sqrt(1.0f - (_3592 * _3592));\n    int _3603 = int(_3528.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3562)\n    {\n        int param_4 = _3524 + 2;\n        float4 _3622 = fa_light_texel(param_4);\n        int param_5 = (_3524 + 3) + face;\n        float4 _3629 = fa_light_texel(param_5);\n        if (_3629.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3640 = world - lpos;\n        float3 axis;\n        if (_3566)\n        {\n            int param_6 = face;\n            float3 param_7 = _3640;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3598;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3524 + 4;\n            float3 _3670 = fa_light_texel(param_12).xyz;\n            int param_13 = _3524 + 5;\n            float3 _3676 = fa_light_texel(param_13).xyz;\n            int param_14 = _3524 + 6;\n            float3 _3682 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3640, _3670), dot(_3640, _3676), dot(_3640, _3682));\n            float3 _3702 = float3(dot(n, _3670), dot(n, _3676), dot(n, _3682));\n            axis = _3702;\n            dq = _3702 * _3598;\n        }\n        planes = _3622.xy;\n        bool _3712 = q.z < _3622.x;\n        bool _3721;\n        if (!_3712)\n        {\n            _3721 = q.z > planes.y;\n        }\n        else\n        {\n            _3721 = _3712;\n        }\n        bool _3734;\n        if (!_3721)\n        {\n            _3734 = abs(q.x) > (_3622.w * q.z);\n        }\n        else\n        {\n            _3734 = _3721;\n        }\n        bool _3747;\n        if (!_3734)\n        {\n            _3747 = abs(q.y) > (_3622.w * q.z);\n        }\n        else\n        {\n            _3747 = _3734;\n        }\n        if (_3747)\n        {\n            return 1.0f;\n        }\n        float _3754 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3533.xy, min(sqrt(1.0f - (_3754 * _3754)) / max(abs(dot(n, _3640)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3629.xy, _3622.w, 0.0f);\n        int _3827 = clamp(int(floor(log2(max(max((_2393_fa_vsm_sel.x * dot(world - _2393_fa_shadow_eye.xyz, _2393_fa_shadow_fwd.xyz)) + _2393_fa_vsm_sel.y, 0.0f) / max(_3622.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3533.z)), int(_3629.z + 0.5f), 5);\n        own = _3827;\n        bool _3832 = (_3603 == 2) && (_3827 < 5);\n        wide = _3832;\n        tries = _3832 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3841 = (_3524 + 2) + (face * 6);\n        int param_15 = _3841;\n        int param_16 = _3841 + 1;\n        int param_17 = _3841 + 3;\n        float4 _3855 = fa_light_texel(param_17);\n        int param_18 = _3841 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3841 + 5;\n        float4 _3864 = fa_light_texel(param_19);\n        float _3876 = _3864.x * max(dot(_3855, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3893 = clamp(dot(n, _3855.xyz), -1.0f, 1.0f);\n        float _3912 = min(sqrt(1.0f - (_3893 * _3893)) / max(abs(dot(n, world - lpos)) / max(dot(_3855, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3915 = _3533.y;\n        float _3917;\n        if (_3915 > 0.0f)\n        {\n            _3917 = _3915;\n        }\n        else\n        {\n            _3917 = 1.5f * _3876;\n        }\n        float4 _3937 = float4(world + (n * (_3917 * _3598)), 1.0f);\n        float _3941 = dot(_3855, _3937);\n        if (_3941 < _3864.y)\n        {\n            return 1.0f;\n        }\n        float2 _3958 = float2(dot(fa_light_texel(param_15), _3937), dot(fa_light_texel(param_16), _3937)) / _3941.xx;\n        uv = _3958;\n        bool _3963 = _3958.x < rect.x;\n        bool _3972;\n        if (!_3963)\n        {\n            _3972 = uv.x > rect.z;\n        }\n        else\n        {\n            _3972 = _3963;\n        }\n        bool _3981;\n        if (!_3972)\n        {\n            _3981 = uv.y < rect.y;\n        }\n        else\n        {\n            _3981 = _3972;\n        }\n        bool _3990;\n        if (!_3981)\n        {\n            _3990 = uv.y > rect.w;\n        }\n        else\n        {\n            _3990 = _3981;\n        }\n        if (_3990)\n        {\n            return 1.0f;\n        }\n        float _3996 = _3533.x;\n        float _3998;\n        if (_3996 > 0.0f)\n        {\n            _3998 = _3996;\n        }\n        else\n        {\n            _3998 = 1.5f * _3876;\n        }\n        z = float4(_3941 - (_3998 * (1.0f + (0.5f * _3912))), _3876, (_3876 * min(_3912, 3.0f)) * 0.5f, 0.0f);\n        planes = _3864.yz;\n    }\n    float s = -1.0f;\n    int _4038;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4070;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3562)\n        {\n            if (wide)\n            {\n                _4038 = min((own + 2), 5);\n            }\n            else\n            {\n                _4038 = own;\n            }\n            int param_20 = _4038;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4059 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4059;\n            if (_4059 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4070 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4070 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3603;\n        float param_37 = _3528.w;\n        float param_38 = _4070;\n        float _4113 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4113 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4113;\n        if (_3562)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4133;\n    if (s < 0.0f)\n    {\n        _4133 = 1.0f;\n    }\n    else\n    {\n        _4133 = lerp(1.0f, s, fade);\n    }\n    return _4133;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5072 = _718_fa_ct_b.w > 0.5f;\n    bool _5078;\n    if (_5072)\n    {\n        _5078 = _718_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5078 = _5072;\n    }\n    bool _5084;\n    if (_5078)\n    {\n        _5084 = _2393_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5084 = _5078;\n    }\n    if (_5084)\n    {\n        int param = (int(_2393_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5096 = fa_light_texel(param);\n        float _5097 = _5096.z;\n        if (_5097 > 0.5f)\n        {\n            traced = true;\n            float _5110 = dot(_718_fa_ct_fwd.xyz, world) + _718_fa_ct_fwd.w;\n            float _5115 = fa_rt_slope;\n            float _5116 = ((0.00200000009499490261077880859375f * _5110) + 0.00999999977648258209228515625f) + _5115;\n            float4 _5122 = float4(world, 1.0f);\n            float _5127 = dot(_718_fa_ct_vpw, _5122);\n            if (_5127 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5144 = float2(dot(_718_fa_ct_vpx, _5122), dot(_718_fa_ct_vpy, _5122)) / _5127.xx;\n                float _5149 = (_5144.x * 0.5f) + 0.5f;\n                float _5153;\n                if (_718_fa_ct_a.y > 0.5f)\n                {\n                    _5153 = (_5144.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5153 = 0.5f - (_5144.y * 0.5f);\n                }\n                bool _5169 = _5149 >= 0.0f;\n                bool _5175;\n                if (_5169)\n                {\n                    _5175 = _5149 < 1.0f;\n                }\n                else\n                {\n                    _5175 = _5169;\n                }\n                bool _5181;\n                if (_5175)\n                {\n                    _5181 = _5153 >= 0.0f;\n                }\n                else\n                {\n                    _5181 = _5175;\n                }\n                bool _5187;\n                if (_5181)\n                {\n                    _5187 = _5153 < 1.0f;\n                }\n                else\n                {\n                    _5187 = _5181;\n                }\n                if (_5187)\n                {\n                    int2 _5194 = int2(_718_fa_ct_a.zw);\n                    int2 _5205 = clamp(int2(float2(_5149, _5153) * _718_fa_ct_a.zw), int2(0, 0), _5194 - int2(1, 1));\n                    bool _5208 = _5097 < 1.5f;\n                    float _5209;\n                    if (_5208)\n                    {\n                        _5209 = 1.0f;\n                    }\n                    else\n                    {\n                        _5209 = (_5097 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5223 = fa_screen_tex.Load(int3(_5205, 0));\n                    bool _5226 = _5223.w > 0.5f;\n                    bool _5236;\n                    if (_5226)\n                    {\n                        _5236 = abs(_5110 - _5223.x) <= _5116;\n                    }\n                    else\n                    {\n                        _5236 = _5226;\n                    }\n                    if (_5236)\n                    {\n                        best = mod(floor(_5223.z / _5209), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5205;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5205 + int2(-1, -1);\n                        int2 param_2 = _5194;\n                        float param_3 = _5110;\n                        float param_4 = _5116;\n                        float param_5 = _5209;\n                        float param_6 = best;\n                        float _5261 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5261;\n                        int2 param_7 = _5205 + int2(0, -1);\n                        int2 param_8 = _5194;\n                        float param_9 = _5110;\n                        float param_10 = _5116;\n                        float param_11 = _5209;\n                        float param_12 = _5261;\n                        float _5276 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5276;\n                        int2 param_13 = _5205 + int2(1, -1);\n                        int2 param_14 = _5194;\n                        float param_15 = _5110;\n                        float param_16 = _5116;\n                        float param_17 = _5209;\n                        float param_18 = _5276;\n                        float _5291 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5291;\n                        int2 param_19 = _5205 + int2(-1, 0);\n                        int2 param_20 = _5194;\n                        float param_21 = _5110;\n                        float param_22 = _5116;\n                        float param_23 = _5209;\n                        float param_24 = _5291;\n                        float _5306 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5306;\n                        int2 param_25 = _5205 + int2(1, 0);\n                        int2 param_26 = _5194;\n                        float param_27 = _5110;\n                        float param_28 = _5116;\n                        float param_29 = _5209;\n                        float param_30 = _5306;\n                        float _5321 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5321;\n                        int2 param_31 = _5205 + int2(-1, 1);\n                        int2 param_32 = _5194;\n                        float param_33 = _5110;\n                        float param_34 = _5116;\n                        float param_35 = _5209;\n                        float param_36 = _5321;\n                        float _5336 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5336;\n                        int2 param_37 = _5205 + int2(0, 1);\n                        int2 param_38 = _5194;\n                        float param_39 = _5110;\n                        float param_40 = _5116;\n                        float param_41 = _5209;\n                        float param_42 = _5336;\n                        float _5351 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5351;\n                        int2 param_43 = _5205 + int2(1, 1);\n                        int2 param_44 = _5194;\n                        float param_45 = _5110;\n                        float param_46 = _5116;\n                        float param_47 = _5209;\n                        float param_48 = _5351;\n                        float _5366 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5366;\n                    }\n                    if ((_718_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5385 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5194.x, 0), 0));\n                        float _5389;\n                        if (_5208)\n                        {\n                            _5389 = _5385.y;\n                        }\n                        else\n                        {\n                            float _5397;\n                            if (_5097 < 2.5f)\n                            {\n                                _5397 = _5385.z;\n                            }\n                            else\n                            {\n                                _5397 = _5385.w;\n                            }\n                            _5389 = _5397;\n                        }\n                        if (_5389 < 16777214.0f)\n                        {\n                            float param_49 = _5389;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5416 = !traced;\n    bool _5423;\n    if (!_5416)\n    {\n        _5423 = _718_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5423 = _5416;\n    }\n    if (_5423)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5436 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5436;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _5798 = _718_fa_ct_a.x < 0.5f;\n    bool _5805;\n    if (!_5798)\n    {\n        _5805 = _2393_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _5805 = _5798;\n    }\n    if (_5805)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2393_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _5818 = fa_light_texel(param);\n    float _5819 = _5818.y;\n    float len = _5819;\n    if (_5819 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _5829 = _718_fa_stereo_px.x > 0.0f;\n    bool _5837;\n    if (_5829)\n    {\n        _5837 = gl_FragCoord.x >= _718_fa_stereo_px.x;\n    }\n    else\n    {\n        _5837 = _5829;\n    }\n    float4 _5838;\n    if (_5837)\n    {\n        _5838 = _718_fa_camera_pos_r;\n    }\n    else\n    {\n        _5838 = _718_fa_camera_pos;\n    }\n    float _5849 = length(world - _5838.xyz);\n    float _5858 = 1.0f - smoothstep(0.5f * _718_fa_ct_b.x, _718_fa_ct_b.x, _5849);\n    if (_5858 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _5864 = len;\n    float _5867 = min(_5864, 0.89999997615814208984375f * dist);\n    len = _5867;\n    float _5873 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _5849);\n    float _5878 = _5873 + (0.5f * _5867);\n    float3 _5884 = world + (gn * _5873);\n    float _5886 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _5947;\n    for (int k = 0; k < 12; k++)\n    {\n        float _5901 = (float(k) + _5886) * 0.083333335816860198974609375f;\n        float3 _5909 = _5884 + (l * (_5901 * len));\n        float4 _5915 = float4(_5909, 1.0f);\n        float _5920 = dot(_718_fa_ct_vpw, _5915);\n        if (_5920 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _5938 = float2(dot(_718_fa_ct_vpx, _5915), dot(_718_fa_ct_vpy, _5915)) / _5920.xx;\n        float _5942 = _5938.x * 0.5f;\n        float _5943 = _5942 + 0.5f;\n        if (_718_fa_ct_a.y > 0.5f)\n        {\n            _5947 = (_5938.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _5947 = 0.5f - (_5938.y * 0.5f);\n        }\n        bool _5963 = _5943 < 0.0f;\n        bool _5970;\n        if (!_5963)\n        {\n            _5970 = _5943 >= 1.0f;\n        }\n        else\n        {\n            _5970 = _5963;\n        }\n        bool _5977;\n        if (!_5970)\n        {\n            _5977 = _5947 < 0.0f;\n        }\n        else\n        {\n            _5977 = _5970;\n        }\n        bool _5984;\n        if (!_5977)\n        {\n            _5984 = _5947 >= 1.0f;\n        }\n        else\n        {\n            _5984 = _5977;\n        }\n        if (_5984)\n        {\n            break;\n        }\n        float4 _6008 = fa_screen_tex.Load(int3(clamp(int2(float2(_5943, _5947) * _718_fa_ct_a.zw), int2(0, 0), int2(_718_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6008.w < 0.5f)\n        {\n            continue;\n        }\n        float _6026 = (dot(_718_fa_ct_fwd.xyz, _5909) + _718_fa_ct_fwd.w) - _6008.x;\n        if ((_6026 > _5873) && (_6026 < _5878))\n        {\n            occ = max(occ, (1.0f - (_5901 * _5901)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_5943, 0.5f - _5942), min(_5947, 1.0f - _5947))));\n        }\n    }\n    return 1.0f - (occ * _5858);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _6196 = fa_baked_keep(param);\n    if (_6196 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12094 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12094;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _6222 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12096 = _6222.color;\n    float _12097 = _6222.attenuation;\n    float _12098 = _6222.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6226 = shadow_always || fa_light_is_area;\n    bool _6233;\n    if (!_6226)\n    {\n        _6233 = _2393_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _6233 = _6226;\n    }\n    bool _6242;\n    if (!_6233)\n    {\n        _6242 = dot(seen, _6222.direction) > 0.0f;\n    }\n    else\n    {\n        _6242 = _6233;\n    }\n    bool _6251;\n    if (!_6242)\n    {\n        _6251 = dot(coat, _6222.direction) > 0.0f;\n    }\n    else\n    {\n        _6251 = _6242;\n    }\n    bool _6258;\n    if (_6251)\n    {\n        _6258 = _6222.type == 0;\n    }\n    else\n    {\n        _6258 = _6251;\n    }\n    if (_6258 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _6222.direction;\n        float _6269 = fa_shadow_factor(param_5, param_6);\n        _12098 = _6269;\n        _12096 = (_12096 * _6269) * fa_rt_tint;\n    }\n    else\n    {\n        bool _6286;\n        if (_6251)\n        {\n            _6286 = _6222.type != 0;\n        }\n        else\n        {\n            _6286 = _6251;\n        }\n        bool _6292;\n        if (_6286)\n        {\n            _6292 = _12097 > 0.0f;\n        }\n        else\n        {\n            _6292 = _6286;\n        }\n        if (_6292)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _6222.direction;\n            float _6311 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12098 = _6311;\n            _12096 = (_12096 * _6311) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _6330;\n    if (_6251)\n    {\n        _6330 = _718_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _6330 = _6251;\n    }\n    bool _6336;\n    if (_6330)\n    {\n        _6336 = _12097 > 0.0f;\n    }\n    else\n    {\n        _6336 = _6330;\n    }\n    if (_6336)\n    {\n        float _6343;\n        if (_6222.type == 0)\n        {\n            _6343 = 1000000000.0f;\n        }\n        else\n        {\n            _6343 = _6222._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _6222.direction;\n        float param_18 = _6343;\n        float _6361 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12098 *= _6361;\n        _12096 *= _6361;\n    }\n    float _6374 = _12097;\n    float _6375 = _6374 * _6196;\n    _12097 = _6375;\n    float3 _6379 = _12096;\n    float3 _6380 = _6379 * _6196;\n    _12096 = _6380;\n    LightSample _12113 = { _6222.direction, _6380, _6375, _12098, _6222._distance, _6222.type };\n    return _12113;\n}\n\nfloat3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    float _6394;\n    if (dot(s.normal, l.direction) > 0.5f)\n    {\n        _6394 = 1.0f;\n    }\n    else\n    {\n        _6394 = _6400_dark;\n    }\n    return (s.albedo * l.color) * _6394;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2393_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2393_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4677 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4680;\n            if (_4677 == 0)\n            {\n                _4680 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4688;\n                if (_4677 == 1)\n                {\n                    _4688 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4696;\n                    if (_4677 == 2)\n                    {\n                        _4696 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4704;\n                        if (_4677 == 3)\n                        {\n                            _4704 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4714 = (_4677 == 4).xxx;\n                            _4704 = float3(_4714.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4714.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4714.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4696 = _4704;\n                    }\n                    _4688 = _4696;\n                }\n                _4680 = _4688;\n            }\n            paint = lerp(_4680, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4736 = int(_2393_fa_shadow_cfg.x + 0.5f);\n    float _4746 = dot(world - _2393_fa_shadow_eye.xyz, _2393_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4749 = _4736 > 0;\n    bool _4758;\n    if (_4749)\n    {\n        int param = _4736 - 1;\n        _4758 = _4746 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4758 = _4749;\n    }\n    if (_4758)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4762 = _4736 > 1;\n        bool _4769;\n        if (_4762)\n        {\n            _4769 = _4746 > _2393_fa_shadow_split.x;\n        }\n        else\n        {\n            _4769 = _4762;\n        }\n        if (_4769)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4773 = _4736 > 2;\n        bool _4780;\n        if (_4773)\n        {\n            _4780 = _4746 > _2393_fa_shadow_split.y;\n        }\n        else\n        {\n            _4780 = _4773;\n        }\n        if (_4780)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4784 = _4736 > 3;\n        bool _4791;\n        if (_4784)\n        {\n            _4791 = _4746 > _2393_fa_shadow_split.z;\n        }\n        else\n        {\n            _4791 = _4784;\n        }\n        if (_4791)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_718_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10305 = int(fa_pv_info.x + 0.5f);\n    float3 _10309;\n    if (_10305 == 0)\n    {\n        _10309 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10316;\n        if (_10305 == 1)\n        {\n            _10316 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10326 = (_10305 == 2).xxx;\n            _10316 = float3(_10326.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10326.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10326.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10309 = _10316;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10309 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _6868 = int2(frag) & int2(3, 3);\n    int _6871 = _6868.x;\n    int _6874 = _6868.y;\n    int _6875 = _6874 & 1;\n    int _6888 = _6874 >> 1;\n    return (float((4 * ((2 * ((_6871 & 1) ^ _6875)) + _6875)) + ((2 * ((_6871 >> 1) ^ _6888)) + _6888)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _6911 = _718_fa_retro.z > 0.5f;\n    if (_6911)\n    {\n        float3 param = c;\n        float3 _6916 = fa_linear_to_srgb(param);\n        c = _6916;\n    }\n    float _6921 = exp2(_718_fa_retro.x) - 1.0f;\n    float _6926;\n    if (_718_fa_retro.y > 0.5f)\n    {\n        float _6936;\n        if (gl_FragCoord.x >= _718_fa_stereo_px.x)\n        {\n            _6936 = _718_fa_stereo_px.x;\n        }\n        else\n        {\n            _6936 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_6936, 0.0f);\n        _6926 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _6926 = 0.5f;\n    }\n    c = floor((c * _6921) + _6926.xxx) / _6921.xxx;\n    if (_6911)\n    {\n        float3 param_2 = c;\n        float3 _6966 = fa_srgb_to_linear(param_2);\n        c = _6966;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11781 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11781 = -_11781;\n    }\n    float2 param = fa_uv;\n    float2 _11213 = fa_retro_uv(param);\n    bool _11220 = _718_fa_stereo_px.x > 0.0f;\n    bool _11228;\n    if (_11220)\n    {\n        _11228 = gl_FragCoord.x >= _718_fa_stereo_px.x;\n    }\n    else\n    {\n        _11228 = _11220;\n    }\n    float4 _11229;\n    if (_11228)\n    {\n        _11229 = _718_fa_camera_pos_r;\n    }\n    else\n    {\n        _11229 = _718_fa_camera_pos;\n    }\n    float3 _11241 = normalize(_11229.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11794 = { fa_world_pos, _11781, fa_world_tangent, _11213, fa_vertex_color, _11241, gl_FrontFacing };\n    SurfaceInput param_2 = _11794;\n    Surface _11249 = fa_standard_surface(param_2);\n    float3 _11812 = _11249.albedo;\n    float _11813 = _11249.alpha;\n    float3 _11814 = _11249.normal;\n    float _11815 = _11249.metallic;\n    float _11816 = _11249.roughness;\n    float _11817 = _11249.occlusion;\n    float3 _11818 = _11249.emission;\n    float _11819 = _11249.clearcoat;\n    float _11820 = _11249.clearcoat_roughness;\n    float3 _11821 = _11249.sheen_color;\n    float _11822 = _11249.sheen_roughness;\n    float _11823 = _11249.anisotropy;\n    float _11824 = _11249.anisotropy_rotation;\n    float _11825 = _11249.specular;\n    float _11826 = _11249.ior;\n    float3 _11827 = _11249.specular_color;\n    float _11828 = _11249.transmission;\n    float _11829 = _11249.thickness;\n    float3 _11830 = _11249.attenuation_color;\n    float _11831 = _11249.attenuation_distance;\n    float _11832 = _11249.hair;\n    float _11833 = _11249.hair_shift;\n    float _11834 = _11249.hair_secondary_shift;\n    float3 _11835 = _11249.hair_secondary_color;\n    float _11836 = _11249.hair_wrap;\n    float2 _11837 = _11249.hair_flow;\n    SurfaceInput _11802 = { fa_world_pos, _11781, fa_world_tangent, _11213, fa_vertex_color, _11241, gl_FrontFacing };\n    SurfaceInput param_3 = _11802;\n    Surface param_4 = _11249;\n    surface(param_3, param_4);\n    _11812 = param_4.albedo;\n    _11813 = param_4.alpha;\n    _11814 = param_4.normal;\n    _11815 = param_4.metallic;\n    _11816 = param_4.roughness;\n    _11817 = param_4.occlusion;\n    _11818 = param_4.emission;\n    _11819 = param_4.clearcoat;\n    _11820 = param_4.clearcoat_roughness;\n    _11821 = param_4.sheen_color;\n    _11822 = param_4.sheen_roughness;\n    _11823 = param_4.anisotropy;\n    _11824 = param_4.anisotropy_rotation;\n    _11825 = param_4.specular;\n    _11826 = param_4.ior;\n    _11827 = param_4.specular_color;\n    _11828 = param_4.transmission;\n    _11829 = param_4.thickness;\n    _11830 = param_4.attenuation_color;\n    _11831 = param_4.attenuation_distance;\n    _11832 = param_4.hair;\n    _11833 = param_4.hair_shift;\n    _11834 = param_4.hair_secondary_shift;\n    _11835 = param_4.hair_secondary_color;\n    _11836 = param_4.hair_wrap;\n    _11837 = param_4.hair_flow;\n    if (_718_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _11943 = { _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837 };\n        Surface param_6 = _11943;\n        fa_ground_blend(param_5, param_6);\n        _11812 = param_6.albedo;\n        _11813 = param_6.alpha;\n        _11814 = param_6.normal;\n        _11815 = param_6.metallic;\n        _11816 = param_6.roughness;\n        _11817 = param_6.occlusion;\n        _11818 = param_6.emission;\n        _11819 = param_6.clearcoat;\n        _11820 = param_6.clearcoat_roughness;\n        _11821 = param_6.sheen_color;\n        _11822 = param_6.sheen_roughness;\n        _11823 = param_6.anisotropy;\n        _11824 = param_6.anisotropy_rotation;\n        _11825 = param_6.specular;\n        _11826 = param_6.ior;\n        _11827 = param_6.specular_color;\n        _11828 = param_6.transmission;\n        _11829 = param_6.thickness;\n        _11830 = param_6.attenuation_color;\n        _11831 = param_6.attenuation_distance;\n        _11832 = param_6.hair;\n        _11833 = param_6.hair_shift;\n        _11834 = param_6.hair_secondary_shift;\n        _11835 = param_6.hair_secondary_color;\n        _11836 = param_6.hair_wrap;\n        _11837 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _11781;\n    float3 param_9 = _11812;\n    float3 param_10 = _11814;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _11812 = param_9;\n    _11814 = param_10;\n    if (_718_fa_emissive.w < 0.5f)\n    {\n        Surface _11996 = { _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837 };\n        Surface param_11 = _11996;\n        float3 param_12 = _11781;\n        fa_apply_weather(param_11, param_12);\n        _11812 = param_11.albedo;\n        _11813 = param_11.alpha;\n        _11814 = param_11.normal;\n        _11815 = param_11.metallic;\n        _11816 = param_11.roughness;\n        _11817 = param_11.occlusion;\n        _11818 = param_11.emission;\n        _11819 = param_11.clearcoat;\n        _11820 = param_11.clearcoat_roughness;\n        _11821 = param_11.sheen_color;\n        _11822 = param_11.sheen_roughness;\n        _11823 = param_11.anisotropy;\n        _11824 = param_11.anisotropy_rotation;\n        _11825 = param_11.specular;\n        _11826 = param_11.ior;\n        _11827 = param_11.specular_color;\n        _11828 = param_11.transmission;\n        _11829 = param_11.thickness;\n        _11830 = param_11.attenuation_color;\n        _11831 = param_11.attenuation_distance;\n        _11832 = param_11.hair;\n        _11833 = param_11.hair_shift;\n        _11834 = param_11.hair_secondary_shift;\n        _11835 = param_11.hair_secondary_color;\n        _11836 = param_11.hair_wrap;\n        _11837 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_718_fa_emissive.w > 0.5f)\n    {\n        result = _11812;\n    }\n    else\n    {\n        float3 _11312 = _11814;\n        float3 _11313 = normalize(_11312);\n        bool _11319 = _718_fa_pv.y > 0.5f;\n        bool _11325;\n        if (_11319)\n        {\n            _11325 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11325 = _11319;\n        }\n        if (_11325)\n        {\n            float3 param_13 = _11313;\n            float3 param_14 = _11241;\n            fa_pv_apply(param_13, param_14);\n        }\n        _11814 = _11313;\n        float3 param_15 = _11313;\n        float3 lit = (fa_indirect_diffuse(param_15) * _11812) * _11817;\n        int _11348 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _11348; ln++)\n        {\n            int param_16 = ln;\n            int _11361 = fa_cl_light(param_16);\n            int param_17 = _11361;\n            if (fa_baked_keep(param_17) <= 0.0f)\n            {\n                continue;\n            }\n            int param_18 = _11361;\n            float3 param_19 = fa_world_pos;\n            float3 param_20 = _11781;\n            float3 param_21 = _11781;\n            float3 param_22 = _11781;\n            bool param_23 = true;\n            LightSample _11382 = fa_light_shadowed(param_18, param_19, param_20, param_21, param_22, param_23);\n            SurfaceInput _11810 = { fa_world_pos, _11781, fa_world_tangent, _11213, fa_vertex_color, _11241, gl_FrontFacing };\n            SurfaceInput param_24 = _11810;\n            Surface _12049 = { _11812, _11813, _11814, _11815, _11816, _11817, _11818, _11819, _11820, _11821, _11822, _11823, _11824, _11825, _11826, _11827, _11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837 };\n            Surface param_25 = _12049;\n            LightSample param_26 = _11382;\n            lit += light(param_24, param_25, param_26);\n        }\n        result = lit;\n    }\n    float3 _11397 = result;\n    float3 _11398 = _11397 + _11818;\n    result = _11398;\n    float3 param_27 = _11398;\n    float3 param_28 = fa_world_pos;\n    float3 _11404 = fa_shadow_debug(param_27, param_28);\n    result = _11404;\n    float3 param_29 = _11404;\n    result = fa_pv_debug(param_29);\n    bool _11410 = _718_fa_fog.w > 0.0f;\n    bool _11417;\n    if (!_11410)\n    {\n        _11417 = _718_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11417 = _11410;\n    }\n    if (_11417)\n    {\n        bool _11433;\n        if (_11220)\n        {\n            _11433 = gl_FragCoord.x >= _718_fa_stereo_px.x;\n        }\n        else\n        {\n            _11433 = _11220;\n        }\n        float4 _11434;\n        if (_11433)\n        {\n            _11434 = _718_fa_camera_pos_r;\n        }\n        else\n        {\n            _11434 = _718_fa_camera_pos;\n        }\n        float3 _11444 = fa_world_pos - _11434.xyz;\n        float _11450 = dot(_11444, _718_fa_fog_c.xyz);\n        bool _11454 = _718_fa_fog_c.w > 0.5f;\n        float _11455;\n        if (_11454)\n        {\n            _11455 = _11450;\n        }\n        else\n        {\n            _11455 = length(_11444);\n        }\n        float _11467 = _11455 - _718_fa_fog_b.x;\n        if (_11467 > 0.0f)\n        {\n            float _11476 = _718_fa_fog.w * _11467;\n            float tau = _11476 * _11476;\n            if (_718_fa_fog_b.y > 0.0f)\n            {\n                float _11492;\n                if (_11454)\n                {\n                    _11492 = fa_world_pos.y - (_718_fa_fog_c.y * _11450);\n                }\n                else\n                {\n                    bool _11512;\n                    if (_11220)\n                    {\n                        _11512 = gl_FragCoord.x >= _718_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11512 = _11220;\n                    }\n                    float4 _11513;\n                    if (_11512)\n                    {\n                        _11513 = _718_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11513 = _718_fa_camera_pos;\n                    }\n                    _11492 = _11513.y;\n                }\n                float _11532 = lerp(_11492, fa_world_pos.y, clamp(_718_fa_fog_b.x / _11455, 0.0f, 1.0f));\n                float _11536 = fa_world_pos.y - _11532;\n                float _11541 = _11532 - _718_fa_fog_b.z;\n                float _11546 = fa_world_pos.y - _718_fa_fog_b.z;\n                bool _11549 = _11541 <= 0.0f;\n                bool _11550 = !_11549;\n                bool _11556;\n                if (_11550)\n                {\n                    _11556 = _718_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11556 = _11549;\n                }\n                float _11557;\n                if (_11556)\n                {\n                    _11557 = _718_fa_fog_b.y;\n                }\n                else\n                {\n                    _11557 = _718_fa_fog_b.y * exp(-min(_718_fa_fog_b.w * _11541, 80.0f));\n                }\n                bool _11584;\n                if (_11550)\n                {\n                    _11584 = _718_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11584 = _11549;\n                }\n                float _11585;\n                if (_11584)\n                {\n                    _11585 = _718_fa_fog_b.y * _11541;\n                }\n                else\n                {\n                    _11585 = (_718_fa_fog_b.y * (1.0f - exp(-min(_718_fa_fog_b.w * _11541, 80.0f)))) / _718_fa_fog_b.w;\n                }\n                bool _11610 = _11546 <= 0.0f;\n                bool _11617;\n                if (!_11610)\n                {\n                    _11617 = _718_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11617 = _11610;\n                }\n                float _11618;\n                if (_11617)\n                {\n                    _11618 = _718_fa_fog_b.y * _11546;\n                }\n                else\n                {\n                    _11618 = (_718_fa_fog_b.y * (1.0f - exp(-min(_718_fa_fog_b.w * _11546, 80.0f)))) / _718_fa_fog_b.w;\n                }\n                float _11645;\n                if (abs(_11536) < 0.001000000047497451305389404296875f)\n                {\n                    _11645 = _11557;\n                }\n                else\n                {\n                    _11645 = (_11618 - _11585) / _11536;\n                }\n                tau += (_11467 * max(_11645, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_718_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11455 - _718_fa_retro_b.x) / max(_718_fa_retro_b.y - _718_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _718_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _11693 = fa_tr_blend;\n    float _11697 = max(_11693, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _11697;\n    if (_11697 > 0.0f)\n    {\n        float _11703 = 1.0f - fa_tr_blend;\n        result /= _11703.xxx;\n        _11813 *= _11703;\n    }\n    if (_718_fa_retro.x > 0.0f)\n    {\n        float3 param_30 = result;\n        float3 _11720 = fa_retro_depth(param_30);\n        result = _11720;\n    }\n    fa_frag_color = float4(result, _11813);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_718",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
            "inst_name": "_718",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
            "inst_name": "_718",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
            "inst_name": "_718",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2393",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_6400",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _654_fa_camera_pos : packoffset(c0);\n    float4 _654_fa_ambient : packoffset(c1);\n    float4 _654_fa_base_color : packoffset(c2);\n    float4 _654_fa_emissive : packoffset(c3);\n    float4 _654_fa_model_emissive : packoffset(c4);\n    float4 _654_fa_pbr : packoffset(c5);\n    float4 _654_fa_maps : packoffset(c6);\n    float4 _654_fa_fog : packoffset(c7);\n    float4 _654_fa_fog_b : packoffset(c8);\n    float4 _654_fa_fog_c : packoffset(c9);\n    float4 _654_fa_counts : packoffset(c10);\n    float4 _654_fa_env_sky : packoffset(c11);\n    float4 _654_fa_env_horizon : packoffset(c12);\n    float4 _654_fa_time : packoffset(c13);\n    float4 _654_fa_cl_vpx : packoffset(c14);\n    float4 _654_fa_cl_vpy : packoffset(c15);\n    float4 _654_fa_cl_vpw : packoffset(c16);\n    float4 _654_fa_cl_fwd : packoffset(c17);\n    float4 _654_fa_cl_grid : packoffset(c18);\n    float4 _654_fa_cl_info : packoffset(c19);\n    float4 _654_fa_layers_a : packoffset(c20);\n    float4 _654_fa_layers_b : packoffset(c21);\n    float4 _654_fa_layers_c : packoffset(c22);\n    float4 _654_fa_layers_d : packoffset(c23);\n    float4 _654_fa_ct_a : packoffset(c24);\n    float4 _654_fa_ct_b : packoffset(c25);\n    float4 _654_fa_ct_vpx : packoffset(c26);\n    float4 _654_fa_ct_vpy : packoffset(c27);\n    float4 _654_fa_ct_vpw : packoffset(c28);\n    float4 _654_fa_ct_fwd : packoffset(c29);\n    float4 _654_fa_tr_a : packoffset(c30);\n    float4 _654_fa_tr_b : packoffset(c31);\n    float4 _654_fa_probe_sh[9] : packoffset(c32);\n    float4 _654_fa_atlas : packoffset(c41);\n    float4 _654_fa_rpa_tile : packoffset(c42);\n    float4 _654_fa_rpa_pos : packoffset(c43);\n    float4 _654_fa_rpa_bx : packoffset(c44);\n    float4 _654_fa_rpa_by : packoffset(c45);\n    float4 _654_fa_rpa_bz : packoffset(c46);\n    float4 _654_fa_rpb_tile : packoffset(c47);\n    float4 _654_fa_rpb_pos : packoffset(c48);\n    float4 _654_fa_rpb_bx : packoffset(c49);\n    float4 _654_fa_rpb_by : packoffset(c50);\n    float4 _654_fa_rpb_bz : packoffset(c51);\n    float4 _654_fa_gi : packoffset(c52);\n    float4 _654_fa_gi_px : packoffset(c53);\n    float4 _654_fa_pv : packoffset(c54);\n    float4 _654_fa_retro : packoffset(c55);\n    float4 _654_fa_retro_b : packoffset(c56);\n    float4 _654_fa_layers_e : packoffset(c57);\n    float4 _654_fa_layers_f : packoffset(c58);\n    float4 _654_fa_leaf_a : packoffset(c59);\n    float4 _654_fa_leaf_b : packoffset(c60);\n    float4 _654_fa_weather : packoffset(c61);\n    float4 _654_fa_weather2 : packoffset(c62);\n    float4 _654_fa_vt[5] : packoffset(c63);\n    float4 _654_fa_weather3 : packoffset(c68);\n    float4 _654_fa_weather4 : packoffset(c69);\n    float4 _654_fa_camera_pos_r : packoffset(c70);\n    float4 _654_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _660;\n    if (_654_fa_retro_b.z > 0.5f)\n    {\n        _660 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _660 = uv;\n    }\n    return _660;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0f)\n    {\n        _201 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    float4 _220 = fa_vt_texel(param);\n    float2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    float2 _244 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _247 = frac(uv);\n    float2 _262 = min(floor((_247 * _244) * 0.0078125f.xx), ceil(_244 * 0.0078125f.xx) - 1.0f.xx);\n    int _278 = (int(_225.x) + (int(_262.y) * int(_225.y))) + int(_262.x);\n    int param_1 = (_213 + 8) + (_278 >> 2);\n    float4 _287 = fa_vt_texel(param_1);\n    int _291 = _278 & 3;\n    float _295;\n    if (_291 == 0)\n    {\n        _295 = _287.x;\n    }\n    else\n    {\n        float _303;\n        if (_291 == 1)\n        {\n            _303 = _287.y;\n        }\n        else\n        {\n            float _311;\n            if (_291 == 2)\n            {\n                _311 = _287.z;\n            }\n            else\n            {\n                _311 = _287.w;\n            }\n            _303 = _311;\n        }\n        _295 = _303;\n    }\n    float _325 = max(_295 - 1.0f, 0.0f);\n    float _330 = floor(_325 * 0.000244140625f);\n    float _335 = _325 - (_330 * 4096.0f);\n    float _340 = floor(_335 * 0.015625f);\n    float2 _356 = max(floor(info.yz * exp2(-_330)), 1.0f.xx);\n    return float4((((float2(_335 - (_340 * 64.0f), _340) * 136.0f) + 4.0f.xx) + clamp((_247 * _356) - (min(floor(_262 * exp2(float(level) - _330)), ceil(_356 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _356 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _413 = dx * info.yz;\n    float2 _418 = dy * info.yz;\n    float _422 = dot(_413, _413);\n    float _426 = dot(_418, _418);\n    float _448 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _459 = clamp((0.5f * log2(max(max(min(_422, _426), max(_422, _426) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _448);\n    float _462 = floor(_459);\n    weight = _459 - _462;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_462);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_462 + 1.0f, _448));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _489 = dx * tap.zw;\n    float2 _494 = dy * tap.zw;\n    float _502 = max(length(_489), length(_494)) * side;\n    float _506;\n    if (_502 > 4.0f)\n    {\n        _506 = 4.0f / _502;\n    }\n    else\n    {\n        _506 = 1.0f;\n    }\n    return float4(_489 * _506, _494 * _506);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _548 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _554 = min(_548, 128.0f.xx - _548);\n    float3 _569 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _579 = (min(_554.x, _554.y) < 2.0f).xxx;\n    return float4(float3(_579.x ? 0.0f.xxx.x : _569.x, _579.y ? 0.0f.xxx.y : _569.y, _579.z ? 0.0f.xxx.z : _569.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _636 = fa_linear_to_srgb(param);\n        c = _636;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _644 = fa_srgb_to_linear(param_1);\n            c = _644;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _687 = ddx(i.uv);\n    float2 _691 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_654_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _654_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _687;\n        float2 param_3 = _691;\n        float param_4 = _654_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _687;\n        float2 param_9 = _691;\n        float4 param_10 = param_5;\n        float param_11 = _654_fa_vt[0].w;\n        float4 _733 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _687;\n        float2 param_13 = _691;\n        float4 param_14 = param_6;\n        float param_15 = _654_fa_vt[0].w;\n        float4 _744 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _733.xy, _733.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _744.xy, _744.zw), param_7.xxxx);\n        if (_654_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _654_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_19 = _654_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _803 = fa_tex_fix(param_21, param_22);\n    float4 _1963 = base_t;\n    _1963.x = _803.x;\n    _1963.y = _803.y;\n    _1963.z = _803.z;\n    base_t = _1963;\n    float4 _818 = (_1963 * _654_fa_base_color) * i.vertex_color;\n    float3 _1895 = i.world_normal;\n    float2 _1918 = 0.0f.xx;\n    if (_654_fa_maps.z > 0.5f)\n    {\n        float2 _840 = ddx(i.uv);\n        float2 _844 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_654_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _654_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _840;\n            float2 param_26 = _844;\n            float param_27 = _654_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _840;\n            float2 param_32 = _844;\n            float4 param_33 = param_28;\n            float param_34 = _654_fa_vt[1].w;\n            float4 _883 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _840;\n            float2 param_36 = _844;\n            float4 param_37 = param_29;\n            float param_38 = _654_fa_vt[1].w;\n            float4 _894 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _883.xy, _883.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _894.xy, _894.zw), param_30.xxxx);\n            if (_654_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _654_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n        }\n        float param_42 = _654_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _953 = fa_tex_fix(param_44, param_45);\n        float3 m = (_953 * 2.0f) - 1.0f.xxx;\n        bool _960 = _654_fa_layers_f.w > 0.5f;\n        bool _967;\n        if (_960)\n        {\n            _967 = _654_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _967 = _960;\n        }\n        if (_967)\n        {\n            _1918 = m.xy;\n        }\n        else\n        {\n            float3 _976 = m;\n            float2 _978 = _976.xy * _654_fa_maps.x;\n            float3 _1972 = _976;\n            _1972.x = _978.x;\n            _1972.y = _978.y;\n            m = _1972;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1972;\n            _1895 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _992 = ddx(i.uv);\n    float2 _996 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_654_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _654_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _992;\n        float2 param_51 = _996;\n        float param_52 = _654_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _992;\n        float2 param_57 = _996;\n        float4 param_58 = param_53;\n        float param_59 = _654_fa_vt[2].w;\n        float4 _1035 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _992;\n        float2 param_61 = _996;\n        float4 param_62 = param_54;\n        float param_63 = _654_fa_vt[2].w;\n        float4 _1046 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1035.xy, _1035.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1046.xy, _1046.zw), param_55.xxxx);\n        if (_654_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _654_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_67 = _654_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1104 = fa_tex_fix(param_69, param_70);\n    float4 _1976 = mrt;\n    _1976.x = _1104.x;\n    _1976.y = _1104.y;\n    _1976.z = _1104.z;\n    mrt = _1976;\n    float2 _1130 = ddx(i.uv);\n    float2 _1134 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_654_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _654_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1130;\n        float2 param_74 = _1134;\n        float param_75 = _654_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1130;\n        float2 param_80 = _1134;\n        float4 param_81 = param_76;\n        float param_82 = _654_fa_vt[3].w;\n        float4 _1173 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1130;\n        float2 param_84 = _1134;\n        float4 param_85 = param_77;\n        float param_86 = _654_fa_vt[3].w;\n        float4 _1184 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1173.xy, _1173.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1184.xy, _1184.zw), param_78.xxxx);\n        if (_654_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _654_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_90 = _654_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1244 = fa_tex_fix(param_92, param_93);\n    float2 _1256 = ddx(i.uv);\n    float2 _1260 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_654_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _654_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1256;\n        float2 param_97 = _1260;\n        float param_98 = _654_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1256;\n        float2 param_103 = _1260;\n        float4 param_104 = param_99;\n        float param_105 = _654_fa_vt[4].w;\n        float4 _1299 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1256;\n        float2 param_107 = _1260;\n        float4 param_108 = param_100;\n        float param_109 = _654_fa_vt[4].w;\n        float4 _1310 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1299.xy, _1299.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1310.xy, _1310.zw), param_101.xxxx);\n        if (_654_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _654_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    if (_654_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _654_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1380 = fa_tex_fix(param_115, param_116);\n    float _1900 = _654_fa_layers_a.x;\n    float _1901 = _654_fa_layers_a.y;\n    float _1904 = _654_fa_layers_a.z;\n    float _1903 = _654_fa_layers_b.w;\n    float _1906 = _654_fa_layers_c.x;\n    if (_654_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_654_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1900 *= _1244.y;\n            _1901 *= _1244.z;\n            _1903 *= occ_t.w;\n        }\n        if (_654_fa_layers_c.z > 1.5f)\n        {\n            _1904 *= mrt.x;\n            _1906 *= mrt.w;\n        }\n    }\n    Surface _1945 = { _818.xyz, _818.w, _1895, clamp(_654_fa_pbr.x * _1104.z, 0.0f, 1.0f), clamp(_654_fa_pbr.y * _1104.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_654_fa_maps.y * (_1244.x - 1.0f)), _654_fa_emissive.xyz + (_654_fa_model_emissive.xyz * _1380), _1900, _1901, _654_fa_layers_b.xyz, _1903, _1904, _654_fa_layers_a.w, _1906, _654_fa_layers_c.y, _654_fa_layers_d.xyz, _654_fa_tr_a.x, _654_fa_tr_a.y, _654_fa_tr_b.xyz, _654_fa_tr_a.z, _654_fa_layers_e.x, _654_fa_layers_e.y, _654_fa_layers_e.z, _654_fa_layers_f.xyz, _654_fa_layers_e.w, _1918 };\n    return _1945;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1766 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1766 = -_1766;\n    }\n    float2 param = fa_uv;\n    float2 _1548 = fa_retro_uv(param);\n    bool _1556 = _654_fa_stereo_px.x > 0.0f;\n    bool _1564;\n    if (_1556)\n    {\n        _1564 = gl_FragCoord.x >= _654_fa_stereo_px.x;\n    }\n    else\n    {\n        _1564 = _1556;\n    }\n    float4 _1565;\n    if (_1564)\n    {\n        _1565 = _654_fa_camera_pos_r;\n    }\n    else\n    {\n        _1565 = _654_fa_camera_pos;\n    }\n    float3 _1578 = normalize(_1565.xyz - fa_world_pos);\n    SurfaceInput _1779 = { fa_world_pos, _1766, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing };\n    SurfaceInput param_1 = _1779;\n    SurfaceInput _1787 = { fa_world_pos, _1766, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing };\n    SurfaceInput param_2 = _1787;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1593 = normalize(param_3.normal);\n    float3 _1608 = normalize(float3(dot(fa_pre_r0, _1593), dot(fa_pre_r1, _1593), dot(fa_pre_r2, _1593)));\n    float _1620 = _1608.z;\n    float2 e = _1608.xy / ((abs(_1608.x) + abs(_1608.y)) + abs(_1620)).xx;\n    if (_1620 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1663 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1670;\n    if (_1663)\n    {\n        _1670 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    if (_1670)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
