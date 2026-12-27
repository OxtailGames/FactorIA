{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6066[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _10841 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _683_fa_camera_pos : packoffset(c0);\n    float4 _683_fa_ambient : packoffset(c1);\n    float4 _683_fa_base_color : packoffset(c2);\n    float4 _683_fa_emissive : packoffset(c3);\n    float4 _683_fa_model_emissive : packoffset(c4);\n    float4 _683_fa_pbr : packoffset(c5);\n    float4 _683_fa_maps : packoffset(c6);\n    float4 _683_fa_fog : packoffset(c7);\n    float4 _683_fa_fog_b : packoffset(c8);\n    float4 _683_fa_fog_c : packoffset(c9);\n    float4 _683_fa_counts : packoffset(c10);\n    float4 _683_fa_env_sky : packoffset(c11);\n    float4 _683_fa_env_horizon : packoffset(c12);\n    float4 _683_fa_time : packoffset(c13);\n    float4 _683_fa_cl_vpx : packoffset(c14);\n    float4 _683_fa_cl_vpy : packoffset(c15);\n    float4 _683_fa_cl_vpw : packoffset(c16);\n    float4 _683_fa_cl_fwd : packoffset(c17);\n    float4 _683_fa_cl_grid : packoffset(c18);\n    float4 _683_fa_cl_info : packoffset(c19);\n    float4 _683_fa_layers_a : packoffset(c20);\n    float4 _683_fa_layers_b : packoffset(c21);\n    float4 _683_fa_layers_c : packoffset(c22);\n    float4 _683_fa_layers_d : packoffset(c23);\n    float4 _683_fa_ct_a : packoffset(c24);\n    float4 _683_fa_ct_b : packoffset(c25);\n    float4 _683_fa_ct_vpx : packoffset(c26);\n    float4 _683_fa_ct_vpy : packoffset(c27);\n    float4 _683_fa_ct_vpw : packoffset(c28);\n    float4 _683_fa_ct_fwd : packoffset(c29);\n    float4 _683_fa_tr_a : packoffset(c30);\n    float4 _683_fa_tr_b : packoffset(c31);\n    float4 _683_fa_probe_sh[9] : packoffset(c32);\n    float4 _683_fa_atlas : packoffset(c41);\n    float4 _683_fa_rpa_tile : packoffset(c42);\n    float4 _683_fa_rpa_pos : packoffset(c43);\n    float4 _683_fa_rpa_bx : packoffset(c44);\n    float4 _683_fa_rpa_by : packoffset(c45);\n    float4 _683_fa_rpa_bz : packoffset(c46);\n    float4 _683_fa_rpb_tile : packoffset(c47);\n    float4 _683_fa_rpb_pos : packoffset(c48);\n    float4 _683_fa_rpb_bx : packoffset(c49);\n    float4 _683_fa_rpb_by : packoffset(c50);\n    float4 _683_fa_rpb_bz : packoffset(c51);\n    float4 _683_fa_gi : packoffset(c52);\n    float4 _683_fa_gi_px : packoffset(c53);\n    float4 _683_fa_retro : packoffset(c54);\n    float4 _683_fa_retro_b : packoffset(c55);\n    float4 _683_fa_layers_e : packoffset(c56);\n    float4 _683_fa_layers_f : packoffset(c57);\n    float4 _683_fa_leaf_a : packoffset(c58);\n    float4 _683_fa_leaf_b : packoffset(c59);\n    float4 _683_fa_weather : packoffset(c60);\n    float4 _683_fa_weather2 : packoffset(c61);\n    float4 _683_fa_vt[5] : packoffset(c62);\n    float4 _683_fa_weather3 : packoffset(c67);\n    float4 _683_fa_weather4 : packoffset(c68);\n    float4 _683_fa_camera_pos_r : packoffset(c69);\n    float4 _683_fa_stereo_px : packoffset(c70);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2363_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2363_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2363_fa_shadow_info[4] : packoffset(c20);\n    float4 _2363_fa_shadow_split : packoffset(c24);\n    float4 _2363_fa_shadow_cfg : packoffset(c25);\n    float4 _2363_fa_shadow_bias : packoffset(c26);\n    float4 _2363_fa_shadow_eye : packoffset(c27);\n    float4 _2363_fa_shadow_fwd : packoffset(c28);\n    float4 _2363_fa_shadow_lcfg : packoffset(c29);\n    float4 _2363_fa_vsm_win[12] : packoffset(c30);\n    float4 _2363_fa_vsm_ax : packoffset(c42);\n    float4 _2363_fa_vsm_ay : packoffset(c43);\n    float4 _2363_fa_vsm_az : packoffset(c44);\n    float4 _2363_fa_vsm_sel : packoffset(c45);\n    float4 _2363_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7485_dark : packoffset(c0);\n    float _7485_fa_pad0 : packoffset(c0.y);\n    float _7485_fa_pad1 : packoffset(c0.z);\n    float _7485_fa_pad2 : packoffset(c0.w);\n    float _7485_skyAmount : packoffset(c1);\n    float _7485_fa_pad3 : packoffset(c1.y);\n    float _7485_fa_pad4 : packoffset(c1.z);\n    float _7485_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _7948;\n    if (_683_fa_retro_b.z > 0.5f)\n    {\n        _7948 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7948 = uv;\n    }\n    return _7948;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1625 = _683_fa_cl_info.x < 0.0f;\n    bool _1632;\n    if (!_1625)\n    {\n        _1632 = _683_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1632 = _1625;\n    }\n    bool _1640;\n    if (!_1632)\n    {\n        _1640 = _683_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1640 = _1632;\n    }\n    bool _1647;\n    if (!_1640)\n    {\n        _1647 = _683_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1647 = _1640;\n    }\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = _683_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    if (_1654)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1664 = float4(world_pos, 1.0f);\n    float _1670 = dot(_683_fa_cl_vpw, _1664);\n    if (!(_1670 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1692 = float2(dot(_683_fa_cl_vpx, _1664), dot(_683_fa_cl_vpy, _1664)) / _1670.xx;\n    int _1696 = int(_683_fa_cl_grid.x);\n    int _1700 = int(_683_fa_cl_grid.y);\n    int param = (int(_683_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_683_fa_cl_fwd.xyz, world_pos) + _683_fa_cl_fwd.w, _683_fa_cl_grid.w) / _683_fa_cl_grid.w) * _683_fa_cl_grid.z)), 0, int(_683_fa_cl_info.y) - 1) * _1700) + clamp(int(floor(((_1692.y * 0.5f) + 0.5f) * _683_fa_cl_grid.y)), 0, _1700 - 1)) * _1696)) + clamp(int(floor(((_1692.x * 0.5f) + 0.5f) * _683_fa_cl_grid.x)), 0, _1696 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1776 = fa_cluster_texel(param);\n    return int2(int(_1776.x), int(_1776.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7094 = dot(_683_fa_ct_fwd.xyz, world_pos) + _683_fa_ct_fwd.w;\n    float _7097 = fwidth(_7094);\n    bool _7100 = _683_fa_ct_b.y > 0.5f;\n    bool _7107;\n    if (!_7100)\n    {\n        _7107 = _683_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7107 = _7100;\n    }\n    if (_7107)\n    {\n        fa_rt_slope = min(1.5f * _7097, 0.100000001490116119384765625f * _7094);\n    }\n    fa_cl_ndir = int(_683_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7122 = fa_cluster_lookup(param);\n    fa_cl_slot = _7122.x;\n    fa_cl_local = _7122.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _7526;\n    if (info.x < 0.0f)\n    {\n        _7526 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _7526 = info.x;\n    }\n    int _7537 = int(_7526);\n    int param = _7537 + (level >> 1);\n    float4 _7544 = fa_vt_texel(param);\n    float2 _7549;\n    if ((level & 1) == 0)\n    {\n        _7549 = _7544.xy;\n    }\n    else\n    {\n        _7549 = _7544.zw;\n    }\n    float2 _7567 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _7570 = frac(uv);\n    float2 _7584 = min(floor((_7570 * _7567) * 0.0078125f.xx), ceil(_7567 * 0.0078125f.xx) - 1.0f.xx);\n    int _7600 = (int(_7549.x) + (int(_7584.y) * int(_7549.y))) + int(_7584.x);\n    int param_1 = (_7537 + 8) + (_7600 >> 2);\n    float4 _7608 = fa_vt_texel(param_1);\n    int _7611 = _7600 & 3;\n    float _7615;\n    if (_7611 == 0)\n    {\n        _7615 = _7608.x;\n    }\n    else\n    {\n        float _7623;\n        if (_7611 == 1)\n        {\n            _7623 = _7608.y;\n        }\n        else\n        {\n            float _7631;\n            if (_7611 == 2)\n            {\n                _7631 = _7608.z;\n            }\n            else\n            {\n                _7631 = _7608.w;\n            }\n            _7623 = _7631;\n        }\n        _7615 = _7623;\n    }\n    float _7645 = max(_7615 - 1.0f, 0.0f);\n    float _7650 = floor(_7645 * 0.000244140625f);\n    float _7655 = _7645 - (_7650 * 4096.0f);\n    float _7659 = floor(_7655 * 0.015625f);\n    float2 _7675 = max(floor(info.yz * exp2(-_7650)), 1.0f.xx);\n    return float4((((float2(_7655 - (_7659 * 64.0f), _7659) * 136.0f) + 4.0f.xx) + clamp((_7570 * _7675) - (min(floor(_7584 * exp2(float(level) - _7650)), ceil(_7675 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _7675 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _7728 = dx * info.yz;\n    float2 _7733 = dy * info.yz;\n    float _7737 = dot(_7728, _7728);\n    float _7741 = dot(_7733, _7733);\n    float _7762 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _7771 = clamp((0.5f * log2(max(max(min(_7737, _7741), max(_7737, _7741) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _7762);\n    float _7774 = floor(_7771);\n    weight = _7771 - _7774;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7774);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_7774 + 1.0f, _7762));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _7801 = dx * tap.zw;\n    float2 _7806 = dy * tap.zw;\n    float _7814 = max(length(_7801), length(_7806)) * side;\n    float _7818;\n    if (_7814 > 4.0f)\n    {\n        _7818 = 4.0f / _7814;\n    }\n    else\n    {\n        _7818 = 1.0f;\n    }\n    return float4(_7801 * _7818, _7806 * _7818);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _7860 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _7866 = min(_7860, 128.0f.xx - _7860);\n    float3 _7879 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _7887 = (min(_7866.x, _7866.y) < 2.0f).xxx;\n    return float4(float3(_7887.x ? 0.0f.xxx.x : _7879.x, _7887.y ? 0.0f.xxx.y : _7879.y, _7887.z ? 0.0f.xxx.z : _7879.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _7932 = fa_linear_to_srgb(param);\n        c = _7932;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _7940 = fa_srgb_to_linear(param_1);\n            c = _7940;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _487;\n    if (i.front_facing)\n    {\n        _487 = i.world_normal;\n    }\n    else\n    {\n        _487 = -i.world_normal;\n    }\n    float3 _511 = normalize(i.world_tangent.xyz - (_487 * dot(_487, i.world_tangent.xyz)));\n    float3 _539 = normalize(((_511 * m.x) + ((cross(_487, _511) * i.world_tangent.w) * m.y)) + (_487 * m.z));\n    float3 _542;\n    if (i.front_facing)\n    {\n        _542 = _539;\n    }\n    else\n    {\n        _542 = -_539;\n    }\n    return _542;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8077 = ddx(i.uv);\n    float2 _8081 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_683_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _683_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8077;\n        float2 param_3 = _8081;\n        float param_4 = _683_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8077;\n        float2 param_9 = _8081;\n        float4 param_10 = param_5;\n        float param_11 = _683_fa_vt[0].w;\n        float4 _8121 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8077;\n        float2 param_13 = _8081;\n        float4 param_14 = param_6;\n        float param_15 = _683_fa_vt[0].w;\n        float4 _8132 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8121.xy, _8121.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8132.xy, _8132.zw), param_7.xxxx);\n        if (_683_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _683_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n    }\n    float param_19 = _683_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8191 = fa_tex_fix(param_21, param_22);\n    float4 _10768 = base_t;\n    _10768.x = _8191.x;\n    _10768.y = _8191.y;\n    _10768.z = _8191.z;\n    base_t = _10768;\n    float4 _8205 = (_10768 * _683_fa_base_color) * i.vertex_color;\n    float3 _10463 = i.world_normal;\n    float2 _10486 = 0.0f.xx;\n    if (_683_fa_maps.z > 0.5f)\n    {\n        float2 _8225 = ddx(i.uv);\n        float2 _8229 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_683_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _683_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8225;\n            float2 param_26 = _8229;\n            float param_27 = _683_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8225;\n            float2 param_32 = _8229;\n            float4 param_33 = param_28;\n            float param_34 = _683_fa_vt[1].w;\n            float4 _8268 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8225;\n            float2 param_36 = _8229;\n            float4 param_37 = param_29;\n            float param_38 = _683_fa_vt[1].w;\n            float4 _8279 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8268.xy, _8268.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8279.xy, _8279.zw), param_30.xxxx);\n            if (_683_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _683_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n        }\n        float param_42 = _683_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8338 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8338 * 2.0f) - 1.0f.xxx;\n        bool _8345 = _683_fa_layers_f.w > 0.5f;\n        bool _8352;\n        if (_8345)\n        {\n            _8352 = _683_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8352 = _8345;\n        }\n        if (_8352)\n        {\n            _10486 = m.xy;\n        }\n        else\n        {\n            float3 _8361 = m;\n            float2 _8363 = _8361.xy * _683_fa_maps.x;\n            float3 _10777 = _8361;\n            _10777.x = _8363.x;\n            _10777.y = _8363.y;\n            m = _10777;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _10777;\n            _10463 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8377 = ddx(i.uv);\n    float2 _8381 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_683_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _683_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8377;\n        float2 param_51 = _8381;\n        float param_52 = _683_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8377;\n        float2 param_57 = _8381;\n        float4 param_58 = param_53;\n        float param_59 = _683_fa_vt[2].w;\n        float4 _8420 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8377;\n        float2 param_61 = _8381;\n        float4 param_62 = param_54;\n        float param_63 = _683_fa_vt[2].w;\n        float4 _8431 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _8420.xy, _8420.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _8431.xy, _8431.zw), param_55.xxxx);\n        if (_683_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _683_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n    }\n    float param_67 = _683_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8489 = fa_tex_fix(param_69, param_70);\n    float4 _10781 = mrt;\n    _10781.x = _8489.x;\n    _10781.y = _8489.y;\n    _10781.z = _8489.z;\n    mrt = _10781;\n    float2 _8513 = ddx(i.uv);\n    float2 _8517 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_683_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _683_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8513;\n        float2 param_74 = _8517;\n        float param_75 = _683_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _8513;\n        float2 param_80 = _8517;\n        float4 param_81 = param_76;\n        float param_82 = _683_fa_vt[3].w;\n        float4 _8556 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8513;\n        float2 param_84 = _8517;\n        float4 param_85 = param_77;\n        float param_86 = _683_fa_vt[3].w;\n        float4 _8567 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _8556.xy, _8556.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _8567.xy, _8567.zw), param_78.xxxx);\n        if (_683_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _683_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n    }\n    float param_90 = _683_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8626 = fa_tex_fix(param_92, param_93);\n    float2 _8638 = ddx(i.uv);\n    float2 _8642 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_683_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _683_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8638;\n        float2 param_97 = _8642;\n        float param_98 = _683_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _8638;\n        float2 param_103 = _8642;\n        float4 param_104 = param_99;\n        float param_105 = _683_fa_vt[4].w;\n        float4 _8681 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8638;\n        float2 param_107 = _8642;\n        float4 param_108 = param_100;\n        float param_109 = _683_fa_vt[4].w;\n        float4 _8692 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _8681.xy, _8681.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _8692.xy, _8692.zw), param_101.xxxx);\n        if (_683_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _683_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _683_fa_env_horizon.w);\n    }\n    float param_113 = _683_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8756 = fa_tex_fix(param_115, param_116);\n    float _10468 = _683_fa_layers_a.x;\n    float _10469 = _683_fa_layers_a.y;\n    float _10472 = _683_fa_layers_a.z;\n    float _10471 = _683_fa_layers_b.w;\n    float _10474 = _683_fa_layers_c.x;\n    if (_683_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_683_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _10468 *= _8626.y;\n            _10469 *= _8626.z;\n            _10471 *= occ_t.w;\n        }\n        if (_683_fa_layers_c.z > 1.5f)\n        {\n            _10472 *= mrt.x;\n            _10474 *= mrt.w;\n        }\n    }\n    Surface _10513 = { _8205.xyz, _8205.w, _10463, clamp(_683_fa_pbr.x * _8489.z, 0.0f, 1.0f), clamp(_683_fa_pbr.y * _8489.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_683_fa_maps.y * (_8626.x - 1.0f)), _683_fa_emissive.xyz + (_683_fa_model_emissive.xyz * _8756), _10468, _10469, _683_fa_layers_b.xyz, _10471, _10472, _683_fa_layers_a.w, _10474, _683_fa_layers_c.y, _683_fa_layers_d.xyz, _683_fa_tr_a.x, _683_fa_tr_a.y, _683_fa_tr_b.xyz, _683_fa_tr_a.z, _683_fa_layers_e.x, _683_fa_layers_e.y, _683_fa_layers_e.z, _683_fa_layers_f.xyz, _683_fa_layers_e.w, _10486 };\n    return _10513;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1856 = rect.zw - rect.xy;\n    float2 _1860 = _1856 * atlas;\n    float2 _1864 = ddx * _1860;\n    float2 _1868 = ddy * _1860;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1856), clamp(0.5f * log2(max(max(dot(_1864, _1864), dot(_1868, _1868)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1901 = _683_fa_counts.y < 0.5f;\n    bool _1908;\n    if (!_1901)\n    {\n        _1908 = _683_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1908 = _1901;\n    }\n    if (_1908)\n    {\n        return;\n    }\n    float3 _1914 = ddx(world_pos);\n    float3 _1917 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1921 = fa_cluster_texel(param);\n    int _1925 = int(_1921.w);\n    if (_1925 < 1)\n    {\n        return;\n    }\n    int _1935 = int(_683_fa_counts.y + 0.5f);\n    int param_1 = _1935;\n    float4 _1939 = fa_light_texel(param_1);\n    float2 _1942 = _1939.yz;\n    int _1946 = int(_1939.w);\n    int param_2 = _1935 + 1;\n    float4 _1951 = fa_light_texel(param_2);\n    float _1952 = _1951.x;\n    int _1958 = int(_683_fa_counts.w + 0.5f) - 1;\n    int _1962 = int(_1921.z);\n    float3 _2227;\n    for (int k = 0; k < _1925; k++)\n    {\n        int _1975 = _1962 + k;\n        int param_3 = _1946 + (_1975 >> 2);\n        int _1992 = (_1935 + 2) + (int(fa_light_texel(param_3)[_1975 & 3]) * 7);\n        int param_4 = _1992 + 6;\n        float4 _1997 = fa_light_texel(param_4);\n        if (((int(_1997.w + 0.5f) >> _1958) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1992;\n        float4 _2012 = fa_light_texel(param_5);\n        int param_6 = _1992 + 1;\n        float4 _2017 = fa_light_texel(param_6);\n        int param_7 = _1992 + 2;\n        float4 _2022 = fa_light_texel(param_7);\n        float3 _2025 = _2012.xyz;\n        float _2030 = dot(_2025, world_pos) + _2012.w;\n        float3 _2032 = _2017.xyz;\n        float _2037 = dot(_2032, world_pos) + _2017.w;\n        float3 _2039 = _2022.xyz;\n        float _2044 = dot(_2039, world_pos) + _2022.w;\n        bool _2049 = abs(_2030) > 0.5f;\n        bool _2057;\n        if (!_2049)\n        {\n            _2057 = abs(_2037) > 0.5f;\n        }\n        else\n        {\n            _2057 = _2049;\n        }\n        bool _2065;\n        if (!_2057)\n        {\n            _2065 = abs(_2044) > 0.5f;\n        }\n        else\n        {\n            _2065 = _2057;\n        }\n        if (_2065)\n        {\n            continue;\n        }\n        float _2080 = clamp(dot(geo_normal, normalize(_2039)) * _1997.z, 0.0f, 1.0f);\n        if (_2080 <= 0.0f)\n        {\n            continue;\n        }\n        float _2100 = (clamp((0.5f - abs(_2044)) * 10.0f, 0.0f, 1.0f) * _2080) * _1997.x;\n        float2 _2108 = float2(_2030 + 0.5f, 0.5f - _2037);\n        float2 _2118 = float2(dot(_2025, _1914), dot(_2032, _1914));\n        float2 _2128 = float2(dot(_2025, _1917), dot(_2032, _1917));\n        int param_8 = _1992 + 5;\n        float4 _2133 = fa_light_texel(param_8);\n        int param_9 = _1992 + 3;\n        float4 _2138 = fa_light_texel(param_9);\n        int param_10 = _1992 + 4;\n        float4 _2143 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2133.xyz;\n        bool _2153 = _2138.z > _2138.x;\n        if (_2153)\n        {\n            float4 param_11 = _2138;\n            float2 param_12 = _2108;\n            float2 param_13 = _1942;\n            float2 param_14 = _2118;\n            float2 param_15 = _2128;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1952 > 0.5f) && (_1952 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2179 = fa_dc_to_linear(param_16);\n                float4 _10564 = tx;\n                _10564.x = _2179.x;\n                _10564.y = _2179.y;\n                _10564.z = _2179.z;\n                tx = _10564;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2100 * tex_a) * _2133.w, 0.0f, 1.0f).xxx);\n        if (_2143.z > _2143.x)\n        {\n            float4 param_17 = _2143;\n            float2 param_18 = _2108;\n            float2 param_19 = _1942;\n            float2 param_20 = _2118;\n            float2 param_21 = _2128;\n            float4 _2223 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1952 > 1.5f)\n            {\n                float3 param_22 = _2223.xyz;\n                float3 _2233 = fa_dc_to_srgb(param_22);\n                _2227 = _2233;\n            }\n            else\n            {\n                _2227 = _2223.xyz;\n            }\n            float3 _2242 = (_2227 * 2.0f) - 1.0f.xxx;\n            float2 _2247 = _2242.xy * _1997.y;\n            float3 _2269 = (normalize(_2025) * _2247.x) + (normalize(_2032) * _2247.y);\n            float3 _2272 = normalize(normal);\n            normal = normalize(lerp(_2272, normalize((_2272 * max(_2242.z, 0.0500000007450580596923828125f)) + (_2269 - (_2272 * dot(_2272, _2269)))), clamp(_2100 * (_2153 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9087 = ix < org.x;\n    bool _9096;\n    if (!_9087)\n    {\n        _9096 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9096 = _9087;\n    }\n    bool _9104;\n    if (!_9096)\n    {\n        _9104 = iz < org.y;\n    }\n    else\n    {\n        _9104 = _9096;\n    }\n    bool _9113;\n    if (!_9104)\n    {\n        _9113 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9113 = _9104;\n    }\n    if (_9113)\n    {\n        return 0.0f;\n    }\n    int _9123 = ((ix & 31) * 32) + (iz & 31);\n    int _9128 = base + (_9123 >> 2);\n    float4 _9139 = fa_light_tex.Load(int3(int2(_9128 & 1023, _9128 >> 10), 0));\n    int _9142 = _9123 & 3;\n    float _9146;\n    if (_9142 == 0)\n    {\n        _9146 = _9139.x;\n    }\n    else\n    {\n        float _9154;\n        if (_9142 == 1)\n        {\n            _9154 = _9139.y;\n        }\n        else\n        {\n            float _9162;\n            if (_9142 == 2)\n            {\n                _9162 = _9139.z;\n            }\n            else\n            {\n                _9162 = _9139.w;\n            }\n            _9154 = _9162;\n        }\n        _9146 = _9154;\n    }\n    return float(y < (_9146 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_683_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9192 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9197 = _9192.xz - 0.5f.xx;\n    float2 _9200 = floor(_9197);\n    float2 _9204 = _9197 - _9200;\n    int _9208 = int(_9200.x);\n    int _9212 = int(_9200.y);\n    int _9216 = int(_683_fa_weather3.x);\n    int2 _9224 = int2(int(_683_fa_weather3.y), int(_683_fa_weather3.z));\n    int param = _9208;\n    int param_1 = _9212;\n    float _9232 = _9192.y;\n    float param_2 = _9232;\n    int param_3 = _9216;\n    int2 param_4 = _9224;\n    int _9240 = _9208 + 1;\n    int param_5 = _9240;\n    int param_6 = _9212;\n    float param_7 = _9232;\n    int param_8 = _9216;\n    int2 param_9 = _9224;\n    int _9254 = _9212 + 1;\n    int param_10 = _9208;\n    int param_11 = _9254;\n    float param_12 = _9232;\n    int param_13 = _9216;\n    int2 param_14 = _9224;\n    int param_15 = _9240;\n    int param_16 = _9254;\n    float param_17 = _9232;\n    int param_18 = _9216;\n    int2 param_19 = _9224;\n    float _9284 = _9204.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9284), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9284), _9204.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _683_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _8874 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _8884 = _8874 + dot(_8874, _8874.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_8884.x + _8884.y) * _8884.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _8898 = floor(p);\n    float2 _8901 = frac(p);\n    float2 _8909 = (_8901 * _8901) * (3.0f.xx - (_8901 * 2.0f));\n    float2 _8914 = mod(_8898, period.xx);\n    float2 _8921 = mod(_8898 + 1.0f.xx, period.xx);\n    float2 param = _8914;\n    float2 param_1 = float2(_8921.x, _8914.y);\n    float _8933 = _8909.x;\n    float2 param_2 = float2(_8914.x, _8921.y);\n    float2 param_3 = _8921;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _8933), lerp(fa_hash21(param_2), fa_hash21(param_3), _8933), _8909.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _8976 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_8976 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _8984 = xz * 3.0f;\n    float2 _8990 = mod(floor(_8984), 3840.0f.xx);\n    float2 param = _8990 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9008 = frac(_8984) - 0.5f.xx;\n    float2 param_1 = _8990 + 3.0f.xx;\n    float2 param_2 = _8990 + 29.0f.xx;\n    float2 _9026 = _9008 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _8990 + 17.0f.xx;\n    float _9038 = frac((_683_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9041 = length(_9026);\n    float _9046 = _9041 - (_9038 * 0.3499999940395355224609375f);\n    return (_9026 / max(_9041, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9046 * 70.0f) * (((1.0f - _9038) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9046)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9008.x), abs(_9008.y))))) * _8976);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9300 = clamp(_683_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9300;\n    float _9304 = clamp(_683_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9304;\n    float _9308 = clamp(_683_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9308;\n    if (((_9300 <= 0.0f) && (_9304 <= 0.0f)) && (_9308 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9326 = 1.0f - fa_shelter(param);\n    float _9328 = wet;\n    float _9329 = _9328 * _9326;\n    wet = _9329;\n    float _9331 = snow;\n    float _9332 = _9331 * _9326;\n    snow = _9332;\n    float _9334 = pud;\n    float _9335 = _9334 * _9326;\n    pud = _9335;\n    if (((_9329 <= 0.0f) && (_9332 <= 0.0f)) && (_9335 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9350 = s.normal;\n    float _9354 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9350).y);\n    float _9357 = s.metallic;\n    float _9359 = 1.0f - clamp(_9357, 0.0f, 1.0f);\n    float _9363 = 1.0f - _9354;\n    float _9364 = wet * _9363;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9364) * _9359));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9364);\n    float _9387 = (0.300000011920928955078125f * _9364) * _9359;\n    if (_9387 > s.clearcoat)\n    {\n        s.clearcoat = _9387;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9400;\n    if (pud > 0.0f)\n    {\n        _9400 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9400 = 0.0f;\n    }\n    if (_9400 > 0.0f)\n    {\n        float2 _9418 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9418 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9418 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9452 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9400) * _9363;\n        if (_9452 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9452.xxx);\n            float _9467 = clamp(_683_fa_weather2.x, 0.0f, 1.0f);\n            if (_9467 > 0.0f)\n            {\n                float2 param_5 = _9418;\n                float param_6 = _9467;\n                float param_7 = fa_footprint;\n                float2 _9479 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9479.x, 0.0f, _9479.y) * _9452);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9452));\n            s.metallic *= (1.0f - _9452);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9452);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9452);\n            s.clearcoat = max(s.clearcoat, _9452);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_683_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9354 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9363;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9354);\n    s.clearcoat *= _9363;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _10841;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_683_fa_cl_info.x) + int(_683_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_683_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7027;\n    if (fa_lm.z > 0.5f)\n    {\n        _7027 = 0.0f;\n    }\n    else\n    {\n        _7027 = 1.0f - clamp(_683_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7040 = _683_fa_gi_px.y > 0.5f;\n    if ((_7027 >= 1.0f) && (!_7040))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7055 = fa_light_texel(param_1);\n    bool _7070;\n    if (_7040)\n    {\n        _7070 = (int(_7055.y + 0.5f) & (int(_683_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7070 = _7040;\n    }\n    if (_7070)\n    {\n        return 0.0f;\n    }\n    bool _7075 = _7027 < 1.0f;\n    bool _7081;\n    if (_7075)\n    {\n        _7081 = _7055.w > 0.5f;\n    }\n    else\n    {\n        _7081 = _7075;\n    }\n    return _7081 ? _7027 : 1.0f;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _851 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _864 = (c - (ru * hx)) - p;\n        float3 _870 = ru * (2.0f * hx);\n        float _876 = max(dot(_870, _870), 9.9999999392252902907785028219223e-09f);\n        float _880 = dot(_864, _870);\n        float t = clamp((-_880) / _876, 0.0f, 1.0f);\n        if (_851)\n        {\n            float _895 = dot(r, _870);\n            float _901 = _876 - (_895 * _895);\n            if (abs(_901) > (9.9999997473787516355514526367188e-06f * _876))\n            {\n                t = clamp(((dot(r, _864) * _895) - _880) / _901, 0.0f, 1.0f);\n            }\n        }\n        return (p + _864) + (_870 * t);\n    }\n    float3 q = p;\n    float _933 = dot(r, axis);\n    bool _941;\n    if (_851)\n    {\n        _941 = abs(_933) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _941 = _851;\n    }\n    if (_941)\n    {\n        float _951 = dot(c - p, axis) / _933;\n        if (_951 > 0.0f)\n        {\n            q = p + (r * _951);\n        }\n    }\n    float3 _964 = q - c;\n    float2 xy = float2(dot(_964, ru), dot(_964, uu));\n    if (shape > 0.5f)\n    {\n        float _979 = length(xy);\n        if (_979 > hx)\n        {\n            xy *= (hx / _979);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _731_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _731_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _770 = dot(d, right);\n    float _774 = dot(d, up);\n    float _785;\n    if (((_770 * _770) + (_774 * _774)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _785 = atan2(_774, _770) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _785 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_785 - floor(_785)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _554 = abs(d);\n    float _556 = _554.x;\n    float _558 = _554.y;\n    bool _559 = _556 >= _558;\n    bool _567;\n    if (_559)\n    {\n        _567 = _556 >= _554.z;\n    }\n    else\n    {\n        _567 = _559;\n    }\n    int _568;\n    if (_567)\n    {\n        _568 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _582;\n        if (_558 >= _554.z)\n        {\n            _582 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _582 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _568 = _582;\n    }\n    return _568;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1017 = fa_light_base(param);\n    bool _1021 = _683_fa_ambient.w > 4.5f;\n    int param_1 = _1017;\n    float4 _1025 = fa_light_texel(param_1);\n    int param_2 = _1017 + 1;\n    float4 _1030 = fa_light_texel(param_2);\n    float _1033 = _1030.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1045 = _1021 && (_1033 > 2.5f);\n    fa_light_is_area = _1045;\n    bool _1047 = _1033 < 0.5f;\n    float3 l;\n    if (_1047)\n    {\n        l = normalize(_1025.xyz);\n        if (_1021)\n        {\n            int param_3 = _1017 + 6;\n            float4 _1061 = fa_light_texel(param_3);\n            if (_1061.z > 0.5f)\n            {\n                int param_4 = _1017 + 4;\n                float4 _1071 = fa_light_texel(param_4);\n                int param_5 = _1017 + 5;\n                float4 _1076 = fa_light_texel(param_5);\n                float2 param_6 = _1061.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1071.xyz) * _1071.w, (-dot(world_pos, _1076.xyz)) * _1076.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1106 = _1025.xyz;\n        float3 _1108 = _1106 - world_pos;\n        float3 to_light = _1108;\n        float _1111 = length(_1108);\n        float reach = _1111;\n        bool front = true;\n        if (_1045)\n        {\n            int param_8 = _1017 + 7;\n            reach = max(_1111 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1017 + 4;\n            float4 _1135 = fa_light_texel(param_9);\n            int param_10 = _1017 + 5;\n            float4 _1140 = fa_light_texel(param_10);\n            int param_11 = _1017 + 6;\n            float4 _1145 = fa_light_texel(param_11);\n            float _1146 = _1145.w;\n            int param_12 = _1017 + 2;\n            float3 _1153 = normalize(fa_light_texel(param_12).xyz);\n            bool _1155 = _1146 > 1.5f;\n            bool _1163;\n            if (!_1155)\n            {\n                _1163 = dot(_1153, to_light) < 0.0f;\n            }\n            else\n            {\n                _1163 = _1155;\n            }\n            front = _1163;\n            float3 r = 0.0f.xxx;\n            bool _1170 = _683_fa_stereo_px.x > 0.0f;\n            bool _1181;\n            if (_1170)\n            {\n                _1181 = gl_FragCoord.x >= _683_fa_stereo_px.x;\n            }\n            else\n            {\n                _1181 = _1170;\n            }\n            float4 _1182;\n            if (_1181)\n            {\n                _1182 = _683_fa_camera_pos_r;\n            }\n            else\n            {\n                _1182 = _683_fa_camera_pos;\n            }\n            float3 _1195 = _1182.xyz - world_pos;\n            bool _1199 = dot(n, n) > 0.5f;\n            bool _1207;\n            if (_1199)\n            {\n                _1207 = dot(_1195, _1195) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1207 = _1199;\n            }\n            if (_1207)\n            {\n                r = reflect(-normalize(_1195), normalize(n));\n            }\n            float3 param_13 = _1106;\n            float3 param_14 = _1153;\n            float3 param_15 = _1135.xyz;\n            float3 param_16 = _1140.xyz;\n            float param_17 = _1135.w;\n            float param_18 = _1140.w;\n            float param_19 = _1146;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1243 = length(to_light);\n        dist = _1243;\n        l = to_light / max(_1243, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1257 = reach / max(_1025.w, 0.001000000047497451305389404296875f);\n        float _1263 = clamp(1.0f - (_1257 * _1257), 0.0f, 1.0f);\n        float _1265;\n        if (front)\n        {\n            _1265 = _1263 * _1263;\n        }\n        else\n        {\n            _1265 = 0.0f;\n        }\n        atten = _1265;\n        bool _1276 = _1033 < 2.5f;\n        if ((_1033 > 1.5f) && _1276)\n        {\n            int param_22 = _1017 + 2;\n            float4 _1284 = fa_light_texel(param_22);\n            float _1294 = _1284.w;\n            int param_23 = _1017 + 3;\n            float4 _1299 = fa_light_texel(param_23);\n            float _1300 = _1299.x;\n            float cos_inner = _1300;\n            if (_1300 > 1.5f)\n            {\n                cos_inner = lerp(_1294, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1294, cos_inner, dot(-l, normalize(_1284.xyz)));\n        }\n        if (_1021 && (_1033 < 1.5f))\n        {\n            int param_24 = _1017 + 6;\n            float4 _1324 = fa_light_texel(param_24);\n            if (_1324.z > 0.5f)\n            {\n                float3 _1332 = -to_light;\n                int param_25 = _1017 + 4;\n                int param_26 = _1017 + 5;\n                float3 _1346 = fa_light_texel(param_25).xyz;\n                float3 _1350 = fa_light_texel(param_26).xyz;\n                float3 _1359 = float3(dot(_1332, _1346), dot(_1332, _1350), dot(_1332, cross(_1346, _1350)));\n                float3 param_27 = _1359;\n                int _1363 = fa_cube_face(param_27);\n                int param_28 = _1363;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1390 = float2(dot(_1359, cross(param_29, param_30)), dot(_1359, param_30)) / max(dot(_1359, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1394 = _1363 / 3;\n                float2 param_31 = _1324.xy + (float2(float(_1363 - (_1394 * 3)), float(_1394)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1390.x), 0.5f - (0.5f * _1390.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1017 + 7;\n            float4 _1424 = fa_light_texel(param_33);\n            if (_1424.z > 0.5f)\n            {\n                int param_34 = _1017 + 2;\n                int param_35 = _1017 + 4;\n                int param_36 = _1017 + 5;\n                float2 param_37 = _1424.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1021 && _1276)\n            {\n                int param_42 = _1017 + 6;\n                float4 _1471 = fa_light_texel(param_42);\n                int param_43 = _1017 + 7;\n                float4 _1476 = fa_light_texel(param_43);\n                bool _1479 = _1471.z > 0.5f;\n                bool _1486;\n                if (!_1479)\n                {\n                    _1486 = _1476.z > 0.5f;\n                }\n                else\n                {\n                    _1486 = _1479;\n                }\n                if (_1486)\n                {\n                    int param_44 = _1017 + 2;\n                    float4 _1493 = fa_light_texel(param_44);\n                    float3 _1497 = normalize(_1493.xyz);\n                    int param_45 = _1017 + 4;\n                    float4 _1502 = fa_light_texel(param_45);\n                    int param_46 = _1017 + 5;\n                    float4 _1507 = fa_light_texel(param_46);\n                    if (_1479)\n                    {\n                        float3 _1515 = -to_light;\n                        float _1522 = _1493.w;\n                        float _1538 = 0.5f / max(dot(_1515, _1497) * (sqrt(max(1.0f - (_1522 * _1522), 0.0f)) / max(_1522, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1471.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1515, _1502.xyz) * _1538), 0.5f - (dot(_1515, _1507.xyz) * _1538));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1476.z > 0.5f)\n                    {\n                        float2 param_49 = _1476.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1497;\n                        float3 param_52 = _1502.xyz;\n                        float3 param_53 = _1507.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _10234 = _1030.xyz * atten;\n    if (_1021)\n    {\n        _10234 *= fa_light_tint;\n    }\n    int _1607;\n    if (_1047)\n    {\n        _1607 = 0;\n    }\n    else\n    {\n        _1607 = ((_1033 > 1.5f) && (_1033 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _10245 = { l, _10234, atten, 1.0f, dist, _1607 };\n    return _10245;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7369 = n < 0;\n    bool _7376;\n    if (!_7369)\n    {\n        _7376 = n >= fa_light_count();\n    }\n    else\n    {\n        _7376 = _7369;\n    }\n    if (_7376)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7384 = fa_cl_light(param);\n    int param_1 = _7384;\n    float _7388 = fa_baked_keep(param_1);\n    if (_7388 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7384;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7404 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _10451 = { _7404.direction, _7404.color * _7388, _7404.attenuation * _7388, _7404.shadow, _7404._distance, _7404.type };\n    return _10451;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _4968 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _4971 = _4968.w > 0.5f;\n    bool _4981;\n    if (_4971)\n    {\n        _4981 = abs(d - _4968.x) <= tol;\n    }\n    else\n    {\n        _4981 = _4971;\n    }\n    if (_4981)\n    {\n        best = min(best, mod(floor(_4968.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3198 = int(face.y + 0.5f);\n    int _3209 = 32 >> _3198;\n    int _3212 = 32 >> ((want < _3198) ? _3198 : want);\n    int n = _3212;\n    float2 _3224 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3236 = int2(clamp(floor(_3224 * float(_3212)), 0.0f.xx, float(_3212 - 1).xx));\n    int2 page = _3236;\n    int _3254 = (((((_3209 * _3209) - (_3212 * _3212)) * 4) / 3) + (_3236.y * _3212)) + _3236.x;\n    int param = int(face.x + 0.5f) + (_3254 >> 2);\n    float4 _3264 = fa_light_texel(param);\n    int _3267 = _3254 & 3;\n    float _3271;\n    if (_3267 == 0)\n    {\n        _3271 = _3264.x;\n    }\n    else\n    {\n        float _3279;\n        if (_3267 == 1)\n        {\n            _3279 = _3264.y;\n        }\n        else\n        {\n            float _3287;\n            if (_3267 == 2)\n            {\n                _3287 = _3264.z;\n            }\n            else\n            {\n                _3287 = _3264.w;\n            }\n            _3279 = _3287;\n        }\n        _3271 = _3279;\n    }\n    if (_3271 < 0.5f)\n    {\n        return -1;\n    }\n    int _3306 = int(_3271 + 0.5f);\n    int _3310 = (_3306 >> 14) & 15;\n    int _3312 = 32 >> _3310;\n    n = _3312;\n    float _3315 = float(_3312);\n    page = int2(clamp(floor(_3224 * _3315), 0.0f.xx, float(_3312 - 1).xx));\n    int _3327 = (_3306 & 16383) - 1;\n    int _3332 = int(_2363_fa_vsm_az.w + 0.5f);\n    float _3343 = ((2.0f * face.z) * q.z) / (_3315 * 128.0f);\n    float _3348;\n    if (biases.y > 0.0f)\n    {\n        _3348 = biases.y;\n    }\n    else\n    {\n        _3348 = 1.5f * _3343;\n    }\n    float3 _3362 = q + (dq * _3348);\n    float _3370 = _3362.z;\n    int _3390 = _3327 / _3332;\n    float2 _3400 = float2(float(_3327 - (_3390 * _3332)), float(_3390)) * 136.0f;\n    uv = ((_3400 + 4.0f.xx) + clamp(((((_3362.xy / ((2.0f * face.z) * max(_3370, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2363_fa_vsm_atlas.xy;\n    rect = float4((_3400 + 0.5f.xx) / _2363_fa_vsm_atlas.xy, (_3400 + 135.5f.xx) / _2363_fa_vsm_atlas.xy);\n    float _3430;\n    if (biases.x > 0.0f)\n    {\n        _3430 = biases.x;\n    }\n    else\n    {\n        _3430 = 1.5f * _3343;\n    }\n    z = float4(_3370 - (_3430 * (1.0f + (0.5f * biases.z))), _3343, (_3343 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3306 >> 18);\n    return _3310;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2410 = fa_shadow_depth(param, param_1);\n    float _2414;\n    if (conv.x < 0.5f)\n    {\n        _2414 = _2410;\n    }\n    else\n    {\n        _2414 = (conv.y * conv.z) / (conv.z - (_2410 * (conv.z - conv.y)));\n    }\n    return _2414;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2312;\n    if (gl_FragCoord.x >= _683_fa_stereo_px.x)\n    {\n        _2312 = _683_fa_stereo_px.x;\n    }\n    else\n    {\n        _2312 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2312, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2460 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2466 = float2(cos(_2460), sin(_2460));\n    float2 dir = _2466;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2475;\n        if (k < 0.0f)\n        {\n            _2475 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2475 = k;\n        }\n        float _2498 = clamp((_2475 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2516 = sqrt((float(i) + 0.5f) * 0.0625f) * _2498;\n            float2 param_3 = uv + (dir * (_2363_fa_shadow_bias.zw * _2516));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2530 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2530 < (zr - (_2516 * plane)))\n            {\n                sum += _2530;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2558 = sum / cnt;\n        float _2568;\n        if (k < 0.0f)\n        {\n            _2568 = (-k) / max(_2558, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2568 = k;\n        }\n        fa_shadow_want = ((max(zr - _2558, 0.0f) * unit) * _2568) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2466;\n    }\n    float lit = 0.0f;\n    int _2602 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2602; i_1++)\n    {\n        float _2621 = sqrt((float(i_1) + 0.5f) / float(_2602)) * radius;\n        float2 param_7 = uv + (dir * (_2363_fa_shadow_bias.zw * _2621));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2621 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2602);\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3464 = _683_fa_pbr.z < 0.5f;\n    bool _3471;\n    if (!_3464)\n    {\n        _3471 = _2363_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3471 = _3464;\n    }\n    if (_3471)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2363_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3484 = fa_light_texel(param);\n    float _3485 = _3484.x;\n    if (_3485 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3494 = int(_3485 + 0.5f);\n    int param_1 = _3494;\n    float4 _3498 = fa_light_texel(param_1);\n    int param_2 = _3494 + 1;\n    float4 _3503 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3506 = _3498.y;\n    if (_3506 > 0.0f)\n    {\n        float _3523 = 1.0f - smoothstep(0.75f * _3506, _3506, length(world - _2363_fa_shadow_eye.xyz));\n        fade = _3523;\n        if (_3523 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3531 = _3498.x;\n    bool _3532 = _3531 > 2.5f;\n    int face = 0;\n    bool _3536 = _3531 > 3.5f;\n    bool _3548;\n    if (!_3536)\n    {\n        bool _3541 = !_3532;\n        bool _3547;\n        if (_3541)\n        {\n            _3547 = _3531 > 1.5f;\n        }\n        else\n        {\n            _3547 = _3541;\n        }\n        _3548 = _3547;\n    }\n    else\n    {\n        _3548 = _3536;\n    }\n    if (_3548)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3562 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3568 = sqrt(1.0f - (_3562 * _3562));\n    int _3573 = int(_3498.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3532)\n    {\n        int param_4 = _3494 + 2;\n        float4 _3592 = fa_light_texel(param_4);\n        int param_5 = (_3494 + 3) + face;\n        float4 _3599 = fa_light_texel(param_5);\n        if (_3599.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3610 = world - lpos;\n        float3 axis;\n        if (_3536)\n        {\n            int param_6 = face;\n            float3 param_7 = _3610;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3568;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3494 + 4;\n            float3 _3640 = fa_light_texel(param_12).xyz;\n            int param_13 = _3494 + 5;\n            float3 _3646 = fa_light_texel(param_13).xyz;\n            int param_14 = _3494 + 6;\n            float3 _3652 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3610, _3640), dot(_3610, _3646), dot(_3610, _3652));\n            float3 _3672 = float3(dot(n, _3640), dot(n, _3646), dot(n, _3652));\n            axis = _3672;\n            dq = _3672 * _3568;\n        }\n        planes = _3592.xy;\n        bool _3682 = q.z < _3592.x;\n        bool _3691;\n        if (!_3682)\n        {\n            _3691 = q.z > planes.y;\n        }\n        else\n        {\n            _3691 = _3682;\n        }\n        bool _3704;\n        if (!_3691)\n        {\n            _3704 = abs(q.x) > (_3592.w * q.z);\n        }\n        else\n        {\n            _3704 = _3691;\n        }\n        bool _3717;\n        if (!_3704)\n        {\n            _3717 = abs(q.y) > (_3592.w * q.z);\n        }\n        else\n        {\n            _3717 = _3704;\n        }\n        if (_3717)\n        {\n            return 1.0f;\n        }\n        float _3724 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3503.xy, min(sqrt(1.0f - (_3724 * _3724)) / max(abs(dot(n, _3610)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3599.xy, _3592.w, 0.0f);\n        int _3797 = clamp(int(floor(log2(max(max((_2363_fa_vsm_sel.x * dot(world - _2363_fa_shadow_eye.xyz, _2363_fa_shadow_fwd.xyz)) + _2363_fa_vsm_sel.y, 0.0f) / max(_3592.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3503.z)), int(_3599.z + 0.5f), 5);\n        own = _3797;\n        bool _3802 = (_3573 == 2) && (_3797 < 5);\n        wide = _3802;\n        tries = _3802 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3811 = (_3494 + 2) + (face * 6);\n        int param_15 = _3811;\n        int param_16 = _3811 + 1;\n        int param_17 = _3811 + 3;\n        float4 _3825 = fa_light_texel(param_17);\n        int param_18 = _3811 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3811 + 5;\n        float4 _3834 = fa_light_texel(param_19);\n        float _3846 = _3834.x * max(dot(_3825, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3863 = clamp(dot(n, _3825.xyz), -1.0f, 1.0f);\n        float _3882 = min(sqrt(1.0f - (_3863 * _3863)) / max(abs(dot(n, world - lpos)) / max(dot(_3825, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3885 = _3503.y;\n        float _3887;\n        if (_3885 > 0.0f)\n        {\n            _3887 = _3885;\n        }\n        else\n        {\n            _3887 = 1.5f * _3846;\n        }\n        float4 _3907 = float4(world + (n * (_3887 * _3568)), 1.0f);\n        float _3911 = dot(_3825, _3907);\n        if (_3911 < _3834.y)\n        {\n            return 1.0f;\n        }\n        float2 _3928 = float2(dot(fa_light_texel(param_15), _3907), dot(fa_light_texel(param_16), _3907)) / _3911.xx;\n        uv = _3928;\n        bool _3933 = _3928.x < rect.x;\n        bool _3942;\n        if (!_3933)\n        {\n            _3942 = uv.x > rect.z;\n        }\n        else\n        {\n            _3942 = _3933;\n        }\n        bool _3951;\n        if (!_3942)\n        {\n            _3951 = uv.y < rect.y;\n        }\n        else\n        {\n            _3951 = _3942;\n        }\n        bool _3960;\n        if (!_3951)\n        {\n            _3960 = uv.y > rect.w;\n        }\n        else\n        {\n            _3960 = _3951;\n        }\n        if (_3960)\n        {\n            return 1.0f;\n        }\n        float _3966 = _3503.x;\n        float _3968;\n        if (_3966 > 0.0f)\n        {\n            _3968 = _3966;\n        }\n        else\n        {\n            _3968 = 1.5f * _3846;\n        }\n        z = float4(_3911 - (_3968 * (1.0f + (0.5f * _3882))), _3846, (_3846 * min(_3882, 3.0f)) * 0.5f, 0.0f);\n        planes = _3834.yz;\n    }\n    float s = -1.0f;\n    int _4008;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4040;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3532)\n        {\n            if (wide)\n            {\n                _4008 = min((own + 2), 5);\n            }\n            else\n            {\n                _4008 = own;\n            }\n            int param_20 = _4008;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4029 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4029;\n            if (_4029 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4040 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4040 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3573;\n        float param_37 = _3498.w;\n        float param_38 = _4040;\n        float _4083 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4083 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4083;\n        if (_3532)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4103;\n    if (s < 0.0f)\n    {\n        _4103 = 1.0f;\n    }\n    else\n    {\n        _4103 = lerp(1.0f, s, fade);\n    }\n    return _4103;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5001 = _683_fa_ct_b.w > 0.5f;\n    bool _5007;\n    if (_5001)\n    {\n        _5007 = _683_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5007 = _5001;\n    }\n    bool _5013;\n    if (_5007)\n    {\n        _5013 = _2363_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5013 = _5007;\n    }\n    if (_5013)\n    {\n        int param = (int(_2363_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5025 = fa_light_texel(param);\n        float _5026 = _5025.z;\n        if (_5026 > 0.5f)\n        {\n            traced = true;\n            float _5039 = dot(_683_fa_ct_fwd.xyz, world) + _683_fa_ct_fwd.w;\n            float _5045 = ((0.00200000009499490261077880859375f * _5039) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5051 = float4(world, 1.0f);\n            float _5056 = dot(_683_fa_ct_vpw, _5051);\n            if (_5056 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5073 = float2(dot(_683_fa_ct_vpx, _5051), dot(_683_fa_ct_vpy, _5051)) / _5056.xx;\n                float _5078 = (_5073.x * 0.5f) + 0.5f;\n                float _5082;\n                if (_683_fa_ct_a.y > 0.5f)\n                {\n                    _5082 = (_5073.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5082 = 0.5f - (_5073.y * 0.5f);\n                }\n                bool _5098 = _5078 >= 0.0f;\n                bool _5104;\n                if (_5098)\n                {\n                    _5104 = _5078 < 1.0f;\n                }\n                else\n                {\n                    _5104 = _5098;\n                }\n                bool _5110;\n                if (_5104)\n                {\n                    _5110 = _5082 >= 0.0f;\n                }\n                else\n                {\n                    _5110 = _5104;\n                }\n                bool _5116;\n                if (_5110)\n                {\n                    _5116 = _5082 < 1.0f;\n                }\n                else\n                {\n                    _5116 = _5110;\n                }\n                if (_5116)\n                {\n                    int2 _5123 = int2(_683_fa_ct_a.zw);\n                    int2 _5134 = clamp(int2(float2(_5078, _5082) * _683_fa_ct_a.zw), int2(0, 0), _5123 - int2(1, 1));\n                    float _5138;\n                    if (_5026 < 1.5f)\n                    {\n                        _5138 = 1.0f;\n                    }\n                    else\n                    {\n                        _5138 = (_5026 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5153 = fa_screen_tex.Load(int3(_5134, 0));\n                    bool _5156 = _5153.w > 0.5f;\n                    bool _5166;\n                    if (_5156)\n                    {\n                        _5166 = abs(_5039 - _5153.x) <= _5045;\n                    }\n                    else\n                    {\n                        _5166 = _5156;\n                    }\n                    if (_5166)\n                    {\n                        best = mod(floor(_5153.z / _5138), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5134 + int2(-1, -1);\n                        int2 param_2 = _5123;\n                        float param_3 = _5039;\n                        float param_4 = _5045;\n                        float param_5 = _5138;\n                        float param_6 = best;\n                        float _5191 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5191;\n                        int2 param_7 = _5134 + int2(0, -1);\n                        int2 param_8 = _5123;\n                        float param_9 = _5039;\n                        float param_10 = _5045;\n                        float param_11 = _5138;\n                        float param_12 = _5191;\n                        float _5206 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5206;\n                        int2 param_13 = _5134 + int2(1, -1);\n                        int2 param_14 = _5123;\n                        float param_15 = _5039;\n                        float param_16 = _5045;\n                        float param_17 = _5138;\n                        float param_18 = _5206;\n                        float _5221 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5221;\n                        int2 param_19 = _5134 + int2(-1, 0);\n                        int2 param_20 = _5123;\n                        float param_21 = _5039;\n                        float param_22 = _5045;\n                        float param_23 = _5138;\n                        float param_24 = _5221;\n                        float _5236 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5236;\n                        int2 param_25 = _5134 + int2(1, 0);\n                        int2 param_26 = _5123;\n                        float param_27 = _5039;\n                        float param_28 = _5045;\n                        float param_29 = _5138;\n                        float param_30 = _5236;\n                        float _5251 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5251;\n                        int2 param_31 = _5134 + int2(-1, 1);\n                        int2 param_32 = _5123;\n                        float param_33 = _5039;\n                        float param_34 = _5045;\n                        float param_35 = _5138;\n                        float param_36 = _5251;\n                        float _5266 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5266;\n                        int2 param_37 = _5134 + int2(0, 1);\n                        int2 param_38 = _5123;\n                        float param_39 = _5039;\n                        float param_40 = _5045;\n                        float param_41 = _5138;\n                        float param_42 = _5266;\n                        float _5281 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5281;\n                        int2 param_43 = _5134 + int2(1, 1);\n                        int2 param_44 = _5123;\n                        float param_45 = _5039;\n                        float param_46 = _5045;\n                        float param_47 = _5138;\n                        float param_48 = _5281;\n                        float _5296 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5296;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5299 = !traced;\n    bool _5306;\n    if (!_5299)\n    {\n        _5306 = _683_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5306 = _5299;\n    }\n    if (_5306)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5319 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5319;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2351;\n    if (i == 0)\n    {\n        _2351 = _2363_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2369;\n        if (i == 1)\n        {\n            _2369 = _2363_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2377;\n            if (i == 2)\n            {\n                _2377 = _2363_fa_shadow_split.z;\n            }\n            else\n            {\n                _2377 = _2363_fa_shadow_split.w;\n            }\n            _2369 = _2377;\n        }\n        _2351 = _2369;\n    }\n    return _2351;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2667 = max(_2363_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2672 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2678 = sqrt(1.0f - (_2672 * _2672));\n    float _2686 = min(_2678 / max(_2672, 0.20000000298023223876953125f), 4.0f);\n    float _2691;\n    if (_2363_fa_shadow_bias.y > 0.0f)\n    {\n        _2691 = _2363_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2691 = 1.5f * _2363_fa_shadow_info[ci].x;\n    }\n    float4 _2716 = mul(float4(world + (n * (_2691 * _2678)), 1.0f), _2363_fa_shadow_mat[ci]);\n    rect = _2363_fa_shadow_rect[ci];\n    uv = _2716.xy;\n    z = 0.0f.xxxx;\n    float _2724 = _2716.x;\n    bool _2727 = _2724 < rect.x;\n    bool _2736;\n    if (!_2727)\n    {\n        _2736 = _2724 > rect.z;\n    }\n    else\n    {\n        _2736 = _2727;\n    }\n    bool _2745;\n    if (!_2736)\n    {\n        _2745 = _2716.y < rect.y;\n    }\n    else\n    {\n        _2745 = _2736;\n    }\n    bool _2754;\n    if (!_2745)\n    {\n        _2754 = _2716.y > rect.w;\n    }\n    else\n    {\n        _2754 = _2745;\n    }\n    bool _2761;\n    if (!_2754)\n    {\n        _2761 = _2716.z > 1.0f;\n    }\n    else\n    {\n        _2761 = _2754;\n    }\n    if (_2761)\n    {\n        return false;\n    }\n    float _2770;\n    if (_2363_fa_shadow_bias.x > 0.0f)\n    {\n        _2770 = _2363_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2770 = 1.5f * _2363_fa_shadow_info[ci].x;\n    }\n    z = float4(_2716.z - ((_2770 * (1.0f + (0.5f * _2686))) / _2667), _2363_fa_shadow_info[ci].x, _2667, ((_2363_fa_shadow_info[ci].x * min(_2686, 3.0f)) * 0.5f) / _2667);\n    return true;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2363_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2820 = fa_vsm_texel(param);\n    int _2823 = entry & 3;\n    float _2826;\n    if (_2823 == 0)\n    {\n        _2826 = _2820.x;\n    }\n    else\n    {\n        float _2834;\n        if (_2823 == 1)\n        {\n            _2834 = _2820.y;\n        }\n        else\n        {\n            float _2842;\n            if (_2823 == 2)\n            {\n                _2842 = _2820.z;\n            }\n            else\n            {\n                _2842 = _2820.w;\n            }\n            _2834 = _2842;\n        }\n        _2826 = _2834;\n    }\n    return _2826;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2869 = 0.125f * exp2(float(level));\n    float _2875 = exp2(float(got - level));\n    float _2898 = _2869 * _2875;\n    return float4(_2363_fa_vsm_win[got].xy + (floor((page + floor(((_2363_fa_vsm_win[level].xy - _2363_fa_vsm_win[got].xy) / _2869.xx) + 0.5f.xx)) / _2875.xx) * _2898), _2898, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2917 = 0.125f * exp2(float(level));\n    float2 _2926 = floor((at - _2363_fa_vsm_win[level].xy) / _2917.xx);\n    float _2928 = _2926.x;\n    bool _2929 = _2928 < 0.0f;\n    bool _2936;\n    if (!_2929)\n    {\n        _2936 = _2926.y < 0.0f;\n    }\n    else\n    {\n        _2936 = _2929;\n    }\n    bool _2943;\n    if (!_2936)\n    {\n        _2943 = _2928 >= 64.0f;\n    }\n    else\n    {\n        _2943 = _2936;\n    }\n    bool _2950;\n    if (!_2943)\n    {\n        _2950 = _2926.y >= 64.0f;\n    }\n    else\n    {\n        _2950 = _2943;\n    }\n    if (_2950)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _2966 = (int2(_2363_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2926)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_2966.y * 64) + _2966.x;\n    float _2978 = fa_vsm_entry(param, param_1);\n    if (_2978 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _2990 = (int(_2978 + 0.5f) >> 14) & 15;\n    if (_2990 != level)\n    {\n        int param_2 = level;\n        int param_3 = _2990;\n        float2 param_4 = _2926;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _2978);\n    }\n    return float4(_2363_fa_vsm_win[level].xy + (_2926 * _2917), _2917, _2978);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3027 = int(found.w + 0.5f);\n    int _3035 = (_3027 & 16383) - 1;\n    int _3041 = int(_2363_fa_vsm_az.w + 0.5f);\n    float _3045 = found.z * 0.0078125f;\n    float _3050;\n    if (_2363_fa_shadow_bias.y > 0.0f)\n    {\n        _3050 = _2363_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3050 = found.z * 0.01171875f;\n    }\n    float _3063 = _3050 * b.z;\n    int _3089 = _3035 / _3041;\n    float2 _3100 = float2(float(_3035 - (_3089 * _3041)), float(_3089)) * 136.0f;\n    uv = ((_3100 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3063)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2363_fa_vsm_atlas.xy;\n    rect = float4((_3100 + 0.5f.xx) / _2363_fa_vsm_atlas.xy, (_3100 + 135.5f.xx) / _2363_fa_vsm_atlas.xy);\n    float _3134 = max(_2363_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3139;\n    if (_2363_fa_shadow_bias.x > 0.0f)\n    {\n        _3139 = _2363_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3139 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3063)) - _2363_fa_vsm_ax.w) * _2363_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3139 * (1.0f + (0.5f * b.w))) / _3134), _3045, _3134, ((_3045 * min(b.w, 3.0f)) * 0.5f) / _3134);\n    fa_vsm_fresh = float(_3027 >> 18);\n    return (_3027 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_683_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4123 = int(_2363_fa_shadow_cfg.x + 0.5f);\n    if (_4123 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4132 = _2363_fa_shadow_lcfg.y > 0.5f;\n    float _4142 = dot(world - _2363_fa_shadow_eye.xyz, _2363_fa_shadow_fwd.xyz);\n    float _4145;\n    if (_4132)\n    {\n        _4145 = _2363_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4123 - 1;\n        _4145 = fa_shadow_split_at(param);\n    }\n    if (_4142 > _4145)\n    {\n        return 1.0f;\n    }\n    int _4167 = int(_2363_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4132)\n    {\n        int _4184 = int(_2363_fa_vsm_sel.w + 0.5f);\n        float _4199 = log2(max(((_2363_fa_vsm_sel.x * _4142) + _2363_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2363_fa_vsm_sel.z;\n        int _4204 = clamp(int(floor(_4199)), 0, _4184);\n        own = _4204;\n        if (((_2363_fa_shadow_cfg.y > 0.0f) && (_4199 > 0.0f)) && (_4204 < _4184))\n        {\n            t = clamp((frac(_4199) - (1.0f - _2363_fa_shadow_cfg.y)) / _2363_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4229 = (_4167 == 2) && (own < _4184);\n        wide = _4229;\n        int _4231;\n        if (_4229)\n        {\n            _4231 = min((own + 2), _4184);\n        }\n        else\n        {\n            _4231 = own;\n        }\n        m = _4231;\n        end = _4184 + 1;\n        tries = _4184 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4247 = _4123 > 1;\n        bool _4254;\n        if (_4247)\n        {\n            _4254 = _4142 > _2363_fa_shadow_split.x;\n        }\n        else\n        {\n            _4254 = _4247;\n        }\n        if (_4254)\n        {\n            m = 1;\n        }\n        bool _4258 = _4123 > 2;\n        bool _4265;\n        if (_4258)\n        {\n            _4265 = _4142 > _2363_fa_shadow_split.y;\n        }\n        else\n        {\n            _4265 = _4258;\n        }\n        if (_4265)\n        {\n            m = 2;\n        }\n        bool _4269 = _4123 > 3;\n        bool _4276;\n        if (_4269)\n        {\n            _4276 = _4142 > _2363_fa_shadow_split.z;\n        }\n        else\n        {\n            _4276 = _4269;\n        }\n        if (_4276)\n        {\n            m = 3;\n        }\n        int _4280 = min(_4123, 4);\n        end = _4280;\n        tries = _4280;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4132)\n    {\n        pa = float4(dot(world, _2363_fa_vsm_ax.xyz), dot(world, _2363_fa_vsm_ay.xyz), dot(n, _2363_fa_vsm_ax.xyz), dot(n, _2363_fa_vsm_ay.xyz));\n        float _4316 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4322 = sqrt(1.0f - (_4316 * _4316));\n        pb = float4(dot(world, _2363_fa_vsm_az.xyz), dot(n, _2363_fa_vsm_az.xyz), _4322, min(_4322 / max(_4316, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4415;\n    int _4486;\n    float _4514;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4132)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4369 = fa_vsm_page_at(param_1, param_2);\n            float _4371 = _4369.w;\n            bool _4372 = _4371 >= 0.0f;\n            has = _4372;\n            none = (_4371 > (-1.5f)) && (!_4372);\n            if (_4372)\n            {\n                float4 param_3 = _4369;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4392 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4392;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4408 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4408;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4415 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4415 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4167;\n            float param_25 = _2363_fa_shadow_cfg.w;\n            float param_26 = _4415;\n            float _4457 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4457;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4486 = end;\n            }\n            else\n            {\n                _4486 = m + 1;\n            }\n            m = _4486;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4132)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2363_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4514 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4514 = _2363_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4533 = _2363_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4514, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4142 - (fa_shadow_split_at(param_29) - _4533)) / _4533, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4132)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4132)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4582 = max(_2363_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2363_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4142 - (_2363_fa_shadow_split.x - _4582)) / _4582, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4603;\n        if ((found + 1) < _4123)\n        {\n            _4603 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4603 = 1.0f;\n        }\n        s = lerp(s, _4603, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4775 = _683_fa_ct_b.y > 0.5f;\n    bool _4781;\n    if (_4775)\n    {\n        _4781 = _683_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4781 = _4775;\n    }\n    if (_4781)\n    {\n        float _4795 = dot(_683_fa_ct_fwd.xyz, fa_world_pos) + _683_fa_ct_fwd.w;\n        float4 _4803 = float4(fa_world_pos, 1.0f);\n        float _4809 = dot(_683_fa_ct_vpw, _4803);\n        if (_4809 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4828 = float2(dot(_683_fa_ct_vpx, _4803), dot(_683_fa_ct_vpy, _4803)) / _4809.xx;\n            float _4833 = (_4828.x * 0.5f) + 0.5f;\n            float _4837;\n            if (_683_fa_ct_a.y > 0.5f)\n            {\n                _4837 = (_4828.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4837 = 0.5f - (_4828.y * 0.5f);\n            }\n            bool _4853 = _4833 >= 0.0f;\n            bool _4859;\n            if (_4853)\n            {\n                _4859 = _4833 < 1.0f;\n            }\n            else\n            {\n                _4859 = _4853;\n            }\n            bool _4865;\n            if (_4859)\n            {\n                _4865 = _4837 >= 0.0f;\n            }\n            else\n            {\n                _4865 = _4859;\n            }\n            bool _4871;\n            if (_4865)\n            {\n                _4871 = _4837 < 1.0f;\n            }\n            else\n            {\n                _4871 = _4865;\n            }\n            if (_4871)\n            {\n                float4 _4896 = fa_screen_tex.Load(int3(clamp(int2(float2(_4833, _4837) * _683_fa_ct_a.zw), int2(0, 0), int2(_683_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _4899 = _4896.w > 0.5f;\n                bool _4915;\n                if (_4899)\n                {\n                    _4915 = abs(_4795 - _4896.x) <= (((0.00200000009499490261077880859375f * _4795) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _4915 = _4899;\n                }\n                if (_4915)\n                {\n                    rt_hit = true;\n                    rt_vis = _4896.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _4922 = !rt_hit;\n    bool _4929;\n    if (!_4922)\n    {\n        _4929 = _683_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4929 = _4922;\n    }\n    if (_4929)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _4938 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4938;\n    }\n    if (rt_hit)\n    {\n        float _4945;\n        if (_683_fa_ct_b.z > 0.5f)\n        {\n            _4945 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4945 = rt_vis;\n        }\n        return _4945;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6754 = _683_fa_ct_a.x < 0.5f;\n    bool _6761;\n    if (!_6754)\n    {\n        _6761 = _2363_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6761 = _6754;\n    }\n    if (_6761)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2363_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6774 = fa_light_texel(param);\n    float _6775 = _6774.y;\n    float len = _6775;\n    if (_6775 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6785 = _683_fa_stereo_px.x > 0.0f;\n    bool _6793;\n    if (_6785)\n    {\n        _6793 = gl_FragCoord.x >= _683_fa_stereo_px.x;\n    }\n    else\n    {\n        _6793 = _6785;\n    }\n    float4 _6794;\n    if (_6793)\n    {\n        _6794 = _683_fa_camera_pos_r;\n    }\n    else\n    {\n        _6794 = _683_fa_camera_pos;\n    }\n    float _6805 = length(world - _6794.xyz);\n    float _6814 = 1.0f - smoothstep(0.5f * _683_fa_ct_b.x, _683_fa_ct_b.x, _6805);\n    if (_6814 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6820 = len;\n    float _6823 = min(_6820, 0.89999997615814208984375f * dist);\n    len = _6823;\n    float _6828 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6805);\n    float _6833 = _6828 + (0.5f * _6823);\n    float3 _6839 = world + (gn * _6828);\n    float _6841 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6902;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6856 = (float(k) + _6841) * 0.083333335816860198974609375f;\n        float3 _6864 = _6839 + (l * (_6856 * len));\n        float4 _6870 = float4(_6864, 1.0f);\n        float _6875 = dot(_683_fa_ct_vpw, _6870);\n        if (_6875 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6893 = float2(dot(_683_fa_ct_vpx, _6870), dot(_683_fa_ct_vpy, _6870)) / _6875.xx;\n        float _6897 = _6893.x * 0.5f;\n        float _6898 = _6897 + 0.5f;\n        if (_683_fa_ct_a.y > 0.5f)\n        {\n            _6902 = (_6893.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6902 = 0.5f - (_6893.y * 0.5f);\n        }\n        bool _6918 = _6898 < 0.0f;\n        bool _6925;\n        if (!_6918)\n        {\n            _6925 = _6898 >= 1.0f;\n        }\n        else\n        {\n            _6925 = _6918;\n        }\n        bool _6932;\n        if (!_6925)\n        {\n            _6932 = _6902 < 0.0f;\n        }\n        else\n        {\n            _6932 = _6925;\n        }\n        bool _6939;\n        if (!_6932)\n        {\n            _6939 = _6902 >= 1.0f;\n        }\n        else\n        {\n            _6939 = _6932;\n        }\n        if (_6939)\n        {\n            break;\n        }\n        float4 _6963 = fa_screen_tex.Load(int3(clamp(int2(float2(_6898, _6902) * _683_fa_ct_a.zw), int2(0, 0), int2(_683_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6963.w < 0.5f)\n        {\n            continue;\n        }\n        float _6981 = (dot(_683_fa_ct_fwd.xyz, _6864) + _683_fa_ct_fwd.w) - _6963.x;\n        if ((_6981 > _6828) && (_6981 < _6833))\n        {\n            occ = max(occ, (1.0f - (_6856 * _6856)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6898, 0.5f - _6897), min(_6902, 1.0f - _6902))));\n        }\n    }\n    return 1.0f - (occ * _6814);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7148 = fa_baked_keep(param);\n    if (_7148 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _10413 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _10413;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7174 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _10415 = _7174.color;\n    float _10416 = _7174.attenuation;\n    float _10417 = _7174.shadow;\n    bool _7178 = shadow_always || fa_light_is_area;\n    bool _7185;\n    if (!_7178)\n    {\n        _7185 = _2363_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7185 = _7178;\n    }\n    bool _7194;\n    if (!_7185)\n    {\n        _7194 = dot(seen, _7174.direction) > 0.0f;\n    }\n    else\n    {\n        _7194 = _7185;\n    }\n    bool _7203;\n    if (!_7194)\n    {\n        _7203 = dot(coat, _7174.direction) > 0.0f;\n    }\n    else\n    {\n        _7203 = _7194;\n    }\n    bool _7210;\n    if (_7203)\n    {\n        _7210 = _7174.type == 0;\n    }\n    else\n    {\n        _7210 = _7203;\n    }\n    if (_7210 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7174.direction;\n        float _7221 = fa_shadow_factor(param_5, param_6);\n        _10417 = _7221;\n        _10415 *= _7221;\n    }\n    else\n    {\n        bool _7236;\n        if (_7203)\n        {\n            _7236 = _7174.type != 0;\n        }\n        else\n        {\n            _7236 = _7203;\n        }\n        bool _7242;\n        if (_7236)\n        {\n            _7242 = _10416 > 0.0f;\n        }\n        else\n        {\n            _7242 = _7236;\n        }\n        if (_7242)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7174.direction;\n            float _7261 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10417 = _7261;\n            _10415 *= _7261;\n        }\n    }\n    bool _7275;\n    if (_7203)\n    {\n        _7275 = _683_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7275 = _7203;\n    }\n    bool _7281;\n    if (_7275)\n    {\n        _7281 = _10416 > 0.0f;\n    }\n    else\n    {\n        _7281 = _7275;\n    }\n    if (_7281)\n    {\n        float _7288;\n        if (_7174.type == 0)\n        {\n            _7288 = 1000000000.0f;\n        }\n        else\n        {\n            _7288 = _7174._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7174.direction;\n        float param_18 = _7288;\n        float _7306 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10417 *= _7306;\n        _10415 *= _7306;\n    }\n    float _7319 = _10416;\n    float _7320 = _7319 * _7148;\n    _10416 = _7320;\n    float3 _7324 = _10415;\n    float3 _7325 = _7324 * _7148;\n    _10415 = _7325;\n    LightSample _10432 = { _7174.direction, _7325, _7320, _10417, _7174._distance, _7174.type };\n    return _10432;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7336 = n < 0;\n    bool _7343;\n    if (!_7336)\n    {\n        _7343 = n >= fa_light_count();\n    }\n    else\n    {\n        _7343 = _7336;\n    }\n    if (_7343)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7365 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7365;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5991 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5999 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6002 = int(_5991);\n    int _6005 = int(_5999);\n    float _6015 = _5999 - float(_6005);\n    int _6070 = (_6002 * 9) + _6005;\n    int _6090 = ((_6002 + 1) * 9) + _6005;\n    return lerp(lerp(_6066[_6070], _6066[_6070 + 1], _6015), lerp(_6066[_6090], _6066[_6090 + 1], _6015), _5991 - float(_6002));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _10246 = false;\n    float _10247 = 1.0f;\n    float _10248 = 1.0f;\n    float _10249 = 1.0f;\n    float _10250 = 0.0f;\n    float _10251 = 0.0f;\n    float _10252 = 0.0f;\n    float _10253 = 0.0f;\n    float _10255 = 1.0f;\n    bool _10256 = false;\n    float3 _10257 = 0.0f.xxx;\n    float _10258 = 1.0f;\n    float _10259 = 1.0f;\n    float _10260 = 1.0f;\n    float _10261 = 0.0f;\n    float _10262 = 0.0f;\n    float3 _10263 = float3(1.0f, 0.0f, 0.0f);\n    float3 _10264 = float3(0.0f, 0.0f, 1.0f);\n    float _10265 = 1.0f;\n    float _10266 = 1.0f;\n    bool _10267 = false;\n    float _10268 = 0.0f;\n    float3 _10269 = float3(1.0f, 0.0f, 0.0f);\n    float _10270 = 0.0f;\n    float _10271 = 0.0f;\n    float3 _10272 = 1.0f.xxx;\n    float _10273 = 0.0f;\n    float _6149 = clamp(s.specular, 0.0f, 1.0f);\n    float _6153 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6158 = (_6149 != 1.0f) || (_6153 != 1.5f);\n    bool _6166;\n    if (!_6158)\n    {\n        _6166 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6166 = _6158;\n    }\n    if (_6166)\n    {\n        float _6174 = (_6153 - 1.0f) / (_6153 + 1.0f);\n        f0 = lerp(min((_6174 * _6174).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6149, s.albedo, metallic.xxx);\n        _10247 = lerp(_6149, 1.0f, metallic);\n        _10246 = true;\n    }\n    float _6201 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6201 > 0.0f)\n    {\n        float _6209 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _10250 = _6201;\n        _10251 = _6209;\n        float _6216 = _6209 * _6209;\n        _10252 = _6216;\n        _10253 = _6216 * _6216;\n        float _6228 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _10255 = _6228;\n        _10248 = 1.0f - (_6201 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6228, 0.0f, 1.0f), 5.0f))));\n        _10246 = true;\n    }\n    float3 _6247 = max(s.sheen_color, 0.0f.xxx);\n    float _6256 = max(_6247.x, max(_6247.y, _6247.z));\n    if (_6256 > 0.0f)\n    {\n        float _6264 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _10256 = true;\n        _10257 = _6247;\n        _10258 = _6264;\n        _10259 = _6264 * _6264;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6264;\n        float _6281 = fa_sheen_albedo(param, param_1);\n        _10261 = _6281;\n        _10260 = 1.0f - min(_6256 * _6281, 1.0f);\n        _10246 = true;\n    }\n    _10249 = _10248 * _10260;\n    float _6300 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6300 != 0.0f)\n    {\n        float3 _6315 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6315;\n        if (dot(_6315, _6315) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6327 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6327.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6327.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6327.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6331 = t;\n        float3 _6332 = normalize(_6331);\n        t = _6332;\n        float3 _6357 = normalize((_6332 * cos(s.anisotropy_rotation)) + ((cross(n, _6332) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _10263 = _6357;\n        _10264 = cross(n, _6357);\n        float _6367 = roughness * roughness;\n        float _6373 = lerp(_6367, 1.0f, _6300 * _6300);\n        bool _6375 = _6300 > 0.0f;\n        _10265 = _6375 ? _6373 : _6367;\n        _10266 = _6375 ? _6367 : _6373;\n        _10262 = _6300;\n        _10246 = true;\n    }\n    float _6392 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6392 > 0.0f)\n    {\n        float3 _6407 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6407;\n        if (dot(_6407, _6407) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6418 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6418.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6418.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6418.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6422 = t_1;\n        float3 _6423 = normalize(_6422);\n        t_1 = _6423;\n        float3 _6432 = cross(n, _6423) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _10269 = normalize((t_1 * s.hair_flow.x) + (_6432 * s.hair_flow.y));\n        }\n        else\n        {\n            _10269 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6432 * sin(s.anisotropy_rotation)));\n        }\n        _10267 = true;\n        _10268 = _6392;\n        _10270 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _10271 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _10272 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _10273 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6392;\n        _10246 = true;\n    }\n    FaLayers _10302 = { _10246, _10247, _10248, _10249, _10250, _10251, _10252, _10253, i.world_normal, _10255, _10256, _10257, _10258, _10259, _10260, _10261, _10262, _10263, _10264, _10265, _10266, _10267, _10268, _10269, _10270, _10271, _10272, _10273 };\n    return _10302;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5955 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5958 = _5955.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5958 * _5958, exp2((-9.27999973297119140625f) * ndv)) * _5958) + _5955.y)) + _5955.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5536 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5543 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5550 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5556 = dot(bx.xyz, d);\n    float _5560 = dot(by.xyz, d);\n    float _5564 = dot(bz.xyz, d);\n    float _5570;\n    if (_5556 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5570 = (1.0f - _5536) / _5556;\n    }\n    else\n    {\n        float _5584;\n        if (_5556 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5584 = ((-1.0f) - _5536) / _5556;\n        }\n        else\n        {\n            _5584 = 1000000015047466219876688855040.0f;\n        }\n        _5570 = _5584;\n    }\n    float tx = _5570;\n    float _5601;\n    if (_5560 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5601 = (1.0f - _5543) / _5560;\n    }\n    else\n    {\n        float _5614;\n        if (_5560 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5614 = ((-1.0f) - _5543) / _5560;\n        }\n        else\n        {\n            _5614 = 1000000015047466219876688855040.0f;\n        }\n        _5601 = _5614;\n    }\n    float ty = _5601;\n    float _5630;\n    if (_5564 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5630 = (1.0f - _5550) / _5564;\n    }\n    else\n    {\n        float _5643;\n        if (_5564 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5643 = ((-1.0f) - _5550) / _5564;\n        }\n        else\n        {\n            _5643 = 1000000015047466219876688855040.0f;\n        }\n        _5630 = _5643;\n    }\n    float _5655 = tx;\n    float _5658 = (_5655 > 0.0f) ? _5655 : 1000000015047466219876688855040.0f;\n    tx = _5658;\n    float _5659 = ty;\n    float _5662 = (_5659 > 0.0f) ? _5659 : 1000000015047466219876688855040.0f;\n    ty = _5662;\n    float _5672 = min(_5658, min(_5662, (_5630 > 0.0f) ? _5630 : 1000000015047466219876688855040.0f));\n    if (_5672 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5688 = (fa_world_pos + (d * _5672)) - posw.xyz;\n    float3 _5693;\n    if (dot(_5688, _5688) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5693 = normalize(_5688);\n    }\n    else\n    {\n        _5693 = d;\n    }\n    return _5693;\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5350 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5353 = _5350.x;\n    float _5355 = _5350.z;\n    float2 e = float2(_5353, _5355);\n    if (_5350.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5355)) * ((_5353 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5353)) * ((_5355 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5389_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5389_dummy_parameter)));\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5402;\n    if (lv == 0)\n    {\n        _5402 = 0.0f;\n    }\n    else\n    {\n        _5402 = res + 2.0f;\n    }\n    float _5412;\n    if (lv == 0)\n    {\n        _5412 = 0.0f;\n    }\n    else\n    {\n        _5412 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5402, _5412)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5458;\n    if (res > 64.5f)\n    {\n        _5458 = 5.0f;\n    }\n    else\n    {\n        _5458 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5473 = clamp(rough, 0.0f, 1.0f) * (_5458 - 1.0f);\n    int _5480 = int(min(floor(_5473), _5458 - 2.0f));\n    float _5485 = _5473 - float(_5480);\n    float3 param = d;\n    float2 _5489 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5480;\n    float2 param_4 = _5489;\n    float3 _5499 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5485 < 0.00200000009499490261077880859375f)\n    {\n        return _5499;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5480 + 1;\n    float2 param_8 = _5489;\n    return lerp(_5499, fa_probe_level(param_5, param_6, param_7, param_8), _5485.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_683_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5719 = (1.0f - _683_fa_rpa_tile.w) - _683_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5723 = _5719 > 0.0005000000237487256526947021484375f;\n    bool _5729;\n    if (_5723)\n    {\n        _5729 = _683_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5729 = _5723;\n    }\n    if (_5729)\n    {\n        float _5735 = rough * rough;\n        float _5764 = 0.60000002384185791015625f * _5735;\n        outc = lerp(lerp(_683_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_683_fa_env_horizon.xyz, _683_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5735)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5764, 0.0500000007450580596923828125f + _5764, d.y).xxx), ((_683_fa_env_sky.xyz + _683_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5735 * 0.60000002384185791015625f).xxx) * _5719;\n    }\n    float4 _5829;\n    float4 _5850;\n    float4 _5864;\n    float4 _5878;\n    float4 _5892;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _683_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5719;\n        bool _5819;\n        if (_5723)\n        {\n            _5819 = _683_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5819 = _5723;\n        }\n        bool run = _5819;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5829 = _683_fa_rpa_tile;\n            }\n            else\n            {\n                _5829 = _683_fa_rpb_tile;\n            }\n            origin = _5829.xy;\n            res = _5829.z;\n            wgt = _5829.w;\n            run = _5829.w > 0.0f;\n            if (t == 1)\n            {\n                _5850 = _683_fa_rpa_pos;\n            }\n            else\n            {\n                _5850 = _683_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5864 = _683_fa_rpa_bx;\n            }\n            else\n            {\n                _5864 = _683_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5878 = _683_fa_rpa_by;\n            }\n            else\n            {\n                _5878 = _683_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5892 = _683_fa_rpa_bz;\n            }\n            else\n            {\n                _5892 = _683_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5850;\n                float4 param_2 = _5864;\n                float4 param_3 = _5878;\n                float4 param_4 = _5892;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6511 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6511, _6511) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6511), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6539;\n            if (L.aniso >= 0.0f)\n            {\n                _6539 = L.b;\n            }\n            else\n            {\n                _6539 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6539, v), _6539), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6570 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6570.x) + (L.f90.xxx * _6570.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6640 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6640.x) + _6640.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6701 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6705 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6716 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6716;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6701;\n    float param_5 = _6705;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6701.xxx);\n    FaLayers _6733 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6733;\n    float3 param_8 = _6716;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6705;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7434 = fa_light_unshadowed(param, param_1);\n        float _7442 = dot(_7434.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7442 > bestPower)\n        {\n            bestPower = _7442;\n            best = n;\n        }\n    }\n    float3 lit = (_683_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7471 = fa_light(param_2, param_3);\n        float _7479;\n        if (dot(s.normal, _7471.direction) > 0.5f)\n        {\n            _7479 = 1.0f;\n        }\n        else\n        {\n            _7479 = _7485_dark;\n        }\n        lit += ((s.albedo * _7471.color) * _7479);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7485_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2363_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2363_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4647 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4650;\n            if (_4647 == 0)\n            {\n                _4650 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4658;\n                if (_4647 == 1)\n                {\n                    _4658 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4666;\n                    if (_4647 == 2)\n                    {\n                        _4666 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4674;\n                        if (_4647 == 3)\n                        {\n                            _4674 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4684 = (_4647 == 4).xxx;\n                            _4674 = float3(_4684.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4684.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4684.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4666 = _4674;\n                    }\n                    _4658 = _4666;\n                }\n                _4650 = _4658;\n            }\n            paint = lerp(_4650, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4706 = int(_2363_fa_shadow_cfg.x + 0.5f);\n    float _4716 = dot(world - _2363_fa_shadow_eye.xyz, _2363_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4719 = _4706 > 0;\n    bool _4728;\n    if (_4719)\n    {\n        int param = _4706 - 1;\n        _4728 = _4716 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4728 = _4719;\n    }\n    if (_4728)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4732 = _4706 > 1;\n        bool _4739;\n        if (_4732)\n        {\n            _4739 = _4716 > _2363_fa_shadow_split.x;\n        }\n        else\n        {\n            _4739 = _4732;\n        }\n        if (_4739)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4743 = _4706 > 2;\n        bool _4750;\n        if (_4743)\n        {\n            _4750 = _4716 > _2363_fa_shadow_split.y;\n        }\n        else\n        {\n            _4750 = _4743;\n        }\n        if (_4750)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4754 = _4706 > 3;\n        bool _4761;\n        if (_4754)\n        {\n            _4761 = _4716 > _2363_fa_shadow_split.z;\n        }\n        else\n        {\n            _4761 = _4754;\n        }\n        if (_4761)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _7964 = int2(frag) & int2(3, 3);\n    int _7967 = _7964.x;\n    int _7970 = _7964.y;\n    int _7971 = _7970 & 1;\n    int _7984 = _7970 >> 1;\n    return (float((4 * ((2 * ((_7967 & 1) ^ _7971)) + _7971)) + ((2 * ((_7967 >> 1) ^ _7984)) + _7984)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8007 = _683_fa_retro.z > 0.5f;\n    if (_8007)\n    {\n        float3 param = c;\n        float3 _8012 = fa_linear_to_srgb(param);\n        c = _8012;\n    }\n    float _8017 = exp2(_683_fa_retro.x) - 1.0f;\n    float _8022;\n    if (_683_fa_retro.y > 0.5f)\n    {\n        float _8032;\n        if (gl_FragCoord.x >= _683_fa_stereo_px.x)\n        {\n            _8032 = _683_fa_stereo_px.x;\n        }\n        else\n        {\n            _8032 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8032, 0.0f);\n        _8022 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8022 = 0.5f;\n    }\n    c = floor((c * _8017) + _8022.xxx) / _8017.xxx;\n    if (_8007)\n    {\n        float3 param_2 = c;\n        float3 _8062 = fa_srgb_to_linear(param_2);\n        c = _8062;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _10017 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10017 = -_10017;\n    }\n    float2 param = fa_uv;\n    float2 _9585 = fa_retro_uv(param);\n    bool _9592 = _683_fa_stereo_px.x > 0.0f;\n    bool _9600;\n    if (_9592)\n    {\n        _9600 = gl_FragCoord.x >= _683_fa_stereo_px.x;\n    }\n    else\n    {\n        _9600 = _9592;\n    }\n    float4 _9601;\n    if (_9600)\n    {\n        _9601 = _683_fa_camera_pos_r;\n    }\n    else\n    {\n        _9601 = _683_fa_camera_pos;\n    }\n    float3 _9613 = normalize(_9601.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _10030 = { fa_world_pos, _10017, fa_world_tangent, _9585, fa_vertex_color, _9613, gl_FrontFacing };\n    SurfaceInput param_2 = _10030;\n    Surface _9621 = fa_standard_surface(param_2);\n    float3 _10048 = _9621.albedo;\n    float _10049 = _9621.alpha;\n    float3 _10050 = _9621.normal;\n    float _10051 = _9621.metallic;\n    float _10052 = _9621.roughness;\n    float _10053 = _9621.occlusion;\n    float3 _10054 = _9621.emission;\n    float _10055 = _9621.clearcoat;\n    float _10056 = _9621.clearcoat_roughness;\n    float3 _10057 = _9621.sheen_color;\n    float _10058 = _9621.sheen_roughness;\n    float _10059 = _9621.anisotropy;\n    float _10060 = _9621.anisotropy_rotation;\n    float _10061 = _9621.specular;\n    float _10062 = _9621.ior;\n    float3 _10063 = _9621.specular_color;\n    float _10064 = _9621.transmission;\n    float _10065 = _9621.thickness;\n    float3 _10066 = _9621.attenuation_color;\n    float _10067 = _9621.attenuation_distance;\n    float _10068 = _9621.hair;\n    float _10069 = _9621.hair_shift;\n    float _10070 = _9621.hair_secondary_shift;\n    float3 _10071 = _9621.hair_secondary_color;\n    float _10072 = _9621.hair_wrap;\n    float2 _10073 = _9621.hair_flow;\n    SurfaceInput _10038 = { fa_world_pos, _10017, fa_world_tangent, _9585, fa_vertex_color, _9613, gl_FrontFacing };\n    SurfaceInput param_3 = _10038;\n    Surface param_4 = _9621;\n    surface(param_3, param_4);\n    _10048 = param_4.albedo;\n    _10049 = param_4.alpha;\n    _10050 = param_4.normal;\n    _10051 = param_4.metallic;\n    _10052 = param_4.roughness;\n    _10053 = param_4.occlusion;\n    _10054 = param_4.emission;\n    _10055 = param_4.clearcoat;\n    _10056 = param_4.clearcoat_roughness;\n    _10057 = param_4.sheen_color;\n    _10058 = param_4.sheen_roughness;\n    _10059 = param_4.anisotropy;\n    _10060 = param_4.anisotropy_rotation;\n    _10061 = param_4.specular;\n    _10062 = param_4.ior;\n    _10063 = param_4.specular_color;\n    _10064 = param_4.transmission;\n    _10065 = param_4.thickness;\n    _10066 = param_4.attenuation_color;\n    _10067 = param_4.attenuation_distance;\n    _10068 = param_4.hair;\n    _10069 = param_4.hair_shift;\n    _10070 = param_4.hair_secondary_shift;\n    _10071 = param_4.hair_secondary_color;\n    _10072 = param_4.hair_wrap;\n    _10073 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _10017;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10048 = param_7;\n    _10050 = param_8;\n    if (_683_fa_emissive.w < 0.5f)\n    {\n        Surface _10179 = { _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073 };\n        Surface param_9 = _10179;\n        float3 param_10 = _10017;\n        fa_apply_weather(param_9, param_10);\n        _10048 = param_9.albedo;\n        _10049 = param_9.alpha;\n        _10050 = param_9.normal;\n        _10051 = param_9.metallic;\n        _10052 = param_9.roughness;\n        _10053 = param_9.occlusion;\n        _10054 = param_9.emission;\n        _10055 = param_9.clearcoat;\n        _10056 = param_9.clearcoat_roughness;\n        _10057 = param_9.sheen_color;\n        _10058 = param_9.sheen_roughness;\n        _10059 = param_9.anisotropy;\n        _10060 = param_9.anisotropy_rotation;\n        _10061 = param_9.specular;\n        _10062 = param_9.ior;\n        _10063 = param_9.specular_color;\n        _10064 = param_9.transmission;\n        _10065 = param_9.thickness;\n        _10066 = param_9.attenuation_color;\n        _10067 = param_9.attenuation_distance;\n        _10068 = param_9.hair;\n        _10069 = param_9.hair_shift;\n        _10070 = param_9.hair_secondary_shift;\n        _10071 = param_9.hair_secondary_color;\n        _10072 = param_9.hair_wrap;\n        _10073 = param_9.hair_flow;\n    }\n    float3 result;\n    if (_683_fa_emissive.w > 0.5f)\n    {\n        result = _10048;\n    }\n    else\n    {\n        float3 _9672 = _10050;\n        float3 _9673 = normalize(_9672);\n        _10050 = _9673;\n        SurfaceInput _10046 = { fa_world_pos, _10017, fa_world_tangent, _9585, fa_vertex_color, _9613, gl_FrontFacing };\n        SurfaceInput param_11 = _10046;\n        Surface _10232 = { _10048, _10049, _9673, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070, _10071, _10072, _10073 };\n        Surface param_12 = _10232;\n        float3 _9684 = lighting(param_11, param_12);\n        result = _9684;\n    }\n    float3 _9688 = result;\n    float3 _9689 = _9688 + _10054;\n    result = _9689;\n    float3 param_13 = _9689;\n    float3 param_14 = fa_world_pos;\n    result = fa_shadow_debug(param_13, param_14);\n    bool _9698 = _683_fa_fog.w > 0.0f;\n    bool _9705;\n    if (!_9698)\n    {\n        _9705 = _683_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _9705 = _9698;\n    }\n    if (_9705)\n    {\n        bool _9721;\n        if (_9592)\n        {\n            _9721 = gl_FragCoord.x >= _683_fa_stereo_px.x;\n        }\n        else\n        {\n            _9721 = _9592;\n        }\n        float4 _9722;\n        if (_9721)\n        {\n            _9722 = _683_fa_camera_pos_r;\n        }\n        else\n        {\n            _9722 = _683_fa_camera_pos;\n        }\n        float3 _9732 = fa_world_pos - _9722.xyz;\n        float _9738 = dot(_9732, _683_fa_fog_c.xyz);\n        bool _9742 = _683_fa_fog_c.w > 0.5f;\n        float _9743;\n        if (_9742)\n        {\n            _9743 = _9738;\n        }\n        else\n        {\n            _9743 = length(_9732);\n        }\n        float _9755 = _9743 - _683_fa_fog_b.x;\n        if (_9755 > 0.0f)\n        {\n            float _9764 = _683_fa_fog.w * _9755;\n            float tau = _9764 * _9764;\n            if (_683_fa_fog_b.y > 0.0f)\n            {\n                float _9780;\n                if (_9742)\n                {\n                    _9780 = fa_world_pos.y - (_683_fa_fog_c.y * _9738);\n                }\n                else\n                {\n                    bool _9800;\n                    if (_9592)\n                    {\n                        _9800 = gl_FragCoord.x >= _683_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _9800 = _9592;\n                    }\n                    float4 _9801;\n                    if (_9800)\n                    {\n                        _9801 = _683_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _9801 = _683_fa_camera_pos;\n                    }\n                    _9780 = _9801.y;\n                }\n                float _9820 = lerp(_9780, fa_world_pos.y, clamp(_683_fa_fog_b.x / _9743, 0.0f, 1.0f));\n                float _9824 = fa_world_pos.y - _9820;\n                float _9829 = _9820 - _683_fa_fog_b.z;\n                float _9834 = fa_world_pos.y - _683_fa_fog_b.z;\n                bool _9837 = _9829 <= 0.0f;\n                bool _9838 = !_9837;\n                bool _9844;\n                if (_9838)\n                {\n                    _9844 = _683_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9844 = _9837;\n                }\n                float _9845;\n                if (_9844)\n                {\n                    _9845 = _683_fa_fog_b.y;\n                }\n                else\n                {\n                    _9845 = _683_fa_fog_b.y * exp(-min(_683_fa_fog_b.w * _9829, 80.0f));\n                }\n                bool _9872;\n                if (_9838)\n                {\n                    _9872 = _683_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9872 = _9837;\n                }\n                float _9873;\n                if (_9872)\n                {\n                    _9873 = _683_fa_fog_b.y * _9829;\n                }\n                else\n                {\n                    _9873 = (_683_fa_fog_b.y * (1.0f - exp(-min(_683_fa_fog_b.w * _9829, 80.0f)))) / _683_fa_fog_b.w;\n                }\n                bool _9898 = _9834 <= 0.0f;\n                bool _9905;\n                if (!_9898)\n                {\n                    _9905 = _683_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _9905 = _9898;\n                }\n                float _9906;\n                if (_9905)\n                {\n                    _9906 = _683_fa_fog_b.y * _9834;\n                }\n                else\n                {\n                    _9906 = (_683_fa_fog_b.y * (1.0f - exp(-min(_683_fa_fog_b.w * _9834, 80.0f)))) / _683_fa_fog_b.w;\n                }\n                float _9933;\n                if (abs(_9824) < 0.001000000047497451305389404296875f)\n                {\n                    _9933 = _9845;\n                }\n                else\n                {\n                    _9933 = (_9906 - _9873) / _9824;\n                }\n                tau += (_9755 * max(_9933, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_683_fa_retro.w > 0.5f)\n            {\n                f = clamp((_9743 - _683_fa_retro_b.x) / max(_683_fa_retro_b.y - _683_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _683_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (_683_fa_retro.x > 0.0f)\n    {\n        float3 param_15 = result;\n        float3 _10003 = fa_retro_depth(param_15);\n        result = _10003;\n    }\n    fa_frag_color = float4(result, _10049);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_shadow_tex_fa_shadow_smp",
            "view_name": "fa_shadow_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 1,
            "sampler_slot": 1
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
            "inst_name": "_683",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2363",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7485",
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
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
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
