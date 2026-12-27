{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6075[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _11020 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _684_fa_camera_pos : packoffset(c0);\n    float4 _684_fa_ambient : packoffset(c1);\n    float4 _684_fa_base_color : packoffset(c2);\n    float4 _684_fa_emissive : packoffset(c3);\n    float4 _684_fa_model_emissive : packoffset(c4);\n    float4 _684_fa_pbr : packoffset(c5);\n    float4 _684_fa_maps : packoffset(c6);\n    float4 _684_fa_fog : packoffset(c7);\n    float4 _684_fa_fog_b : packoffset(c8);\n    float4 _684_fa_fog_c : packoffset(c9);\n    float4 _684_fa_counts : packoffset(c10);\n    float4 _684_fa_env_sky : packoffset(c11);\n    float4 _684_fa_env_horizon : packoffset(c12);\n    float4 _684_fa_time : packoffset(c13);\n    float4 _684_fa_cl_vpx : packoffset(c14);\n    float4 _684_fa_cl_vpy : packoffset(c15);\n    float4 _684_fa_cl_vpw : packoffset(c16);\n    float4 _684_fa_cl_fwd : packoffset(c17);\n    float4 _684_fa_cl_grid : packoffset(c18);\n    float4 _684_fa_cl_info : packoffset(c19);\n    float4 _684_fa_layers_a : packoffset(c20);\n    float4 _684_fa_layers_b : packoffset(c21);\n    float4 _684_fa_layers_c : packoffset(c22);\n    float4 _684_fa_layers_d : packoffset(c23);\n    float4 _684_fa_ct_a : packoffset(c24);\n    float4 _684_fa_ct_b : packoffset(c25);\n    float4 _684_fa_ct_vpx : packoffset(c26);\n    float4 _684_fa_ct_vpy : packoffset(c27);\n    float4 _684_fa_ct_vpw : packoffset(c28);\n    float4 _684_fa_ct_fwd : packoffset(c29);\n    float4 _684_fa_tr_a : packoffset(c30);\n    float4 _684_fa_tr_b : packoffset(c31);\n    float4 _684_fa_probe_sh[9] : packoffset(c32);\n    float4 _684_fa_atlas : packoffset(c41);\n    float4 _684_fa_rpa_tile : packoffset(c42);\n    float4 _684_fa_rpa_pos : packoffset(c43);\n    float4 _684_fa_rpa_bx : packoffset(c44);\n    float4 _684_fa_rpa_by : packoffset(c45);\n    float4 _684_fa_rpa_bz : packoffset(c46);\n    float4 _684_fa_rpb_tile : packoffset(c47);\n    float4 _684_fa_rpb_pos : packoffset(c48);\n    float4 _684_fa_rpb_bx : packoffset(c49);\n    float4 _684_fa_rpb_by : packoffset(c50);\n    float4 _684_fa_rpb_bz : packoffset(c51);\n    float4 _684_fa_gi : packoffset(c52);\n    float4 _684_fa_gi_px : packoffset(c53);\n    float4 _684_fa_retro : packoffset(c54);\n    float4 _684_fa_retro_b : packoffset(c55);\n    float4 _684_fa_layers_e : packoffset(c56);\n    float4 _684_fa_layers_f : packoffset(c57);\n    float4 _684_fa_leaf_a : packoffset(c58);\n    float4 _684_fa_leaf_b : packoffset(c59);\n    float4 _684_fa_weather : packoffset(c60);\n    float4 _684_fa_weather2 : packoffset(c61);\n    float4 _684_fa_weather3 : packoffset(c62);\n    float4 _684_fa_weather4 : packoffset(c63);\n    float4 _684_fa_camera_pos_r : packoffset(c64);\n    float4 _684_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2372_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2372_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2372_fa_shadow_info[4] : packoffset(c20);\n    float4 _2372_fa_shadow_split : packoffset(c24);\n    float4 _2372_fa_shadow_cfg : packoffset(c25);\n    float4 _2372_fa_shadow_bias : packoffset(c26);\n    float4 _2372_fa_shadow_eye : packoffset(c27);\n    float4 _2372_fa_shadow_fwd : packoffset(c28);\n    float4 _2372_fa_shadow_lcfg : packoffset(c29);\n    float4 _2372_fa_vsm_win[12] : packoffset(c30);\n    float4 _2372_fa_vsm_ax : packoffset(c42);\n    float4 _2372_fa_vsm_ay : packoffset(c43);\n    float4 _2372_fa_vsm_az : packoffset(c44);\n    float4 _2372_fa_vsm_sel : packoffset(c45);\n    float4 _2372_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7459_dark : packoffset(c0);\n    float _7459_fa_pad0 : packoffset(c0.y);\n    float _7459_fa_pad1 : packoffset(c0.z);\n    float _7459_fa_pad2 : packoffset(c0.w);\n    float _7459_skyAmount : packoffset(c1);\n    float _7459_fa_pad3 : packoffset(c1.y);\n    float _7459_fa_pad4 : packoffset(c1.z);\n    float _7459_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7536;\n    if (_684_fa_retro_b.z > 0.5f)\n    {\n        _7536 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7536 = uv;\n    }\n    return _7536;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1634 = _684_fa_cl_info.x < 0.0f;\n    bool _1641;\n    if (!_1634)\n    {\n        _1641 = _684_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1641 = _1634;\n    }\n    bool _1649;\n    if (!_1641)\n    {\n        _1649 = _684_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1649 = _1641;\n    }\n    bool _1656;\n    if (!_1649)\n    {\n        _1656 = _684_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1656 = _1649;\n    }\n    bool _1663;\n    if (!_1656)\n    {\n        _1663 = _684_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1663 = _1656;\n    }\n    if (_1663)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1673 = float4(world_pos, 1.0f);\n    float _1679 = dot(_684_fa_cl_vpw, _1673);\n    if (!(_1679 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1701 = float2(dot(_684_fa_cl_vpx, _1673), dot(_684_fa_cl_vpy, _1673)) / _1679.xx;\n    int _1705 = int(_684_fa_cl_grid.x);\n    int _1709 = int(_684_fa_cl_grid.y);\n    int param = (int(_684_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_684_fa_cl_fwd.xyz, world_pos) + _684_fa_cl_fwd.w, _684_fa_cl_grid.w) / _684_fa_cl_grid.w) * _684_fa_cl_grid.z)), 0, int(_684_fa_cl_info.y) - 1) * _1709) + clamp(int(floor(((_1701.y * 0.5f) + 0.5f) * _684_fa_cl_grid.y)), 0, _1709 - 1)) * _1705)) + clamp(int(floor(((_1701.x * 0.5f) + 0.5f) * _684_fa_cl_grid.x)), 0, _1705 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1785 = fa_cluster_texel(param);\n    return int2(int(_1785.x), int(_1785.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7068 = dot(_684_fa_ct_fwd.xyz, world_pos) + _684_fa_ct_fwd.w;\n    float _7071 = fwidth(_7068);\n    bool _7074 = _684_fa_ct_b.y > 0.5f;\n    bool _7081;\n    if (!_7074)\n    {\n        _7081 = _684_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7081 = _7074;\n    }\n    if (_7081)\n    {\n        fa_rt_slope = min(1.5f * _7071, 0.100000001490116119384765625f * _7068);\n    }\n    fa_cl_ndir = int(_684_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7096 = fa_cluster_lookup(param);\n    fa_cl_slot = _7096.x;\n    fa_cl_local = _7096.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7520 = fa_linear_to_srgb(param);\n        c = _7520;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7528 = fa_srgb_to_linear(param_1);\n            c = _7528;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _490;\n    if (i.front_facing)\n    {\n        _490 = i.world_normal;\n    }\n    else\n    {\n        _490 = -i.world_normal;\n    }\n    float3 _514 = normalize(i.world_tangent.xyz - (_490 * dot(_490, i.world_tangent.xyz)));\n    float3 _542 = normalize(((_514 * m.x) + ((cross(_490, _514) * i.world_tangent.w) * m.y)) + (_490 * m.z));\n    float3 _545;\n    if (i.front_facing)\n    {\n        _545 = _542;\n    }\n    else\n    {\n        _545 = -_542;\n    }\n    return _545;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _684_fa_env_horizon.w);\n    float param = _684_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _7682 = fa_tex_fix(param_2, param_3);\n    float4 _10918 = base_t;\n    _10918.x = _7682.x;\n    _10918.y = _7682.y;\n    _10918.z = _7682.z;\n    base_t = _10918;\n    float4 _7696 = (_10918 * _684_fa_base_color) * i.vertex_color;\n    float3 _10626 = i.world_normal;\n    float2 _10649 = 0.0f.xx;\n    if (_684_fa_maps.z > 0.5f)\n    {\n        float param_4 = _684_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _684_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _7731 = fa_tex_fix(param_6, param_7);\n        float3 m = (_7731 * 2.0f) - 1.0f.xxx;\n        bool _7738 = _684_fa_layers_f.w > 0.5f;\n        bool _7745;\n        if (_7738)\n        {\n            _7745 = _684_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _7745 = _7738;\n        }\n        if (_7745)\n        {\n            _10649 = m.xy;\n        }\n        else\n        {\n            float3 _7754 = m;\n            float2 _7756 = _7754.xy * _684_fa_maps.x;\n            float3 _10926 = _7754;\n            _10926.x = _7756.x;\n            _10926.y = _7756.y;\n            m = _10926;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _10926;\n            _10626 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _684_fa_env_horizon.w);\n    float param_10 = _684_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _7786 = fa_tex_fix(param_12, param_13);\n    float4 _10929 = mrt;\n    _10929.x = _7786.x;\n    _10929.y = _7786.y;\n    _10929.z = _7786.z;\n    mrt = _10929;\n    float4 _7816 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _684_fa_env_horizon.w);\n    float param_14 = _684_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _7816.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _7827 = fa_tex_fix(param_16, param_17);\n    float param_18 = _684_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _684_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _7859 = fa_tex_fix(param_20, param_21);\n    float _10631 = _684_fa_layers_a.x;\n    float _10632 = _684_fa_layers_a.y;\n    float _10635 = _684_fa_layers_a.z;\n    float _10634 = _684_fa_layers_b.w;\n    float _10637 = _684_fa_layers_c.x;\n    if (_684_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_684_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10631 *= _7827.y;\n            _10632 *= _7827.z;\n            _10634 *= _7816.w;\n        }\n        if (_684_fa_layers_c.z > 1.5f)\n        {\n            _10635 *= mrt.x;\n            _10637 *= mrt.w;\n        }\n    }\n    Surface _10676 = { _7696.xyz, _7696.w, _10626, clamp(_684_fa_pbr.x * _7786.z, 0.0f, 1.0f), clamp(_684_fa_pbr.y * _7786.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_684_fa_maps.y * (_7827.x - 1.0f)), _684_fa_emissive.xyz + (_684_fa_model_emissive.xyz * _7859), _10631, _10632, _684_fa_layers_b.xyz, _10634, _10635, _684_fa_layers_a.w, _10637, _684_fa_layers_c.y, _684_fa_layers_d.xyz, _684_fa_tr_a.x, _684_fa_tr_a.y, _684_fa_tr_b.xyz, _684_fa_tr_a.z, _684_fa_layers_e.x, _684_fa_layers_e.y, _684_fa_layers_e.z, _684_fa_layers_f.xyz, _684_fa_layers_e.w, _10649 };\n    return _10676;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1865 = rect.zw - rect.xy;\n    float2 _1869 = _1865 * atlas;\n    float2 _1873 = ddx * _1869;\n    float2 _1877 = ddy * _1869;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1865), clamp(0.5f * log2(max(max(dot(_1873, _1873), dot(_1877, _1877)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1910 = _684_fa_counts.y < 0.5f;\n    bool _1917;\n    if (!_1910)\n    {\n        _1917 = _684_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1917 = _1910;\n    }\n    if (_1917)\n    {\n        return;\n    }\n    float3 _1923 = ddx(world_pos);\n    float3 _1926 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1930 = fa_cluster_texel(param);\n    int _1934 = int(_1930.w);\n    if (_1934 < 1)\n    {\n        return;\n    }\n    int _1944 = int(_684_fa_counts.y + 0.5f);\n    int param_1 = _1944;\n    float4 _1948 = fa_light_texel(param_1);\n    float2 _1951 = _1948.yz;\n    int _1955 = int(_1948.w);\n    int param_2 = _1944 + 1;\n    float4 _1960 = fa_light_texel(param_2);\n    float _1961 = _1960.x;\n    int _1967 = int(_684_fa_counts.w + 0.5f) - 1;\n    int _1971 = int(_1930.z);\n    float3 _2236;\n    for (int k = 0; k < _1934; k++)\n    {\n        int _1984 = _1971 + k;\n        int param_3 = _1955 + (_1984 >> 2);\n        int _2001 = (_1944 + 2) + (int(fa_light_texel(param_3)[_1984 & 3]) * 7);\n        int param_4 = _2001 + 6;\n        float4 _2006 = fa_light_texel(param_4);\n        if (((int(_2006.w + 0.5f) >> _1967) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2001;\n        float4 _2021 = fa_light_texel(param_5);\n        int param_6 = _2001 + 1;\n        float4 _2026 = fa_light_texel(param_6);\n        int param_7 = _2001 + 2;\n        float4 _2031 = fa_light_texel(param_7);\n        float3 _2034 = _2021.xyz;\n        float _2039 = dot(_2034, world_pos) + _2021.w;\n        float3 _2041 = _2026.xyz;\n        float _2046 = dot(_2041, world_pos) + _2026.w;\n        float3 _2048 = _2031.xyz;\n        float _2053 = dot(_2048, world_pos) + _2031.w;\n        bool _2058 = abs(_2039) > 0.5f;\n        bool _2066;\n        if (!_2058)\n        {\n            _2066 = abs(_2046) > 0.5f;\n        }\n        else\n        {\n            _2066 = _2058;\n        }\n        bool _2074;\n        if (!_2066)\n        {\n            _2074 = abs(_2053) > 0.5f;\n        }\n        else\n        {\n            _2074 = _2066;\n        }\n        if (_2074)\n        {\n            continue;\n        }\n        float _2089 = clamp(dot(geo_normal, normalize(_2048)) * _2006.z, 0.0f, 1.0f);\n        if (_2089 <= 0.0f)\n        {\n            continue;\n        }\n        float _2109 = (clamp((0.5f - abs(_2053)) * 10.0f, 0.0f, 1.0f) * _2089) * _2006.x;\n        float2 _2117 = float2(_2039 + 0.5f, 0.5f - _2046);\n        float2 _2127 = float2(dot(_2034, _1923), dot(_2041, _1923));\n        float2 _2137 = float2(dot(_2034, _1926), dot(_2041, _1926));\n        int param_8 = _2001 + 5;\n        float4 _2142 = fa_light_texel(param_8);\n        int param_9 = _2001 + 3;\n        float4 _2147 = fa_light_texel(param_9);\n        int param_10 = _2001 + 4;\n        float4 _2152 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2142.xyz;\n        bool _2162 = _2147.z > _2147.x;\n        if (_2162)\n        {\n            float4 param_11 = _2147;\n            float2 param_12 = _2117;\n            float2 param_13 = _1951;\n            float2 param_14 = _2127;\n            float2 param_15 = _2137;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1961 > 0.5f) && (_1961 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2188 = fa_dc_to_linear(param_16);\n                float4 _10727 = tx;\n                _10727.x = _2188.x;\n                _10727.y = _2188.y;\n                _10727.z = _2188.z;\n                tx = _10727;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2109 * tex_a) * _2142.w, 0.0f, 1.0f).xxx);\n        if (_2152.z > _2152.x)\n        {\n            float4 param_17 = _2152;\n            float2 param_18 = _2117;\n            float2 param_19 = _1951;\n            float2 param_20 = _2127;\n            float2 param_21 = _2137;\n            float4 _2232 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1961 > 1.5f)\n            {\n                float3 param_22 = _2232.xyz;\n                float3 _2242 = fa_dc_to_srgb(param_22);\n                _2236 = _2242;\n            }\n            else\n            {\n                _2236 = _2232.xyz;\n            }\n            float3 _2251 = (_2236 * 2.0f) - 1.0f.xxx;\n            float2 _2256 = _2251.xy * _2006.y;\n            float3 _2278 = (normalize(_2034) * _2256.x) + (normalize(_2041) * _2256.y);\n            float3 _2281 = normalize(normal);\n            normal = normalize(lerp(_2281, normalize((_2281 * max(_2251.z, 0.0500000007450580596923828125f)) + (_2278 - (_2281 * dot(_2281, _2278)))), clamp(_2109 * (_2162 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _8190 = ix < org.x;\n    bool _8199;\n    if (!_8190)\n    {\n        _8199 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8199 = _8190;\n    }\n    bool _8207;\n    if (!_8199)\n    {\n        _8207 = iz < org.y;\n    }\n    else\n    {\n        _8207 = _8199;\n    }\n    bool _8216;\n    if (!_8207)\n    {\n        _8216 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8216 = _8207;\n    }\n    if (_8216)\n    {\n        return 0.0f;\n    }\n    int _8226 = ((ix & 31) * 32) + (iz & 31);\n    int _8231 = base + (_8226 >> 2);\n    float4 _8242 = fa_light_tex.Load(int3(int2(_8231 & 1023, _8231 >> 10), 0));\n    int _8245 = _8226 & 3;\n    float _8249;\n    if (_8245 == 0)\n    {\n        _8249 = _8242.x;\n    }\n    else\n    {\n        float _8257;\n        if (_8245 == 1)\n        {\n            _8257 = _8242.y;\n        }\n        else\n        {\n            float _8265;\n            if (_8245 == 2)\n            {\n                _8265 = _8242.z;\n            }\n            else\n            {\n                _8265 = _8242.w;\n            }\n            _8257 = _8265;\n        }\n        _8249 = _8257;\n    }\n    return float(y < (_8249 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_684_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _8295 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _8300 = _8295.xz - 0.5f.xx;\n    float2 _8303 = floor(_8300);\n    float2 _8307 = _8300 - _8303;\n    int _8311 = int(_8303.x);\n    int _8315 = int(_8303.y);\n    int _8319 = int(_684_fa_weather3.x);\n    int2 _8327 = int2(int(_684_fa_weather3.y), int(_684_fa_weather3.z));\n    int param = _8311;\n    int param_1 = _8315;\n    float _8335 = _8295.y;\n    float param_2 = _8335;\n    int param_3 = _8319;\n    int2 param_4 = _8327;\n    int _8343 = _8311 + 1;\n    int param_5 = _8343;\n    int param_6 = _8315;\n    float param_7 = _8335;\n    int param_8 = _8319;\n    int2 param_9 = _8327;\n    int _8357 = _8315 + 1;\n    int param_10 = _8311;\n    int param_11 = _8357;\n    float param_12 = _8335;\n    int param_13 = _8319;\n    int2 param_14 = _8327;\n    int param_15 = _8343;\n    int param_16 = _8357;\n    float param_17 = _8335;\n    int param_18 = _8319;\n    int2 param_19 = _8327;\n    float _8387 = _8307.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8387), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8387), _8307.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _684_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _7977 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _7987 = _7977 + dot(_7977, _7977.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_7987.x + _7987.y) * _7987.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8001 = floor(p);\n    float2 _8004 = frac(p);\n    float2 _8012 = (_8004 * _8004) * (3.0f.xx - (_8004 * 2.0f));\n    float2 _8017 = mod(_8001, period.xx);\n    float2 _8024 = mod(_8001 + 1.0f.xx, period.xx);\n    float2 param = _8017;\n    float2 param_1 = float2(_8024.x, _8017.y);\n    float _8036 = _8012.x;\n    float2 param_2 = float2(_8017.x, _8024.y);\n    float2 param_3 = _8024;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8036), lerp(fa_hash21(param_2), fa_hash21(param_3), _8036), _8012.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8079 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8079 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8087 = xz * 3.0f;\n    float2 _8093 = mod(floor(_8087), 3840.0f.xx);\n    float2 param = _8093 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _8111 = frac(_8087) - 0.5f.xx;\n    float2 param_1 = _8093 + 3.0f.xx;\n    float2 param_2 = _8093 + 29.0f.xx;\n    float2 _8129 = _8111 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8093 + 17.0f.xx;\n    float _8141 = frac((_684_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _8144 = length(_8129);\n    float _8149 = _8144 - (_8141 * 0.3499999940395355224609375f);\n    return (_8129 / max(_8144, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_8149 * 70.0f) * (((1.0f - _8141) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_8149)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_8111.x), abs(_8111.y))))) * _8079);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _8403 = clamp(_684_fa_weather.x, 0.0f, 1.0f);\n    float wet = _8403;\n    float _8407 = clamp(_684_fa_weather.y, 0.0f, 1.0f);\n    float snow = _8407;\n    float _8411 = clamp(_684_fa_weather.w, 0.0f, 1.0f);\n    float pud = _8411;\n    if (((_8403 <= 0.0f) && (_8407 <= 0.0f)) && (_8411 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _8429 = 1.0f - fa_shelter(param);\n    float _8431 = wet;\n    float _8432 = _8431 * _8429;\n    wet = _8432;\n    float _8434 = snow;\n    float _8435 = _8434 * _8429;\n    snow = _8435;\n    float _8437 = pud;\n    float _8438 = _8437 * _8429;\n    pud = _8438;\n    if (((_8432 <= 0.0f) && (_8435 <= 0.0f)) && (_8438 <= 0.0f))\n    {\n        return;\n    }\n    float3 _8453 = s.normal;\n    float _8457 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_8453).y);\n    float _8460 = s.metallic;\n    float _8462 = 1.0f - clamp(_8460, 0.0f, 1.0f);\n    float _8466 = 1.0f - _8457;\n    float _8467 = wet * _8466;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _8467) * _8462));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _8467);\n    float _8490 = (0.300000011920928955078125f * _8467) * _8462;\n    if (_8490 > s.clearcoat)\n    {\n        s.clearcoat = _8490;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _8503;\n    if (pud > 0.0f)\n    {\n        _8503 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _8503 = 0.0f;\n    }\n    if (_8503 > 0.0f)\n    {\n        float2 _8521 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _8521 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_8521 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _8555 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _8503) * _8466;\n        if (_8555 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _8555.xxx);\n            float _8570 = clamp(_684_fa_weather2.x, 0.0f, 1.0f);\n            if (_8570 > 0.0f)\n            {\n                float2 param_5 = _8521;\n                float param_6 = _8570;\n                float param_7 = fa_footprint;\n                float2 _8582 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_8582.x, 0.0f, _8582.y) * _8555);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _8555));\n            s.metallic *= (1.0f - _8555);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _8555);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _8555);\n            s.clearcoat = max(s.clearcoat, _8555);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_684_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_8457 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _8466;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _8457);\n    s.clearcoat *= _8466;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _8671 = float(3 << rootLevel);\n    float span = _8671;\n    float3 _8677 = floor(rel / _8671.xxx);\n    bool _8680 = any(bool3(_8677.x < 0.0f.xxx.x, _8677.y < 0.0f.xxx.y, _8677.z < 0.0f.xxx.z));\n    bool _8688;\n    if (!_8680)\n    {\n        _8688 = any(bool3(_8677.x >= dims.x, _8677.y >= dims.y, _8677.z >= dims.z));\n    }\n    else\n    {\n        _8688 = _8680;\n    }\n    if (_8688)\n    {\n        return 0;\n    }\n    int _8708 = int((_8677.x + (dims.x * (_8677.y + (dims.y * _8677.z)))) + 0.5f);\n    int param = base + (_8708 / 4);\n    int code = int(fa_light_texel(param)[_8708 & 3]);\n    float3 org = _8677 * span;\n    int _8726 = rootLevel + 2;\n    for (int k = 0; (k < _8726) && (code > 0); k++)\n    {\n        float _8739 = span;\n        float _8740 = _8739 * 0.5f;\n        span = _8740;\n        float3 _8742 = org;\n        float3 _8747 = step(_8742 + _8740.xxx, rel);\n        org = _8742 + (_8747 * _8740);\n        int _8765 = int(((_8747.x + (2.0f * _8747.y)) + (4.0f * _8747.z)) + 0.5f);\n        int param_1 = (base + code) + (_8765 / 4);\n        code = int(fa_light_texel(param_1)[_8765 & 3]);\n    }\n    int _8782;\n    if (code < 0)\n    {\n        _8782 = -code;\n    }\n    else\n    {\n        _8782 = 0;\n    }\n    return _8782;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5398_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5398_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5359 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5362 = _5359.x;\n    float _5364 = _5359.z;\n    float2 e = float2(_5362, _5364);\n    if (_5359.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5364)) * ((_5362 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5362)) * ((_5364 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _8797 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _8805 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _8813 = fa_light_texel(param_2);\n    float _8817 = max(_8797.w, 9.9999997473787516355514526367188e-05f);\n    float3 _8825 = (fa_world_pos - _8797.xyz) / _8817.xxx;\n    int _8832 = region + int(_8813.x + 0.5f);\n    int param_3 = _8832;\n    float3 param_4 = _8825;\n    float3 param_5 = _8805.xyz;\n    int param_6 = int(_8805.w + 0.5f);\n    int _8846 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_8846 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _8860 = _8825 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _8864 = _8832 + _8846;\n    int param_7 = _8864;\n    float4 _8866 = fa_light_texel(param_7);\n    bool _8870 = _8866.x < 0.0f;\n    int _8873;\n    if (_8870)\n    {\n        _8873 = min(int(_8866.y + 0.5f), 8);\n    }\n    else\n    {\n        _8873 = 1;\n    }\n    float _8889 = 0.3257350027561187744140625f * n.y;\n    float _8893 = 0.3257350027561187744140625f * n.z;\n    float _8897 = 0.3257350027561187744140625f * n.x;\n    float _8905 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _8912 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _8922 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _8929 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _8943 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _8953 = 8 + int(_8813.w);\n    int _8965;\n    float _9100;\n    float _9113;\n    float _9127;\n    for (int i = 0; i < _8873; i++)\n    {\n        if (_8870)\n        {\n            int param_8 = (_8864 + 1) + (i / 4);\n            _8965 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _8965 = _8846;\n        }\n        int _8987 = _8832 + _8965;\n        int param_9 = _8987;\n        float4 _8989 = fa_light_texel(param_9);\n        int _8994 = int(_8989.x + 0.5f);\n        float _8998 = float(1 << _8994);\n        float3 spot = _8825;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_8870)\n        {\n            float3 _9007 = spot;\n            float3 _9009 = _8989.yzw;\n            float3 _9016 = clamp(_9007, _9009, _9009 + (3.0f * _8998).xxx);\n            float _9023 = 1.0f - (length(_9007 - _9016) / _8998);\n            within = _9023;\n            spot = _9016;\n            if (!(_9023 > 0.0f))\n            {\n                continue;\n            }\n            float _9033 = 1.0f - within;\n            pull = within / max(_9033 * _9033, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _8817 * _8998;\n            info.x = float(_8994);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _9056 = _8989.yzw;\n        float3 _9060 = (spot - _9056) / _8998.xxx;\n        float3 _9063 = floor(_9060);\n        float3 _9065 = clamp(_9063, 0.0f.xxx, 2.0f.xxx);\n        float3 _9070 = clamp(_9060 - _9065, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        for (int k = 0; k < _8953; k++)\n        {\n            float _9086 = float(k & 1);\n            float _9090 = float((k >> 1) & 1);\n            float _9094 = float((k >> 2) & 1);\n            if (_9086 > 0.5f)\n            {\n                _9100 = _9070.x;\n            }\n            else\n            {\n                _9100 = 1.0f - _9070.x;\n            }\n            if (_9090 > 0.5f)\n            {\n                _9113 = _9070.y;\n            }\n            else\n            {\n                _9113 = 1.0f - _9070.y;\n            }\n            if (_9094 > 0.5f)\n            {\n                _9127 = _9070.z;\n            }\n            else\n            {\n                _9127 = 1.0f - _9070.z;\n            }\n            float w = (_9100 * _9113) * _9127;\n            float3 _9141 = _9065 + float3(_9086, _9090, _9094);\n            int _9154 = int(((_9141.x + (4.0f * _9141.y)) + (16.0f * _9141.z)) + 0.5f);\n            int param_10 = (_8987 + 1) + (_9154 / 4);\n            int _9168 = int(fa_light_texel(param_10)[_9154 & 3]);\n            if (_9168 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_9168 < 0))\n            {\n                continue;\n            }\n            float2 _9196 = float2(float(_9168 % 102) * 10.0f, 1024.0f + (float(_9168 / 102) * 11.0f));\n            float2 param_11 = _9196 + float2(9.5f, 10.5f);\n            float3 _9218 = ((_8860 - (_9056 + (_9141 * _8998))) * _8817) - fa_gi_fetch(param_11).xyz;\n            float _9221 = length(_9218);\n            if (_9221 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _9230 = _9218 / _9221.xxx;\n                float _9237 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_9230, n)) * 0.5f);\n                w *= (_9237 * _9237);\n                float3 param_12 = _9230;\n                float2 param_13 = (_9196 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                float4 _9254 = fa_gi_fetch(param_13);\n                float _9261 = min(_9221 / _8813.y, 1.0f);\n                float _9264 = _9254.x;\n                if (_9261 > _9264)\n                {\n                    float _9277 = max(_9254.y - (_9264 * _9264), 0.0f);\n                    float _9282 = _9261 - _9264;\n                    float _9291 = _9277 / max(_9277 + (_9282 * _9282), 9.9999999600419720025001879548654e-13f);\n                    w *= ((_9291 * _9291) * _9291);\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _9196 + float2(0.5f, 10.5f);\n            float2 param_15 = _9196 + float2(1.5f, 10.5f);\n            float2 param_16 = _9196 + float2(2.5f, 10.5f);\n            float2 param_17 = _9196 + float2(3.5f, 10.5f);\n            float2 param_18 = _9196 + float2(4.5f, 10.5f);\n            float2 param_19 = _9196 + float2(5.5f, 10.5f);\n            float2 param_20 = _9196 + float2(6.5f, 10.5f);\n            float2 param_21 = _9196 + float2(7.5f, 10.5f);\n            float2 param_22 = _9196 + float2(8.5f, 10.5f);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_15).xyz * _8889)) + (fa_gi_fetch(param_16).xyz * _8893)) + (fa_gi_fetch(param_17).xyz * _8897)) + (fa_gi_fetch(param_18).xyz * _8905)) + (fa_gi_fetch(param_19).xyz * _8912)) + (fa_gi_fetch(param_20).xyz * _8922)) + (fa_gi_fetch(param_21).xyz * _8929)) + (fa_gi_fetch(param_22).xyz * _8943)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _9409 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_9409 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_9409 / total));\n        weights += _9409;\n        if ((!_8870) || (_9409 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_9063, 1.0f.xxx), 2.0f);\n        }\n        if (_8870 && (_9409 > strongest))\n        {\n            strongest = _9409;\n            spacing = _8817 * _8998;\n            info.x = float(_8994);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _8813.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _9487 = int(_684_fa_gi_px.y + 0.5f);\n    int _9492 = int(_684_fa_gi_px.z + 0.5f);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    float spacings[8];\n    float4 found[8];\n    for (int i = 0; (i < _9492) && (i < 8); i++)\n    {\n        int param = _9487;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _9519 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_9519.w > 0.0f))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _9559 = j - 1;\n            found[j] = found[_9559];\n            spacings[j] = spacings[_9559];\n            at = _9559;\n        }\n        found[at] = _9519;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    for (int k = 0; k < used; k++)\n    {\n        float _9604 = left * found[k].w;\n        bool _9607 = !(left > 0.001000000047497451305389404296875f);\n        bool _9614;\n        if (!_9607)\n        {\n            _9614 = !(_9604 > 0.0f);\n        }\n        else\n        {\n            _9614 = _9607;\n        }\n        if (_9614)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _9604);\n        left -= _9604;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0f - left;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _11020;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_684_fa_cl_info.x) + int(_684_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_684_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7036;\n    if (fa_lm.z > 0.5f)\n    {\n        _7036 = 0.0f;\n    }\n    else\n    {\n        _7036 = (1.0f - clamp(_684_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7049 = _7036 < 1.0f;\n    bool _7055;\n    if (_7049)\n    {\n        int param = li;\n        _7055 = fa_light_baked(param);\n    }\n    else\n    {\n        _7055 = _7049;\n    }\n    return _7055 ? _7036 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _862 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _875 = (c - (ru * hx)) - p;\n        float3 _881 = ru * (2.0f * hx);\n        float _887 = max(dot(_881, _881), 9.9999999392252902907785028219223e-09f);\n        float _891 = dot(_875, _881);\n        float t = clamp((-_891) / _887, 0.0f, 1.0f);\n        if (_862)\n        {\n            float _906 = dot(r, _881);\n            float _912 = _887 - (_906 * _906);\n            if (abs(_912) > (9.9999997473787516355514526367188e-06f * _887))\n            {\n                t = clamp(((dot(r, _875) * _906) - _891) / _912, 0.0f, 1.0f);\n            }\n        }\n        return (p + _875) + (_881 * t);\n    }\n    float3 q = p;\n    float _944 = dot(r, axis);\n    bool _952;\n    if (_862)\n    {\n        _952 = abs(_944) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _952 = _862;\n    }\n    if (_952)\n    {\n        float _962 = dot(c - p, axis) / _944;\n        if (_962 > 0.0f)\n        {\n            q = p + (r * _962);\n        }\n    }\n    float3 _975 = q - c;\n    float2 xy = float2(dot(_975, ru), dot(_975, uu));\n    if (shape > 0.5f)\n    {\n        float _990 = length(xy);\n        if (_990 > hx)\n        {\n            xy *= (hx / _990);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _743_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _743_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _782 = dot(d, right);\n    float _786 = dot(d, up);\n    float _797;\n    if (((_782 * _782) + (_786 * _786)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _797 = atan2(_786, _782) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _797 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_797 - floor(_797)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _557 = abs(d);\n    float _559 = _557.x;\n    float _561 = _557.y;\n    bool _562 = _559 >= _561;\n    bool _570;\n    if (_562)\n    {\n        _570 = _559 >= _557.z;\n    }\n    else\n    {\n        _570 = _562;\n    }\n    int _571;\n    if (_570)\n    {\n        _571 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _585;\n        if (_561 >= _557.z)\n        {\n            _585 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _585 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _571 = _585;\n    }\n    return _571;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1028 = fa_light_base(param);\n    bool _1032 = _684_fa_ambient.w > 4.5f;\n    int param_1 = _1028;\n    float4 _1036 = fa_light_texel(param_1);\n    int param_2 = _1028 + 1;\n    float4 _1041 = fa_light_texel(param_2);\n    float _1044 = _1041.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1055 = _1032 && (_1044 > 2.5f);\n    fa_light_is_area = _1055;\n    bool _1057 = _1044 < 0.5f;\n    float3 l;\n    if (_1057)\n    {\n        l = normalize(_1036.xyz);\n        if (_1032)\n        {\n            int param_3 = _1028 + 6;\n            float4 _1071 = fa_light_texel(param_3);\n            if (_1071.z > 0.5f)\n            {\n                int param_4 = _1028 + 4;\n                float4 _1081 = fa_light_texel(param_4);\n                int param_5 = _1028 + 5;\n                float4 _1086 = fa_light_texel(param_5);\n                float2 param_6 = _1071.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1081.xyz) * _1081.w, (-dot(world_pos, _1086.xyz)) * _1086.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1116 = _1036.xyz;\n        float3 _1118 = _1116 - world_pos;\n        float3 to_light = _1118;\n        float _1121 = length(_1118);\n        float reach = _1121;\n        bool front = true;\n        if (_1055)\n        {\n            int param_8 = _1028 + 7;\n            reach = max(_1121 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1028 + 4;\n            float4 _1145 = fa_light_texel(param_9);\n            int param_10 = _1028 + 5;\n            float4 _1150 = fa_light_texel(param_10);\n            int param_11 = _1028 + 6;\n            float4 _1155 = fa_light_texel(param_11);\n            float _1156 = _1155.w;\n            int param_12 = _1028 + 2;\n            float3 _1163 = normalize(fa_light_texel(param_12).xyz);\n            bool _1165 = _1156 > 1.5f;\n            bool _1173;\n            if (!_1165)\n            {\n                _1173 = dot(_1163, to_light) < 0.0f;\n            }\n            else\n            {\n                _1173 = _1165;\n            }\n            front = _1173;\n            float3 r = 0.0f.xxx;\n            bool _1179 = _684_fa_stereo_px.x > 0.0f;\n            bool _1190;\n            if (_1179)\n            {\n                _1190 = gl_FragCoord.x >= _684_fa_stereo_px.x;\n            }\n            else\n            {\n                _1190 = _1179;\n            }\n            float4 _1191;\n            if (_1190)\n            {\n                _1191 = _684_fa_camera_pos_r;\n            }\n            else\n            {\n                _1191 = _684_fa_camera_pos;\n            }\n            float3 _1204 = _1191.xyz - world_pos;\n            bool _1208 = dot(n, n) > 0.5f;\n            bool _1216;\n            if (_1208)\n            {\n                _1216 = dot(_1204, _1204) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1216 = _1208;\n            }\n            if (_1216)\n            {\n                r = reflect(-normalize(_1204), normalize(n));\n            }\n            float3 param_13 = _1116;\n            float3 param_14 = _1163;\n            float3 param_15 = _1145.xyz;\n            float3 param_16 = _1150.xyz;\n            float param_17 = _1145.w;\n            float param_18 = _1150.w;\n            float param_19 = _1156;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1252 = length(to_light);\n        dist = _1252;\n        l = to_light / max(_1252, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1266 = reach / max(_1036.w, 0.001000000047497451305389404296875f);\n        float _1272 = clamp(1.0f - (_1266 * _1266), 0.0f, 1.0f);\n        float _1274;\n        if (front)\n        {\n            _1274 = _1272 * _1272;\n        }\n        else\n        {\n            _1274 = 0.0f;\n        }\n        atten = _1274;\n        bool _1285 = _1044 < 2.5f;\n        if ((_1044 > 1.5f) && _1285)\n        {\n            int param_22 = _1028 + 2;\n            float4 _1293 = fa_light_texel(param_22);\n            float _1303 = _1293.w;\n            int param_23 = _1028 + 3;\n            float4 _1308 = fa_light_texel(param_23);\n            float _1309 = _1308.x;\n            float cos_inner = _1309;\n            if (_1309 > 1.5f)\n            {\n                cos_inner = lerp(_1303, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1303, cos_inner, dot(-l, normalize(_1293.xyz)));\n        }\n        if (_1032 && (_1044 < 1.5f))\n        {\n            int param_24 = _1028 + 6;\n            float4 _1333 = fa_light_texel(param_24);\n            if (_1333.z > 0.5f)\n            {\n                float3 _1341 = -to_light;\n                int param_25 = _1028 + 4;\n                int param_26 = _1028 + 5;\n                float3 _1355 = fa_light_texel(param_25).xyz;\n                float3 _1359 = fa_light_texel(param_26).xyz;\n                float3 _1368 = float3(dot(_1341, _1355), dot(_1341, _1359), dot(_1341, cross(_1355, _1359)));\n                float3 param_27 = _1368;\n                int _1372 = fa_cube_face(param_27);\n                int param_28 = _1372;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1399 = float2(dot(_1368, cross(param_29, param_30)), dot(_1368, param_30)) / max(dot(_1368, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1403 = _1372 / 3;\n                float2 param_31 = _1333.xy + (float2(float(_1372 - (_1403 * 3)), float(_1403)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1399.x), 0.5f - (0.5f * _1399.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1028 + 7;\n            float4 _1433 = fa_light_texel(param_33);\n            if (_1433.z > 0.5f)\n            {\n                int param_34 = _1028 + 2;\n                int param_35 = _1028 + 4;\n                int param_36 = _1028 + 5;\n                float2 param_37 = _1433.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1032 && _1285)\n            {\n                int param_42 = _1028 + 6;\n                float4 _1480 = fa_light_texel(param_42);\n                int param_43 = _1028 + 7;\n                float4 _1485 = fa_light_texel(param_43);\n                bool _1488 = _1480.z > 0.5f;\n                bool _1495;\n                if (!_1488)\n                {\n                    _1495 = _1485.z > 0.5f;\n                }\n                else\n                {\n                    _1495 = _1488;\n                }\n                if (_1495)\n                {\n                    int param_44 = _1028 + 2;\n                    float4 _1502 = fa_light_texel(param_44);\n                    float3 _1506 = normalize(_1502.xyz);\n                    int param_45 = _1028 + 4;\n                    float4 _1511 = fa_light_texel(param_45);\n                    int param_46 = _1028 + 5;\n                    float4 _1516 = fa_light_texel(param_46);\n                    if (_1488)\n                    {\n                        float3 _1524 = -to_light;\n                        float _1531 = _1502.w;\n                        float _1547 = 0.5f / max(dot(_1524, _1506) * (sqrt(max(1.0f - (_1531 * _1531), 0.0f)) / max(_1531, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1480.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1524, _1511.xyz) * _1547), 0.5f - (dot(_1524, _1516.xyz) * _1547));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1485.z > 0.5f)\n                    {\n                        float2 param_49 = _1485.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1506;\n                        float3 param_52 = _1511.xyz;\n                        float3 param_53 = _1516.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10397 = _1041.xyz * atten;\n    if (_1032)\n    {\n        _10397 *= fa_light_tint;\n    }\n    int _1616;\n    if (_1057)\n    {\n        _1616 = 0;\n    }\n    else\n    {\n        _1616 = ((_1044 > 1.5f) && (_1044 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10408 = { l, _10397, atten, 1.0f, dist, _1616 };\n    return _10408;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7343 = n < 0;\n    bool _7350;\n    if (!_7343)\n    {\n        _7350 = n >= fa_light_count();\n    }\n    else\n    {\n        _7350 = _7343;\n    }\n    if (_7350)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7358 = fa_cl_light(param);\n    int param_1 = _7358;\n    float _7362 = fa_baked_keep(param_1);\n    if (_7362 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7358;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7378 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _10614 = { _7378.direction, _7378.color * _7362, _7378.attenuation * _7362, _7378.shadow, _7378._distance, _7378.type };\n    return _10614;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4977 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4980 = _4977.w > 0.5f;\n    bool _4990;\n    if (_4980)\n    {\n        _4990 = abs(d - _4977.x) <= tol;\n    }\n    else\n    {\n        _4990 = _4980;\n    }\n    if (_4990)\n    {\n        best = min(best, mod(floor(_4977.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3207 = int(face.y + 0.5f);\n    int _3218 = 32 >> _3207;\n    int _3221 = 32 >> ((want < _3207) ? _3207 : want);\n    int n = _3221;\n    float2 _3233 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3245 = int2(clamp(floor(_3233 * float(_3221)), 0.0f.xx, float(_3221 - 1).xx));\n    int2 page = _3245;\n    int _3263 = (((((_3218 * _3218) - (_3221 * _3221)) * 4) / 3) + (_3245.y * _3221)) + _3245.x;\n    int param = int(face.x + 0.5f) + (_3263 >> 2);\n    float4 _3273 = fa_light_texel(param);\n    int _3276 = _3263 & 3;\n    float _3280;\n    if (_3276 == 0)\n    {\n        _3280 = _3273.x;\n    }\n    else\n    {\n        float _3288;\n        if (_3276 == 1)\n        {\n            _3288 = _3273.y;\n        }\n        else\n        {\n            float _3296;\n            if (_3276 == 2)\n            {\n                _3296 = _3273.z;\n            }\n            else\n            {\n                _3296 = _3273.w;\n            }\n            _3288 = _3296;\n        }\n        _3280 = _3288;\n    }\n    if (_3280 < 0.5f)\n    {\n        return -1;\n    }\n    int _3315 = int(_3280 + 0.5f);\n    int _3319 = (_3315 >> 14) & 15;\n    int _3321 = 32 >> _3319;\n    n = _3321;\n    float _3324 = float(_3321);\n    page = int2(clamp(floor(_3233 * _3324), 0.0f.xx, float(_3321 - 1).xx));\n    int _3336 = (_3315 & 16383) - 1;\n    int _3341 = int(_2372_fa_vsm_az.w + 0.5f);\n    float _3352 = ((2.0f * face.z) * q.z) / (_3324 * 128.0f);\n    float _3357;\n    if (biases.y > 0.0f)\n    {\n        _3357 = biases.y;\n    }\n    else\n    {\n        _3357 = 1.5f * _3352;\n    }\n    float3 _3371 = q + (dq * _3357);\n    float _3379 = _3371.z;\n    int _3399 = _3336 / _3341;\n    float2 _3409 = float2(float(_3336 - (_3399 * _3341)), float(_3399)) * 136.0f;\n    uv = ((_3409 + 4.0f.xx) + clamp(((((_3371.xy / ((2.0f * face.z) * max(_3379, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2372_fa_vsm_atlas.xy;\n    rect = float4((_3409 + 0.5f.xx) / _2372_fa_vsm_atlas.xy, (_3409 + 135.5f.xx) / _2372_fa_vsm_atlas.xy);\n    float _3439;\n    if (biases.x > 0.0f)\n    {\n        _3439 = biases.x;\n    }\n    else\n    {\n        _3439 = 1.5f * _3352;\n    }\n    z = float4(_3379 - (_3439 * (1.0f + (0.5f * biases.z))), _3352, (_3352 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3315 >> 18);\n    return _3319;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2419 = fa_shadow_depth(param, param_1);\n    float _2423;\n    if (conv.x < 0.5f)\n    {\n        _2423 = _2419;\n    }\n    else\n    {\n        _2423 = (conv.y * conv.z) / (conv.z - (_2419 * (conv.z - conv.y)));\n    }\n    return _2423;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2321;\n    if (gl_FragCoord.x >= _684_fa_stereo_px.x)\n    {\n        _2321 = _684_fa_stereo_px.x;\n    }\n    else\n    {\n        _2321 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2321, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2469 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2475 = float2(cos(_2469), sin(_2469));\n    float2 dir = _2475;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2484;\n        if (k < 0.0f)\n        {\n            _2484 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2484 = k;\n        }\n        float _2507 = clamp((_2484 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2525 = sqrt((float(i) + 0.5f) * 0.0625f) * _2507;\n            float2 param_3 = uv + (dir * (_2372_fa_shadow_bias.zw * _2525));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2539 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2539 < (zr - (_2525 * plane)))\n            {\n                sum += _2539;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2567 = sum / cnt;\n        float _2577;\n        if (k < 0.0f)\n        {\n            _2577 = (-k) / max(_2567, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2577 = k;\n        }\n        fa_shadow_want = ((max(zr - _2567, 0.0f) * unit) * _2577) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2475;\n    }\n    float lit = 0.0f;\n    int _2611 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2611; i_1++)\n    {\n        float _2630 = sqrt((float(i_1) + 0.5f) / float(_2611)) * radius;\n        float2 param_7 = uv + (dir * (_2372_fa_shadow_bias.zw * _2630));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2630 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2611);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3473 = _684_fa_pbr.z < 0.5f;\n    bool _3480;\n    if (!_3473)\n    {\n        _3480 = _2372_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3480 = _3473;\n    }\n    if (_3480)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2372_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3493 = fa_light_texel(param);\n    float _3494 = _3493.x;\n    if (_3494 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3503 = int(_3494 + 0.5f);\n    int param_1 = _3503;\n    float4 _3507 = fa_light_texel(param_1);\n    int param_2 = _3503 + 1;\n    float4 _3512 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3515 = _3507.y;\n    if (_3515 > 0.0f)\n    {\n        float _3532 = 1.0f - smoothstep(0.75f * _3515, _3515, length(world - _2372_fa_shadow_eye.xyz));\n        fade = _3532;\n        if (_3532 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3540 = _3507.x;\n    bool _3541 = _3540 > 2.5f;\n    int face = 0;\n    bool _3545 = _3540 > 3.5f;\n    bool _3557;\n    if (!_3545)\n    {\n        bool _3550 = !_3541;\n        bool _3556;\n        if (_3550)\n        {\n            _3556 = _3540 > 1.5f;\n        }\n        else\n        {\n            _3556 = _3550;\n        }\n        _3557 = _3556;\n    }\n    else\n    {\n        _3557 = _3545;\n    }\n    if (_3557)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3571 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3577 = sqrt(1.0f - (_3571 * _3571));\n    int _3582 = int(_3507.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3541)\n    {\n        int param_4 = _3503 + 2;\n        float4 _3601 = fa_light_texel(param_4);\n        int param_5 = (_3503 + 3) + face;\n        float4 _3608 = fa_light_texel(param_5);\n        if (_3608.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3619 = world - lpos;\n        float3 axis;\n        if (_3545)\n        {\n            int param_6 = face;\n            float3 param_7 = _3619;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3577;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3503 + 4;\n            float3 _3649 = fa_light_texel(param_12).xyz;\n            int param_13 = _3503 + 5;\n            float3 _3655 = fa_light_texel(param_13).xyz;\n            int param_14 = _3503 + 6;\n            float3 _3661 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3619, _3649), dot(_3619, _3655), dot(_3619, _3661));\n            float3 _3681 = float3(dot(n, _3649), dot(n, _3655), dot(n, _3661));\n            axis = _3681;\n            dq = _3681 * _3577;\n        }\n        planes = _3601.xy;\n        bool _3691 = q.z < _3601.x;\n        bool _3700;\n        if (!_3691)\n        {\n            _3700 = q.z > planes.y;\n        }\n        else\n        {\n            _3700 = _3691;\n        }\n        bool _3713;\n        if (!_3700)\n        {\n            _3713 = abs(q.x) > (_3601.w * q.z);\n        }\n        else\n        {\n            _3713 = _3700;\n        }\n        bool _3726;\n        if (!_3713)\n        {\n            _3726 = abs(q.y) > (_3601.w * q.z);\n        }\n        else\n        {\n            _3726 = _3713;\n        }\n        if (_3726)\n        {\n            return 1.0f;\n        }\n        float _3733 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3512.xy, min(sqrt(1.0f - (_3733 * _3733)) / max(abs(dot(n, _3619)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3608.xy, _3601.w, 0.0f);\n        int _3806 = clamp(int(floor(log2(max(max((_2372_fa_vsm_sel.x * dot(world - _2372_fa_shadow_eye.xyz, _2372_fa_shadow_fwd.xyz)) + _2372_fa_vsm_sel.y, 0.0f) / max(_3601.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3512.z)), int(_3608.z + 0.5f), 5);\n        own = _3806;\n        bool _3811 = (_3582 == 2) && (_3806 < 5);\n        wide = _3811;\n        tries = _3811 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3820 = (_3503 + 2) + (face * 6);\n        int param_15 = _3820;\n        int param_16 = _3820 + 1;\n        int param_17 = _3820 + 3;\n        float4 _3834 = fa_light_texel(param_17);\n        int param_18 = _3820 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3820 + 5;\n        float4 _3843 = fa_light_texel(param_19);\n        float _3855 = _3843.x * max(dot(_3834, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3872 = clamp(dot(n, _3834.xyz), -1.0f, 1.0f);\n        float _3891 = min(sqrt(1.0f - (_3872 * _3872)) / max(abs(dot(n, world - lpos)) / max(dot(_3834, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3894 = _3512.y;\n        float _3896;\n        if (_3894 > 0.0f)\n        {\n            _3896 = _3894;\n        }\n        else\n        {\n            _3896 = 1.5f * _3855;\n        }\n        float4 _3916 = float4(world + (n * (_3896 * _3577)), 1.0f);\n        float _3920 = dot(_3834, _3916);\n        if (_3920 < _3843.y)\n        {\n            return 1.0f;\n        }\n        float2 _3937 = float2(dot(fa_light_texel(param_15), _3916), dot(fa_light_texel(param_16), _3916)) / _3920.xx;\n        uv = _3937;\n        bool _3942 = _3937.x < rect.x;\n        bool _3951;\n        if (!_3942)\n        {\n            _3951 = uv.x > rect.z;\n        }\n        else\n        {\n            _3951 = _3942;\n        }\n        bool _3960;\n        if (!_3951)\n        {\n            _3960 = uv.y < rect.y;\n        }\n        else\n        {\n            _3960 = _3951;\n        }\n        bool _3969;\n        if (!_3960)\n        {\n            _3969 = uv.y > rect.w;\n        }\n        else\n        {\n            _3969 = _3960;\n        }\n        if (_3969)\n        {\n            return 1.0f;\n        }\n        float _3975 = _3512.x;\n        float _3977;\n        if (_3975 > 0.0f)\n        {\n            _3977 = _3975;\n        }\n        else\n        {\n            _3977 = 1.5f * _3855;\n        }\n        z = float4(_3920 - (_3977 * (1.0f + (0.5f * _3891))), _3855, (_3855 * min(_3891, 3.0f)) * 0.5f, 0.0f);\n        planes = _3843.yz;\n    }\n    float s = -1.0f;\n    int _4017;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4049;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3541)\n        {\n            if (wide)\n            {\n                _4017 = min((own + 2), 5);\n            }\n            else\n            {\n                _4017 = own;\n            }\n            int param_20 = _4017;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4038 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4038;\n            if (_4038 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4049 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4049 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3582;\n        float param_37 = _3507.w;\n        float param_38 = _4049;\n        float _4092 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4092 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4092;\n        if (_3541)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4112;\n    if (s < 0.0f)\n    {\n        _4112 = 1.0f;\n    }\n    else\n    {\n        _4112 = lerp(1.0f, s, fade);\n    }\n    return _4112;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5010 = _684_fa_ct_b.w > 0.5f;\n    bool _5016;\n    if (_5010)\n    {\n        _5016 = _684_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5016 = _5010;\n    }\n    bool _5022;\n    if (_5016)\n    {\n        _5022 = _2372_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5022 = _5016;\n    }\n    if (_5022)\n    {\n        int param = (int(_2372_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5034 = fa_light_texel(param);\n        float _5035 = _5034.z;\n        if (_5035 > 0.5f)\n        {\n            traced = true;\n            float _5048 = dot(_684_fa_ct_fwd.xyz, world) + _684_fa_ct_fwd.w;\n            float _5054 = ((0.00200000009499490261077880859375f * _5048) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5060 = float4(world, 1.0f);\n            float _5065 = dot(_684_fa_ct_vpw, _5060);\n            if (_5065 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5082 = float2(dot(_684_fa_ct_vpx, _5060), dot(_684_fa_ct_vpy, _5060)) / _5065.xx;\n                float _5087 = (_5082.x * 0.5f) + 0.5f;\n                float _5091;\n                if (_684_fa_ct_a.y > 0.5f)\n                {\n                    _5091 = (_5082.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5091 = 0.5f - (_5082.y * 0.5f);\n                }\n                bool _5107 = _5087 >= 0.0f;\n                bool _5113;\n                if (_5107)\n                {\n                    _5113 = _5087 < 1.0f;\n                }\n                else\n                {\n                    _5113 = _5107;\n                }\n                bool _5119;\n                if (_5113)\n                {\n                    _5119 = _5091 >= 0.0f;\n                }\n                else\n                {\n                    _5119 = _5113;\n                }\n                bool _5125;\n                if (_5119)\n                {\n                    _5125 = _5091 < 1.0f;\n                }\n                else\n                {\n                    _5125 = _5119;\n                }\n                if (_5125)\n                {\n                    int2 _5132 = int2(_684_fa_ct_a.zw);\n                    int2 _5143 = clamp(int2(float2(_5087, _5091) * _684_fa_ct_a.zw), int2(0, 0), _5132 - int2(1, 1));\n                    float _5147;\n                    if (_5035 < 1.5f)\n                    {\n                        _5147 = 1.0f;\n                    }\n                    else\n                    {\n                        _5147 = (_5035 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5162 = fa_screen_tex.Load(int3(_5143, 0));\n                    bool _5165 = _5162.w > 0.5f;\n                    bool _5175;\n                    if (_5165)\n                    {\n                        _5175 = abs(_5048 - _5162.x) <= _5054;\n                    }\n                    else\n                    {\n                        _5175 = _5165;\n                    }\n                    if (_5175)\n                    {\n                        best = mod(floor(_5162.z / _5147), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5143 + int2(-1, -1);\n                        int2 param_2 = _5132;\n                        float param_3 = _5048;\n                        float param_4 = _5054;\n                        float param_5 = _5147;\n                        float param_6 = best;\n                        float _5200 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5200;\n                        int2 param_7 = _5143 + int2(0, -1);\n                        int2 param_8 = _5132;\n                        float param_9 = _5048;\n                        float param_10 = _5054;\n                        float param_11 = _5147;\n                        float param_12 = _5200;\n                        float _5215 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5215;\n                        int2 param_13 = _5143 + int2(1, -1);\n                        int2 param_14 = _5132;\n                        float param_15 = _5048;\n                        float param_16 = _5054;\n                        float param_17 = _5147;\n                        float param_18 = _5215;\n                        float _5230 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5230;\n                        int2 param_19 = _5143 + int2(-1, 0);\n                        int2 param_20 = _5132;\n                        float param_21 = _5048;\n                        float param_22 = _5054;\n                        float param_23 = _5147;\n                        float param_24 = _5230;\n                        float _5245 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5245;\n                        int2 param_25 = _5143 + int2(1, 0);\n                        int2 param_26 = _5132;\n                        float param_27 = _5048;\n                        float param_28 = _5054;\n                        float param_29 = _5147;\n                        float param_30 = _5245;\n                        float _5260 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5260;\n                        int2 param_31 = _5143 + int2(-1, 1);\n                        int2 param_32 = _5132;\n                        float param_33 = _5048;\n                        float param_34 = _5054;\n                        float param_35 = _5147;\n                        float param_36 = _5260;\n                        float _5275 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5275;\n                        int2 param_37 = _5143 + int2(0, 1);\n                        int2 param_38 = _5132;\n                        float param_39 = _5048;\n                        float param_40 = _5054;\n                        float param_41 = _5147;\n                        float param_42 = _5275;\n                        float _5290 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5290;\n                        int2 param_43 = _5143 + int2(1, 1);\n                        int2 param_44 = _5132;\n                        float param_45 = _5048;\n                        float param_46 = _5054;\n                        float param_47 = _5147;\n                        float param_48 = _5290;\n                        float _5305 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5305;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5308 = !traced;\n    bool _5315;\n    if (!_5308)\n    {\n        _5315 = _684_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5315 = _5308;\n    }\n    if (_5315)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5328 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5328;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2360;\n    if (i == 0)\n    {\n        _2360 = _2372_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2378;\n        if (i == 1)\n        {\n            _2378 = _2372_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2386;\n            if (i == 2)\n            {\n                _2386 = _2372_fa_shadow_split.z;\n            }\n            else\n            {\n                _2386 = _2372_fa_shadow_split.w;\n            }\n            _2378 = _2386;\n        }\n        _2360 = _2378;\n    }\n    return _2360;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2676 = max(_2372_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2681 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2687 = sqrt(1.0f - (_2681 * _2681));\n    float _2695 = min(_2687 / max(_2681, 0.20000000298023223876953125f), 4.0f);\n    float _2700;\n    if (_2372_fa_shadow_bias.y > 0.0f)\n    {\n        _2700 = _2372_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2700 = 1.5f * _2372_fa_shadow_info[ci].x;\n    }\n    float4 _2725 = mul(float4(world + (n * (_2700 * _2687)), 1.0f), _2372_fa_shadow_mat[ci]);\n    rect = _2372_fa_shadow_rect[ci];\n    uv = _2725.xy;\n    z = 0.0f.xxxx;\n    float _2733 = _2725.x;\n    bool _2736 = _2733 < rect.x;\n    bool _2745;\n    if (!_2736)\n    {\n        _2745 = _2733 > rect.z;\n    }\n    else\n    {\n        _2745 = _2736;\n    }\n    bool _2754;\n    if (!_2745)\n    {\n        _2754 = _2725.y < rect.y;\n    }\n    else\n    {\n        _2754 = _2745;\n    }\n    bool _2763;\n    if (!_2754)\n    {\n        _2763 = _2725.y > rect.w;\n    }\n    else\n    {\n        _2763 = _2754;\n    }\n    bool _2770;\n    if (!_2763)\n    {\n        _2770 = _2725.z > 1.0f;\n    }\n    else\n    {\n        _2770 = _2763;\n    }\n    if (_2770)\n    {\n        return false;\n    }\n    float _2779;\n    if (_2372_fa_shadow_bias.x > 0.0f)\n    {\n        _2779 = _2372_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2779 = 1.5f * _2372_fa_shadow_info[ci].x;\n    }\n    z = float4(_2725.z - ((_2779 * (1.0f + (0.5f * _2695))) / _2676), _2372_fa_shadow_info[ci].x, _2676, ((_2372_fa_shadow_info[ci].x * min(_2695, 3.0f)) * 0.5f) / _2676);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2372_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2829 = fa_vsm_texel(param);\n    int _2832 = entry & 3;\n    float _2835;\n    if (_2832 == 0)\n    {\n        _2835 = _2829.x;\n    }\n    else\n    {\n        float _2843;\n        if (_2832 == 1)\n        {\n            _2843 = _2829.y;\n        }\n        else\n        {\n            float _2851;\n            if (_2832 == 2)\n            {\n                _2851 = _2829.z;\n            }\n            else\n            {\n                _2851 = _2829.w;\n            }\n            _2843 = _2851;\n        }\n        _2835 = _2843;\n    }\n    return _2835;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2878 = 0.125f * exp2(float(level));\n    float _2884 = exp2(float(got - level));\n    float _2907 = _2878 * _2884;\n    return float4(_2372_fa_vsm_win[got].xy + (floor((page + floor(((_2372_fa_vsm_win[level].xy - _2372_fa_vsm_win[got].xy) / _2878.xx) + 0.5f.xx)) / _2884.xx) * _2907), _2907, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2926 = 0.125f * exp2(float(level));\n    float2 _2935 = floor((at - _2372_fa_vsm_win[level].xy) / _2926.xx);\n    float _2937 = _2935.x;\n    bool _2938 = _2937 < 0.0f;\n    bool _2945;\n    if (!_2938)\n    {\n        _2945 = _2935.y < 0.0f;\n    }\n    else\n    {\n        _2945 = _2938;\n    }\n    bool _2952;\n    if (!_2945)\n    {\n        _2952 = _2937 >= 64.0f;\n    }\n    else\n    {\n        _2952 = _2945;\n    }\n    bool _2959;\n    if (!_2952)\n    {\n        _2959 = _2935.y >= 64.0f;\n    }\n    else\n    {\n        _2959 = _2952;\n    }\n    if (_2959)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2975 = (int2(_2372_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2935)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2975.y * 64) + _2975.x;\n    float _2987 = fa_vsm_entry(param, param_1);\n    if (_2987 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2999 = (int(_2987 + 0.5f) >> 14) & 15;\n    if (_2999 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2999;\n        float2 param_4 = _2935;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2987);\n    }\n    return float4(_2372_fa_vsm_win[level].xy + (_2935 * _2926), _2926, _2987);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3036 = int(found.w + 0.5f);\n    int _3044 = (_3036 & 16383) - 1;\n    int _3050 = int(_2372_fa_vsm_az.w + 0.5f);\n    float _3054 = found.z * 0.0078125f;\n    float _3059;\n    if (_2372_fa_shadow_bias.y > 0.0f)\n    {\n        _3059 = _2372_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3059 = found.z * 0.01171875f;\n    }\n    float _3072 = _3059 * b.z;\n    int _3098 = _3044 / _3050;\n    float2 _3109 = float2(float(_3044 - (_3098 * _3050)), float(_3098)) * 136.0f;\n    uv = ((_3109 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3072)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2372_fa_vsm_atlas.xy;\n    rect = float4((_3109 + 0.5f.xx) / _2372_fa_vsm_atlas.xy, (_3109 + 135.5f.xx) / _2372_fa_vsm_atlas.xy);\n    float _3143 = max(_2372_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3148;\n    if (_2372_fa_shadow_bias.x > 0.0f)\n    {\n        _3148 = _2372_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3148 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3072)) - _2372_fa_vsm_ax.w) * _2372_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3148 * (1.0f + (0.5f * b.w))) / _3143), _3054, _3143, ((_3054 * min(b.w, 3.0f)) * 0.5f) / _3143);\n    fa_vsm_fresh = float(_3036 >> 18);\n    return (_3036 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_684_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4132 = int(_2372_fa_shadow_cfg.x + 0.5f);\n    if (_4132 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4141 = _2372_fa_shadow_lcfg.y > 0.5f;\n    float _4151 = dot(world - _2372_fa_shadow_eye.xyz, _2372_fa_shadow_fwd.xyz);\n    float _4154;\n    if (_4141)\n    {\n        _4154 = _2372_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4132 - 1;\n        _4154 = fa_shadow_split_at(param);\n    }\n    if (_4151 > _4154)\n    {\n        return 1.0f;\n    }\n    int _4176 = int(_2372_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4141)\n    {\n        int _4193 = int(_2372_fa_vsm_sel.w + 0.5f);\n        float _4208 = log2(max(((_2372_fa_vsm_sel.x * _4151) + _2372_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2372_fa_vsm_sel.z;\n        int _4213 = clamp(int(floor(_4208)), 0, _4193);\n        own = _4213;\n        if (((_2372_fa_shadow_cfg.y > 0.0f) && (_4208 > 0.0f)) && (_4213 < _4193))\n        {\n            t = clamp((frac(_4208) - (1.0f - _2372_fa_shadow_cfg.y)) / _2372_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4238 = (_4176 == 2) && (own < _4193);\n        wide = _4238;\n        int _4240;\n        if (_4238)\n        {\n            _4240 = min((own + 2), _4193);\n        }\n        else\n        {\n            _4240 = own;\n        }\n        m = _4240;\n        end = _4193 + 1;\n        tries = _4193 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4256 = _4132 > 1;\n        bool _4263;\n        if (_4256)\n        {\n            _4263 = _4151 > _2372_fa_shadow_split.x;\n        }\n        else\n        {\n            _4263 = _4256;\n        }\n        if (_4263)\n        {\n            m = 1;\n        }\n        bool _4267 = _4132 > 2;\n        bool _4274;\n        if (_4267)\n        {\n            _4274 = _4151 > _2372_fa_shadow_split.y;\n        }\n        else\n        {\n            _4274 = _4267;\n        }\n        if (_4274)\n        {\n            m = 2;\n        }\n        bool _4278 = _4132 > 3;\n        bool _4285;\n        if (_4278)\n        {\n            _4285 = _4151 > _2372_fa_shadow_split.z;\n        }\n        else\n        {\n            _4285 = _4278;\n        }\n        if (_4285)\n        {\n            m = 3;\n        }\n        int _4289 = min(_4132, 4);\n        end = _4289;\n        tries = _4289;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4141)\n    {\n        pa = float4(dot(world, _2372_fa_vsm_ax.xyz), dot(world, _2372_fa_vsm_ay.xyz), dot(n, _2372_fa_vsm_ax.xyz), dot(n, _2372_fa_vsm_ay.xyz));\n        float _4325 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4331 = sqrt(1.0f - (_4325 * _4325));\n        pb = float4(dot(world, _2372_fa_vsm_az.xyz), dot(n, _2372_fa_vsm_az.xyz), _4331, min(_4331 / max(_4325, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4424;\n    int _4495;\n    float _4523;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4141)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4378 = fa_vsm_page_at(param_1, param_2);\n            float _4380 = _4378.w;\n            bool _4381 = _4380 >= 0.0f;\n            has = _4381;\n            none = (_4380 > (-1.5f)) && (!_4381);\n            if (_4381)\n            {\n                float4 param_3 = _4378;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4401 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4401;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4417 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4417;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4424 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4424 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4176;\n            float param_25 = _2372_fa_shadow_cfg.w;\n            float param_26 = _4424;\n            float _4466 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4466;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4495 = end;\n            }\n            else\n            {\n                _4495 = m + 1;\n            }\n            m = _4495;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4141)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2372_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4523 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4523 = _2372_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4542 = _2372_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4523, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4151 - (fa_shadow_split_at(param_29) - _4542)) / _4542, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4141)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4141)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4591 = max(_2372_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2372_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4151 - (_2372_fa_shadow_split.x - _4591)) / _4591, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4612;\n        if ((found + 1) < _4132)\n        {\n            _4612 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4612 = 1.0f;\n        }\n        s = lerp(s, _4612, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4784 = _684_fa_ct_b.y > 0.5f;\n    bool _4790;\n    if (_4784)\n    {\n        _4790 = _684_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4790 = _4784;\n    }\n    if (_4790)\n    {\n        float _4804 = dot(_684_fa_ct_fwd.xyz, fa_world_pos) + _684_fa_ct_fwd.w;\n        float4 _4812 = float4(fa_world_pos, 1.0f);\n        float _4818 = dot(_684_fa_ct_vpw, _4812);\n        if (_4818 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4837 = float2(dot(_684_fa_ct_vpx, _4812), dot(_684_fa_ct_vpy, _4812)) / _4818.xx;\n            float _4842 = (_4837.x * 0.5f) + 0.5f;\n            float _4846;\n            if (_684_fa_ct_a.y > 0.5f)\n            {\n                _4846 = (_4837.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4846 = 0.5f - (_4837.y * 0.5f);\n            }\n            bool _4862 = _4842 >= 0.0f;\n            bool _4868;\n            if (_4862)\n            {\n                _4868 = _4842 < 1.0f;\n            }\n            else\n            {\n                _4868 = _4862;\n            }\n            bool _4874;\n            if (_4868)\n            {\n                _4874 = _4846 >= 0.0f;\n            }\n            else\n            {\n                _4874 = _4868;\n            }\n            bool _4880;\n            if (_4874)\n            {\n                _4880 = _4846 < 1.0f;\n            }\n            else\n            {\n                _4880 = _4874;\n            }\n            if (_4880)\n            {\n                float4 _4905 = fa_screen_tex.Load(int3(clamp(int2(float2(_4842, _4846) * _684_fa_ct_a.zw), int2(0, 0), int2(_684_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4908 = _4905.w > 0.5f;\n                bool _4924;\n                if (_4908)\n                {\n                    _4924 = abs(_4804 - _4905.x) <= (((0.00200000009499490261077880859375f * _4804) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4924 = _4908;\n                }\n                if (_4924)\n                {\n                    rt_hit = true;\n                    rt_vis = _4905.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4931 = !rt_hit;\n    bool _4938;\n    if (!_4931)\n    {\n        _4938 = _684_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4938 = _4931;\n    }\n    if (_4938)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4947 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4947;\n    }\n    if (rt_hit)\n    {\n        float _4954;\n        if (_684_fa_ct_b.z > 0.5f)\n        {\n            _4954 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4954 = rt_vis;\n        }\n        return _4954;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6763 = _684_fa_ct_a.x < 0.5f;\n    bool _6770;\n    if (!_6763)\n    {\n        _6770 = _2372_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6770 = _6763;\n    }\n    if (_6770)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2372_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6783 = fa_light_texel(param);\n    float _6784 = _6783.y;\n    float len = _6784;\n    if (_6784 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6794 = _684_fa_stereo_px.x > 0.0f;\n    bool _6802;\n    if (_6794)\n    {\n        _6802 = gl_FragCoord.x >= _684_fa_stereo_px.x;\n    }\n    else\n    {\n        _6802 = _6794;\n    }\n    float4 _6803;\n    if (_6802)\n    {\n        _6803 = _684_fa_camera_pos_r;\n    }\n    else\n    {\n        _6803 = _684_fa_camera_pos;\n    }\n    float _6814 = length(world - _6803.xyz);\n    float _6823 = 1.0f - smoothstep(0.5f * _684_fa_ct_b.x, _684_fa_ct_b.x, _6814);\n    if (_6823 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6829 = len;\n    float _6832 = min(_6829, 0.89999997615814208984375f * dist);\n    len = _6832;\n    float _6837 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6814);\n    float _6842 = _6837 + (0.5f * _6832);\n    float3 _6848 = world + (gn * _6837);\n    float _6850 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6911;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6865 = (float(k) + _6850) * 0.083333335816860198974609375f;\n        float3 _6873 = _6848 + (l * (_6865 * len));\n        float4 _6879 = float4(_6873, 1.0f);\n        float _6884 = dot(_684_fa_ct_vpw, _6879);\n        if (_6884 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6902 = float2(dot(_684_fa_ct_vpx, _6879), dot(_684_fa_ct_vpy, _6879)) / _6884.xx;\n        float _6906 = _6902.x * 0.5f;\n        float _6907 = _6906 + 0.5f;\n        if (_684_fa_ct_a.y > 0.5f)\n        {\n            _6911 = (_6902.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6911 = 0.5f - (_6902.y * 0.5f);\n        }\n        bool _6927 = _6907 < 0.0f;\n        bool _6934;\n        if (!_6927)\n        {\n            _6934 = _6907 >= 1.0f;\n        }\n        else\n        {\n            _6934 = _6927;\n        }\n        bool _6941;\n        if (!_6934)\n        {\n            _6941 = _6911 < 0.0f;\n        }\n        else\n        {\n            _6941 = _6934;\n        }\n        bool _6948;\n        if (!_6941)\n        {\n            _6948 = _6911 >= 1.0f;\n        }\n        else\n        {\n            _6948 = _6941;\n        }\n        if (_6948)\n        {\n            break;\n        }\n        float4 _6972 = fa_screen_tex.Load(int3(clamp(int2(float2(_6907, _6911) * _684_fa_ct_a.zw), int2(0, 0), int2(_684_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6972.w < 0.5f)\n        {\n            continue;\n        }\n        float _6990 = (dot(_684_fa_ct_fwd.xyz, _6873) + _684_fa_ct_fwd.w) - _6972.x;\n        if ((_6990 > _6837) && (_6990 < _6842))\n        {\n            occ = max(occ, (1.0f - (_6865 * _6865)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6907, 0.5f - _6906), min(_6911, 1.0f - _6911))));\n        }\n    }\n    return 1.0f - (occ * _6823);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7122 = fa_baked_keep(param);\n    if (_7122 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10576 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10576;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7148 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10578 = _7148.color;\n    float _10579 = _7148.attenuation;\n    float _10580 = _7148.shadow;\n    bool _7152 = shadow_always || fa_light_is_area;\n    bool _7159;\n    if (!_7152)\n    {\n        _7159 = _2372_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7159 = _7152;\n    }\n    bool _7168;\n    if (!_7159)\n    {\n        _7168 = dot(seen, _7148.direction) > 0.0f;\n    }\n    else\n    {\n        _7168 = _7159;\n    }\n    bool _7177;\n    if (!_7168)\n    {\n        _7177 = dot(coat, _7148.direction) > 0.0f;\n    }\n    else\n    {\n        _7177 = _7168;\n    }\n    bool _7184;\n    if (_7177)\n    {\n        _7184 = _7148.type == 0;\n    }\n    else\n    {\n        _7184 = _7177;\n    }\n    if (_7184 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7148.direction;\n        float _7195 = fa_shadow_factor(param_5, param_6);\n        _10580 = _7195;\n        _10578 *= _7195;\n    }\n    else\n    {\n        bool _7210;\n        if (_7177)\n        {\n            _7210 = _7148.type != 0;\n        }\n        else\n        {\n            _7210 = _7177;\n        }\n        bool _7216;\n        if (_7210)\n        {\n            _7216 = _10579 > 0.0f;\n        }\n        else\n        {\n            _7216 = _7210;\n        }\n        if (_7216)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7148.direction;\n            float _7235 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10580 = _7235;\n            _10578 *= _7235;\n        }\n    }\n    bool _7249;\n    if (_7177)\n    {\n        _7249 = _684_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7249 = _7177;\n    }\n    bool _7255;\n    if (_7249)\n    {\n        _7255 = _10579 > 0.0f;\n    }\n    else\n    {\n        _7255 = _7249;\n    }\n    if (_7255)\n    {\n        float _7262;\n        if (_7148.type == 0)\n        {\n            _7262 = 1000000000.0f;\n        }\n        else\n        {\n            _7262 = _7148._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7148.direction;\n        float param_18 = _7262;\n        float _7280 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10580 *= _7280;\n        _10578 *= _7280;\n    }\n    float _7293 = _10579;\n    float _7294 = _7293 * _7122;\n    _10579 = _7294;\n    float3 _7298 = _10578;\n    float3 _7299 = _7298 * _7122;\n    _10578 = _7299;\n    LightSample _10595 = { _7148.direction, _7299, _7294, _10580, _7148._distance, _7148.type };\n    return _10595;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7310 = n < 0;\n    bool _7317;\n    if (!_7310)\n    {\n        _7317 = n >= fa_light_count();\n    }\n    else\n    {\n        _7317 = _7310;\n    }\n    if (_7317)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7339 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7339;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6000 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6008 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6011 = int(_6000);\n    int _6014 = int(_6008);\n    float _6024 = _6008 - float(_6014);\n    int _6079 = (_6011 * 9) + _6014;\n    int _6099 = ((_6011 + 1) * 9) + _6014;\n    return lerp(lerp(_6075[_6079], _6075[_6079 + 1], _6024), lerp(_6075[_6099], _6075[_6099 + 1], _6024), _6000 - float(_6011));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10409 = false;\n    float _10410 = 1.0f;\n    float _10411 = 1.0f;\n    float _10412 = 1.0f;\n    float _10413 = 0.0f;\n    float _10414 = 0.0f;\n    float _10415 = 0.0f;\n    float _10416 = 0.0f;\n    float _10418 = 1.0f;\n    bool _10419 = false;\n    float3 _10420 = 0.0f.xxx;\n    float _10421 = 1.0f;\n    float _10422 = 1.0f;\n    float _10423 = 1.0f;\n    float _10424 = 0.0f;\n    float _10425 = 0.0f;\n    float3 _10426 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10427 = float3(0.0f, 0.0f, 1.0f);\n    float _10428 = 1.0f;\n    float _10429 = 1.0f;\n    bool _10430 = false;\n    float _10431 = 0.0f;\n    float3 _10432 = float3(1.0f, 0.0f, 0.0f);\n    float _10433 = 0.0f;\n    float _10434 = 0.0f;\n    float3 _10435 = 1.0f.xxx;\n    float _10436 = 0.0f;\n    float _6158 = clamp(s.specular, 0.0f, 1.0f);\n    float _6162 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6167 = (_6158 != 1.0f) || (_6162 != 1.5f);\n    bool _6175;\n    if (!_6167)\n    {\n        _6175 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6175 = _6167;\n    }\n    if (_6175)\n    {\n        float _6183 = (_6162 - 1.0f) / (_6162 + 1.0f);\n        f0 = lerp(min((_6183 * _6183).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6158, s.albedo, metallic.xxx);\n        _10410 = lerp(_6158, 1.0f, metallic);\n        _10409 = true;\n    }\n    float _6210 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6210 > 0.0f)\n    {\n        float _6218 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10413 = _6210;\n        _10414 = _6218;\n        float _6225 = _6218 * _6218;\n        _10415 = _6225;\n        _10416 = _6225 * _6225;\n        float _6237 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10418 = _6237;\n        _10411 = 1.0f - (_6210 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6237, 0.0f, 1.0f), 5.0f))));\n        _10409 = true;\n    }\n    float3 _6256 = max(s.sheen_color, 0.0f.xxx);\n    float _6265 = max(_6256.x, max(_6256.y, _6256.z));\n    if (_6265 > 0.0f)\n    {\n        float _6273 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10419 = true;\n        _10420 = _6256;\n        _10421 = _6273;\n        _10422 = _6273 * _6273;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6273;\n        float _6290 = fa_sheen_albedo(param, param_1);\n        _10424 = _6290;\n        _10423 = 1.0f - min(_6265 * _6290, 1.0f);\n        _10409 = true;\n    }\n    _10412 = _10411 * _10423;\n    float _6309 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6309 != 0.0f)\n    {\n        float3 _6324 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6324;\n        if (dot(_6324, _6324) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6336 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6336.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6336.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6336.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6340 = t;\n        float3 _6341 = normalize(_6340);\n        t = _6341;\n        float3 _6366 = normalize((_6341 * cos(s.anisotropy_rotation)) + ((cross(n, _6341) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10426 = _6366;\n        _10427 = cross(n, _6366);\n        float _6376 = roughness * roughness;\n        float _6382 = lerp(_6376, 1.0f, _6309 * _6309);\n        bool _6384 = _6309 > 0.0f;\n        _10428 = _6384 ? _6382 : _6376;\n        _10429 = _6384 ? _6376 : _6382;\n        _10425 = _6309;\n        _10409 = true;\n    }\n    float _6401 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6401 > 0.0f)\n    {\n        float3 _6416 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6416;\n        if (dot(_6416, _6416) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6427 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6427.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6427.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6427.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6431 = t_1;\n        float3 _6432 = normalize(_6431);\n        t_1 = _6432;\n        float3 _6441 = cross(n, _6432) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10432 = normalize((t_1 * s.hair_flow.x) + (_6441 * s.hair_flow.y));\n        }\n        else\n        {\n            _10432 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6441 * sin(s.anisotropy_rotation)));\n        }\n        _10430 = true;\n        _10431 = _6401;\n        _10433 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10434 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10435 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10436 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6401;\n        _10409 = true;\n    }\n    FaLayers _10465 = { _10409, _10410, _10411, _10412, _10413, _10414, _10415, _10416, i.world_normal, _10418, _10419, _10420, _10421, _10422, _10423, _10424, _10425, _10426, _10427, _10428, _10429, _10430, _10431, _10432, _10433, _10434, _10435, _10436 };\n    return _10465;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5964 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5967 = _5964.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5967 * _5967, exp2((-9.27999973297119140625f) * ndv)) * _5967) + _5964.y)) + _5964.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5545 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5552 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5559 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5565 = dot(bx.xyz, d);\n    float _5569 = dot(by.xyz, d);\n    float _5573 = dot(bz.xyz, d);\n    float _5579;\n    if (_5565 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5579 = (1.0f - _5545) / _5565;\n    }\n    else\n    {\n        float _5593;\n        if (_5565 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5593 = ((-1.0f) - _5545) / _5565;\n        }\n        else\n        {\n            _5593 = 1000000015047466219876688855040.0f;\n        }\n        _5579 = _5593;\n    }\n    float tx = _5579;\n    float _5610;\n    if (_5569 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5610 = (1.0f - _5552) / _5569;\n    }\n    else\n    {\n        float _5623;\n        if (_5569 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5623 = ((-1.0f) - _5552) / _5569;\n        }\n        else\n        {\n            _5623 = 1000000015047466219876688855040.0f;\n        }\n        _5610 = _5623;\n    }\n    float ty = _5610;\n    float _5639;\n    if (_5573 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5639 = (1.0f - _5559) / _5573;\n    }\n    else\n    {\n        float _5652;\n        if (_5573 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5652 = ((-1.0f) - _5559) / _5573;\n        }\n        else\n        {\n            _5652 = 1000000015047466219876688855040.0f;\n        }\n        _5639 = _5652;\n    }\n    float _5664 = tx;\n    float _5667 = (_5664 > 0.0f) ? _5664 : 1000000015047466219876688855040.0f;\n    tx = _5667;\n    float _5668 = ty;\n    float _5671 = (_5668 > 0.0f) ? _5668 : 1000000015047466219876688855040.0f;\n    ty = _5671;\n    float _5681 = min(_5667, min(_5671, (_5639 > 0.0f) ? _5639 : 1000000015047466219876688855040.0f));\n    if (_5681 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5697 = (fa_world_pos + (d * _5681)) - posw.xyz;\n    float3 _5702;\n    if (dot(_5697, _5697) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5702 = normalize(_5697);\n    }\n    else\n    {\n        _5702 = d;\n    }\n    return _5702;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5411;\n    if (lv == 0)\n    {\n        _5411 = 0.0f;\n    }\n    else\n    {\n        _5411 = res + 2.0f;\n    }\n    float _5421;\n    if (lv == 0)\n    {\n        _5421 = 0.0f;\n    }\n    else\n    {\n        _5421 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5411, _5421)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5467;\n    if (res > 64.5f)\n    {\n        _5467 = 5.0f;\n    }\n    else\n    {\n        _5467 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5482 = clamp(rough, 0.0f, 1.0f) * (_5467 - 1.0f);\n    int _5489 = int(min(floor(_5482), _5467 - 2.0f));\n    float _5494 = _5482 - float(_5489);\n    float3 param = d;\n    float2 _5498 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5489;\n    float2 param_4 = _5498;\n    float3 _5508 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5494 < 0.00200000009499490261077880859375f)\n    {\n        return _5508;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5489 + 1;\n    float2 param_8 = _5498;\n    return lerp(_5508, fa_probe_level(param_5, param_6, param_7, param_8), _5494.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_684_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5728 = (1.0f - _684_fa_rpa_tile.w) - _684_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5732 = _5728 > 0.0005000000237487256526947021484375f;\n    bool _5738;\n    if (_5732)\n    {\n        _5738 = _684_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5738 = _5732;\n    }\n    if (_5738)\n    {\n        float _5744 = rough * rough;\n        float _5773 = 0.60000002384185791015625f * _5744;\n        outc = lerp(lerp(_684_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_684_fa_env_horizon.xyz, _684_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5744)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5773, 0.0500000007450580596923828125f + _5773, d.y).xxx), ((_684_fa_env_sky.xyz + _684_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5744 * 0.60000002384185791015625f).xxx) * _5728;\n    }\n    float4 _5838;\n    float4 _5859;\n    float4 _5873;\n    float4 _5887;\n    float4 _5901;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _684_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5728;\n        bool _5828;\n        if (_5732)\n        {\n            _5828 = _684_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5828 = _5732;\n        }\n        bool run = _5828;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5838 = _684_fa_rpa_tile;\n            }\n            else\n            {\n                _5838 = _684_fa_rpb_tile;\n            }\n            origin = _5838.xy;\n            res = _5838.z;\n            wgt = _5838.w;\n            run = _5838.w > 0.0f;\n            if (t == 1)\n            {\n                _5859 = _684_fa_rpa_pos;\n            }\n            else\n            {\n                _5859 = _684_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5873 = _684_fa_rpa_bx;\n            }\n            else\n            {\n                _5873 = _684_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5887 = _684_fa_rpa_by;\n            }\n            else\n            {\n                _5887 = _684_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5901 = _684_fa_rpa_bz;\n            }\n            else\n            {\n                _5901 = _684_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5859;\n                float4 param_2 = _5873;\n                float4 param_3 = _5887;\n                float4 param_4 = _5901;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6520 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6520, _6520) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6520), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6548;\n            if (L.aniso >= 0.0f)\n            {\n                _6548 = L.b;\n            }\n            else\n            {\n                _6548 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6548, v), _6548), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6579 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6579.x) + (L.f90.xxx * _6579.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6649 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6649.x) + _6649.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6710 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6714 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6725 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6725;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6710;\n    float param_5 = _6714;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6710.xxx);\n    FaLayers _6742 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6742;\n    float3 param_8 = _6725;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6714;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7408 = fa_light_unshadowed(param, param_1);\n        float _7416 = dot(_7408.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7416 > bestPower)\n        {\n            bestPower = _7416;\n            best = n;\n        }\n    }\n    float3 lit = (_684_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7445 = fa_light(param_2, param_3);\n        float _7453;\n        if (dot(s.normal, _7445.direction) > 0.5f)\n        {\n            _7453 = 1.0f;\n        }\n        else\n        {\n            _7453 = _7459_dark;\n        }\n        lit += ((s.albedo * _7445.color) * _7453);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7459_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2372_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2372_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4656 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4659;\n            if (_4656 == 0)\n            {\n                _4659 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4667;\n                if (_4656 == 1)\n                {\n                    _4667 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4675;\n                    if (_4656 == 2)\n                    {\n                        _4675 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4683;\n                        if (_4656 == 3)\n                        {\n                            _4683 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4693 = (_4656 == 4).xxx;\n                            _4683 = float3(_4693.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4693.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4693.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4675 = _4683;\n                    }\n                    _4667 = _4675;\n                }\n                _4659 = _4667;\n            }\n            paint = lerp(_4659, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4715 = int(_2372_fa_shadow_cfg.x + 0.5f);\n    float _4725 = dot(world - _2372_fa_shadow_eye.xyz, _2372_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4728 = _4715 > 0;\n    bool _4737;\n    if (_4728)\n    {\n        int param = _4715 - 1;\n        _4737 = _4725 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4737 = _4728;\n    }\n    if (_4737)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4741 = _4715 > 1;\n        bool _4748;\n        if (_4741)\n        {\n            _4748 = _4725 > _2372_fa_shadow_split.x;\n        }\n        else\n        {\n            _4748 = _4741;\n        }\n        if (_4748)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4752 = _4715 > 2;\n        bool _4759;\n        if (_4752)\n        {\n            _4759 = _4725 > _2372_fa_shadow_split.y;\n        }\n        else\n        {\n            _4759 = _4752;\n        }\n        if (_4759)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4763 = _4715 > 3;\n        bool _4770;\n        if (_4763)\n        {\n            _4770 = _4725 > _2372_fa_shadow_split.z;\n        }\n        else\n        {\n            _4770 = _4763;\n        }\n        if (_4770)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_684_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _9653 = int(fa_pv_info.x + 0.5f);\n    float3 _9657;\n    if (_9653 == 0)\n    {\n        _9657 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _9664;\n        if (_9653 == 1)\n        {\n            _9664 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _9674 = (_9653 == 2).xxx;\n            _9664 = float3(_9674.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _9674.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _9674.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _9657 = _9664;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _9657 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7552 = int2(frag) & int2(3, 3);\n    int _7555 = _7552.x;\n    int _7558 = _7552.y;\n    int _7559 = _7558 & 1;\n    int _7572 = _7558 >> 1;\n    return (float((4 * ((2 * ((_7555 & 1) ^ _7559)) + _7559)) + ((2 * ((_7555 >> 1) ^ _7572)) + _7572)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _7595 = _684_fa_retro.z > 0.5f;\n    if (_7595)\n    {\n        float3 param = c;\n        float3 _7600 = fa_linear_to_srgb(param);\n        c = _7600;\n    }\n    float _7605 = exp2(_684_fa_retro.x) - 1.0f;\n    float _7610;\n    if (_684_fa_retro.y > 0.5f)\n    {\n        float _7620;\n        if (gl_FragCoord.x >= _684_fa_stereo_px.x)\n        {\n            _7620 = _684_fa_stereo_px.x;\n        }\n        else\n        {\n            _7620 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_7620, 0.0f);\n        _7610 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7610 = 0.5f;\n    }\n    c = floor((c * _7605) + _7610.xxx) / _7605.xxx;\n    if (_7595)\n    {\n        float3 param_2 = c;\n        float3 _7650 = fa_srgb_to_linear(param_2);\n        c = _7650;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10180 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10180 = -_10180;\n    }\n    float2 param = fa_uv;\n    float2 _9729 = fa_retro_uv(param);\n    bool _9736 = _684_fa_stereo_px.x > 0.0f;\n    bool _9744;\n    if (_9736)\n    {\n        _9744 = gl_FragCoord.x >= _684_fa_stereo_px.x;\n    }\n    else\n    {\n        _9744 = _9736;\n    }\n    float4 _9745;\n    if (_9744)\n    {\n        _9745 = _684_fa_camera_pos_r;\n    }\n    else\n    {\n        _9745 = _684_fa_camera_pos;\n    }\n    float3 _9757 = normalize(_9745.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10193 = { fa_world_pos, _10180, fa_world_tangent, _9729, fa_vertex_color, _9757, gl_FrontFacing };\n    SurfaceInput param_2 = _10193;\n    Surface _9765 = fa_standard_surface(param_2);\n    float3 _10211 = _9765.albedo;\n    float _10212 = _9765.alpha;\n    float3 _10213 = _9765.normal;\n    float _10214 = _9765.metallic;\n    float _10215 = _9765.roughness;\n    float _10216 = _9765.occlusion;\n    float3 _10217 = _9765.emission;\n    float _10218 = _9765.clearcoat;\n    float _10219 = _9765.clearcoat_roughness;\n    float3 _10220 = _9765.sheen_color;\n    float _10221 = _9765.sheen_roughness;\n    float _10222 = _9765.anisotropy;\n    float _10223 = _9765.anisotropy_rotation;\n    float _10224 = _9765.specular;\n    float _10225 = _9765.ior;\n    float3 _10226 = _9765.specular_color;\n    float _10227 = _9765.transmission;\n    float _10228 = _9765.thickness;\n    float3 _10229 = _9765.attenuation_color;\n    float _10230 = _9765.attenuation_distance;\n    float _10231 = _9765.hair;\n    float _10232 = _9765.hair_shift;\n    float _10233 = _9765.hair_secondary_shift;\n    float3 _10234 = _9765.hair_secondary_color;\n    float _10235 = _9765.hair_wrap;\n    float2 _10236 = _9765.hair_flow;\n    SurfaceInput _10201 = { fa_world_pos, _10180, fa_world_tangent, _9729, fa_vertex_color, _9757, gl_FrontFacing };\n    SurfaceInput param_3 = _10201;\n    Surface param_4 = _9765;\n    surface(param_3, param_4);\n    _10211 = param_4.albedo;\n    _10212 = param_4.alpha;\n    _10213 = param_4.normal;\n    _10214 = param_4.metallic;\n    _10215 = param_4.roughness;\n    _10216 = param_4.occlusion;\n    _10217 = param_4.emission;\n    _10218 = param_4.clearcoat;\n    _10219 = param_4.clearcoat_roughness;\n    _10220 = param_4.sheen_color;\n    _10221 = param_4.sheen_roughness;\n    _10222 = param_4.anisotropy;\n    _10223 = param_4.anisotropy_rotation;\n    _10224 = param_4.specular;\n    _10225 = param_4.ior;\n    _10226 = param_4.specular_color;\n    _10227 = param_4.transmission;\n    _10228 = param_4.thickness;\n    _10229 = param_4.attenuation_color;\n    _10230 = param_4.attenuation_distance;\n    _10231 = param_4.hair;\n    _10232 = param_4.hair_shift;\n    _10233 = param_4.hair_secondary_shift;\n    _10234 = param_4.hair_secondary_color;\n    _10235 = param_4.hair_wrap;\n    _10236 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10180;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10211 = param_7;\n    _10213 = param_8;\n    if (_684_fa_emissive.w < 0.5f)\n    {\n        Surface _10342 = { _10211, _10212, _10213, _10214, _10215, _10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236 };\n        Surface param_9 = _10342;\n        float3 param_10 = _10180;\n        fa_apply_weather(param_9, param_10);\n        _10211 = param_9.albedo;\n        _10212 = param_9.alpha;\n        _10213 = param_9.normal;\n        _10214 = param_9.metallic;\n        _10215 = param_9.roughness;\n        _10216 = param_9.occlusion;\n        _10217 = param_9.emission;\n        _10218 = param_9.clearcoat;\n        _10219 = param_9.clearcoat_roughness;\n        _10220 = param_9.sheen_color;\n        _10221 = param_9.sheen_roughness;\n        _10222 = param_9.anisotropy;\n        _10223 = param_9.anisotropy_rotation;\n        _10224 = param_9.specular;\n        _10225 = param_9.ior;\n        _10226 = param_9.specular_color;\n        _10227 = param_9.transmission;\n        _10228 = param_9.thickness;\n        _10229 = param_9.attenuation_color;\n        _10230 = param_9.attenuation_distance;\n        _10231 = param_9.hair;\n        _10232 = param_9.hair_shift;\n        _10233 = param_9.hair_secondary_shift;\n        _10234 = param_9.hair_secondary_color;\n        _10235 = param_9.hair_wrap;\n        _10236 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_684_fa_emissive.w > 0.5f)\n    {\n        result = _10211;\n    }\n    else\n    {\n        float3 _9816 = _10213;\n        float3 _9817 = normalize(_9816);\n        bool _9823 = _684_fa_gi_px.z > 0.5f;\n        bool _9829;\n        if (_9823)\n        {\n            _9829 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _9829 = _9823;\n        }\n        if (_9829)\n        {\n            float3 param_11 = _9817;\n            float3 param_12 = _9757;\n            fa_pv_apply(param_11, param_12);\n        }\n        _10213 = _9817;\n        SurfaceInput _10209 = { fa_world_pos, _10180, fa_world_tangent, _9729, fa_vertex_color, _9757, gl_FrontFacing };\n        SurfaceInput param_13 = _10209;\n        Surface _10395 = { _10211, _10212, _9817, _10214, _10215, _10216, _10217, _10218, _10219, _10220, _10221, _10222, _10223, _10224, _10225, _10226, _10227, _10228, _10229, _10230, _10231, _10232, _10233, _10234, _10235, _10236 };\n        Surface param_14 = _10395;\n        float3 _9844 = lighting(param_13, param_14);\n        result = _9844;\n    }\n    float3 _9848 = result;\n    float3 _9849 = _9848 + _10217;\n    result = _9849;\n    float3 param_15 = _9849;\n    float3 param_16 = fa_world_pos;\n    float3 _9855 = fa_shadow_debug(param_15, param_16);\n    result = _9855;\n    float3 param_17 = _9855;\n    result = fa_pv_debug(param_17);\n    bool _9861 = _684_fa_fog.w > 0.0f;\n    bool _9868;\n    if (!_9861)\n    {\n        _9868 = _684_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9868 = _9861;\n    }\n    if (_9868)\n    {\n        bool _9884;\n        if (_9736)\n        {\n            _9884 = gl_FragCoord.x >= _684_fa_stereo_px.x;\n        }\n        else\n        {\n            _9884 = _9736;\n        }\n        float4 _9885;\n        if (_9884)\n        {\n            _9885 = _684_fa_camera_pos_r;\n        }\n        else\n        {\n            _9885 = _684_fa_camera_pos;\n        }\n        float3 _9895 = fa_world_pos - _9885.xyz;\n        float _9901 = dot(_9895, _684_fa_fog_c.xyz);\n        bool _9905 = _684_fa_fog_c.w > 0.5f;\n        float _9906;\n        if (_9905)\n        {\n            _9906 = _9901;\n        }\n        else\n        {\n            _9906 = length(_9895);\n        }\n        float _9918 = _9906 - _684_fa_fog_b.x;\n        if (_9918 > 0.0f)\n        {\n            float _9927 = _684_fa_fog.w * _9918;\n            float tau = _9927 * _9927;\n            if (_684_fa_fog_b.y > 0.0f)\n            {\n                float _9943;\n                if (_9905)\n                {\n                    _9943 = fa_world_pos.y - (_684_fa_fog_c.y * _9901);\n                }\n                else\n                {\n                    bool _9963;\n                    if (_9736)\n                    {\n                        _9963 = gl_FragCoord.x >= _684_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9963 = _9736;\n                    }\n                    float4 _9964;\n                    if (_9963)\n                    {\n                        _9964 = _684_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9964 = _684_fa_camera_pos;\n                    }\n                    _9943 = _9964.y;\n                }\n                float _9983 = lerp(_9943, fa_world_pos.y, clamp(_684_fa_fog_b.x / _9906, 0.0f, 1.0f));\n                float _9987 = fa_world_pos.y - _9983;\n                float _9992 = _9983 - _684_fa_fog_b.z;\n                float _9997 = fa_world_pos.y - _684_fa_fog_b.z;\n                bool _10000 = _9992 <= 0.0f;\n                bool _10001 = !_10000;\n                bool _10007;\n                if (_10001)\n                {\n                    _10007 = _684_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10007 = _10000;\n                }\n                float _10008;\n                if (_10007)\n                {\n                    _10008 = _684_fa_fog_b.y;\n                }\n                else\n                {\n                    _10008 = _684_fa_fog_b.y * exp(-min(_684_fa_fog_b.w * _9992, 80.0f));\n                }\n                bool _10035;\n                if (_10001)\n                {\n                    _10035 = _684_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10035 = _10000;\n                }\n                float _10036;\n                if (_10035)\n                {\n                    _10036 = _684_fa_fog_b.y * _9992;\n                }\n                else\n                {\n                    _10036 = (_684_fa_fog_b.y * (1.0f - exp(-min(_684_fa_fog_b.w * _9992, 80.0f)))) / _684_fa_fog_b.w;\n                }\n                bool _10061 = _9997 <= 0.0f;\n                bool _10068;\n                if (!_10061)\n                {\n                    _10068 = _684_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _10068 = _10061;\n                }\n                float _10069;\n                if (_10068)\n                {\n                    _10069 = _684_fa_fog_b.y * _9997;\n                }\n                else\n                {\n                    _10069 = (_684_fa_fog_b.y * (1.0f - exp(-min(_684_fa_fog_b.w * _9997, 80.0f)))) / _684_fa_fog_b.w;\n                }\n                float _10096;\n                if (abs(_9987) < 0.001000000047497451305389404296875f)\n                {\n                    _10096 = _10008;\n                }\n                else\n                {\n                    _10096 = (_10069 - _10036) / _9987;\n                }\n                tau += (_9918 * max(_10096, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_684_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9906 - _684_fa_retro_b.x) / max(_684_fa_retro_b.y - _684_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _684_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_684_fa_retro.x > 0.0f)\n    {\n        float3 param_18 = result;\n        float3 _10166 = fa_retro_depth(param_18);\n        result = _10166;\n    }\n    fa_frag_color = float4(result, _10212);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_684",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2372",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 10,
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
            "inst_name": "_684",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2372",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
            "inst_name": "_684",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2372",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
            "inst_name": "_684",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2372",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7459",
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
              "slot": 27,
              "stage": "fragment",
              "name": "fa_decal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
