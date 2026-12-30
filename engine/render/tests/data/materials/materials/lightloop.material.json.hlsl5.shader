{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6221[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _13119 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _755_fa_camera_pos : packoffset(c0);\n    float4 _755_fa_ambient : packoffset(c1);\n    float4 _755_fa_base_color : packoffset(c2);\n    float4 _755_fa_emissive : packoffset(c3);\n    float4 _755_fa_model_emissive : packoffset(c4);\n    float4 _755_fa_pbr : packoffset(c5);\n    float4 _755_fa_maps : packoffset(c6);\n    float4 _755_fa_fog : packoffset(c7);\n    float4 _755_fa_fog_b : packoffset(c8);\n    float4 _755_fa_fog_c : packoffset(c9);\n    float4 _755_fa_counts : packoffset(c10);\n    float4 _755_fa_env_sky : packoffset(c11);\n    float4 _755_fa_env_horizon : packoffset(c12);\n    float4 _755_fa_time : packoffset(c13);\n    float4 _755_fa_cl_vpx : packoffset(c14);\n    float4 _755_fa_cl_vpy : packoffset(c15);\n    float4 _755_fa_cl_vpw : packoffset(c16);\n    float4 _755_fa_cl_fwd : packoffset(c17);\n    float4 _755_fa_cl_grid : packoffset(c18);\n    float4 _755_fa_cl_info : packoffset(c19);\n    float4 _755_fa_layers_a : packoffset(c20);\n    float4 _755_fa_layers_b : packoffset(c21);\n    float4 _755_fa_layers_c : packoffset(c22);\n    float4 _755_fa_layers_d : packoffset(c23);\n    float4 _755_fa_ct_a : packoffset(c24);\n    float4 _755_fa_ct_b : packoffset(c25);\n    float4 _755_fa_ct_vpx : packoffset(c26);\n    float4 _755_fa_ct_vpy : packoffset(c27);\n    float4 _755_fa_ct_vpw : packoffset(c28);\n    float4 _755_fa_ct_fwd : packoffset(c29);\n    float4 _755_fa_tr_a : packoffset(c30);\n    float4 _755_fa_tr_b : packoffset(c31);\n    float4 _755_fa_probe_sh[9] : packoffset(c32);\n    float4 _755_fa_atlas : packoffset(c41);\n    float4 _755_fa_rpa_tile : packoffset(c42);\n    float4 _755_fa_rpa_pos : packoffset(c43);\n    float4 _755_fa_rpa_bx : packoffset(c44);\n    float4 _755_fa_rpa_by : packoffset(c45);\n    float4 _755_fa_rpa_bz : packoffset(c46);\n    float4 _755_fa_rpb_tile : packoffset(c47);\n    float4 _755_fa_rpb_pos : packoffset(c48);\n    float4 _755_fa_rpb_bx : packoffset(c49);\n    float4 _755_fa_rpb_by : packoffset(c50);\n    float4 _755_fa_rpb_bz : packoffset(c51);\n    float4 _755_fa_gi : packoffset(c52);\n    float4 _755_fa_gi_px : packoffset(c53);\n    float4 _755_fa_pv : packoffset(c54);\n    float4 _755_fa_retro : packoffset(c55);\n    float4 _755_fa_retro_b : packoffset(c56);\n    float4 _755_fa_layers_e : packoffset(c57);\n    float4 _755_fa_layers_f : packoffset(c58);\n    float4 _755_fa_leaf_a : packoffset(c59);\n    float4 _755_fa_leaf_b : packoffset(c60);\n    float4 _755_fa_weather : packoffset(c61);\n    float4 _755_fa_weather2 : packoffset(c62);\n    float4 _755_fa_vt[5] : packoffset(c63);\n    float4 _755_fa_weather3 : packoffset(c68);\n    float4 _755_fa_weather4 : packoffset(c69);\n    float4 _755_fa_camera_pos_r : packoffset(c70);\n    float4 _755_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2431_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2431_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2431_fa_shadow_info[4] : packoffset(c20);\n    float4 _2431_fa_shadow_split : packoffset(c24);\n    float4 _2431_fa_shadow_cfg : packoffset(c25);\n    float4 _2431_fa_shadow_bias : packoffset(c26);\n    float4 _2431_fa_shadow_eye : packoffset(c27);\n    float4 _2431_fa_shadow_fwd : packoffset(c28);\n    float4 _2431_fa_shadow_lcfg : packoffset(c29);\n    float4 _2431_fa_vsm_win[12] : packoffset(c30);\n    float4 _2431_fa_vsm_ax : packoffset(c42);\n    float4 _2431_fa_vsm_ay : packoffset(c43);\n    float4 _2431_fa_vsm_az : packoffset(c44);\n    float4 _2431_fa_vsm_sel : packoffset(c45);\n    float4 _2431_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7650_dark : packoffset(c0);\n    float _7650_fa_pad0 : packoffset(c0.y);\n    float _7650_fa_pad1 : packoffset(c0.z);\n    float _7650_fa_pad2 : packoffset(c0.w);\n    float _7650_skyAmount : packoffset(c1);\n    float _7650_fa_pad3 : packoffset(c1.y);\n    float _7650_fa_pad4 : packoffset(c1.z);\n    float _7650_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8113;\n    if (_755_fa_retro_b.z > 0.5f)\n    {\n        _8113 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8113 = uv;\n    }\n    return _8113;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1693 = _755_fa_cl_info.x < 0.0f;\n    bool _1700;\n    if (!_1693)\n    {\n        _1700 = _755_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1700 = _1693;\n    }\n    bool _1708;\n    if (!_1700)\n    {\n        _1708 = _755_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1708 = _1700;\n    }\n    bool _1715;\n    if (!_1708)\n    {\n        _1715 = _755_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1715 = _1708;\n    }\n    bool _1722;\n    if (!_1715)\n    {\n        _1722 = _755_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1722 = _1715;\n    }\n    if (_1722)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1732 = float4(world_pos, 1.0f);\n    float _1738 = dot(_755_fa_cl_vpw, _1732);\n    if (!(_1738 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1760 = float2(dot(_755_fa_cl_vpx, _1732), dot(_755_fa_cl_vpy, _1732)) / _1738.xx;\n    int _1764 = int(_755_fa_cl_grid.x);\n    int _1768 = int(_755_fa_cl_grid.y);\n    int param = (int(_755_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_755_fa_cl_fwd.xyz, world_pos) + _755_fa_cl_fwd.w, _755_fa_cl_grid.w) / _755_fa_cl_grid.w) * _755_fa_cl_grid.z)), 0, int(_755_fa_cl_info.y) - 1) * _1768) + clamp(int(floor(((_1760.y * 0.5f) + 0.5f) * _755_fa_cl_grid.y)), 0, _1768 - 1)) * _1764)) + clamp(int(floor(((_1760.x * 0.5f) + 0.5f) * _755_fa_cl_grid.x)), 0, _1764 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1844 = fa_cluster_texel(param);\n    return int2(int(_1844.x), int(_1844.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7252 = dot(_755_fa_ct_fwd.xyz, world_pos) + _755_fa_ct_fwd.w;\n    float _7255 = fwidth(_7252);\n    bool _7258 = _755_fa_ct_b.y > 0.5f;\n    bool _7265;\n    if (!_7258)\n    {\n        _7265 = _755_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7265 = _7258;\n    }\n    if (_7265)\n    {\n        fa_rt_slope = min(1.5f * _7255, 0.100000001490116119384765625f * _7252);\n    }\n    fa_cl_ndir = int(_755_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7280 = fa_cluster_lookup(param);\n    fa_cl_slot = _7280.x;\n    fa_cl_local = _7280.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _7691;\n    if (info.x < 0.0f)\n    {\n        _7691 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _7691 = info.x;\n    }\n    int _7702 = int(_7691);\n    int param = _7702 + (level >> 1);\n    float4 _7709 = fa_vt_texel(param);\n    float2 _7714;\n    if ((level & 1) == 0)\n    {\n        _7714 = _7709.xy;\n    }\n    else\n    {\n        _7714 = _7709.zw;\n    }\n    float2 _7732 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _7735 = frac(uv);\n    float2 _7749 = min(floor((_7735 * _7732) * 0.0078125f.xx), ceil(_7732 * 0.0078125f.xx) - 1.0f.xx);\n    int _7765 = (int(_7714.x) + (int(_7749.y) * int(_7714.y))) + int(_7749.x);\n    int param_1 = (_7702 + 8) + (_7765 >> 2);\n    float4 _7773 = fa_vt_texel(param_1);\n    int _7776 = _7765 & 3;\n    float _7780;\n    if (_7776 == 0)\n    {\n        _7780 = _7773.x;\n    }\n    else\n    {\n        float _7788;\n        if (_7776 == 1)\n        {\n            _7788 = _7773.y;\n        }\n        else\n        {\n            float _7796;\n            if (_7776 == 2)\n            {\n                _7796 = _7773.z;\n            }\n            else\n            {\n                _7796 = _7773.w;\n            }\n            _7788 = _7796;\n        }\n        _7780 = _7788;\n    }\n    float _7810 = max(_7780 - 1.0f, 0.0f);\n    float _7815 = floor(_7810 * 0.000244140625f);\n    float _7820 = _7810 - (_7815 * 4096.0f);\n    float _7824 = floor(_7820 * 0.015625f);\n    float2 _7840 = max(floor(info.yz * exp2(-_7815)), 1.0f.xx);\n    return float4((((float2(_7820 - (_7824 * 64.0f), _7824) * 136.0f) + 4.0f.xx) + clamp((_7735 * _7840) - (min(floor(_7749 * exp2(float(level) - _7815)), ceil(_7840 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _7840 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _7893 = dx * info.yz;\n    float2 _7898 = dy * info.yz;\n    float _7902 = dot(_7893, _7893);\n    float _7906 = dot(_7898, _7898);\n    float _7927 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _7936 = clamp((0.5f * log2(max(max(min(_7902, _7906), max(_7902, _7906) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _7927);\n    float _7939 = floor(_7936);\n    weight = _7936 - _7939;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7939);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_7939 + 1.0f, _7927));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _7966 = dx * tap.zw;\n    float2 _7971 = dy * tap.zw;\n    float _7979 = max(length(_7966), length(_7971)) * side;\n    float _7983;\n    if (_7979 > 4.0f)\n    {\n        _7983 = 4.0f / _7979;\n    }\n    else\n    {\n        _7983 = 1.0f;\n    }\n    return float4(_7966 * _7983, _7971 * _7983);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _8025 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _8031 = min(_8025, 128.0f.xx - _8025);\n    float3 _8044 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8052 = (min(_8031.x, _8031.y) < 2.0f).xxx;\n    return float4(float3(_8052.x ? 0.0f.xxx.x : _8044.x, _8052.y ? 0.0f.xxx.y : _8044.y, _8052.z ? 0.0f.xxx.z : _8044.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8097 = fa_linear_to_srgb(param);\n        c = _8097;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8105 = fa_srgb_to_linear(param_1);\n            c = _8105;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _560;\n    if (i.front_facing)\n    {\n        _560 = i.world_normal;\n    }\n    else\n    {\n        _560 = -i.world_normal;\n    }\n    float3 _584 = normalize(i.world_tangent.xyz - (_560 * dot(_560, i.world_tangent.xyz)));\n    float3 _612 = normalize(((_584 * m.x) + ((cross(_560, _584) * i.world_tangent.w) * m.y)) + (_560 * m.z));\n    float3 _615;\n    if (i.front_facing)\n    {\n        _615 = _612;\n    }\n    else\n    {\n        _615 = -_612;\n    }\n    return _615;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8242 = ddx(i.uv);\n    float2 _8246 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_755_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _755_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8242;\n        float2 param_3 = _8246;\n        float param_4 = _755_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8242;\n        float2 param_9 = _8246;\n        float4 param_10 = param_5;\n        float param_11 = _755_fa_vt[0].w;\n        float4 _8286 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8242;\n        float2 param_13 = _8246;\n        float4 param_14 = param_6;\n        float param_15 = _755_fa_vt[0].w;\n        float4 _8297 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8286.xy, _8286.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8297.xy, _8297.zw), param_7.xxxx);\n        if (_755_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _755_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _755_fa_env_horizon.w);\n    }\n    float param_19 = _755_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8356 = fa_tex_fix(param_21, param_22);\n    float4 _12960 = base_t;\n    _12960.x = _8356.x;\n    _12960.y = _8356.y;\n    _12960.z = _8356.z;\n    base_t = _12960;\n    float4 _8370 = (_12960 * _755_fa_base_color) * i.vertex_color;\n    float3 _12651 = i.world_normal;\n    float2 _12674 = 0.0f.xx;\n    if (_755_fa_maps.z > 0.5f)\n    {\n        float2 _8390 = ddx(i.uv);\n        float2 _8394 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_755_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _755_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8390;\n            float2 param_26 = _8394;\n            float param_27 = _755_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8390;\n            float2 param_32 = _8394;\n            float4 param_33 = param_28;\n            float param_34 = _755_fa_vt[1].w;\n            float4 _8433 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8390;\n            float2 param_36 = _8394;\n            float4 param_37 = param_29;\n            float param_38 = _755_fa_vt[1].w;\n            float4 _8444 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8433.xy, _8433.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8444.xy, _8444.zw), param_30.xxxx);\n            if (_755_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _755_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _755_fa_env_horizon.w);\n        }\n        float param_42 = _755_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8503 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8503 * 2.0f) - 1.0f.xxx;\n        bool _8510 = _755_fa_layers_f.w > 0.5f;\n        bool _8517;\n        if (_8510)\n        {\n            _8517 = _755_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8517 = _8510;\n        }\n        if (_8517)\n        {\n            _12674 = m.xy;\n        }\n        else\n        {\n            float3 _8526 = m;\n            float2 _8528 = _8526.xy * _755_fa_maps.x;\n            float3 _12969 = _8526;\n            _12969.x = _8528.x;\n            _12969.y = _8528.y;\n            m = _12969;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12969;\n            _12651 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8542 = ddx(i.uv);\n    float2 _8546 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_755_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _755_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8542;\n        float2 param_51 = _8546;\n        float param_52 = _755_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8542;\n        float2 param_57 = _8546;\n        float4 param_58 = param_53;\n        float param_59 = _755_fa_vt[2].w;\n        float4 _8585 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8542;\n        float2 param_61 = _8546;\n        float4 param_62 = param_54;\n        float param_63 = _755_fa_vt[2].w;\n        float4 _8596 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _8585.xy, _8585.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _8596.xy, _8596.zw), param_55.xxxx);\n        if (_755_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _755_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _755_fa_env_horizon.w);\n    }\n    float param_67 = _755_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8654 = fa_tex_fix(param_69, param_70);\n    float4 _12973 = mrt;\n    _12973.x = _8654.x;\n    _12973.y = _8654.y;\n    _12973.z = _8654.z;\n    mrt = _12973;\n    float2 _8678 = ddx(i.uv);\n    float2 _8682 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_755_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _755_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8678;\n        float2 param_74 = _8682;\n        float param_75 = _755_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _8678;\n        float2 param_80 = _8682;\n        float4 param_81 = param_76;\n        float param_82 = _755_fa_vt[3].w;\n        float4 _8721 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8678;\n        float2 param_84 = _8682;\n        float4 param_85 = param_77;\n        float param_86 = _755_fa_vt[3].w;\n        float4 _8732 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _8721.xy, _8721.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _8732.xy, _8732.zw), param_78.xxxx);\n        if (_755_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _755_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _755_fa_env_horizon.w);\n    }\n    float param_90 = _755_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8791 = fa_tex_fix(param_92, param_93);\n    float2 _8803 = ddx(i.uv);\n    float2 _8807 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_755_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _755_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8803;\n        float2 param_97 = _8807;\n        float param_98 = _755_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _8803;\n        float2 param_103 = _8807;\n        float4 param_104 = param_99;\n        float param_105 = _755_fa_vt[4].w;\n        float4 _8846 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8803;\n        float2 param_107 = _8807;\n        float4 param_108 = param_100;\n        float param_109 = _755_fa_vt[4].w;\n        float4 _8857 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _8846.xy, _8846.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _8857.xy, _8857.zw), param_101.xxxx);\n        if (_755_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _755_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _755_fa_env_horizon.w);\n    }\n    if (_755_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _755_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8927 = fa_tex_fix(param_115, param_116);\n    float _12656 = _755_fa_layers_a.x;\n    float _12657 = _755_fa_layers_a.y;\n    float _12660 = _755_fa_layers_a.z;\n    float _12659 = _755_fa_layers_b.w;\n    float _12662 = _755_fa_layers_c.x;\n    if (_755_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_755_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12656 *= _8791.y;\n            _12657 *= _8791.z;\n            _12659 *= occ_t.w;\n        }\n        if (_755_fa_layers_c.z > 1.5f)\n        {\n            _12660 *= mrt.x;\n            _12662 *= mrt.w;\n        }\n    }\n    Surface _12701 = { _8370.xyz, _8370.w, _12651, clamp(_755_fa_pbr.x * _8654.z, 0.0f, 1.0f), clamp(_755_fa_pbr.y * _8654.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_755_fa_maps.y * (_8791.x - 1.0f)), _755_fa_emissive.xyz + (_755_fa_model_emissive.xyz * _8927), _12656, _12657, _755_fa_layers_b.xyz, _12659, _12660, _755_fa_layers_a.w, _12662, _755_fa_layers_c.y, _755_fa_layers_d.xyz, _755_fa_tr_a.x, _755_fa_tr_a.y, _755_fa_tr_b.xyz, _755_fa_tr_a.z, _755_fa_layers_e.x, _755_fa_layers_e.y, _755_fa_layers_e.z, _755_fa_layers_f.xyz, _755_fa_layers_e.w, _12674 };\n    return _12701;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _11014 = fa_light_texel(param);\n    float2 _11019;\n    if ((level & 1) == 0)\n    {\n        _11019 = _11014.xy;\n    }\n    else\n    {\n        _11019 = _11014.zw;\n    }\n    float2 _11037 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _11051 = min(floor((uv * _11037) * 0.0078125f.xx), ceil(_11037 * 0.0078125f.xx) - 1.0f.xx);\n    int _11067 = (int(_11019.x) + (int(_11051.y) * int(_11019.y))) + int(_11051.x);\n    int param_1 = (base_levels + 8) + (_11067 >> 2);\n    float4 _11075 = fa_light_texel(param_1);\n    int _11078 = _11067 & 3;\n    float _11082;\n    if (_11078 == 0)\n    {\n        _11082 = _11075.x;\n    }\n    else\n    {\n        float _11090;\n        if (_11078 == 1)\n        {\n            _11090 = _11075.y;\n        }\n        else\n        {\n            float _11098;\n            if (_11078 == 2)\n            {\n                _11098 = _11075.z;\n            }\n            else\n            {\n                _11098 = _11075.w;\n            }\n            _11090 = _11098;\n        }\n        _11082 = _11090;\n    }\n    float _11112 = max(_11082 - 1.0f, 0.0f);\n    float _11116 = floor(_11112 * 0.000244140625f);\n    float _11121 = _11112 - (_11116 * 4096.0f);\n    float _11125 = floor(_11121 * 0.015625f);\n    float2 _11141 = max(floor(g0.yz * exp2(-_11116)), 1.0f.xx);\n    return float4(((float2(_11121 - (_11125 * 64.0f), _11125) * 136.0f) + 4.0f.xx) + clamp((uv * _11141) - (min(floor(_11051 * exp2(float(level) - _11116)), ceil(_11141 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _11141);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _11188 = int(_755_fa_retro_b.w + 0.5f);\n    int param = _11188 - 1;\n    float4 _11193 = fa_light_texel(param);\n    int param_1 = _11188;\n    float4 _11198 = fa_light_texel(param_1);\n    int param_2 = _11188 + 1;\n    float4 _11203 = fa_light_texel(param_2);\n    int param_3 = _11188 + 2;\n    float4 _11208 = fa_light_texel(param_3);\n    int param_4 = _11188 + 3;\n    float4 _11213 = fa_light_texel(param_4);\n    int param_5 = _11188 + 4;\n    float4 _11218 = fa_light_texel(param_5);\n    float4 _11224 = float4(world, 1.0f);\n    float _11231 = dot(_11198, _11224);\n    float3 _11238 = ddx(world);\n    float3 _11241 = ddy(world);\n    float2 _11246 = _11213.xy;\n    float2 _11249 = (float3(dot(_11193, _11224), _11231, dot(_11203, _11224)).xz * _11246) + 0.5f.xx;\n    bool _11253 = any(bool2(_11249.x < 0.0f.xx.x, _11249.y < 0.0f.xx.y));\n    bool _11260;\n    if (!_11253)\n    {\n        _11260 = any(bool2(_11249.x > 1.0f.xx.x, _11249.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _11260 = _11253;\n    }\n    if (_11260)\n    {\n        return;\n    }\n    float3 _11266 = _11193.xyz;\n    float3 _11270 = _11203.xyz;\n    float2 _11278 = _11208.yz;\n    float2 _11279 = (float2(dot(_11266, _11238), dot(_11270, _11238)) * _11246) * _11278;\n    float2 _11295 = (float2(dot(_11266, _11241), dot(_11270, _11241)) * _11246) * _11278;\n    float _11299 = dot(_11279, _11279);\n    float _11303 = dot(_11295, _11295);\n    float4 param_6 = _11208;\n    int param_7 = int(_11208.x + 0.5f);\n    float2 param_8 = _11249;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_11299, _11303), max(_11299, _11303) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _11213.z - 1.0f));\n    float4 _11336 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _11341 = _11336.xy - 0.5f.xx;\n    float2 _11344 = floor(_11341);\n    int2 _11345 = int2(_11344);\n    float2 _11356 = _11341 - _11344;\n    float4 _11363 = fa_emissive_tex.Load(int3(_11345, 0));\n    float4 _11371 = fa_emissive_tex.Load(int3(_11345 + int2(1, 0), 0));\n    float4 _11379 = fa_emissive_tex.Load(int3(_11345 + int2(0, 1), 0));\n    float4 _11387 = fa_emissive_tex.Load(int3(_11345 + int2(1, 1), 0));\n    int2 _11394 = _11345 + int2(int(_11208.w + 0.5f), 0);\n    float4 _11396 = fa_emissive_tex.Load(int3(_11394, 0));\n    float4 _11406 = fa_emissive_tex.Load(int3(_11394 + int2(1, 0), 0));\n    float4 _11416 = fa_emissive_tex.Load(int3(_11394 + int2(0, 1), 0));\n    float4 _11426 = fa_emissive_tex.Load(int3(_11394 + int2(1, 1), 0));\n    float _11437 = ((_11363.w * 65280.0f) + (_11396.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11446 = ((_11371.w * 65280.0f) + (_11406.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11455 = ((_11379.w * 65280.0f) + (_11416.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11464 = ((_11387.w * 65280.0f) + (_11426.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11471 = _11356.x;\n    float _11479 = _11356.y;\n    float _11482 = _11218.y;\n    float _11497 = 1.0f - smoothstep(0.0f, _755_fa_leaf_b.w, (_11231 - (_11218.x + (lerp(lerp(_11437, _11446, _11471), lerp(_11455, _11464, _11471), _11479) * _11482))) * _11218.z);\n    if (_11497 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11508 = _11471.xxxx;\n    float4 _11518 = _11479.xxxx;\n    float4 _11519 = lerp(lerp(_11363, _11371, _11508), lerp(_11379, _11387, _11508), _11518);\n    float4 _11536 = lerp(lerp(_11396, _11406, _11508), lerp(_11416, _11426, _11508), _11518);\n    float2 _11546 = 1.0f.xx / max(_11246 * _11336.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11584 = (_11536.xy * 2.0f) - 1.0f.xx;\n    float3 _11604 = (normalize(float3(-((lerp(_11446 - _11437, _11464 - _11455, _11479) * _11482) / _11546.x), 1.0f, -((lerp(_11455 - _11437, _11464 - _11446, _11471) * _11482) / _11546.y))) * sqrt(max(1.0f - dot(_11584, _11584), 0.0f))) + float3(_11584.x, 0.0f, _11584.y);\n    float3 _11629;\n    if (_11213.w > 0.5f)\n    {\n        float3 param_10 = _11519.xyz;\n        float param_11 = 1.0f;\n        float3 _11636 = fa_tex_fix(param_10, param_11);\n        _11629 = _11636;\n    }\n    else\n    {\n        _11629 = _11519.xyz;\n    }\n    float3 _11642 = _11497.xxx;\n    s.albedo = lerp(s.albedo, _11629, _11642);\n    s.normal = normalize(lerp(s.normal, normalize(((_11266 * _11604.x) + (_11198.xyz * _11604.y)) + (_11270 * _11604.z)), _11642));\n    s.roughness = lerp(s.roughness, _11536.z, _11497);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1924 = rect.zw - rect.xy;\n    float2 _1928 = _1924 * atlas;\n    float2 _1932 = ddx * _1928;\n    float2 _1936 = ddy * _1928;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1924), clamp(0.5f * log2(max(max(dot(_1932, _1932), dot(_1936, _1936)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1969 = _755_fa_counts.y < 0.5f;\n    bool _1976;\n    if (!_1969)\n    {\n        _1976 = _755_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1976 = _1969;\n    }\n    if (_1976)\n    {\n        return;\n    }\n    float3 _1982 = ddx(world_pos);\n    float3 _1985 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1989 = fa_cluster_texel(param);\n    int _1993 = int(_1989.w);\n    if (_1993 < 1)\n    {\n        return;\n    }\n    int _2003 = int(_755_fa_counts.y + 0.5f);\n    int param_1 = _2003;\n    float4 _2007 = fa_light_texel(param_1);\n    float2 _2010 = _2007.yz;\n    int _2014 = int(_2007.w);\n    int param_2 = _2003 + 1;\n    float4 _2019 = fa_light_texel(param_2);\n    float _2020 = _2019.x;\n    int _2026 = int(_755_fa_counts.w + 0.5f) - 1;\n    int _2030 = int(_1989.z);\n    float3 _2295;\n    for (int k = 0; k < _1993; k++)\n    {\n        int _2043 = _2030 + k;\n        int param_3 = _2014 + (_2043 >> 2);\n        int _2060 = (_2003 + 2) + (int(fa_light_texel(param_3)[_2043 & 3]) * 7);\n        int param_4 = _2060 + 6;\n        float4 _2065 = fa_light_texel(param_4);\n        if (((int(_2065.w + 0.5f) >> _2026) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2060;\n        float4 _2080 = fa_light_texel(param_5);\n        int param_6 = _2060 + 1;\n        float4 _2085 = fa_light_texel(param_6);\n        int param_7 = _2060 + 2;\n        float4 _2090 = fa_light_texel(param_7);\n        float3 _2093 = _2080.xyz;\n        float _2098 = dot(_2093, world_pos) + _2080.w;\n        float3 _2100 = _2085.xyz;\n        float _2105 = dot(_2100, world_pos) + _2085.w;\n        float3 _2107 = _2090.xyz;\n        float _2112 = dot(_2107, world_pos) + _2090.w;\n        bool _2117 = abs(_2098) > 0.5f;\n        bool _2125;\n        if (!_2117)\n        {\n            _2125 = abs(_2105) > 0.5f;\n        }\n        else\n        {\n            _2125 = _2117;\n        }\n        bool _2133;\n        if (!_2125)\n        {\n            _2133 = abs(_2112) > 0.5f;\n        }\n        else\n        {\n            _2133 = _2125;\n        }\n        if (_2133)\n        {\n            continue;\n        }\n        float _2148 = clamp(dot(geo_normal, normalize(_2107)) * _2065.z, 0.0f, 1.0f);\n        if (_2148 <= 0.0f)\n        {\n            continue;\n        }\n        float _2168 = (clamp((0.5f - abs(_2112)) * 10.0f, 0.0f, 1.0f) * _2148) * _2065.x;\n        float2 _2176 = float2(_2098 + 0.5f, 0.5f - _2105);\n        float2 _2186 = float2(dot(_2093, _1982), dot(_2100, _1982));\n        float2 _2196 = float2(dot(_2093, _1985), dot(_2100, _1985));\n        int param_8 = _2060 + 5;\n        float4 _2201 = fa_light_texel(param_8);\n        int param_9 = _2060 + 3;\n        float4 _2206 = fa_light_texel(param_9);\n        int param_10 = _2060 + 4;\n        float4 _2211 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2201.xyz;\n        bool _2221 = _2206.z > _2206.x;\n        if (_2221)\n        {\n            float4 param_11 = _2206;\n            float2 param_12 = _2176;\n            float2 param_13 = _2010;\n            float2 param_14 = _2186;\n            float2 param_15 = _2196;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2020 > 0.5f) && (_2020 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2247 = fa_dc_to_linear(param_16);\n                float4 _12752 = tx;\n                _12752.x = _2247.x;\n                _12752.y = _2247.y;\n                _12752.z = _2247.z;\n                tx = _12752;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2168 * tex_a) * _2201.w, 0.0f, 1.0f).xxx);\n        if (_2211.z > _2211.x)\n        {\n            float4 param_17 = _2211;\n            float2 param_18 = _2176;\n            float2 param_19 = _2010;\n            float2 param_20 = _2186;\n            float2 param_21 = _2196;\n            float4 _2291 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2020 > 1.5f)\n            {\n                float3 param_22 = _2291.xyz;\n                float3 _2301 = fa_dc_to_srgb(param_22);\n                _2295 = _2301;\n            }\n            else\n            {\n                _2295 = _2291.xyz;\n            }\n            float3 _2310 = (_2295 * 2.0f) - 1.0f.xxx;\n            float2 _2315 = _2310.xy * _2065.y;\n            float3 _2337 = (normalize(_2093) * _2315.x) + (normalize(_2100) * _2315.y);\n            float3 _2340 = normalize(normal);\n            normal = normalize(lerp(_2340, normalize((_2340 * max(_2310.z, 0.0500000007450580596923828125f)) + (_2337 - (_2340 * dot(_2340, _2337)))), clamp(_2168 * (_2221 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9258 = ix < org.x;\n    bool _9267;\n    if (!_9258)\n    {\n        _9267 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9267 = _9258;\n    }\n    bool _9275;\n    if (!_9267)\n    {\n        _9275 = iz < org.y;\n    }\n    else\n    {\n        _9275 = _9267;\n    }\n    bool _9284;\n    if (!_9275)\n    {\n        _9284 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9284 = _9275;\n    }\n    if (_9284)\n    {\n        return 0.0f;\n    }\n    int _9294 = ((ix & 31) * 32) + (iz & 31);\n    int _9299 = base + (_9294 >> 2);\n    float4 _9310 = fa_light_tex.Load(int3(int2(_9299 & 1023, _9299 >> 10), 0));\n    int _9313 = _9294 & 3;\n    float _9317;\n    if (_9313 == 0)\n    {\n        _9317 = _9310.x;\n    }\n    else\n    {\n        float _9325;\n        if (_9313 == 1)\n        {\n            _9325 = _9310.y;\n        }\n        else\n        {\n            float _9333;\n            if (_9313 == 2)\n            {\n                _9333 = _9310.z;\n            }\n            else\n            {\n                _9333 = _9310.w;\n            }\n            _9325 = _9333;\n        }\n        _9317 = _9325;\n    }\n    return float(y < (_9317 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_755_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9363 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9368 = _9363.xz - 0.5f.xx;\n    float2 _9371 = floor(_9368);\n    float2 _9375 = _9368 - _9371;\n    int _9379 = int(_9371.x);\n    int _9383 = int(_9371.y);\n    int _9387 = int(_755_fa_weather3.x);\n    int2 _9395 = int2(int(_755_fa_weather3.y), int(_755_fa_weather3.z));\n    int param = _9379;\n    int param_1 = _9383;\n    float _9403 = _9363.y;\n    float param_2 = _9403;\n    int param_3 = _9387;\n    int2 param_4 = _9395;\n    int _9411 = _9379 + 1;\n    int param_5 = _9411;\n    int param_6 = _9383;\n    float param_7 = _9403;\n    int param_8 = _9387;\n    int2 param_9 = _9395;\n    int _9425 = _9383 + 1;\n    int param_10 = _9379;\n    int param_11 = _9425;\n    float param_12 = _9403;\n    int param_13 = _9387;\n    int2 param_14 = _9395;\n    int param_15 = _9411;\n    int param_16 = _9425;\n    float param_17 = _9403;\n    int param_18 = _9387;\n    int2 param_19 = _9395;\n    float _9455 = _9375.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9455), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9455), _9375.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _755_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9045 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9055 = _9045 + dot(_9045, _9045.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9055.x + _9055.y) * _9055.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9069 = floor(p);\n    float2 _9072 = frac(p);\n    float2 _9080 = (_9072 * _9072) * (3.0f.xx - (_9072 * 2.0f));\n    float2 _9085 = mod(_9069, period.xx);\n    float2 _9092 = mod(_9069 + 1.0f.xx, period.xx);\n    float2 param = _9085;\n    float2 param_1 = float2(_9092.x, _9085.y);\n    float _9104 = _9080.x;\n    float2 param_2 = float2(_9085.x, _9092.y);\n    float2 param_3 = _9092;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9104), lerp(fa_hash21(param_2), fa_hash21(param_3), _9104), _9080.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9147 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9147 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9155 = xz * 3.0f;\n    float2 _9161 = mod(floor(_9155), 3840.0f.xx);\n    float2 param = _9161 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9179 = frac(_9155) - 0.5f.xx;\n    float2 param_1 = _9161 + 3.0f.xx;\n    float2 param_2 = _9161 + 29.0f.xx;\n    float2 _9197 = _9179 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9161 + 17.0f.xx;\n    float _9209 = frac((_755_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9212 = length(_9197);\n    float _9217 = _9212 - (_9209 * 0.3499999940395355224609375f);\n    return (_9197 / max(_9212, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9217 * 70.0f) * (((1.0f - _9209) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9217)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9179.x), abs(_9179.y))))) * _9147);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9471 = clamp(_755_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9471;\n    float _9475 = clamp(_755_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9475;\n    float _9479 = clamp(_755_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9479;\n    if (((_9471 <= 0.0f) && (_9475 <= 0.0f)) && (_9479 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9497 = 1.0f - fa_shelter(param);\n    float _9499 = wet;\n    float _9500 = _9499 * _9497;\n    wet = _9500;\n    float _9502 = snow;\n    float _9503 = _9502 * _9497;\n    snow = _9503;\n    float _9505 = pud;\n    float _9506 = _9505 * _9497;\n    pud = _9506;\n    if (((_9500 <= 0.0f) && (_9503 <= 0.0f)) && (_9506 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9521 = s.normal;\n    float _9525 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9521).y);\n    float _9528 = s.metallic;\n    float _9530 = 1.0f - clamp(_9528, 0.0f, 1.0f);\n    float _9534 = 1.0f - _9525;\n    float _9535 = wet * _9534;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9535) * _9530));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9535);\n    float _9558 = (0.300000011920928955078125f * _9535) * _9530;\n    if (_9558 > s.clearcoat)\n    {\n        s.clearcoat = _9558;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9571;\n    if (pud > 0.0f)\n    {\n        _9571 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9571 = 0.0f;\n    }\n    if (_9571 > 0.0f)\n    {\n        float2 _9589 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9589 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9589 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9623 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9571) * _9534;\n        if (_9623 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9623.xxx);\n            float _9638 = clamp(_755_fa_weather2.x, 0.0f, 1.0f);\n            if (_9638 > 0.0f)\n            {\n                float2 param_5 = _9589;\n                float param_6 = _9638;\n                float param_7 = fa_footprint;\n                float2 _9650 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9650.x, 0.0f, _9650.y) * _9623);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9623));\n            s.metallic *= (1.0f - _9623);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9623);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9623);\n            s.clearcoat = max(s.clearcoat, _9623);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_755_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9525 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9534;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9525);\n    s.clearcoat *= _9534;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9739 = float(3 << rootLevel);\n    float span = _9739;\n    float3 _9745 = floor(rel / _9739.xxx);\n    bool _9748 = any(bool3(_9745.x < 0.0f.xxx.x, _9745.y < 0.0f.xxx.y, _9745.z < 0.0f.xxx.z));\n    bool _9756;\n    if (!_9748)\n    {\n        _9756 = any(bool3(_9745.x >= dims.x, _9745.y >= dims.y, _9745.z >= dims.z));\n    }\n    else\n    {\n        _9756 = _9748;\n    }\n    if (_9756)\n    {\n        return 0;\n    }\n    int _9776 = int((_9745.x + (dims.x * (_9745.y + (dims.y * _9745.z)))) + 0.5f);\n    int param = base + (_9776 / 4);\n    int code = int(fa_light_texel(param)[_9776 & 3]);\n    float3 org = _9745 * span;\n    int _9794 = rootLevel + 2;\n    for (int k = 0; (k < _9794) && (code > 0); k++)\n    {\n        float _9807 = span;\n        float _9808 = _9807 * 0.5f;\n        span = _9808;\n        float3 _9810 = org;\n        float3 _9815 = step(_9810 + _9808.xxx, rel);\n        org = _9810 + (_9815 * _9808);\n        int _9833 = int(((_9815.x + (2.0f * _9815.y)) + (4.0f * _9815.z)) + 0.5f);\n        int param_1 = (base + code) + (_9833 / 4);\n        code = int(fa_light_texel(param_1)[_9833 & 3]);\n    }\n    int _9850;\n    if (code < 0)\n    {\n        _9850 = -code;\n    }\n    else\n    {\n        _9850 = 0;\n    }\n    return _9850;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5544_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5544_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5505 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5508 = _5505.x;\n    float _5510 = _5505.z;\n    float2 e = float2(_5508, _5510);\n    if (_5505.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5510)) * ((_5508 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5508)) * ((_5510 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9865 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9873 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9881 = fa_light_texel(param_2);\n    float _9885 = max(_9865.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9893 = (fa_world_pos - _9865.xyz) / _9885.xxx;\n    int _9900 = region + int(_9881.x + 0.5f);\n    int param_3 = _9900;\n    float3 param_4 = _9893;\n    float3 param_5 = _9873.xyz;\n    int param_6 = int(_9873.w + 0.5f);\n    int _9914 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9914 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9928 = _9893 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9932 = _9900 + _9914;\n    int param_7 = _9932;\n    float4 _9934 = fa_light_texel(param_7);\n    bool _9938 = _9934.x < 0.0f;\n    int _9941;\n    if (_9938)\n    {\n        _9941 = min(int(_9934.y + 0.5f), 8);\n    }\n    else\n    {\n        _9941 = 1;\n    }\n    float _9957 = 0.3257350027561187744140625f * n.y;\n    float _9961 = 0.3257350027561187744140625f * n.z;\n    float _9965 = 0.3257350027561187744140625f * n.x;\n    float _9973 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9980 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9990 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9997 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10011 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _10021 = 8 + int(_9881.w);\n    int _10033;\n    float _10190;\n    float _10203;\n    float _10217;\n    for (int i = 0; i < _9941; i++)\n    {\n        if (_9938)\n        {\n            int param_8 = (_9932 + 1) + (i / 4);\n            _10033 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10033 = _9914;\n        }\n        float4 brick = _9934;\n        if (_9938)\n        {\n            int param_9 = _9900 + _10033;\n            brick = fa_light_texel(param_9);\n        }\n        int _10066 = int(brick.x + 0.5f);\n        int _10069 = _10066 & 15;\n        float _10073 = float(1 << _10069);\n        bool _10076 = !_9938;\n        bool _10082;\n        if (_10076)\n        {\n            _10082 = (_10066 & 16) != 0;\n        }\n        else\n        {\n            _10082 = _10076;\n        }\n        bool _10086 = (_10066 & 32) != 0;\n        float3 spot = _9893;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9938)\n        {\n            float3 _10095 = spot;\n            float3 _10104 = clamp(_10095, brick.yzw, brick.yzw + (3.0f * _10073).xxx);\n            float _10111 = 1.0f - (length(_10095 - _10104) / _10073);\n            within = _10111;\n            spot = _10104;\n            if (!(_10111 > 0.0f))\n            {\n                continue;\n            }\n            float _10121 = 1.0f - within;\n            pull = within / max(_10121 * _10121, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9885 * _10073;\n            info.x = float(_10069);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _10148 = (spot - brick.yzw) / _10073.xxx;\n        float3 _10151 = floor(_10148);\n        float3 _10153 = clamp(_10151, 0.0f.xxx, 2.0f.xxx);\n        float3 _10158 = clamp(_10148 - _10153, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _10021; k++)\n        {\n            float _10176 = float(k & 1);\n            float _10180 = float((k >> 1) & 1);\n            float _10184 = float((k >> 2) & 1);\n            if (_10176 > 0.5f)\n            {\n                _10190 = _10158.x;\n            }\n            else\n            {\n                _10190 = 1.0f - _10158.x;\n            }\n            if (_10180 > 0.5f)\n            {\n                _10203 = _10158.y;\n            }\n            else\n            {\n                _10203 = 1.0f - _10158.y;\n            }\n            if (_10184 > 0.5f)\n            {\n                _10217 = _10158.z;\n            }\n            else\n            {\n                _10217 = 1.0f - _10158.z;\n            }\n            float w = (_10190 * _10203) * _10217;\n            float3 _10231 = _10153 + float3(_10176, _10180, _10184);\n            int _10244 = int(((_10231.x + (4.0f * _10231.y)) + (16.0f * _10231.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9900 + _10033) + 1) + (_10244 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10264 = int(blocks[_10244 & 3]);\n            if (_10264 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10264 < 0))\n            {\n                continue;\n            }\n            float2 _10292 = float2(float(_10264 % 102) * 10.0f, 1024.0f + (float(_10264 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_10086)\n            {\n                float2 param_11 = _10292 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _10318 = ((_9928 - (brick.yzw + (_10231 * _10073))) * _9885) - moved;\n            float _10321 = length(_10318);\n            if (_10321 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _10330 = _10318 / _10321.xxx;\n                float _10337 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_10330, n)) * 0.5f);\n                w *= (_10337 * _10337);\n                if (!_10082)\n                {\n                    float3 param_12 = _10330;\n                    float2 param_13 = (_10292 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _10358 = fa_gi_fetch(param_13);\n                    float _10365 = min(_10321 / _9881.y, 1.0f);\n                    float _10368 = _10358.x;\n                    if (_10365 > _10368)\n                    {\n                        float _10381 = max(_10358.y - (_10368 * _10368), 0.0f);\n                        float _10386 = _10365 - _10368;\n                        float _10395 = _10381 / max(_10381 + (_10386 * _10386), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_10395 * _10395) * _10395);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _10292 + float2(0.5f, 10.5f);\n            float4 _10416 = fa_gi_fetch(param_14);\n            float2 param_15 = _10292 + float2(1.5f, 10.5f);\n            float4 _10422 = fa_gi_fetch(param_15);\n            float2 param_16 = _10292 + float2(2.5f, 10.5f);\n            float4 _10428 = fa_gi_fetch(param_16);\n            float2 param_17 = _10292 + float2(3.5f, 10.5f);\n            float4 _10434 = fa_gi_fetch(param_17);\n            float2 param_18 = _10292 + float2(4.5f, 10.5f);\n            float4 _10440 = fa_gi_fetch(param_18);\n            float2 param_19 = _10292 + float2(5.5f, 10.5f);\n            float4 _10446 = fa_gi_fetch(param_19);\n            float2 param_20 = _10292 + float2(6.5f, 10.5f);\n            here += ((((((((((_10416.xyz * 0.2820948064327239990234375f) + (float3(_10416.w, _10422.xy) * _9957)) + (float3(_10422.zw, _10428.x) * _9961)) + (_10428.yzw * _9965)) + (_10434.xyz * _9973)) + (float3(_10434.w, _10440.xy) * _9980)) + (float3(_10440.zw, _10446.x) * _9990)) + (_10446.yzw * _9997)) + (fa_gi_fetch(param_20).xyz * _10011)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _10538 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_10538 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_10538 / total));\n        weights += _10538;\n        if (_10076 || (_10538 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10151, 1.0f.xxx), 2.0f);\n        }\n        if (_9938 && (_10538 > strongest))\n        {\n            strongest = _10538;\n            spacing = _9885 * _10073;\n            info.x = float(_10069);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9881.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _10612 = !moving;\n    bool _10619;\n    if (_10612)\n    {\n        _10619 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10619 = _10612;\n    }\n    if (_10619)\n    {\n        return;\n    }\n    float4 _10624 = slot;\n    float _10626 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10624;\n    spacing = _10626;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _10635 = left * layer.w;\n    bool _10638 = !(left > 0.001000000047497451305389404296875f);\n    bool _10645;\n    if (!_10638)\n    {\n        _10645 = !(_10635 > 0.0f);\n    }\n    else\n    {\n        _10645 = _10638;\n    }\n    if (_10645)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10635);\n    left -= _10635;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10663 = int(_755_fa_pv.x + 0.5f);\n    int _10668 = int(_755_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10668) && (i < 8); i++)\n    {\n        int param = _10663;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10710 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10710;\n        if (!(_10710.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10668 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _13119;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_755_fa_cl_info.x) + int(_755_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_755_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7182;\n    if (fa_lm.z > 0.5f)\n    {\n        _7182 = 0.0f;\n    }\n    else\n    {\n        _7182 = (1.0f - clamp(_755_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7198 = _755_fa_gi_px.y > 0.5f;\n    if ((_7182 >= 1.0f) && (!_7198))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7213 = fa_light_texel(param_1);\n    bool _7228;\n    if (_7198)\n    {\n        _7228 = (int(_7213.y + 0.5f) & (int(_755_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7228 = _7198;\n    }\n    if (_7228)\n    {\n        return 0.0f;\n    }\n    bool _7233 = _7182 < 1.0f;\n    bool _7239;\n    if (_7233)\n    {\n        _7239 = _7213.w > 0.5f;\n    }\n    else\n    {\n        _7239 = _7233;\n    }\n    return _7239 ? _7182 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _922 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _935 = (c - (ru * hx)) - p;\n        float3 _941 = ru * (2.0f * hx);\n        float _947 = max(dot(_941, _941), 9.9999999392252902907785028219223e-09f);\n        float _951 = dot(_935, _941);\n        float t = clamp((-_951) / _947, 0.0f, 1.0f);\n        if (_922)\n        {\n            float _966 = dot(r, _941);\n            float _972 = _947 - (_966 * _966);\n            if (abs(_972) > (9.9999997473787516355514526367188e-06f * _947))\n            {\n                t = clamp(((dot(r, _935) * _966) - _951) / _972, 0.0f, 1.0f);\n            }\n        }\n        return (p + _935) + (_941 * t);\n    }\n    float3 q = p;\n    float _1004 = dot(r, axis);\n    bool _1012;\n    if (_922)\n    {\n        _1012 = abs(_1004) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1012 = _922;\n    }\n    if (_1012)\n    {\n        float _1022 = dot(c - p, axis) / _1004;\n        if (_1022 > 0.0f)\n        {\n            q = p + (r * _1022);\n        }\n    }\n    float3 _1035 = q - c;\n    float2 xy = float2(dot(_1035, ru), dot(_1035, uu));\n    if (shape > 0.5f)\n    {\n        float _1050 = length(xy);\n        if (_1050 > hx)\n        {\n            xy *= (hx / _1050);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _803_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _803_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _841 = dot(d, right);\n    float _845 = dot(d, up);\n    float _856;\n    if (((_841 * _841) + (_845 * _845)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _856 = atan2(_845, _841) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _856 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_856 - floor(_856)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _627 = abs(d);\n    float _629 = _627.x;\n    float _631 = _627.y;\n    bool _632 = _629 >= _631;\n    bool _640;\n    if (_632)\n    {\n        _640 = _629 >= _627.z;\n    }\n    else\n    {\n        _640 = _632;\n    }\n    int _641;\n    if (_640)\n    {\n        _641 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _654;\n        if (_631 >= _627.z)\n        {\n            _654 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _654 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _641 = _654;\n    }\n    return _641;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1088 = fa_light_base(param);\n    bool _1092 = _755_fa_ambient.w > 4.5f;\n    int param_1 = _1088;\n    float4 _1096 = fa_light_texel(param_1);\n    int param_2 = _1088 + 1;\n    float4 _1101 = fa_light_texel(param_2);\n    float _1104 = _1101.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1114 = _1092 && (_1104 > 2.5f);\n    fa_light_is_area = _1114;\n    bool _1116 = _1104 < 0.5f;\n    float3 l;\n    if (_1116)\n    {\n        l = normalize(_1096.xyz);\n        if (_1092)\n        {\n            int param_3 = _1088 + 6;\n            float4 _1130 = fa_light_texel(param_3);\n            if (_1130.z > 0.5f)\n            {\n                int param_4 = _1088 + 4;\n                float4 _1140 = fa_light_texel(param_4);\n                int param_5 = _1088 + 5;\n                float4 _1145 = fa_light_texel(param_5);\n                float2 param_6 = _1130.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1140.xyz) * _1140.w, (-dot(world_pos, _1145.xyz)) * _1145.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1175 = _1096.xyz;\n        float3 _1177 = _1175 - world_pos;\n        float3 to_light = _1177;\n        float _1180 = length(_1177);\n        float reach = _1180;\n        bool front = true;\n        if (_1114)\n        {\n            int param_8 = _1088 + 7;\n            reach = max(_1180 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1088 + 4;\n            float4 _1204 = fa_light_texel(param_9);\n            int param_10 = _1088 + 5;\n            float4 _1209 = fa_light_texel(param_10);\n            int param_11 = _1088 + 6;\n            float4 _1214 = fa_light_texel(param_11);\n            float _1215 = _1214.w;\n            int param_12 = _1088 + 2;\n            float3 _1222 = normalize(fa_light_texel(param_12).xyz);\n            bool _1224 = _1215 > 1.5f;\n            bool _1232;\n            if (!_1224)\n            {\n                _1232 = dot(_1222, to_light) < 0.0f;\n            }\n            else\n            {\n                _1232 = _1224;\n            }\n            front = _1232;\n            float3 r = 0.0f.xxx;\n            bool _1238 = _755_fa_stereo_px.x > 0.0f;\n            bool _1249;\n            if (_1238)\n            {\n                _1249 = gl_FragCoord.x >= _755_fa_stereo_px.x;\n            }\n            else\n            {\n                _1249 = _1238;\n            }\n            float4 _1250;\n            if (_1249)\n            {\n                _1250 = _755_fa_camera_pos_r;\n            }\n            else\n            {\n                _1250 = _755_fa_camera_pos;\n            }\n            float3 _1263 = _1250.xyz - world_pos;\n            bool _1267 = dot(n, n) > 0.5f;\n            bool _1275;\n            if (_1267)\n            {\n                _1275 = dot(_1263, _1263) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1275 = _1267;\n            }\n            if (_1275)\n            {\n                r = reflect(-normalize(_1263), normalize(n));\n            }\n            float3 param_13 = _1175;\n            float3 param_14 = _1222;\n            float3 param_15 = _1204.xyz;\n            float3 param_16 = _1209.xyz;\n            float param_17 = _1204.w;\n            float param_18 = _1209.w;\n            float param_19 = _1215;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1311 = length(to_light);\n        dist = _1311;\n        l = to_light / max(_1311, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1325 = reach / max(_1096.w, 0.001000000047497451305389404296875f);\n        float _1331 = clamp(1.0f - (_1325 * _1325), 0.0f, 1.0f);\n        float _1333;\n        if (front)\n        {\n            _1333 = _1331 * _1331;\n        }\n        else\n        {\n            _1333 = 0.0f;\n        }\n        atten = _1333;\n        bool _1344 = _1104 < 2.5f;\n        if ((_1104 > 1.5f) && _1344)\n        {\n            int param_22 = _1088 + 2;\n            float4 _1352 = fa_light_texel(param_22);\n            float _1362 = _1352.w;\n            int param_23 = _1088 + 3;\n            float4 _1367 = fa_light_texel(param_23);\n            float _1368 = _1367.x;\n            float cos_inner = _1368;\n            if (_1368 > 1.5f)\n            {\n                cos_inner = lerp(_1362, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1362, cos_inner, dot(-l, normalize(_1352.xyz)));\n        }\n        if (_1092 && (_1104 < 1.5f))\n        {\n            int param_24 = _1088 + 6;\n            float4 _1392 = fa_light_texel(param_24);\n            if (_1392.z > 0.5f)\n            {\n                float3 _1400 = -to_light;\n                int param_25 = _1088 + 4;\n                int param_26 = _1088 + 5;\n                float3 _1414 = fa_light_texel(param_25).xyz;\n                float3 _1418 = fa_light_texel(param_26).xyz;\n                float3 _1427 = float3(dot(_1400, _1414), dot(_1400, _1418), dot(_1400, cross(_1414, _1418)));\n                float3 param_27 = _1427;\n                int _1431 = fa_cube_face(param_27);\n                int param_28 = _1431;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1458 = float2(dot(_1427, cross(param_29, param_30)), dot(_1427, param_30)) / max(dot(_1427, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1462 = _1431 / 3;\n                float2 param_31 = _1392.xy + (float2(float(_1431 - (_1462 * 3)), float(_1462)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1458.x), 0.5f - (0.5f * _1458.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1088 + 7;\n            float4 _1492 = fa_light_texel(param_33);\n            if (_1492.z > 0.5f)\n            {\n                int param_34 = _1088 + 2;\n                int param_35 = _1088 + 4;\n                int param_36 = _1088 + 5;\n                float2 param_37 = _1492.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1092 && _1344)\n            {\n                int param_42 = _1088 + 6;\n                float4 _1539 = fa_light_texel(param_42);\n                int param_43 = _1088 + 7;\n                float4 _1544 = fa_light_texel(param_43);\n                bool _1547 = _1539.z > 0.5f;\n                bool _1554;\n                if (!_1547)\n                {\n                    _1554 = _1544.z > 0.5f;\n                }\n                else\n                {\n                    _1554 = _1547;\n                }\n                if (_1554)\n                {\n                    int param_44 = _1088 + 2;\n                    float4 _1561 = fa_light_texel(param_44);\n                    float3 _1565 = normalize(_1561.xyz);\n                    int param_45 = _1088 + 4;\n                    float4 _1570 = fa_light_texel(param_45);\n                    int param_46 = _1088 + 5;\n                    float4 _1575 = fa_light_texel(param_46);\n                    if (_1547)\n                    {\n                        float3 _1583 = -to_light;\n                        float _1590 = _1561.w;\n                        float _1606 = 0.5f / max(dot(_1583, _1565) * (sqrt(max(1.0f - (_1590 * _1590), 0.0f)) / max(_1590, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1539.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1583, _1570.xyz) * _1606), 0.5f - (dot(_1583, _1575.xyz) * _1606));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1544.z > 0.5f)\n                    {\n                        float2 param_49 = _1544.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1565;\n                        float3 param_52 = _1570.xyz;\n                        float3 param_53 = _1575.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12422 = _1101.xyz * atten;\n    if (_1092)\n    {\n        _12422 *= fa_light_tint;\n    }\n    int _1675;\n    if (_1116)\n    {\n        _1675 = 0;\n    }\n    else\n    {\n        _1675 = ((_1104 > 1.5f) && (_1104 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12433 = { l, _12422, atten, 1.0f, dist, _1675 };\n    return _12433;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7534 = n < 0;\n    bool _7541;\n    if (!_7534)\n    {\n        _7541 = n >= fa_light_count();\n    }\n    else\n    {\n        _7541 = _7534;\n    }\n    if (_7541)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7549 = fa_cl_light(param);\n    int param_1 = _7549;\n    float _7553 = fa_baked_keep(param_1);\n    if (_7553 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7549;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7569 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _12639 = { _7569.direction, _7569.color * _7553, _7569.attenuation * _7553, _7569.shadow, _7569._distance, _7569.type };\n    return _12639;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5070 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5077 = fa_screen_tex.Load(int3(_5070, 0));\n    bool _5080 = _5077.w > 0.5f;\n    bool _5090;\n    if (_5080)\n    {\n        _5090 = abs(d - _5077.x) <= tol;\n    }\n    else\n    {\n        _5090 = _5080;\n    }\n    if (_5090)\n    {\n        best = min(best, mod(floor(_5077.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5070;\n    }\n    return best;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3266 = int(face.y + 0.5f);\n    int _3277 = 32 >> _3266;\n    int _3280 = 32 >> ((want < _3266) ? _3266 : want);\n    int n = _3280;\n    float2 _3292 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3304 = int2(clamp(floor(_3292 * float(_3280)), 0.0f.xx, float(_3280 - 1).xx));\n    int2 page = _3304;\n    int _3322 = (((((_3277 * _3277) - (_3280 * _3280)) * 4) / 3) + (_3304.y * _3280)) + _3304.x;\n    int param = int(face.x + 0.5f) + (_3322 >> 2);\n    float4 _3332 = fa_light_texel(param);\n    int _3335 = _3322 & 3;\n    float _3339;\n    if (_3335 == 0)\n    {\n        _3339 = _3332.x;\n    }\n    else\n    {\n        float _3347;\n        if (_3335 == 1)\n        {\n            _3347 = _3332.y;\n        }\n        else\n        {\n            float _3355;\n            if (_3335 == 2)\n            {\n                _3355 = _3332.z;\n            }\n            else\n            {\n                _3355 = _3332.w;\n            }\n            _3347 = _3355;\n        }\n        _3339 = _3347;\n    }\n    if (_3339 < 0.5f)\n    {\n        return -1;\n    }\n    int _3374 = int(_3339 + 0.5f);\n    int _3378 = (_3374 >> 14) & 15;\n    int _3380 = 32 >> _3378;\n    n = _3380;\n    float _3383 = float(_3380);\n    page = int2(clamp(floor(_3292 * _3383), 0.0f.xx, float(_3380 - 1).xx));\n    int _3395 = (_3374 & 16383) - 1;\n    int _3400 = int(_2431_fa_vsm_az.w + 0.5f);\n    float _3411 = ((2.0f * face.z) * q.z) / (_3383 * 128.0f);\n    float _3416;\n    if (biases.y > 0.0f)\n    {\n        _3416 = biases.y;\n    }\n    else\n    {\n        _3416 = 1.5f * _3411;\n    }\n    float3 _3430 = q + (dq * _3416);\n    float _3438 = _3430.z;\n    int _3458 = _3395 / _3400;\n    float2 _3468 = float2(float(_3395 - (_3458 * _3400)), float(_3458)) * 136.0f;\n    uv = ((_3468 + 4.0f.xx) + clamp(((((_3430.xy / ((2.0f * face.z) * max(_3438, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2431_fa_vsm_atlas.xy;\n    rect = float4((_3468 + 0.5f.xx) / _2431_fa_vsm_atlas.xy, (_3468 + 135.5f.xx) / _2431_fa_vsm_atlas.xy);\n    float _3498;\n    if (biases.x > 0.0f)\n    {\n        _3498 = biases.x;\n    }\n    else\n    {\n        _3498 = 1.5f * _3411;\n    }\n    z = float4(_3438 - (_3498 * (1.0f + (0.5f * biases.z))), _3411, (_3411 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3374 >> 18);\n    return _3378;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2478 = fa_shadow_depth(param, param_1);\n    float _2482;\n    if (conv.x < 0.5f)\n    {\n        _2482 = _2478;\n    }\n    else\n    {\n        _2482 = (conv.y * conv.z) / (conv.z - (_2478 * (conv.z - conv.y)));\n    }\n    return _2482;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2380;\n    if (gl_FragCoord.x >= _755_fa_stereo_px.x)\n    {\n        _2380 = _755_fa_stereo_px.x;\n    }\n    else\n    {\n        _2380 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2380, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2528 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2534 = float2(cos(_2528), sin(_2528));\n    float2 dir = _2534;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2543;\n        if (k < 0.0f)\n        {\n            _2543 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2543 = k;\n        }\n        float _2566 = clamp((_2543 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2584 = sqrt((float(i) + 0.5f) * 0.0625f) * _2566;\n            float2 param_3 = uv + (dir * (_2431_fa_shadow_bias.zw * _2584));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2598 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2598 < (zr - (_2584 * plane)))\n            {\n                sum += _2598;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2626 = sum / cnt;\n        float _2636;\n        if (k < 0.0f)\n        {\n            _2636 = (-k) / max(_2626, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2636 = k;\n        }\n        fa_shadow_want = ((max(zr - _2626, 0.0f) * unit) * _2636) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2534;\n    }\n    float lit = 0.0f;\n    int _2670 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2670; i_1++)\n    {\n        float _2689 = sqrt((float(i_1) + 0.5f) / float(_2670)) * radius;\n        float2 param_7 = uv + (dir * (_2431_fa_shadow_bias.zw * _2689));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2689 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2670);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3532 = _755_fa_pbr.z < 0.5f;\n    bool _3539;\n    if (!_3532)\n    {\n        _3539 = _2431_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3539 = _3532;\n    }\n    if (_3539)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2431_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3552 = fa_light_texel(param);\n    float _3553 = _3552.x;\n    if (_3553 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3562 = int(_3553 + 0.5f);\n    int param_1 = _3562;\n    float4 _3566 = fa_light_texel(param_1);\n    int param_2 = _3562 + 1;\n    float4 _3571 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3574 = _3566.y;\n    if (_3574 > 0.0f)\n    {\n        float _3591 = 1.0f - smoothstep(0.75f * _3574, _3574, length(world - _2431_fa_shadow_eye.xyz));\n        fade = _3591;\n        if (_3591 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3599 = _3566.x;\n    bool _3600 = _3599 > 2.5f;\n    int face = 0;\n    bool _3604 = _3599 > 3.5f;\n    bool _3616;\n    if (!_3604)\n    {\n        bool _3609 = !_3600;\n        bool _3615;\n        if (_3609)\n        {\n            _3615 = _3599 > 1.5f;\n        }\n        else\n        {\n            _3615 = _3609;\n        }\n        _3616 = _3615;\n    }\n    else\n    {\n        _3616 = _3604;\n    }\n    if (_3616)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3630 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3636 = sqrt(1.0f - (_3630 * _3630));\n    int _3641 = int(_3566.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3600)\n    {\n        int param_4 = _3562 + 2;\n        float4 _3660 = fa_light_texel(param_4);\n        int param_5 = (_3562 + 3) + face;\n        float4 _3667 = fa_light_texel(param_5);\n        if (_3667.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3678 = world - lpos;\n        float3 axis;\n        if (_3604)\n        {\n            int param_6 = face;\n            float3 param_7 = _3678;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3636;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3562 + 4;\n            float3 _3708 = fa_light_texel(param_12).xyz;\n            int param_13 = _3562 + 5;\n            float3 _3714 = fa_light_texel(param_13).xyz;\n            int param_14 = _3562 + 6;\n            float3 _3720 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3678, _3708), dot(_3678, _3714), dot(_3678, _3720));\n            float3 _3740 = float3(dot(n, _3708), dot(n, _3714), dot(n, _3720));\n            axis = _3740;\n            dq = _3740 * _3636;\n        }\n        planes = _3660.xy;\n        bool _3750 = q.z < _3660.x;\n        bool _3759;\n        if (!_3750)\n        {\n            _3759 = q.z > planes.y;\n        }\n        else\n        {\n            _3759 = _3750;\n        }\n        bool _3772;\n        if (!_3759)\n        {\n            _3772 = abs(q.x) > (_3660.w * q.z);\n        }\n        else\n        {\n            _3772 = _3759;\n        }\n        bool _3785;\n        if (!_3772)\n        {\n            _3785 = abs(q.y) > (_3660.w * q.z);\n        }\n        else\n        {\n            _3785 = _3772;\n        }\n        if (_3785)\n        {\n            return 1.0f;\n        }\n        float _3792 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3571.xy, min(sqrt(1.0f - (_3792 * _3792)) / max(abs(dot(n, _3678)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3667.xy, _3660.w, 0.0f);\n        int _3865 = clamp(int(floor(log2(max(max((_2431_fa_vsm_sel.x * dot(world - _2431_fa_shadow_eye.xyz, _2431_fa_shadow_fwd.xyz)) + _2431_fa_vsm_sel.y, 0.0f) / max(_3660.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3571.z)), int(_3667.z + 0.5f), 5);\n        own = _3865;\n        bool _3870 = (_3641 == 2) && (_3865 < 5);\n        wide = _3870;\n        tries = _3870 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3879 = (_3562 + 2) + (face * 6);\n        int param_15 = _3879;\n        int param_16 = _3879 + 1;\n        int param_17 = _3879 + 3;\n        float4 _3893 = fa_light_texel(param_17);\n        int param_18 = _3879 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3879 + 5;\n        float4 _3902 = fa_light_texel(param_19);\n        float _3914 = _3902.x * max(dot(_3893, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3931 = clamp(dot(n, _3893.xyz), -1.0f, 1.0f);\n        float _3950 = min(sqrt(1.0f - (_3931 * _3931)) / max(abs(dot(n, world - lpos)) / max(dot(_3893, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3953 = _3571.y;\n        float _3955;\n        if (_3953 > 0.0f)\n        {\n            _3955 = _3953;\n        }\n        else\n        {\n            _3955 = 1.5f * _3914;\n        }\n        float4 _3975 = float4(world + (n * (_3955 * _3636)), 1.0f);\n        float _3979 = dot(_3893, _3975);\n        if (_3979 < _3902.y)\n        {\n            return 1.0f;\n        }\n        float2 _3996 = float2(dot(fa_light_texel(param_15), _3975), dot(fa_light_texel(param_16), _3975)) / _3979.xx;\n        uv = _3996;\n        bool _4001 = _3996.x < rect.x;\n        bool _4010;\n        if (!_4001)\n        {\n            _4010 = uv.x > rect.z;\n        }\n        else\n        {\n            _4010 = _4001;\n        }\n        bool _4019;\n        if (!_4010)\n        {\n            _4019 = uv.y < rect.y;\n        }\n        else\n        {\n            _4019 = _4010;\n        }\n        bool _4028;\n        if (!_4019)\n        {\n            _4028 = uv.y > rect.w;\n        }\n        else\n        {\n            _4028 = _4019;\n        }\n        if (_4028)\n        {\n            return 1.0f;\n        }\n        float _4034 = _3571.x;\n        float _4036;\n        if (_4034 > 0.0f)\n        {\n            _4036 = _4034;\n        }\n        else\n        {\n            _4036 = 1.5f * _3914;\n        }\n        z = float4(_3979 - (_4036 * (1.0f + (0.5f * _3950))), _3914, (_3914 * min(_3950, 3.0f)) * 0.5f, 0.0f);\n        planes = _3902.yz;\n    }\n    float s = -1.0f;\n    int _4076;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4108;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3600)\n        {\n            if (wide)\n            {\n                _4076 = min((own + 2), 5);\n            }\n            else\n            {\n                _4076 = own;\n            }\n            int param_20 = _4076;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4097 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4097;\n            if (_4097 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4108 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4108 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3641;\n        float param_37 = _3566.w;\n        float param_38 = _4108;\n        float _4151 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4151 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4151;\n        if (_3600)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4171;\n    if (s < 0.0f)\n    {\n        _4171 = 1.0f;\n    }\n    else\n    {\n        _4171 = lerp(1.0f, s, fade);\n    }\n    return _4171;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5110 = _755_fa_ct_b.w > 0.5f;\n    bool _5116;\n    if (_5110)\n    {\n        _5116 = _755_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5116 = _5110;\n    }\n    bool _5122;\n    if (_5116)\n    {\n        _5122 = _2431_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5122 = _5116;\n    }\n    if (_5122)\n    {\n        int param = (int(_2431_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5134 = fa_light_texel(param);\n        float _5135 = _5134.z;\n        if (_5135 > 0.5f)\n        {\n            traced = true;\n            float _5148 = dot(_755_fa_ct_fwd.xyz, world) + _755_fa_ct_fwd.w;\n            float _5153 = fa_rt_slope;\n            float _5154 = ((0.00200000009499490261077880859375f * _5148) + 0.00999999977648258209228515625f) + _5153;\n            float4 _5160 = float4(world, 1.0f);\n            float _5165 = dot(_755_fa_ct_vpw, _5160);\n            if (_5165 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5182 = float2(dot(_755_fa_ct_vpx, _5160), dot(_755_fa_ct_vpy, _5160)) / _5165.xx;\n                float _5187 = (_5182.x * 0.5f) + 0.5f;\n                float _5191;\n                if (_755_fa_ct_a.y > 0.5f)\n                {\n                    _5191 = (_5182.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5191 = 0.5f - (_5182.y * 0.5f);\n                }\n                bool _5207 = _5187 >= 0.0f;\n                bool _5213;\n                if (_5207)\n                {\n                    _5213 = _5187 < 1.0f;\n                }\n                else\n                {\n                    _5213 = _5207;\n                }\n                bool _5219;\n                if (_5213)\n                {\n                    _5219 = _5191 >= 0.0f;\n                }\n                else\n                {\n                    _5219 = _5213;\n                }\n                bool _5225;\n                if (_5219)\n                {\n                    _5225 = _5191 < 1.0f;\n                }\n                else\n                {\n                    _5225 = _5219;\n                }\n                if (_5225)\n                {\n                    int2 _5232 = int2(_755_fa_ct_a.zw);\n                    int2 _5243 = clamp(int2(float2(_5187, _5191) * _755_fa_ct_a.zw), int2(0, 0), _5232 - int2(1, 1));\n                    bool _5246 = _5135 < 1.5f;\n                    float _5247;\n                    if (_5246)\n                    {\n                        _5247 = 1.0f;\n                    }\n                    else\n                    {\n                        _5247 = (_5135 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5261 = fa_screen_tex.Load(int3(_5243, 0));\n                    bool _5264 = _5261.w > 0.5f;\n                    bool _5274;\n                    if (_5264)\n                    {\n                        _5274 = abs(_5148 - _5261.x) <= _5154;\n                    }\n                    else\n                    {\n                        _5274 = _5264;\n                    }\n                    if (_5274)\n                    {\n                        best = mod(floor(_5261.z / _5247), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5243;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5243 + int2(-1, -1);\n                        int2 param_2 = _5232;\n                        float param_3 = _5148;\n                        float param_4 = _5154;\n                        float param_5 = _5247;\n                        float param_6 = best;\n                        float _5299 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5299;\n                        int2 param_7 = _5243 + int2(0, -1);\n                        int2 param_8 = _5232;\n                        float param_9 = _5148;\n                        float param_10 = _5154;\n                        float param_11 = _5247;\n                        float param_12 = _5299;\n                        float _5314 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5314;\n                        int2 param_13 = _5243 + int2(1, -1);\n                        int2 param_14 = _5232;\n                        float param_15 = _5148;\n                        float param_16 = _5154;\n                        float param_17 = _5247;\n                        float param_18 = _5314;\n                        float _5329 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5329;\n                        int2 param_19 = _5243 + int2(-1, 0);\n                        int2 param_20 = _5232;\n                        float param_21 = _5148;\n                        float param_22 = _5154;\n                        float param_23 = _5247;\n                        float param_24 = _5329;\n                        float _5344 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5344;\n                        int2 param_25 = _5243 + int2(1, 0);\n                        int2 param_26 = _5232;\n                        float param_27 = _5148;\n                        float param_28 = _5154;\n                        float param_29 = _5247;\n                        float param_30 = _5344;\n                        float _5359 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5359;\n                        int2 param_31 = _5243 + int2(-1, 1);\n                        int2 param_32 = _5232;\n                        float param_33 = _5148;\n                        float param_34 = _5154;\n                        float param_35 = _5247;\n                        float param_36 = _5359;\n                        float _5374 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5374;\n                        int2 param_37 = _5243 + int2(0, 1);\n                        int2 param_38 = _5232;\n                        float param_39 = _5148;\n                        float param_40 = _5154;\n                        float param_41 = _5247;\n                        float param_42 = _5374;\n                        float _5389 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5389;\n                        int2 param_43 = _5243 + int2(1, 1);\n                        int2 param_44 = _5232;\n                        float param_45 = _5148;\n                        float param_46 = _5154;\n                        float param_47 = _5247;\n                        float param_48 = _5389;\n                        float _5404 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5404;\n                    }\n                    if ((_755_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5423 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5232.x, 0), 0));\n                        float _5427;\n                        if (_5246)\n                        {\n                            _5427 = _5423.y;\n                        }\n                        else\n                        {\n                            float _5435;\n                            if (_5135 < 2.5f)\n                            {\n                                _5435 = _5423.z;\n                            }\n                            else\n                            {\n                                _5435 = _5423.w;\n                            }\n                            _5427 = _5435;\n                        }\n                        if (_5427 < 16777214.0f)\n                        {\n                            float param_49 = _5427;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5454 = !traced;\n    bool _5461;\n    if (!_5454)\n    {\n        _5461 = _755_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5461 = _5454;\n    }\n    if (_5461)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5474 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5474;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2419;\n    if (i == 0)\n    {\n        _2419 = _2431_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2437;\n        if (i == 1)\n        {\n            _2437 = _2431_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2445;\n            if (i == 2)\n            {\n                _2445 = _2431_fa_shadow_split.z;\n            }\n            else\n            {\n                _2445 = _2431_fa_shadow_split.w;\n            }\n            _2437 = _2445;\n        }\n        _2419 = _2437;\n    }\n    return _2419;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2735 = max(_2431_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2740 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2746 = sqrt(1.0f - (_2740 * _2740));\n    float _2754 = min(_2746 / max(_2740, 0.20000000298023223876953125f), 4.0f);\n    float _2759;\n    if (_2431_fa_shadow_bias.y > 0.0f)\n    {\n        _2759 = _2431_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2759 = 1.5f * _2431_fa_shadow_info[ci].x;\n    }\n    float4 _2784 = mul(float4(world + (n * (_2759 * _2746)), 1.0f), _2431_fa_shadow_mat[ci]);\n    rect = _2431_fa_shadow_rect[ci];\n    uv = _2784.xy;\n    z = 0.0f.xxxx;\n    float _2792 = _2784.x;\n    bool _2795 = _2792 < rect.x;\n    bool _2804;\n    if (!_2795)\n    {\n        _2804 = _2792 > rect.z;\n    }\n    else\n    {\n        _2804 = _2795;\n    }\n    bool _2813;\n    if (!_2804)\n    {\n        _2813 = _2784.y < rect.y;\n    }\n    else\n    {\n        _2813 = _2804;\n    }\n    bool _2822;\n    if (!_2813)\n    {\n        _2822 = _2784.y > rect.w;\n    }\n    else\n    {\n        _2822 = _2813;\n    }\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = _2784.z > 1.0f;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return false;\n    }\n    float _2838;\n    if (_2431_fa_shadow_bias.x > 0.0f)\n    {\n        _2838 = _2431_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2838 = 1.5f * _2431_fa_shadow_info[ci].x;\n    }\n    z = float4(_2784.z - ((_2838 * (1.0f + (0.5f * _2754))) / _2735), _2431_fa_shadow_info[ci].x, _2735, ((_2431_fa_shadow_info[ci].x * min(_2754, 3.0f)) * 0.5f) / _2735);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2431_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2888 = fa_vsm_texel(param);\n    int _2891 = entry & 3;\n    float _2894;\n    if (_2891 == 0)\n    {\n        _2894 = _2888.x;\n    }\n    else\n    {\n        float _2902;\n        if (_2891 == 1)\n        {\n            _2902 = _2888.y;\n        }\n        else\n        {\n            float _2910;\n            if (_2891 == 2)\n            {\n                _2910 = _2888.z;\n            }\n            else\n            {\n                _2910 = _2888.w;\n            }\n            _2902 = _2910;\n        }\n        _2894 = _2902;\n    }\n    return _2894;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2937 = 0.125f * exp2(float(level));\n    float _2943 = exp2(float(got - level));\n    float _2966 = _2937 * _2943;\n    return float4(_2431_fa_vsm_win[got].xy + (floor((page + floor(((_2431_fa_vsm_win[level].xy - _2431_fa_vsm_win[got].xy) / _2937.xx) + 0.5f.xx)) / _2943.xx) * _2966), _2966, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2985 = 0.125f * exp2(float(level));\n    float2 _2994 = floor((at - _2431_fa_vsm_win[level].xy) / _2985.xx);\n    float _2996 = _2994.x;\n    bool _2997 = _2996 < 0.0f;\n    bool _3004;\n    if (!_2997)\n    {\n        _3004 = _2994.y < 0.0f;\n    }\n    else\n    {\n        _3004 = _2997;\n    }\n    bool _3011;\n    if (!_3004)\n    {\n        _3011 = _2996 >= 64.0f;\n    }\n    else\n    {\n        _3011 = _3004;\n    }\n    bool _3018;\n    if (!_3011)\n    {\n        _3018 = _2994.y >= 64.0f;\n    }\n    else\n    {\n        _3018 = _3011;\n    }\n    if (_3018)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3034 = (int2(_2431_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2994)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3034.y * 64) + _3034.x;\n    float _3046 = fa_vsm_entry(param, param_1);\n    if (_3046 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3058 = (int(_3046 + 0.5f) >> 14) & 15;\n    if (_3058 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3058;\n        float2 param_4 = _2994;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3046);\n    }\n    return float4(_2431_fa_vsm_win[level].xy + (_2994 * _2985), _2985, _3046);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3095 = int(found.w + 0.5f);\n    int _3103 = (_3095 & 16383) - 1;\n    int _3109 = int(_2431_fa_vsm_az.w + 0.5f);\n    float _3113 = found.z * 0.0078125f;\n    float _3118;\n    if (_2431_fa_shadow_bias.y > 0.0f)\n    {\n        _3118 = _2431_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3118 = found.z * 0.01171875f;\n    }\n    float _3131 = _3118 * b.z;\n    int _3157 = _3103 / _3109;\n    float2 _3168 = float2(float(_3103 - (_3157 * _3109)), float(_3157)) * 136.0f;\n    uv = ((_3168 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3131)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2431_fa_vsm_atlas.xy;\n    rect = float4((_3168 + 0.5f.xx) / _2431_fa_vsm_atlas.xy, (_3168 + 135.5f.xx) / _2431_fa_vsm_atlas.xy);\n    float _3202 = max(_2431_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3207;\n    if (_2431_fa_shadow_bias.x > 0.0f)\n    {\n        _3207 = _2431_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3207 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3131)) - _2431_fa_vsm_ax.w) * _2431_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3207 * (1.0f + (0.5f * b.w))) / _3202), _3113, _3202, ((_3113 * min(b.w, 3.0f)) * 0.5f) / _3202);\n    fa_vsm_fresh = float(_3095 >> 18);\n    return (_3095 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_755_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4191 = int(_2431_fa_shadow_cfg.x + 0.5f);\n    if (_4191 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4200 = _2431_fa_shadow_lcfg.y > 0.5f;\n    float _4210 = dot(world - _2431_fa_shadow_eye.xyz, _2431_fa_shadow_fwd.xyz);\n    float _4213;\n    if (_4200)\n    {\n        _4213 = _2431_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4191 - 1;\n        _4213 = fa_shadow_split_at(param);\n    }\n    if (_4210 > _4213)\n    {\n        return 1.0f;\n    }\n    int _4235 = int(_2431_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4200)\n    {\n        int _4252 = int(_2431_fa_vsm_sel.w + 0.5f);\n        float _4267 = log2(max(((_2431_fa_vsm_sel.x * _4210) + _2431_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2431_fa_vsm_sel.z;\n        int _4272 = clamp(int(floor(_4267)), 0, _4252);\n        own = _4272;\n        if (((_2431_fa_shadow_cfg.y > 0.0f) && (_4267 > 0.0f)) && (_4272 < _4252))\n        {\n            t = clamp((frac(_4267) - (1.0f - _2431_fa_shadow_cfg.y)) / _2431_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4297 = (_4235 == 2) && (own < _4252);\n        wide = _4297;\n        int _4299;\n        if (_4297)\n        {\n            _4299 = min((own + 2), _4252);\n        }\n        else\n        {\n            _4299 = own;\n        }\n        m = _4299;\n        end = _4252 + 1;\n        tries = _4252 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4315 = _4191 > 1;\n        bool _4322;\n        if (_4315)\n        {\n            _4322 = _4210 > _2431_fa_shadow_split.x;\n        }\n        else\n        {\n            _4322 = _4315;\n        }\n        if (_4322)\n        {\n            m = 1;\n        }\n        bool _4326 = _4191 > 2;\n        bool _4333;\n        if (_4326)\n        {\n            _4333 = _4210 > _2431_fa_shadow_split.y;\n        }\n        else\n        {\n            _4333 = _4326;\n        }\n        if (_4333)\n        {\n            m = 2;\n        }\n        bool _4337 = _4191 > 3;\n        bool _4344;\n        if (_4337)\n        {\n            _4344 = _4210 > _2431_fa_shadow_split.z;\n        }\n        else\n        {\n            _4344 = _4337;\n        }\n        if (_4344)\n        {\n            m = 3;\n        }\n        int _4348 = min(_4191, 4);\n        end = _4348;\n        tries = _4348;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4200)\n    {\n        pa = float4(dot(world, _2431_fa_vsm_ax.xyz), dot(world, _2431_fa_vsm_ay.xyz), dot(n, _2431_fa_vsm_ax.xyz), dot(n, _2431_fa_vsm_ay.xyz));\n        float _4384 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4390 = sqrt(1.0f - (_4384 * _4384));\n        pb = float4(dot(world, _2431_fa_vsm_az.xyz), dot(n, _2431_fa_vsm_az.xyz), _4390, min(_4390 / max(_4384, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4483;\n    int _4554;\n    float _4582;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4200)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4437 = fa_vsm_page_at(param_1, param_2);\n            float _4439 = _4437.w;\n            bool _4440 = _4439 >= 0.0f;\n            has = _4440;\n            none = (_4439 > (-1.5f)) && (!_4440);\n            if (_4440)\n            {\n                float4 param_3 = _4437;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4460 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4460;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4476 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4476;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4483 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4483 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4235;\n            float param_25 = _2431_fa_shadow_cfg.w;\n            float param_26 = _4483;\n            float _4525 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4525;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4554 = end;\n            }\n            else\n            {\n                _4554 = m + 1;\n            }\n            m = _4554;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4200)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2431_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4582 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4582 = _2431_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4601 = _2431_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4582, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4210 - (fa_shadow_split_at(param_29) - _4601)) / _4601, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4200)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4200)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4650 = max(_2431_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2431_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4210 - (_2431_fa_shadow_split.x - _4650)) / _4650, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4671;\n        if ((found + 1) < _4191)\n        {\n            _4671 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4671 = 1.0f;\n        }\n        s = lerp(s, _4671, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4861 = _755_fa_ct_b.y > 0.5f;\n    bool _4867;\n    if (_4861)\n    {\n        _4867 = _755_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4867 = _4861;\n    }\n    if (_4867)\n    {\n        float _4881 = dot(_755_fa_ct_fwd.xyz, fa_world_pos) + _755_fa_ct_fwd.w;\n        float4 _4889 = float4(fa_world_pos, 1.0f);\n        float _4895 = dot(_755_fa_ct_vpw, _4889);\n        if (_4895 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4914 = float2(dot(_755_fa_ct_vpx, _4889), dot(_755_fa_ct_vpy, _4889)) / _4895.xx;\n            float _4919 = (_4914.x * 0.5f) + 0.5f;\n            float _4923;\n            if (_755_fa_ct_a.y > 0.5f)\n            {\n                _4923 = (_4914.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4923 = 0.5f - (_4914.y * 0.5f);\n            }\n            bool _4939 = _4919 >= 0.0f;\n            bool _4945;\n            if (_4939)\n            {\n                _4945 = _4919 < 1.0f;\n            }\n            else\n            {\n                _4945 = _4939;\n            }\n            bool _4951;\n            if (_4945)\n            {\n                _4951 = _4923 >= 0.0f;\n            }\n            else\n            {\n                _4951 = _4945;\n            }\n            bool _4957;\n            if (_4951)\n            {\n                _4957 = _4923 < 1.0f;\n            }\n            else\n            {\n                _4957 = _4951;\n            }\n            if (_4957)\n            {\n                int2 _4973 = clamp(int2(float2(_4919, _4923) * _755_fa_ct_a.zw), int2(0, 0), int2(_755_fa_ct_a.zw) - int2(1, 1));\n                float4 _4981 = fa_screen_tex.Load(int3(_4973, 0));\n                bool _4984 = _4981.w > 0.5f;\n                bool _5000;\n                if (_4984)\n                {\n                    _5000 = abs(_4881 - _4981.x) <= (((0.00200000009499490261077880859375f * _4881) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5000 = _4984;\n                }\n                if (_5000)\n                {\n                    rt_hit = true;\n                    rt_vis = _4981.y;\n                    if (_755_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5020 = fa_screen_tex.Load(int3(_4973 + int2(int(_755_fa_ct_a.z), 0), 0));\n                        float _5021 = _5020.x;\n                        if (_5021 < 16777214.0f)\n                        {\n                            float param = _5021;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5034 = _755_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5034)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5047 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5047;\n    }\n    if (rt_hit)\n    {\n        float _5052;\n        if (_5034)\n        {\n            _5052 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5052 = rt_vis;\n        }\n        return _5052;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6909 = _755_fa_ct_a.x < 0.5f;\n    bool _6916;\n    if (!_6909)\n    {\n        _6916 = _2431_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6916 = _6909;\n    }\n    if (_6916)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2431_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6929 = fa_light_texel(param);\n    float _6930 = _6929.y;\n    float len = _6930;\n    if (_6930 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6940 = _755_fa_stereo_px.x > 0.0f;\n    bool _6948;\n    if (_6940)\n    {\n        _6948 = gl_FragCoord.x >= _755_fa_stereo_px.x;\n    }\n    else\n    {\n        _6948 = _6940;\n    }\n    float4 _6949;\n    if (_6948)\n    {\n        _6949 = _755_fa_camera_pos_r;\n    }\n    else\n    {\n        _6949 = _755_fa_camera_pos;\n    }\n    float _6960 = length(world - _6949.xyz);\n    float _6969 = 1.0f - smoothstep(0.5f * _755_fa_ct_b.x, _755_fa_ct_b.x, _6960);\n    if (_6969 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6975 = len;\n    float _6978 = min(_6975, 0.89999997615814208984375f * dist);\n    len = _6978;\n    float _6983 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6960);\n    float _6988 = _6983 + (0.5f * _6978);\n    float3 _6994 = world + (gn * _6983);\n    float _6996 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7057;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7011 = (float(k) + _6996) * 0.083333335816860198974609375f;\n        float3 _7019 = _6994 + (l * (_7011 * len));\n        float4 _7025 = float4(_7019, 1.0f);\n        float _7030 = dot(_755_fa_ct_vpw, _7025);\n        if (_7030 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7048 = float2(dot(_755_fa_ct_vpx, _7025), dot(_755_fa_ct_vpy, _7025)) / _7030.xx;\n        float _7052 = _7048.x * 0.5f;\n        float _7053 = _7052 + 0.5f;\n        if (_755_fa_ct_a.y > 0.5f)\n        {\n            _7057 = (_7048.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7057 = 0.5f - (_7048.y * 0.5f);\n        }\n        bool _7073 = _7053 < 0.0f;\n        bool _7080;\n        if (!_7073)\n        {\n            _7080 = _7053 >= 1.0f;\n        }\n        else\n        {\n            _7080 = _7073;\n        }\n        bool _7087;\n        if (!_7080)\n        {\n            _7087 = _7057 < 0.0f;\n        }\n        else\n        {\n            _7087 = _7080;\n        }\n        bool _7094;\n        if (!_7087)\n        {\n            _7094 = _7057 >= 1.0f;\n        }\n        else\n        {\n            _7094 = _7087;\n        }\n        if (_7094)\n        {\n            break;\n        }\n        float4 _7118 = fa_screen_tex.Load(int3(clamp(int2(float2(_7053, _7057) * _755_fa_ct_a.zw), int2(0, 0), int2(_755_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7118.w < 0.5f)\n        {\n            continue;\n        }\n        float _7136 = (dot(_755_fa_ct_fwd.xyz, _7019) + _755_fa_ct_fwd.w) - _7118.x;\n        if ((_7136 > _6983) && (_7136 < _6988))\n        {\n            occ = max(occ, (1.0f - (_7011 * _7011)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7053, 0.5f - _7052), min(_7057, 1.0f - _7057))));\n        }\n    }\n    return 1.0f - (occ * _6969);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7306 = fa_baked_keep(param);\n    if (_7306 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12601 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12601;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7332 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12603 = _7332.color;\n    float _12604 = _7332.attenuation;\n    float _12605 = _7332.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7336 = shadow_always || fa_light_is_area;\n    bool _7343;\n    if (!_7336)\n    {\n        _7343 = _2431_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7343 = _7336;\n    }\n    bool _7352;\n    if (!_7343)\n    {\n        _7352 = dot(seen, _7332.direction) > 0.0f;\n    }\n    else\n    {\n        _7352 = _7343;\n    }\n    bool _7361;\n    if (!_7352)\n    {\n        _7361 = dot(coat, _7332.direction) > 0.0f;\n    }\n    else\n    {\n        _7361 = _7352;\n    }\n    bool _7368;\n    if (_7361)\n    {\n        _7368 = _7332.type == 0;\n    }\n    else\n    {\n        _7368 = _7361;\n    }\n    if (_7368 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7332.direction;\n        float _7379 = fa_shadow_factor(param_5, param_6);\n        _12605 = _7379;\n        _12603 = (_12603 * _7379) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7396;\n        if (_7361)\n        {\n            _7396 = _7332.type != 0;\n        }\n        else\n        {\n            _7396 = _7361;\n        }\n        bool _7402;\n        if (_7396)\n        {\n            _7402 = _12604 > 0.0f;\n        }\n        else\n        {\n            _7402 = _7396;\n        }\n        if (_7402)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7332.direction;\n            float _7421 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12605 = _7421;\n            _12603 = (_12603 * _7421) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7440;\n    if (_7361)\n    {\n        _7440 = _755_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7440 = _7361;\n    }\n    bool _7446;\n    if (_7440)\n    {\n        _7446 = _12604 > 0.0f;\n    }\n    else\n    {\n        _7446 = _7440;\n    }\n    if (_7446)\n    {\n        float _7453;\n        if (_7332.type == 0)\n        {\n            _7453 = 1000000000.0f;\n        }\n        else\n        {\n            _7453 = _7332._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7332.direction;\n        float param_18 = _7453;\n        float _7471 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12605 *= _7471;\n        _12603 *= _7471;\n    }\n    float _7484 = _12604;\n    float _7485 = _7484 * _7306;\n    _12604 = _7485;\n    float3 _7489 = _12603;\n    float3 _7490 = _7489 * _7306;\n    _12603 = _7490;\n    LightSample _12620 = { _7332.direction, _7490, _7485, _12605, _7332._distance, _7332.type };\n    return _12620;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7501 = n < 0;\n    bool _7508;\n    if (!_7501)\n    {\n        _7508 = n >= fa_light_count();\n    }\n    else\n    {\n        _7508 = _7501;\n    }\n    if (_7508)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7530 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7530;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6146 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6154 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6157 = int(_6146);\n    int _6160 = int(_6154);\n    float _6170 = _6154 - float(_6160);\n    int _6225 = (_6157 * 9) + _6160;\n    int _6245 = ((_6157 + 1) * 9) + _6160;\n    return lerp(lerp(_6221[_6225], _6221[_6225 + 1], _6170), lerp(_6221[_6245], _6221[_6245 + 1], _6170), _6146 - float(_6157));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12434 = false;\n    float _12435 = 1.0f;\n    float _12436 = 1.0f;\n    float _12437 = 1.0f;\n    float _12438 = 0.0f;\n    float _12439 = 0.0f;\n    float _12440 = 0.0f;\n    float _12441 = 0.0f;\n    float _12443 = 1.0f;\n    bool _12444 = false;\n    float3 _12445 = 0.0f.xxx;\n    float _12446 = 1.0f;\n    float _12447 = 1.0f;\n    float _12448 = 1.0f;\n    float _12449 = 0.0f;\n    float _12450 = 0.0f;\n    float3 _12451 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12452 = float3(0.0f, 0.0f, 1.0f);\n    float _12453 = 1.0f;\n    float _12454 = 1.0f;\n    bool _12455 = false;\n    float _12456 = 0.0f;\n    float3 _12457 = float3(1.0f, 0.0f, 0.0f);\n    float _12458 = 0.0f;\n    float _12459 = 0.0f;\n    float3 _12460 = 1.0f.xxx;\n    float _12461 = 0.0f;\n    float _6304 = clamp(s.specular, 0.0f, 1.0f);\n    float _6308 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6313 = (_6304 != 1.0f) || (_6308 != 1.5f);\n    bool _6321;\n    if (!_6313)\n    {\n        _6321 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6321 = _6313;\n    }\n    if (_6321)\n    {\n        float _6329 = (_6308 - 1.0f) / (_6308 + 1.0f);\n        f0 = lerp(min((_6329 * _6329).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6304, s.albedo, metallic.xxx);\n        _12435 = lerp(_6304, 1.0f, metallic);\n        _12434 = true;\n    }\n    float _6356 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6356 > 0.0f)\n    {\n        float _6364 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12438 = _6356;\n        _12439 = _6364;\n        float _6371 = _6364 * _6364;\n        _12440 = _6371;\n        _12441 = _6371 * _6371;\n        float _6383 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12443 = _6383;\n        _12436 = 1.0f - (_6356 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6383, 0.0f, 1.0f), 5.0f))));\n        _12434 = true;\n    }\n    float3 _6402 = max(s.sheen_color, 0.0f.xxx);\n    float _6411 = max(_6402.x, max(_6402.y, _6402.z));\n    if (_6411 > 0.0f)\n    {\n        float _6419 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12444 = true;\n        _12445 = _6402;\n        _12446 = _6419;\n        _12447 = _6419 * _6419;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6419;\n        float _6436 = fa_sheen_albedo(param, param_1);\n        _12449 = _6436;\n        _12448 = 1.0f - min(_6411 * _6436, 1.0f);\n        _12434 = true;\n    }\n    _12437 = _12436 * _12448;\n    float _6455 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6455 != 0.0f)\n    {\n        float3 _6470 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6470;\n        if (dot(_6470, _6470) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6482 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6482.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6482.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6482.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6486 = t;\n        float3 _6487 = normalize(_6486);\n        t = _6487;\n        float3 _6512 = normalize((_6487 * cos(s.anisotropy_rotation)) + ((cross(n, _6487) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12451 = _6512;\n        _12452 = cross(n, _6512);\n        float _6522 = roughness * roughness;\n        float _6528 = lerp(_6522, 1.0f, _6455 * _6455);\n        bool _6530 = _6455 > 0.0f;\n        _12453 = _6530 ? _6528 : _6522;\n        _12454 = _6530 ? _6522 : _6528;\n        _12450 = _6455;\n        _12434 = true;\n    }\n    float _6547 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6547 > 0.0f)\n    {\n        float3 _6562 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6562;\n        if (dot(_6562, _6562) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6573 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6573.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6573.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6573.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6577 = t_1;\n        float3 _6578 = normalize(_6577);\n        t_1 = _6578;\n        float3 _6587 = cross(n, _6578) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12457 = normalize((t_1 * s.hair_flow.x) + (_6587 * s.hair_flow.y));\n        }\n        else\n        {\n            _12457 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6587 * sin(s.anisotropy_rotation)));\n        }\n        _12455 = true;\n        _12456 = _6547;\n        _12458 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12459 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12460 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12461 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6547;\n        _12434 = true;\n    }\n    FaLayers _12490 = { _12434, _12435, _12436, _12437, _12438, _12439, _12440, _12441, i.world_normal, _12443, _12444, _12445, _12446, _12447, _12448, _12449, _12450, _12451, _12452, _12453, _12454, _12455, _12456, _12457, _12458, _12459, _12460, _12461 };\n    return _12490;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6110 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6113 = _6110.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6113 * _6113, exp2((-9.27999973297119140625f) * ndv)) * _6113) + _6110.y)) + _6110.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5691 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5698 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5705 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5711 = dot(bx.xyz, d);\n    float _5715 = dot(by.xyz, d);\n    float _5719 = dot(bz.xyz, d);\n    float _5725;\n    if (_5711 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5725 = (1.0f - _5691) / _5711;\n    }\n    else\n    {\n        float _5739;\n        if (_5711 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5739 = ((-1.0f) - _5691) / _5711;\n        }\n        else\n        {\n            _5739 = 1000000015047466219876688855040.0f;\n        }\n        _5725 = _5739;\n    }\n    float tx = _5725;\n    float _5756;\n    if (_5715 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5756 = (1.0f - _5698) / _5715;\n    }\n    else\n    {\n        float _5769;\n        if (_5715 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5769 = ((-1.0f) - _5698) / _5715;\n        }\n        else\n        {\n            _5769 = 1000000015047466219876688855040.0f;\n        }\n        _5756 = _5769;\n    }\n    float ty = _5756;\n    float _5785;\n    if (_5719 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5785 = (1.0f - _5705) / _5719;\n    }\n    else\n    {\n        float _5798;\n        if (_5719 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5798 = ((-1.0f) - _5705) / _5719;\n        }\n        else\n        {\n            _5798 = 1000000015047466219876688855040.0f;\n        }\n        _5785 = _5798;\n    }\n    float _5810 = tx;\n    float _5813 = (_5810 > 0.0f) ? _5810 : 1000000015047466219876688855040.0f;\n    tx = _5813;\n    float _5814 = ty;\n    float _5817 = (_5814 > 0.0f) ? _5814 : 1000000015047466219876688855040.0f;\n    ty = _5817;\n    float _5827 = min(_5813, min(_5817, (_5785 > 0.0f) ? _5785 : 1000000015047466219876688855040.0f));\n    if (_5827 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5843 = (fa_world_pos + (d * _5827)) - posw.xyz;\n    float3 _5848;\n    if (dot(_5843, _5843) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5848 = normalize(_5843);\n    }\n    else\n    {\n        _5848 = d;\n    }\n    return _5848;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5557;\n    if (lv == 0)\n    {\n        _5557 = 0.0f;\n    }\n    else\n    {\n        _5557 = res + 2.0f;\n    }\n    float _5567;\n    if (lv == 0)\n    {\n        _5567 = 0.0f;\n    }\n    else\n    {\n        _5567 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5557, _5567)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5613;\n    if (res > 64.5f)\n    {\n        _5613 = 5.0f;\n    }\n    else\n    {\n        _5613 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5628 = clamp(rough, 0.0f, 1.0f) * (_5613 - 1.0f);\n    int _5635 = int(min(floor(_5628), _5613 - 2.0f));\n    float _5640 = _5628 - float(_5635);\n    float3 param = d;\n    float2 _5644 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5635;\n    float2 param_4 = _5644;\n    float3 _5654 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5640 < 0.00200000009499490261077880859375f)\n    {\n        return _5654;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5635 + 1;\n    float2 param_8 = _5644;\n    return lerp(_5654, fa_probe_level(param_5, param_6, param_7, param_8), _5640.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_755_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5874 = (1.0f - _755_fa_rpa_tile.w) - _755_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5878 = _5874 > 0.0005000000237487256526947021484375f;\n    bool _5884;\n    if (_5878)\n    {\n        _5884 = _755_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5884 = _5878;\n    }\n    if (_5884)\n    {\n        float _5890 = rough * rough;\n        float _5919 = 0.60000002384185791015625f * _5890;\n        outc = lerp(lerp(_755_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_755_fa_env_horizon.xyz, _755_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5890)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5919, 0.0500000007450580596923828125f + _5919, d.y).xxx), ((_755_fa_env_sky.xyz + _755_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5890 * 0.60000002384185791015625f).xxx) * _5874;\n    }\n    float4 _5984;\n    float4 _6005;\n    float4 _6019;\n    float4 _6033;\n    float4 _6047;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _755_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5874;\n        bool _5974;\n        if (_5878)\n        {\n            _5974 = _755_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5974 = _5878;\n        }\n        bool run = _5974;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5984 = _755_fa_rpa_tile;\n            }\n            else\n            {\n                _5984 = _755_fa_rpb_tile;\n            }\n            origin = _5984.xy;\n            res = _5984.z;\n            wgt = _5984.w;\n            run = _5984.w > 0.0f;\n            if (t == 1)\n            {\n                _6005 = _755_fa_rpa_pos;\n            }\n            else\n            {\n                _6005 = _755_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6019 = _755_fa_rpa_bx;\n            }\n            else\n            {\n                _6019 = _755_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6033 = _755_fa_rpa_by;\n            }\n            else\n            {\n                _6033 = _755_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6047 = _755_fa_rpa_bz;\n            }\n            else\n            {\n                _6047 = _755_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6005;\n                float4 param_2 = _6019;\n                float4 param_3 = _6033;\n                float4 param_4 = _6047;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6666 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6666, _6666) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6666), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6694;\n            if (L.aniso >= 0.0f)\n            {\n                _6694 = L.b;\n            }\n            else\n            {\n                _6694 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6694, v), _6694), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6725 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6725.x) + (L.f90.xxx * _6725.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6795 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6795.x) + _6795.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6856 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6860 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6871 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6871;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6856;\n    float param_5 = _6860;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6856.xxx);\n    FaLayers _6888 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6888;\n    float3 param_8 = _6871;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6860;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7599 = fa_light_unshadowed(param, param_1);\n        float _7607 = dot(_7599.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7607 > bestPower)\n        {\n            bestPower = _7607;\n            best = n;\n        }\n    }\n    float3 lit = (_755_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7636 = fa_light(param_2, param_3);\n        float _7644;\n        if (dot(s.normal, _7636.direction) > 0.5f)\n        {\n            _7644 = 1.0f;\n        }\n        else\n        {\n            _7644 = _7650_dark;\n        }\n        lit += ((s.albedo * _7636.color) * _7644);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7650_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2431_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2431_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4715 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4718;\n            if (_4715 == 0)\n            {\n                _4718 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4726;\n                if (_4715 == 1)\n                {\n                    _4726 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4734;\n                    if (_4715 == 2)\n                    {\n                        _4734 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4742;\n                        if (_4715 == 3)\n                        {\n                            _4742 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4752 = (_4715 == 4).xxx;\n                            _4742 = float3(_4752.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4752.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4752.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4734 = _4742;\n                    }\n                    _4726 = _4734;\n                }\n                _4718 = _4726;\n            }\n            paint = lerp(_4718, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4774 = int(_2431_fa_shadow_cfg.x + 0.5f);\n    float _4784 = dot(world - _2431_fa_shadow_eye.xyz, _2431_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4787 = _4774 > 0;\n    bool _4796;\n    if (_4787)\n    {\n        int param = _4774 - 1;\n        _4796 = _4784 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4796 = _4787;\n    }\n    if (_4796)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4800 = _4774 > 1;\n        bool _4807;\n        if (_4800)\n        {\n            _4807 = _4784 > _2431_fa_shadow_split.x;\n        }\n        else\n        {\n            _4807 = _4800;\n        }\n        if (_4807)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4811 = _4774 > 2;\n        bool _4818;\n        if (_4811)\n        {\n            _4818 = _4784 > _2431_fa_shadow_split.y;\n        }\n        else\n        {\n            _4818 = _4811;\n        }\n        if (_4818)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4822 = _4774 > 3;\n        bool _4829;\n        if (_4822)\n        {\n            _4829 = _4784 > _2431_fa_shadow_split.z;\n        }\n        else\n        {\n            _4829 = _4822;\n        }\n        if (_4829)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_755_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10959 = int(fa_pv_info.x + 0.5f);\n    float3 _10963;\n    if (_10959 == 0)\n    {\n        _10963 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10970;\n        if (_10959 == 1)\n        {\n            _10970 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10980 = (_10959 == 2).xxx;\n            _10970 = float3(_10980.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10980.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10980.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10963 = _10970;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10963 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8129 = int2(frag) & int2(3, 3);\n    int _8132 = _8129.x;\n    int _8135 = _8129.y;\n    int _8136 = _8135 & 1;\n    int _8149 = _8135 >> 1;\n    return (float((4 * ((2 * ((_8132 & 1) ^ _8136)) + _8136)) + ((2 * ((_8132 >> 1) ^ _8149)) + _8149)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8172 = _755_fa_retro.z > 0.5f;\n    if (_8172)\n    {\n        float3 param = c;\n        float3 _8177 = fa_linear_to_srgb(param);\n        c = _8177;\n    }\n    float _8182 = exp2(_755_fa_retro.x) - 1.0f;\n    float _8187;\n    if (_755_fa_retro.y > 0.5f)\n    {\n        float _8197;\n        if (gl_FragCoord.x >= _755_fa_stereo_px.x)\n        {\n            _8197 = _755_fa_stereo_px.x;\n        }\n        else\n        {\n            _8197 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8197, 0.0f);\n        _8187 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8187 = 0.5f;\n    }\n    c = floor((c * _8182) + _8187.xxx) / _8182.xxx;\n    if (_8172)\n    {\n        float3 param_2 = c;\n        float3 _8227 = fa_srgb_to_linear(param_2);\n        c = _8227;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12152 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12152 = -_12152;\n    }\n    float2 param = fa_uv;\n    float2 _11689 = fa_retro_uv(param);\n    bool _11696 = _755_fa_stereo_px.x > 0.0f;\n    bool _11704;\n    if (_11696)\n    {\n        _11704 = gl_FragCoord.x >= _755_fa_stereo_px.x;\n    }\n    else\n    {\n        _11704 = _11696;\n    }\n    float4 _11705;\n    if (_11704)\n    {\n        _11705 = _755_fa_camera_pos_r;\n    }\n    else\n    {\n        _11705 = _755_fa_camera_pos;\n    }\n    float3 _11717 = normalize(_11705.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12165 = { fa_world_pos, _12152, fa_world_tangent, _11689, fa_vertex_color, _11717, gl_FrontFacing };\n    SurfaceInput param_2 = _12165;\n    Surface _11725 = fa_standard_surface(param_2);\n    float3 _12183 = _11725.albedo;\n    float _12184 = _11725.alpha;\n    float3 _12185 = _11725.normal;\n    float _12186 = _11725.metallic;\n    float _12187 = _11725.roughness;\n    float _12188 = _11725.occlusion;\n    float3 _12189 = _11725.emission;\n    float _12190 = _11725.clearcoat;\n    float _12191 = _11725.clearcoat_roughness;\n    float3 _12192 = _11725.sheen_color;\n    float _12193 = _11725.sheen_roughness;\n    float _12194 = _11725.anisotropy;\n    float _12195 = _11725.anisotropy_rotation;\n    float _12196 = _11725.specular;\n    float _12197 = _11725.ior;\n    float3 _12198 = _11725.specular_color;\n    float _12199 = _11725.transmission;\n    float _12200 = _11725.thickness;\n    float3 _12201 = _11725.attenuation_color;\n    float _12202 = _11725.attenuation_distance;\n    float _12203 = _11725.hair;\n    float _12204 = _11725.hair_shift;\n    float _12205 = _11725.hair_secondary_shift;\n    float3 _12206 = _11725.hair_secondary_color;\n    float _12207 = _11725.hair_wrap;\n    float2 _12208 = _11725.hair_flow;\n    SurfaceInput _12173 = { fa_world_pos, _12152, fa_world_tangent, _11689, fa_vertex_color, _11717, gl_FrontFacing };\n    SurfaceInput param_3 = _12173;\n    Surface param_4 = _11725;\n    surface(param_3, param_4);\n    _12183 = param_4.albedo;\n    _12184 = param_4.alpha;\n    _12185 = param_4.normal;\n    _12186 = param_4.metallic;\n    _12187 = param_4.roughness;\n    _12188 = param_4.occlusion;\n    _12189 = param_4.emission;\n    _12190 = param_4.clearcoat;\n    _12191 = param_4.clearcoat_roughness;\n    _12192 = param_4.sheen_color;\n    _12193 = param_4.sheen_roughness;\n    _12194 = param_4.anisotropy;\n    _12195 = param_4.anisotropy_rotation;\n    _12196 = param_4.specular;\n    _12197 = param_4.ior;\n    _12198 = param_4.specular_color;\n    _12199 = param_4.transmission;\n    _12200 = param_4.thickness;\n    _12201 = param_4.attenuation_color;\n    _12202 = param_4.attenuation_distance;\n    _12203 = param_4.hair;\n    _12204 = param_4.hair_shift;\n    _12205 = param_4.hair_secondary_shift;\n    _12206 = param_4.hair_secondary_color;\n    _12207 = param_4.hair_wrap;\n    _12208 = param_4.hair_flow;\n    if (_755_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _12314 = { _12183, _12184, _12185, _12186, _12187, _12188, _12189, _12190, _12191, _12192, _12193, _12194, _12195, _12196, _12197, _12198, _12199, _12200, _12201, _12202, _12203, _12204, _12205, _12206, _12207, _12208 };\n        Surface param_6 = _12314;\n        fa_ground_blend(param_5, param_6);\n        _12183 = param_6.albedo;\n        _12184 = param_6.alpha;\n        _12185 = param_6.normal;\n        _12186 = param_6.metallic;\n        _12187 = param_6.roughness;\n        _12188 = param_6.occlusion;\n        _12189 = param_6.emission;\n        _12190 = param_6.clearcoat;\n        _12191 = param_6.clearcoat_roughness;\n        _12192 = param_6.sheen_color;\n        _12193 = param_6.sheen_roughness;\n        _12194 = param_6.anisotropy;\n        _12195 = param_6.anisotropy_rotation;\n        _12196 = param_6.specular;\n        _12197 = param_6.ior;\n        _12198 = param_6.specular_color;\n        _12199 = param_6.transmission;\n        _12200 = param_6.thickness;\n        _12201 = param_6.attenuation_color;\n        _12202 = param_6.attenuation_distance;\n        _12203 = param_6.hair;\n        _12204 = param_6.hair_shift;\n        _12205 = param_6.hair_secondary_shift;\n        _12206 = param_6.hair_secondary_color;\n        _12207 = param_6.hair_wrap;\n        _12208 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _12152;\n    float3 param_9 = _12183;\n    float3 param_10 = _12185;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12183 = param_9;\n    _12185 = param_10;\n    if (_755_fa_emissive.w < 0.5f)\n    {\n        Surface _12367 = { _12183, _12184, _12185, _12186, _12187, _12188, _12189, _12190, _12191, _12192, _12193, _12194, _12195, _12196, _12197, _12198, _12199, _12200, _12201, _12202, _12203, _12204, _12205, _12206, _12207, _12208 };\n        Surface param_11 = _12367;\n        float3 param_12 = _12152;\n        fa_apply_weather(param_11, param_12);\n        _12183 = param_11.albedo;\n        _12184 = param_11.alpha;\n        _12185 = param_11.normal;\n        _12186 = param_11.metallic;\n        _12187 = param_11.roughness;\n        _12188 = param_11.occlusion;\n        _12189 = param_11.emission;\n        _12190 = param_11.clearcoat;\n        _12191 = param_11.clearcoat_roughness;\n        _12192 = param_11.sheen_color;\n        _12193 = param_11.sheen_roughness;\n        _12194 = param_11.anisotropy;\n        _12195 = param_11.anisotropy_rotation;\n        _12196 = param_11.specular;\n        _12197 = param_11.ior;\n        _12198 = param_11.specular_color;\n        _12199 = param_11.transmission;\n        _12200 = param_11.thickness;\n        _12201 = param_11.attenuation_color;\n        _12202 = param_11.attenuation_distance;\n        _12203 = param_11.hair;\n        _12204 = param_11.hair_shift;\n        _12205 = param_11.hair_secondary_shift;\n        _12206 = param_11.hair_secondary_color;\n        _12207 = param_11.hair_wrap;\n        _12208 = param_11.hair_flow;\n    }\n    float3 result;\n    if (_755_fa_emissive.w > 0.5f)\n    {\n        result = _12183;\n    }\n    else\n    {\n        float3 _11788 = _12185;\n        float3 _11789 = normalize(_11788);\n        bool _11795 = _755_fa_pv.y > 0.5f;\n        bool _11801;\n        if (_11795)\n        {\n            _11801 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11801 = _11795;\n        }\n        if (_11801)\n        {\n            float3 param_13 = _11789;\n            float3 param_14 = _11717;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12185 = _11789;\n        SurfaceInput _12181 = { fa_world_pos, _12152, fa_world_tangent, _11689, fa_vertex_color, _11717, gl_FrontFacing };\n        SurfaceInput param_15 = _12181;\n        Surface _12420 = { _12183, _12184, _11789, _12186, _12187, _12188, _12189, _12190, _12191, _12192, _12193, _12194, _12195, _12196, _12197, _12198, _12199, _12200, _12201, _12202, _12203, _12204, _12205, _12206, _12207, _12208 };\n        Surface param_16 = _12420;\n        float3 _11816 = lighting(param_15, param_16);\n        result = _11816;\n    }\n    float3 _11820 = result;\n    float3 _11821 = _11820 + _12189;\n    result = _11821;\n    float3 param_17 = _11821;\n    float3 param_18 = fa_world_pos;\n    float3 _11827 = fa_shadow_debug(param_17, param_18);\n    result = _11827;\n    float3 param_19 = _11827;\n    result = fa_pv_debug(param_19);\n    bool _11833 = _755_fa_fog.w > 0.0f;\n    bool _11840;\n    if (!_11833)\n    {\n        _11840 = _755_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11840 = _11833;\n    }\n    if (_11840)\n    {\n        bool _11856;\n        if (_11696)\n        {\n            _11856 = gl_FragCoord.x >= _755_fa_stereo_px.x;\n        }\n        else\n        {\n            _11856 = _11696;\n        }\n        float4 _11857;\n        if (_11856)\n        {\n            _11857 = _755_fa_camera_pos_r;\n        }\n        else\n        {\n            _11857 = _755_fa_camera_pos;\n        }\n        float3 _11867 = fa_world_pos - _11857.xyz;\n        float _11873 = dot(_11867, _755_fa_fog_c.xyz);\n        bool _11877 = _755_fa_fog_c.w > 0.5f;\n        float _11878;\n        if (_11877)\n        {\n            _11878 = _11873;\n        }\n        else\n        {\n            _11878 = length(_11867);\n        }\n        float _11890 = _11878 - _755_fa_fog_b.x;\n        if (_11890 > 0.0f)\n        {\n            float _11899 = _755_fa_fog.w * _11890;\n            float tau = _11899 * _11899;\n            if (_755_fa_fog_b.y > 0.0f)\n            {\n                float _11915;\n                if (_11877)\n                {\n                    _11915 = fa_world_pos.y - (_755_fa_fog_c.y * _11873);\n                }\n                else\n                {\n                    bool _11935;\n                    if (_11696)\n                    {\n                        _11935 = gl_FragCoord.x >= _755_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11935 = _11696;\n                    }\n                    float4 _11936;\n                    if (_11935)\n                    {\n                        _11936 = _755_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11936 = _755_fa_camera_pos;\n                    }\n                    _11915 = _11936.y;\n                }\n                float _11955 = lerp(_11915, fa_world_pos.y, clamp(_755_fa_fog_b.x / _11878, 0.0f, 1.0f));\n                float _11959 = fa_world_pos.y - _11955;\n                float _11964 = _11955 - _755_fa_fog_b.z;\n                float _11969 = fa_world_pos.y - _755_fa_fog_b.z;\n                bool _11972 = _11964 <= 0.0f;\n                bool _11973 = !_11972;\n                bool _11979;\n                if (_11973)\n                {\n                    _11979 = _755_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11979 = _11972;\n                }\n                float _11980;\n                if (_11979)\n                {\n                    _11980 = _755_fa_fog_b.y;\n                }\n                else\n                {\n                    _11980 = _755_fa_fog_b.y * exp(-min(_755_fa_fog_b.w * _11964, 80.0f));\n                }\n                bool _12007;\n                if (_11973)\n                {\n                    _12007 = _755_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12007 = _11972;\n                }\n                float _12008;\n                if (_12007)\n                {\n                    _12008 = _755_fa_fog_b.y * _11964;\n                }\n                else\n                {\n                    _12008 = (_755_fa_fog_b.y * (1.0f - exp(-min(_755_fa_fog_b.w * _11964, 80.0f)))) / _755_fa_fog_b.w;\n                }\n                bool _12033 = _11969 <= 0.0f;\n                bool _12040;\n                if (!_12033)\n                {\n                    _12040 = _755_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12040 = _12033;\n                }\n                float _12041;\n                if (_12040)\n                {\n                    _12041 = _755_fa_fog_b.y * _11969;\n                }\n                else\n                {\n                    _12041 = (_755_fa_fog_b.y * (1.0f - exp(-min(_755_fa_fog_b.w * _11969, 80.0f)))) / _755_fa_fog_b.w;\n                }\n                float _12068;\n                if (abs(_11959) < 0.001000000047497451305389404296875f)\n                {\n                    _12068 = _11980;\n                }\n                else\n                {\n                    _12068 = (_12041 - _12008) / _11959;\n                }\n                tau += (_11890 * max(_12068, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_755_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11878 - _755_fa_retro_b.x) / max(_755_fa_retro_b.y - _755_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _755_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_755_fa_retro.x > 0.0f)\n    {\n        float3 param_20 = result;\n        float3 _12138 = fa_retro_depth(param_20);\n        result = _12138;\n    }\n    fa_frag_color = float4(result, _12184);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_755",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2431",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7650",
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
            "inst_name": "_755",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2431",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7650",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_755",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2431",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7650",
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
            "inst_name": "_755",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2431",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7650",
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
