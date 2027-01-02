{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "hlsl5",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _62_fa_view_proj : packoffset(c0);\n    row_major float4x4 _62_fa_light_vp : packoffset(c4);\n    float4 _62_fa_uv_scale : packoffset(c8);\n    float4 _62_fa_time : packoffset(c9);\n    float4 _62_fa_lm_so : packoffset(c10);\n    float4 _62_fa_retro : packoffset(c11);\n    float4 _62_fa_weather : packoffset(c12);\n    float4 _62_fa_weather2 : packoffset(c13);\n    float4 _62_fa_wind_a : packoffset(c14);\n    float4 _62_fa_wind_b : packoffset(c15);\n    row_major float4x4 _62_fa_view_proj_r : packoffset(c16);\n    float4 _62_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _171 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_171 >> 16) & 255), float((_171 >> 8) & 255), float(_171 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _220 = cross(model[1].xyz, model[2].xyz);\n    float _224 = (dot(model[0].xyz, _220) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _475 = { mul(float4(position, 1.0f), model).xyz, (((_220 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _224, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _224), texcoord0 * _62_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _475;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _71 = _62_fa_stereo.x > 0.5f;\n    bool _81;\n    if (_71)\n    {\n        _81 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _81 = _71;\n    }\n    float4x4 _83;\n    if (_81)\n    {\n        _83 = _62_fa_view_proj_r;\n    }\n    else\n    {\n        _83 = _62_fa_view_proj;\n    }\n    return _83;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _100 = _62_fa_retro.x > 0.0f;\n    bool _107;\n    if (_100)\n    {\n        _107 = p.w > 0.0f;\n    }\n    else\n    {\n        _107 = _100;\n    }\n    if (_107)\n    {\n        float2 _120 = float2(_62_fa_retro.x * _62_fa_retro.y, _62_fa_retro.x) * 0.5f;\n        float4 _121 = p;\n        float _124 = p.w;\n        float _135 = p.w;\n        float2 _136 = (floor(((_121.xy / _124.xx) * _120) + 0.5f.xx) / _120) * _135;\n        p.x = _136.x;\n        p.y = _136.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _148;\n    if (_62_fa_retro.z > 0.5f)\n    {\n        _148 = uv * p.w;\n    }\n    else\n    {\n        _148 = uv;\n    }\n    return _148;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _309 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _482 = _309.world_pos;\n    fa_world_pos = _482;\n    fa_world_normal = _309.world_normal;\n    fa_world_tangent = _309.world_tangent;\n    fa_vertex_color = _309.color;\n    float4 _334 = mul(float4(_482, 1.0f), fa_view_proj_eye());\n    float4 clip = _334;\n    float4 param_6 = _334;\n    float4 _337 = fa_retro_snap(param_6);\n    clip = _337;\n    float2 param_7 = _309.uv;\n    float4 param_8 = _337;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    float inside = 1.0f;\n    if (_62_fa_stereo.x > 0.5f)\n    {\n        float _356 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _487 = clip;\n        inside = _487.w + (_356 * _487.x);\n        _487.x = (0.5f * _487.x) + ((0.5f * _356) * _487.w);\n        clip = _487;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6222[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\nstatic const LightSample _13143 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, 0 };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _756_fa_camera_pos : packoffset(c0);\n    float4 _756_fa_ambient : packoffset(c1);\n    float4 _756_fa_base_color : packoffset(c2);\n    float4 _756_fa_emissive : packoffset(c3);\n    float4 _756_fa_model_emissive : packoffset(c4);\n    float4 _756_fa_pbr : packoffset(c5);\n    float4 _756_fa_maps : packoffset(c6);\n    float4 _756_fa_fog : packoffset(c7);\n    float4 _756_fa_fog_b : packoffset(c8);\n    float4 _756_fa_fog_c : packoffset(c9);\n    float4 _756_fa_counts : packoffset(c10);\n    float4 _756_fa_env_sky : packoffset(c11);\n    float4 _756_fa_env_horizon : packoffset(c12);\n    float4 _756_fa_time : packoffset(c13);\n    float4 _756_fa_cl_vpx : packoffset(c14);\n    float4 _756_fa_cl_vpy : packoffset(c15);\n    float4 _756_fa_cl_vpw : packoffset(c16);\n    float4 _756_fa_cl_fwd : packoffset(c17);\n    float4 _756_fa_cl_grid : packoffset(c18);\n    float4 _756_fa_cl_info : packoffset(c19);\n    float4 _756_fa_layers_a : packoffset(c20);\n    float4 _756_fa_layers_b : packoffset(c21);\n    float4 _756_fa_layers_c : packoffset(c22);\n    float4 _756_fa_layers_d : packoffset(c23);\n    float4 _756_fa_ct_a : packoffset(c24);\n    float4 _756_fa_ct_b : packoffset(c25);\n    float4 _756_fa_ct_vpx : packoffset(c26);\n    float4 _756_fa_ct_vpy : packoffset(c27);\n    float4 _756_fa_ct_vpw : packoffset(c28);\n    float4 _756_fa_ct_fwd : packoffset(c29);\n    float4 _756_fa_tr_a : packoffset(c30);\n    float4 _756_fa_tr_b : packoffset(c31);\n    float4 _756_fa_probe_sh[9] : packoffset(c32);\n    float4 _756_fa_atlas : packoffset(c41);\n    float4 _756_fa_rpa_tile : packoffset(c42);\n    float4 _756_fa_rpa_pos : packoffset(c43);\n    float4 _756_fa_rpa_bx : packoffset(c44);\n    float4 _756_fa_rpa_by : packoffset(c45);\n    float4 _756_fa_rpa_bz : packoffset(c46);\n    float4 _756_fa_rpb_tile : packoffset(c47);\n    float4 _756_fa_rpb_pos : packoffset(c48);\n    float4 _756_fa_rpb_bx : packoffset(c49);\n    float4 _756_fa_rpb_by : packoffset(c50);\n    float4 _756_fa_rpb_bz : packoffset(c51);\n    float4 _756_fa_gi : packoffset(c52);\n    float4 _756_fa_gi_px : packoffset(c53);\n    float4 _756_fa_pv : packoffset(c54);\n    float4 _756_fa_retro : packoffset(c55);\n    float4 _756_fa_retro_b : packoffset(c56);\n    float4 _756_fa_layers_e : packoffset(c57);\n    float4 _756_fa_layers_f : packoffset(c58);\n    float4 _756_fa_leaf_a : packoffset(c59);\n    float4 _756_fa_leaf_b : packoffset(c60);\n    float4 _756_fa_weather : packoffset(c61);\n    float4 _756_fa_weather2 : packoffset(c62);\n    float4 _756_fa_vt[5] : packoffset(c63);\n    float4 _756_fa_weather3 : packoffset(c68);\n    float4 _756_fa_weather4 : packoffset(c69);\n    float4 _756_fa_camera_pos_r : packoffset(c70);\n    float4 _756_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2432_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2432_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2432_fa_shadow_info[4] : packoffset(c20);\n    float4 _2432_fa_shadow_split : packoffset(c24);\n    float4 _2432_fa_shadow_cfg : packoffset(c25);\n    float4 _2432_fa_shadow_bias : packoffset(c26);\n    float4 _2432_fa_shadow_eye : packoffset(c27);\n    float4 _2432_fa_shadow_fwd : packoffset(c28);\n    float4 _2432_fa_shadow_lcfg : packoffset(c29);\n    float4 _2432_fa_vsm_win[12] : packoffset(c30);\n    float4 _2432_fa_vsm_ax : packoffset(c42);\n    float4 _2432_fa_vsm_ay : packoffset(c43);\n    float4 _2432_fa_vsm_az : packoffset(c44);\n    float4 _2432_fa_vsm_sel : packoffset(c45);\n    float4 _2432_fa_vsm_atlas : packoffset(c46);\n};\n\ncbuffer fa_material : register(b5)\n{\n    float _7651_dark : packoffset(c0);\n    float _7651_fa_pad0 : packoffset(c0.y);\n    float _7651_fa_pad1 : packoffset(c0.z);\n    float _7651_fa_pad2 : packoffset(c0.w);\n    float _7651_skyAmount : packoffset(c1);\n    float _7651_fa_pad3 : packoffset(c1.y);\n    float _7651_fa_pad4 : packoffset(c1.z);\n    float _7651_fa_pad5 : packoffset(c1.w);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t9);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t10);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8123;\n    if (_756_fa_retro_b.z > 0.5f)\n    {\n        _8123 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8123 = uv;\n    }\n    return _8123;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1694 = _756_fa_cl_info.x < 0.0f;\n    bool _1701;\n    if (!_1694)\n    {\n        _1701 = _756_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1701 = _1694;\n    }\n    bool _1709;\n    if (!_1701)\n    {\n        _1709 = _756_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1709 = _1701;\n    }\n    bool _1716;\n    if (!_1709)\n    {\n        _1716 = _756_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1716 = _1709;\n    }\n    bool _1723;\n    if (!_1716)\n    {\n        _1723 = _756_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1723 = _1716;\n    }\n    if (_1723)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1733 = float4(world_pos, 1.0f);\n    float _1739 = dot(_756_fa_cl_vpw, _1733);\n    if (!(_1739 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1761 = float2(dot(_756_fa_cl_vpx, _1733), dot(_756_fa_cl_vpy, _1733)) / _1739.xx;\n    int _1765 = int(_756_fa_cl_grid.x);\n    int _1769 = int(_756_fa_cl_grid.y);\n    int param = (int(_756_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_756_fa_cl_fwd.xyz, world_pos) + _756_fa_cl_fwd.w, _756_fa_cl_grid.w) / _756_fa_cl_grid.w) * _756_fa_cl_grid.z)), 0, int(_756_fa_cl_info.y) - 1) * _1769) + clamp(int(floor(((_1761.y * 0.5f) + 0.5f) * _756_fa_cl_grid.y)), 0, _1769 - 1)) * _1765)) + clamp(int(floor(((_1761.x * 0.5f) + 0.5f) * _756_fa_cl_grid.x)), 0, _1765 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1845 = fa_cluster_texel(param);\n    return int2(int(_1845.x), int(_1845.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7253 = dot(_756_fa_ct_fwd.xyz, world_pos) + _756_fa_ct_fwd.w;\n    float _7256 = fwidth(_7253);\n    bool _7259 = _756_fa_ct_b.y > 0.5f;\n    bool _7266;\n    if (!_7259)\n    {\n        _7266 = _756_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7266 = _7259;\n    }\n    if (_7266)\n    {\n        fa_rt_slope = min(1.5f * _7256, 0.100000001490116119384765625f * _7253);\n    }\n    fa_cl_ndir = int(_756_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7281 = fa_cluster_lookup(param);\n    fa_cl_slot = _7281.x;\n    fa_cl_local = _7281.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _7692;\n    if (info.x < 0.0f)\n    {\n        _7692 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _7692 = info.x;\n    }\n    int _7703 = int(_7692);\n    int param = _7703 + (level >> 1);\n    float4 _7710 = fa_vt_texel(param);\n    float2 _7715;\n    if ((level & 1) == 0)\n    {\n        _7715 = _7710.xy;\n    }\n    else\n    {\n        _7715 = _7710.zw;\n    }\n    float2 _7734 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _7737 = frac(uv);\n    float2 _7751 = min(floor((_7737 * _7734) * 0.0078125f.xx), ceil(_7734 * 0.0078125f.xx) - 1.0f.xx);\n    int _7767 = (int(_7715.x) + (int(_7751.y) * int(_7715.y))) + int(_7751.x);\n    int param_1 = (_7703 + 8) + (_7767 >> 2);\n    float4 _7775 = fa_vt_texel(param_1);\n    int _7778 = _7767 & 3;\n    float _7782;\n    if (_7778 == 0)\n    {\n        _7782 = _7775.x;\n    }\n    else\n    {\n        float _7790;\n        if (_7778 == 1)\n        {\n            _7790 = _7775.y;\n        }\n        else\n        {\n            float _7798;\n            if (_7778 == 2)\n            {\n                _7798 = _7775.z;\n            }\n            else\n            {\n                _7798 = _7775.w;\n            }\n            _7790 = _7798;\n        }\n        _7782 = _7790;\n    }\n    float _7812 = max(_7782 - 1.0f, 0.0f);\n    float _7817 = floor(_7812 * 0.000244140625f);\n    float _7822 = _7812 - (_7817 * 4096.0f);\n    float _7826 = floor(_7822 * 0.015625f);\n    int _7836 = int(_7817);\n    float2 _7847 = float2(max((int2(info.yz + 0.5f.xx) >> _7836.xx), int2(1, 1)));\n    return float4((((float2(_7822 - (_7826 * 64.0f), _7826) * 136.0f) + 4.0f.xx) + clamp((_7737 * _7847) - (min(float2(int2(_7751 + 0.5f.xx) >> max((_7836 - level), 0).xx), ceil(_7847 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _7847 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _7903 = dx * info.yz;\n    float2 _7908 = dy * info.yz;\n    float _7912 = dot(_7903, _7903);\n    float _7916 = dot(_7908, _7908);\n    float _7937 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _7946 = clamp((0.5f * log2(max(max(min(_7912, _7916), max(_7912, _7916) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _7937);\n    float _7949 = floor(_7946);\n    weight = _7946 - _7949;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_7949);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_7949 + 1.0f, _7937));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _7976 = dx * tap.zw;\n    float2 _7981 = dy * tap.zw;\n    float _7989 = max(length(_7976), length(_7981)) * side;\n    float _7993;\n    if (_7989 > 4.0f)\n    {\n        _7993 = 4.0f / _7989;\n    }\n    else\n    {\n        _7993 = 1.0f;\n    }\n    return float4(_7976 * _7993, _7981 * _7993);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _8035 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _8041 = min(_8035, 128.0f.xx - _8035);\n    float3 _8054 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _8062 = (min(_8041.x, _8041.y) < 2.0f).xxx;\n    return float4(float3(_8062.x ? 0.0f.xxx.x : _8054.x, _8062.y ? 0.0f.xxx.y : _8054.y, _8062.z ? 0.0f.xxx.z : _8054.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8107 = fa_linear_to_srgb(param);\n        c = _8107;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8115 = fa_srgb_to_linear(param_1);\n            c = _8115;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _561;\n    if (i.front_facing)\n    {\n        _561 = i.world_normal;\n    }\n    else\n    {\n        _561 = -i.world_normal;\n    }\n    float3 _585 = normalize(i.world_tangent.xyz - (_561 * dot(_561, i.world_tangent.xyz)));\n    float3 _613 = normalize(((_585 * m.x) + ((cross(_561, _585) * i.world_tangent.w) * m.y)) + (_561 * m.z));\n    float3 _616;\n    if (i.front_facing)\n    {\n        _616 = _613;\n    }\n    else\n    {\n        _616 = -_613;\n    }\n    return _616;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _8252 = ddx(i.uv);\n    float2 _8256 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_756_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _756_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _8252;\n        float2 param_3 = _8256;\n        float param_4 = _756_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _8252;\n        float2 param_9 = _8256;\n        float4 param_10 = param_5;\n        float param_11 = _756_fa_vt[0].w;\n        float4 _8296 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _8252;\n        float2 param_13 = _8256;\n        float4 param_14 = param_6;\n        float param_15 = _756_fa_vt[0].w;\n        float4 _8307 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _8296.xy, _8296.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _8307.xy, _8307.zw), param_7.xxxx);\n        if (_756_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _756_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _756_fa_env_horizon.w);\n    }\n    float param_19 = _756_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _8366 = fa_tex_fix(param_21, param_22);\n    float4 _12984 = base_t;\n    _12984.x = _8366.x;\n    _12984.y = _8366.y;\n    _12984.z = _8366.z;\n    base_t = _12984;\n    float4 _8380 = (_12984 * _756_fa_base_color) * i.vertex_color;\n    float3 _12675 = i.world_normal;\n    float2 _12698 = 0.0f.xx;\n    if (_756_fa_maps.z > 0.5f)\n    {\n        float2 _8400 = ddx(i.uv);\n        float2 _8404 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_756_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _756_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _8400;\n            float2 param_26 = _8404;\n            float param_27 = _756_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _8400;\n            float2 param_32 = _8404;\n            float4 param_33 = param_28;\n            float param_34 = _756_fa_vt[1].w;\n            float4 _8443 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _8400;\n            float2 param_36 = _8404;\n            float4 param_37 = param_29;\n            float param_38 = _756_fa_vt[1].w;\n            float4 _8454 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _8443.xy, _8443.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _8454.xy, _8454.zw), param_30.xxxx);\n            if (_756_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _756_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _756_fa_env_horizon.w);\n        }\n        float param_42 = _756_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _8513 = fa_tex_fix(param_44, param_45);\n        float3 m = (_8513 * 2.0f) - 1.0f.xxx;\n        bool _8520 = _756_fa_layers_f.w > 0.5f;\n        bool _8527;\n        if (_8520)\n        {\n            _8527 = _756_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8527 = _8520;\n        }\n        if (_8527)\n        {\n            _12698 = m.xy;\n        }\n        else\n        {\n            float3 _8536 = m;\n            float2 _8538 = _8536.xy * _756_fa_maps.x;\n            float3 _12993 = _8536;\n            _12993.x = _8538.x;\n            _12993.y = _8538.y;\n            m = _12993;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _12993;\n            _12675 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _8552 = ddx(i.uv);\n    float2 _8556 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_756_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _756_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _8552;\n        float2 param_51 = _8556;\n        float param_52 = _756_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _8552;\n        float2 param_57 = _8556;\n        float4 param_58 = param_53;\n        float param_59 = _756_fa_vt[2].w;\n        float4 _8595 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _8552;\n        float2 param_61 = _8556;\n        float4 param_62 = param_54;\n        float param_63 = _756_fa_vt[2].w;\n        float4 _8606 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _8595.xy, _8595.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _8606.xy, _8606.zw), param_55.xxxx);\n        if (_756_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _756_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _756_fa_env_horizon.w);\n    }\n    float param_67 = _756_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _8664 = fa_tex_fix(param_69, param_70);\n    float4 _12997 = mrt;\n    _12997.x = _8664.x;\n    _12997.y = _8664.y;\n    _12997.z = _8664.z;\n    mrt = _12997;\n    float2 _8688 = ddx(i.uv);\n    float2 _8692 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_756_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _756_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _8688;\n        float2 param_74 = _8692;\n        float param_75 = _756_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _8688;\n        float2 param_80 = _8692;\n        float4 param_81 = param_76;\n        float param_82 = _756_fa_vt[3].w;\n        float4 _8731 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _8688;\n        float2 param_84 = _8692;\n        float4 param_85 = param_77;\n        float param_86 = _756_fa_vt[3].w;\n        float4 _8742 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _8731.xy, _8731.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _8742.xy, _8742.zw), param_78.xxxx);\n        if (_756_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _756_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _756_fa_env_horizon.w);\n    }\n    float param_90 = _756_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _8801 = fa_tex_fix(param_92, param_93);\n    float2 _8813 = ddx(i.uv);\n    float2 _8817 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_756_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _756_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _8813;\n        float2 param_97 = _8817;\n        float param_98 = _756_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _8813;\n        float2 param_103 = _8817;\n        float4 param_104 = param_99;\n        float param_105 = _756_fa_vt[4].w;\n        float4 _8856 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _8813;\n        float2 param_107 = _8817;\n        float4 param_108 = param_100;\n        float param_109 = _756_fa_vt[4].w;\n        float4 _8867 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _8856.xy, _8856.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _8867.xy, _8867.zw), param_101.xxxx);\n        if (_756_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _756_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _756_fa_env_horizon.w);\n    }\n    if (_756_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _756_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _8937 = fa_tex_fix(param_115, param_116);\n    float _12680 = _756_fa_layers_a.x;\n    float _12681 = _756_fa_layers_a.y;\n    float _12684 = _756_fa_layers_a.z;\n    float _12683 = _756_fa_layers_b.w;\n    float _12686 = _756_fa_layers_c.x;\n    if (_756_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_756_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _12680 *= _8801.y;\n            _12681 *= _8801.z;\n            _12683 *= occ_t.w;\n        }\n        if (_756_fa_layers_c.z > 1.5f)\n        {\n            _12684 *= mrt.x;\n            _12686 *= mrt.w;\n        }\n    }\n    Surface _12725 = { _8380.xyz, _8380.w, _12675, clamp(_756_fa_pbr.x * _8664.z, 0.0f, 1.0f), clamp(_756_fa_pbr.y * _8664.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_756_fa_maps.y * (_8801.x - 1.0f)), _756_fa_emissive.xyz + (_756_fa_model_emissive.xyz * _8937), _12680, _12681, _756_fa_layers_b.xyz, _12683, _12684, _756_fa_layers_a.w, _12686, _756_fa_layers_c.y, _756_fa_layers_d.xyz, _756_fa_tr_a.x, _756_fa_tr_a.y, _756_fa_tr_b.xyz, _756_fa_tr_a.z, _756_fa_layers_e.x, _756_fa_layers_e.y, _756_fa_layers_e.z, _756_fa_layers_f.xyz, _756_fa_layers_e.w, _12698 };\n    return _12725;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _11024 = fa_light_texel(param);\n    float2 _11029;\n    if ((level & 1) == 0)\n    {\n        _11029 = _11024.xy;\n    }\n    else\n    {\n        _11029 = _11024.zw;\n    }\n    float2 _11048 = float2(max((int2(g0.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _11062 = min(floor((uv * _11048) * 0.0078125f.xx), ceil(_11048 * 0.0078125f.xx) - 1.0f.xx);\n    int _11078 = (int(_11029.x) + (int(_11062.y) * int(_11029.y))) + int(_11062.x);\n    int param_1 = (base_levels + 8) + (_11078 >> 2);\n    float4 _11086 = fa_light_texel(param_1);\n    int _11089 = _11078 & 3;\n    float _11093;\n    if (_11089 == 0)\n    {\n        _11093 = _11086.x;\n    }\n    else\n    {\n        float _11101;\n        if (_11089 == 1)\n        {\n            _11101 = _11086.y;\n        }\n        else\n        {\n            float _11109;\n            if (_11089 == 2)\n            {\n                _11109 = _11086.z;\n            }\n            else\n            {\n                _11109 = _11086.w;\n            }\n            _11101 = _11109;\n        }\n        _11093 = _11101;\n    }\n    float _11123 = max(_11093 - 1.0f, 0.0f);\n    float _11127 = floor(_11123 * 0.000244140625f);\n    float _11132 = _11123 - (_11127 * 4096.0f);\n    float _11136 = floor(_11132 * 0.015625f);\n    int _11146 = int(_11127);\n    float2 _11157 = float2(max((int2(g0.yz + 0.5f.xx) >> _11146.xx), int2(1, 1)));\n    return float4(((float2(_11132 - (_11136 * 64.0f), _11136) * 136.0f) + 4.0f.xx) + clamp((uv * _11157) - (min(float2(int2(_11062 + 0.5f.xx) >> max((_11146 - level), 0).xx), ceil(_11157 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _11157);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _11207 = int(_756_fa_retro_b.w + 0.5f);\n    int param = _11207 - 1;\n    float4 _11212 = fa_light_texel(param);\n    int param_1 = _11207;\n    float4 _11217 = fa_light_texel(param_1);\n    int param_2 = _11207 + 1;\n    float4 _11222 = fa_light_texel(param_2);\n    int param_3 = _11207 + 2;\n    float4 _11227 = fa_light_texel(param_3);\n    int param_4 = _11207 + 3;\n    float4 _11232 = fa_light_texel(param_4);\n    int param_5 = _11207 + 4;\n    float4 _11237 = fa_light_texel(param_5);\n    float4 _11243 = float4(world, 1.0f);\n    float _11250 = dot(_11217, _11243);\n    float3 _11257 = ddx(world);\n    float3 _11260 = ddy(world);\n    float2 _11265 = _11232.xy;\n    float2 _11268 = (float3(dot(_11212, _11243), _11250, dot(_11222, _11243)).xz * _11265) + 0.5f.xx;\n    bool _11272 = any(bool2(_11268.x < 0.0f.xx.x, _11268.y < 0.0f.xx.y));\n    bool _11279;\n    if (!_11272)\n    {\n        _11279 = any(bool2(_11268.x > 1.0f.xx.x, _11268.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _11279 = _11272;\n    }\n    if (_11279)\n    {\n        return;\n    }\n    float3 _11285 = _11212.xyz;\n    float3 _11289 = _11222.xyz;\n    float2 _11297 = _11227.yz;\n    float2 _11298 = (float2(dot(_11285, _11257), dot(_11289, _11257)) * _11265) * _11297;\n    float2 _11314 = (float2(dot(_11285, _11260), dot(_11289, _11260)) * _11265) * _11297;\n    float _11318 = dot(_11298, _11298);\n    float _11322 = dot(_11314, _11314);\n    float4 param_6 = _11227;\n    int param_7 = int(_11227.x + 0.5f);\n    float2 param_8 = _11268;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_11318, _11322), max(_11318, _11322) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _11232.z - 1.0f));\n    float4 _11355 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _11360 = _11355.xy - 0.5f.xx;\n    float2 _11363 = floor(_11360);\n    int2 _11364 = int2(_11363);\n    float2 _11375 = _11360 - _11363;\n    float4 _11382 = fa_emissive_tex.Load(int3(_11364, 0));\n    float4 _11390 = fa_emissive_tex.Load(int3(_11364 + int2(1, 0), 0));\n    float4 _11398 = fa_emissive_tex.Load(int3(_11364 + int2(0, 1), 0));\n    float4 _11406 = fa_emissive_tex.Load(int3(_11364 + int2(1, 1), 0));\n    int2 _11413 = _11364 + int2(int(_11227.w + 0.5f), 0);\n    float4 _11415 = fa_emissive_tex.Load(int3(_11413, 0));\n    float4 _11425 = fa_emissive_tex.Load(int3(_11413 + int2(1, 0), 0));\n    float4 _11435 = fa_emissive_tex.Load(int3(_11413 + int2(0, 1), 0));\n    float4 _11445 = fa_emissive_tex.Load(int3(_11413 + int2(1, 1), 0));\n    float _11456 = ((_11382.w * 65280.0f) + (_11415.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11465 = ((_11390.w * 65280.0f) + (_11425.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11474 = ((_11398.w * 65280.0f) + (_11435.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11483 = ((_11406.w * 65280.0f) + (_11445.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _11490 = _11375.x;\n    float _11498 = _11375.y;\n    float _11501 = _11237.y;\n    float _11516 = 1.0f - smoothstep(0.0f, _756_fa_leaf_b.w, (_11250 - (_11237.x + (lerp(lerp(_11456, _11465, _11490), lerp(_11474, _11483, _11490), _11498) * _11501))) * _11237.z);\n    if (_11516 <= 0.0f)\n    {\n        return;\n    }\n    float4 _11527 = _11490.xxxx;\n    float4 _11537 = _11498.xxxx;\n    float4 _11538 = lerp(lerp(_11382, _11390, _11527), lerp(_11398, _11406, _11527), _11537);\n    float4 _11555 = lerp(lerp(_11415, _11425, _11527), lerp(_11435, _11445, _11527), _11537);\n    float2 _11565 = 1.0f.xx / max(_11265 * _11355.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _11603 = (_11555.xy * 2.0f) - 1.0f.xx;\n    float3 _11623 = (normalize(float3(-((lerp(_11465 - _11456, _11483 - _11474, _11498) * _11501) / _11565.x), 1.0f, -((lerp(_11474 - _11456, _11483 - _11465, _11490) * _11501) / _11565.y))) * sqrt(max(1.0f - dot(_11603, _11603), 0.0f))) + float3(_11603.x, 0.0f, _11603.y);\n    float3 _11648;\n    if (_11232.w > 0.5f)\n    {\n        float3 param_10 = _11538.xyz;\n        float param_11 = 1.0f;\n        float3 _11655 = fa_tex_fix(param_10, param_11);\n        _11648 = _11655;\n    }\n    else\n    {\n        _11648 = _11538.xyz;\n    }\n    float3 _11661 = _11516.xxx;\n    s.albedo = lerp(s.albedo, _11648, _11661);\n    s.normal = normalize(lerp(s.normal, normalize(((_11285 * _11623.x) + (_11217.xyz * _11623.y)) + (_11289 * _11623.z)), _11661));\n    s.roughness = lerp(s.roughness, _11555.z, _11516);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1925 = rect.zw - rect.xy;\n    float2 _1929 = _1925 * atlas;\n    float2 _1933 = ddx * _1929;\n    float2 _1937 = ddy * _1929;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1925), clamp(0.5f * log2(max(max(dot(_1933, _1933), dot(_1937, _1937)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1970 = _756_fa_counts.y < 0.5f;\n    bool _1977;\n    if (!_1970)\n    {\n        _1977 = _756_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1977 = _1970;\n    }\n    if (_1977)\n    {\n        return;\n    }\n    float3 _1983 = ddx(world_pos);\n    float3 _1986 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1990 = fa_cluster_texel(param);\n    int _1994 = int(_1990.w);\n    if (_1994 < 1)\n    {\n        return;\n    }\n    int _2004 = int(_756_fa_counts.y + 0.5f);\n    int param_1 = _2004;\n    float4 _2008 = fa_light_texel(param_1);\n    float2 _2011 = _2008.yz;\n    int _2015 = int(_2008.w);\n    int param_2 = _2004 + 1;\n    float4 _2020 = fa_light_texel(param_2);\n    float _2021 = _2020.x;\n    int _2027 = int(_756_fa_counts.w + 0.5f) - 1;\n    int _2031 = int(_1990.z);\n    float3 _2296;\n    for (int k = 0; k < _1994; k++)\n    {\n        int _2044 = _2031 + k;\n        int param_3 = _2015 + (_2044 >> 2);\n        int _2061 = (_2004 + 2) + (int(fa_light_texel(param_3)[_2044 & 3]) * 7);\n        int param_4 = _2061 + 6;\n        float4 _2066 = fa_light_texel(param_4);\n        if (((int(_2066.w + 0.5f) >> _2027) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2061;\n        float4 _2081 = fa_light_texel(param_5);\n        int param_6 = _2061 + 1;\n        float4 _2086 = fa_light_texel(param_6);\n        int param_7 = _2061 + 2;\n        float4 _2091 = fa_light_texel(param_7);\n        float3 _2094 = _2081.xyz;\n        float _2099 = dot(_2094, world_pos) + _2081.w;\n        float3 _2101 = _2086.xyz;\n        float _2106 = dot(_2101, world_pos) + _2086.w;\n        float3 _2108 = _2091.xyz;\n        float _2113 = dot(_2108, world_pos) + _2091.w;\n        bool _2118 = abs(_2099) > 0.5f;\n        bool _2126;\n        if (!_2118)\n        {\n            _2126 = abs(_2106) > 0.5f;\n        }\n        else\n        {\n            _2126 = _2118;\n        }\n        bool _2134;\n        if (!_2126)\n        {\n            _2134 = abs(_2113) > 0.5f;\n        }\n        else\n        {\n            _2134 = _2126;\n        }\n        if (_2134)\n        {\n            continue;\n        }\n        float _2149 = clamp(dot(geo_normal, normalize(_2108)) * _2066.z, 0.0f, 1.0f);\n        if (_2149 <= 0.0f)\n        {\n            continue;\n        }\n        float _2169 = (clamp((0.5f - abs(_2113)) * 10.0f, 0.0f, 1.0f) * _2149) * _2066.x;\n        float2 _2177 = float2(_2099 + 0.5f, 0.5f - _2106);\n        float2 _2187 = float2(dot(_2094, _1983), dot(_2101, _1983));\n        float2 _2197 = float2(dot(_2094, _1986), dot(_2101, _1986));\n        int param_8 = _2061 + 5;\n        float4 _2202 = fa_light_texel(param_8);\n        int param_9 = _2061 + 3;\n        float4 _2207 = fa_light_texel(param_9);\n        int param_10 = _2061 + 4;\n        float4 _2212 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2202.xyz;\n        bool _2222 = _2207.z > _2207.x;\n        if (_2222)\n        {\n            float4 param_11 = _2207;\n            float2 param_12 = _2177;\n            float2 param_13 = _2011;\n            float2 param_14 = _2187;\n            float2 param_15 = _2197;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2021 > 0.5f) && (_2021 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2248 = fa_dc_to_linear(param_16);\n                float4 _12776 = tx;\n                _12776.x = _2248.x;\n                _12776.y = _2248.y;\n                _12776.z = _2248.z;\n                tx = _12776;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2169 * tex_a) * _2202.w, 0.0f, 1.0f).xxx);\n        if (_2212.z > _2212.x)\n        {\n            float4 param_17 = _2212;\n            float2 param_18 = _2177;\n            float2 param_19 = _2011;\n            float2 param_20 = _2187;\n            float2 param_21 = _2197;\n            float4 _2292 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2021 > 1.5f)\n            {\n                float3 param_22 = _2292.xyz;\n                float3 _2302 = fa_dc_to_srgb(param_22);\n                _2296 = _2302;\n            }\n            else\n            {\n                _2296 = _2292.xyz;\n            }\n            float3 _2311 = (_2296 * 2.0f) - 1.0f.xxx;\n            float2 _2316 = _2311.xy * _2066.y;\n            float3 _2338 = (normalize(_2094) * _2316.x) + (normalize(_2101) * _2316.y);\n            float3 _2341 = normalize(normal);\n            normal = normalize(lerp(_2341, normalize((_2341 * max(_2311.z, 0.0500000007450580596923828125f)) + (_2338 - (_2341 * dot(_2341, _2338)))), clamp(_2169 * (_2222 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9268 = ix < org.x;\n    bool _9277;\n    if (!_9268)\n    {\n        _9277 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9277 = _9268;\n    }\n    bool _9285;\n    if (!_9277)\n    {\n        _9285 = iz < org.y;\n    }\n    else\n    {\n        _9285 = _9277;\n    }\n    bool _9294;\n    if (!_9285)\n    {\n        _9294 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9294 = _9285;\n    }\n    if (_9294)\n    {\n        return 0.0f;\n    }\n    int _9304 = ((ix & 31) * 32) + (iz & 31);\n    int _9309 = base + (_9304 >> 2);\n    float4 _9320 = fa_light_tex.Load(int3(int2(_9309 & 1023, _9309 >> 10), 0));\n    int _9323 = _9304 & 3;\n    float _9327;\n    if (_9323 == 0)\n    {\n        _9327 = _9320.x;\n    }\n    else\n    {\n        float _9335;\n        if (_9323 == 1)\n        {\n            _9335 = _9320.y;\n        }\n        else\n        {\n            float _9343;\n            if (_9323 == 2)\n            {\n                _9343 = _9320.z;\n            }\n            else\n            {\n                _9343 = _9320.w;\n            }\n            _9335 = _9343;\n        }\n        _9327 = _9335;\n    }\n    return float(y < (_9327 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_756_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9373 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9378 = _9373.xz - 0.5f.xx;\n    float2 _9381 = floor(_9378);\n    float2 _9385 = _9378 - _9381;\n    int _9389 = int(_9381.x);\n    int _9393 = int(_9381.y);\n    int _9397 = int(_756_fa_weather3.x);\n    int2 _9405 = int2(int(_756_fa_weather3.y), int(_756_fa_weather3.z));\n    int param = _9389;\n    int param_1 = _9393;\n    float _9413 = _9373.y;\n    float param_2 = _9413;\n    int param_3 = _9397;\n    int2 param_4 = _9405;\n    int _9421 = _9389 + 1;\n    int param_5 = _9421;\n    int param_6 = _9393;\n    float param_7 = _9413;\n    int param_8 = _9397;\n    int2 param_9 = _9405;\n    int _9435 = _9393 + 1;\n    int param_10 = _9389;\n    int param_11 = _9435;\n    float param_12 = _9413;\n    int param_13 = _9397;\n    int2 param_14 = _9405;\n    int param_15 = _9421;\n    int param_16 = _9435;\n    float param_17 = _9413;\n    int param_18 = _9397;\n    int2 param_19 = _9405;\n    float _9465 = _9385.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9465), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9465), _9385.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _756_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9055 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9065 = _9055 + dot(_9055, _9055.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9065.x + _9065.y) * _9065.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9079 = floor(p);\n    float2 _9082 = frac(p);\n    float2 _9090 = (_9082 * _9082) * (3.0f.xx - (_9082 * 2.0f));\n    float2 _9095 = mod(_9079, period.xx);\n    float2 _9102 = mod(_9079 + 1.0f.xx, period.xx);\n    float2 param = _9095;\n    float2 param_1 = float2(_9102.x, _9095.y);\n    float _9114 = _9090.x;\n    float2 param_2 = float2(_9095.x, _9102.y);\n    float2 param_3 = _9102;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9114), lerp(fa_hash21(param_2), fa_hash21(param_3), _9114), _9090.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9157 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9157 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9165 = xz * 3.0f;\n    float2 _9171 = mod(floor(_9165), 3840.0f.xx);\n    float2 param = _9171 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9189 = frac(_9165) - 0.5f.xx;\n    float2 param_1 = _9171 + 3.0f.xx;\n    float2 param_2 = _9171 + 29.0f.xx;\n    float2 _9207 = _9189 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9171 + 17.0f.xx;\n    float _9219 = frac((_756_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9222 = length(_9207);\n    float _9227 = _9222 - (_9219 * 0.3499999940395355224609375f);\n    return (_9207 / max(_9222, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9227 * 70.0f) * (((1.0f - _9219) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9227)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9189.x), abs(_9189.y))))) * _9157);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9481 = clamp(_756_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9481;\n    float _9485 = clamp(_756_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9485;\n    float _9489 = clamp(_756_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9489;\n    if (((_9481 <= 0.0f) && (_9485 <= 0.0f)) && (_9489 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9507 = 1.0f - fa_shelter(param);\n    float _9509 = wet;\n    float _9510 = _9509 * _9507;\n    wet = _9510;\n    float _9512 = snow;\n    float _9513 = _9512 * _9507;\n    snow = _9513;\n    float _9515 = pud;\n    float _9516 = _9515 * _9507;\n    pud = _9516;\n    if (((_9510 <= 0.0f) && (_9513 <= 0.0f)) && (_9516 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9531 = s.normal;\n    float _9535 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9531).y);\n    float _9538 = s.metallic;\n    float _9540 = 1.0f - clamp(_9538, 0.0f, 1.0f);\n    float _9544 = 1.0f - _9535;\n    float _9545 = wet * _9544;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9545) * _9540));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9545);\n    float _9568 = (0.300000011920928955078125f * _9545) * _9540;\n    if (_9568 > s.clearcoat)\n    {\n        s.clearcoat = _9568;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9581;\n    if (pud > 0.0f)\n    {\n        _9581 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9581 = 0.0f;\n    }\n    if (_9581 > 0.0f)\n    {\n        float2 _9599 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9599 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9599 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9633 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9581) * _9544;\n        if (_9633 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9633.xxx);\n            float _9648 = clamp(_756_fa_weather2.x, 0.0f, 1.0f);\n            if (_9648 > 0.0f)\n            {\n                float2 param_5 = _9599;\n                float param_6 = _9648;\n                float param_7 = fa_footprint;\n                float2 _9660 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9660.x, 0.0f, _9660.y) * _9633);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9633));\n            s.metallic *= (1.0f - _9633);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9633);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9633);\n            s.clearcoat = max(s.clearcoat, _9633);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_756_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9535 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9544;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9535);\n    s.clearcoat *= _9544;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _9749 = float(3 << rootLevel);\n    float span = _9749;\n    float3 _9755 = floor(rel / _9749.xxx);\n    bool _9758 = any(bool3(_9755.x < 0.0f.xxx.x, _9755.y < 0.0f.xxx.y, _9755.z < 0.0f.xxx.z));\n    bool _9766;\n    if (!_9758)\n    {\n        _9766 = any(bool3(_9755.x >= dims.x, _9755.y >= dims.y, _9755.z >= dims.z));\n    }\n    else\n    {\n        _9766 = _9758;\n    }\n    if (_9766)\n    {\n        return 0;\n    }\n    int _9786 = int((_9755.x + (dims.x * (_9755.y + (dims.y * _9755.z)))) + 0.5f);\n    int param = base + (_9786 / 4);\n    int code = int(fa_light_texel(param)[_9786 & 3]);\n    float3 org = _9755 * span;\n    int _9804 = rootLevel + 2;\n    for (int k = 0; (k < _9804) && (code > 0); k++)\n    {\n        float _9817 = span;\n        float _9818 = _9817 * 0.5f;\n        span = _9818;\n        float3 _9820 = org;\n        float3 _9825 = step(_9820 + _9818.xxx, rel);\n        org = _9820 + (_9825 * _9818);\n        int _9843 = int(((_9825.x + (2.0f * _9825.y)) + (4.0f * _9825.z)) + 0.5f);\n        int param_1 = (base + code) + (_9843 / 4);\n        code = int(fa_light_texel(param_1)[_9843 & 3]);\n    }\n    int _9860;\n    if (code < 0)\n    {\n        _9860 = -code;\n    }\n    else\n    {\n        _9860 = 0;\n    }\n    return _9860;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5545_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5545_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5506 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5509 = _5506.x;\n    float _5511 = _5506.z;\n    float2 e = float2(_5509, _5511);\n    if (_5506.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5511)) * ((_5509 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5509)) * ((_5511 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _9875 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _9883 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _9891 = fa_light_texel(param_2);\n    float _9895 = max(_9875.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9903 = (fa_world_pos - _9875.xyz) / _9895.xxx;\n    int _9910 = region + int(_9891.x + 0.5f);\n    int param_3 = _9910;\n    float3 param_4 = _9903;\n    float3 param_5 = _9883.xyz;\n    int param_6 = int(_9883.w + 0.5f);\n    int _9924 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9924 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _9938 = _9903 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _9942 = _9910 + _9924;\n    int param_7 = _9942;\n    float4 _9944 = fa_light_texel(param_7);\n    bool _9948 = _9944.x < 0.0f;\n    int _9951;\n    if (_9948)\n    {\n        _9951 = min(int(_9944.y + 0.5f), 8);\n    }\n    else\n    {\n        _9951 = 1;\n    }\n    float _9967 = 0.3257350027561187744140625f * n.y;\n    float _9971 = 0.3257350027561187744140625f * n.z;\n    float _9975 = 0.3257350027561187744140625f * n.x;\n    float _9983 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9990 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _10000 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _10007 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _10021 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _10031 = 8 + int(_9891.w);\n    int _10043;\n    float _10200;\n    float _10213;\n    float _10227;\n    for (int i = 0; i < _9951; i++)\n    {\n        if (_9948)\n        {\n            int param_8 = (_9942 + 1) + (i / 4);\n            _10043 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10043 = _9924;\n        }\n        float4 brick = _9944;\n        if (_9948)\n        {\n            int param_9 = _9910 + _10043;\n            brick = fa_light_texel(param_9);\n        }\n        int _10076 = int(brick.x + 0.5f);\n        int _10079 = _10076 & 15;\n        float _10083 = float(1 << _10079);\n        bool _10086 = !_9948;\n        bool _10092;\n        if (_10086)\n        {\n            _10092 = (_10076 & 16) != 0;\n        }\n        else\n        {\n            _10092 = _10086;\n        }\n        bool _10096 = (_10076 & 32) != 0;\n        float3 spot = _9903;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_9948)\n        {\n            float3 _10105 = spot;\n            float3 _10114 = clamp(_10105, brick.yzw, brick.yzw + (3.0f * _10083).xxx);\n            float _10121 = 1.0f - (length(_10105 - _10114) / _10083);\n            within = _10121;\n            spot = _10114;\n            if (!(_10121 > 0.0f))\n            {\n                continue;\n            }\n            float _10131 = 1.0f - within;\n            pull = within / max(_10131 * _10131, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _9895 * _10083;\n            info.x = float(_10079);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _10158 = (spot - brick.yzw) / _10083.xxx;\n        float3 _10161 = floor(_10158);\n        float3 _10163 = clamp(_10161, 0.0f.xxx, 2.0f.xxx);\n        float3 _10168 = clamp(_10158 - _10163, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _10031; k++)\n        {\n            float _10186 = float(k & 1);\n            float _10190 = float((k >> 1) & 1);\n            float _10194 = float((k >> 2) & 1);\n            if (_10186 > 0.5f)\n            {\n                _10200 = _10168.x;\n            }\n            else\n            {\n                _10200 = 1.0f - _10168.x;\n            }\n            if (_10190 > 0.5f)\n            {\n                _10213 = _10168.y;\n            }\n            else\n            {\n                _10213 = 1.0f - _10168.y;\n            }\n            if (_10194 > 0.5f)\n            {\n                _10227 = _10168.z;\n            }\n            else\n            {\n                _10227 = 1.0f - _10168.z;\n            }\n            float w = (_10200 * _10213) * _10227;\n            float3 _10241 = _10163 + float3(_10186, _10190, _10194);\n            int _10254 = int(((_10241.x + (4.0f * _10241.y)) + (16.0f * _10241.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9910 + _10043) + 1) + (_10254 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10274 = int(blocks[_10254 & 3]);\n            if (_10274 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_10274 < 0))\n            {\n                continue;\n            }\n            float2 _10302 = float2(float(_10274 % 102) * 10.0f, 1024.0f + (float(_10274 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_10096)\n            {\n                float2 param_11 = _10302 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _10328 = ((_9938 - (brick.yzw + (_10241 * _10083))) * _9895) - moved;\n            float _10331 = length(_10328);\n            if (_10331 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _10340 = _10328 / _10331.xxx;\n                float _10347 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_10340, n)) * 0.5f);\n                w *= (_10347 * _10347);\n                if (!_10092)\n                {\n                    float3 param_12 = _10340;\n                    float2 param_13 = (_10302 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _10368 = fa_gi_fetch(param_13);\n                    float _10375 = min(_10331 / _9891.y, 1.0f);\n                    float _10378 = _10368.x;\n                    if (_10375 > _10378)\n                    {\n                        float _10391 = max(_10368.y - (_10378 * _10378), 0.0f);\n                        float _10396 = _10375 - _10378;\n                        float _10405 = _10391 / max(_10391 + (_10396 * _10396), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_10405 * _10405) * _10405);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _10302 + float2(0.5f, 10.5f);\n            float4 _10426 = fa_gi_fetch(param_14);\n            float2 param_15 = _10302 + float2(1.5f, 10.5f);\n            float4 _10432 = fa_gi_fetch(param_15);\n            float2 param_16 = _10302 + float2(2.5f, 10.5f);\n            float4 _10438 = fa_gi_fetch(param_16);\n            float2 param_17 = _10302 + float2(3.5f, 10.5f);\n            float4 _10444 = fa_gi_fetch(param_17);\n            float2 param_18 = _10302 + float2(4.5f, 10.5f);\n            float4 _10450 = fa_gi_fetch(param_18);\n            float2 param_19 = _10302 + float2(5.5f, 10.5f);\n            float4 _10456 = fa_gi_fetch(param_19);\n            float2 param_20 = _10302 + float2(6.5f, 10.5f);\n            here += ((((((((((_10426.xyz * 0.2820948064327239990234375f) + (float3(_10426.w, _10432.xy) * _9967)) + (float3(_10432.zw, _10438.x) * _9971)) + (_10438.yzw * _9975)) + (_10444.xyz * _9983)) + (float3(_10444.w, _10450.xy) * _9990)) + (float3(_10450.zw, _10456.x) * _10000)) + (_10456.yzw * _10007)) + (fa_gi_fetch(param_20).xyz * _10021)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _10548 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_10548 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_10548 / total));\n        weights += _10548;\n        if (_10086 || (_10548 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10161, 1.0f.xxx), 2.0f);\n        }\n        if (_9948 && (_10548 > strongest))\n        {\n            strongest = _10548;\n            spacing = _9895 * _10083;\n            info.x = float(_10079);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _9891.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _10622 = !moving;\n    bool _10629;\n    if (_10622)\n    {\n        _10629 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10629 = _10622;\n    }\n    if (_10629)\n    {\n        return;\n    }\n    float4 _10634 = slot;\n    float _10636 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10634;\n    spacing = _10636;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _10645 = left * layer.w;\n    bool _10648 = !(left > 0.001000000047497451305389404296875f);\n    bool _10655;\n    if (!_10648)\n    {\n        _10655 = !(_10645 > 0.0f);\n    }\n    else\n    {\n        _10655 = _10648;\n    }\n    if (_10655)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10645);\n    left -= _10645;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _10673 = int(_756_fa_pv.x + 0.5f);\n    int _10678 = int(_756_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _10678) && (i < 8); i++)\n    {\n        int param = _10673;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _10720 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _10720;\n        if (!(_10720.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10678 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return _13143;\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_756_fa_cl_info.x) + int(_756_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_756_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7183;\n    if (fa_lm.z > 0.5f)\n    {\n        _7183 = 0.0f;\n    }\n    else\n    {\n        _7183 = (1.0f - clamp(_756_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _7199 = _756_fa_gi_px.y > 0.5f;\n    if ((_7183 >= 1.0f) && (!_7199))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _7214 = fa_light_texel(param_1);\n    bool _7229;\n    if (_7199)\n    {\n        _7229 = (int(_7214.y + 0.5f) & (int(_756_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _7229 = _7199;\n    }\n    if (_7229)\n    {\n        return 0.0f;\n    }\n    bool _7234 = _7183 < 1.0f;\n    bool _7240;\n    if (_7234)\n    {\n        _7240 = _7214.w > 0.5f;\n    }\n    else\n    {\n        _7240 = _7234;\n    }\n    return _7240 ? _7183 : 1.0f;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _804_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _804_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _923 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _936 = (c - (ru * hx)) - p;\n        float3 _942 = ru * (2.0f * hx);\n        float _948 = max(dot(_942, _942), 9.9999999392252902907785028219223e-09f);\n        float _952 = dot(_936, _942);\n        float t = clamp((-_952) / _948, 0.0f, 1.0f);\n        if (_923)\n        {\n            float _967 = dot(r, _942);\n            float _973 = _948 - (_967 * _967);\n            if (abs(_973) > (9.9999997473787516355514526367188e-06f * _948))\n            {\n                t = clamp(((dot(r, _936) * _967) - _952) / _973, 0.0f, 1.0f);\n            }\n        }\n        return (p + _936) + (_942 * t);\n    }\n    float3 q = p;\n    float _1005 = dot(r, axis);\n    bool _1013;\n    if (_923)\n    {\n        _1013 = abs(_1005) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1013 = _923;\n    }\n    if (_1013)\n    {\n        float _1023 = dot(c - p, axis) / _1005;\n        if (_1023 > 0.0f)\n        {\n            q = p + (r * _1023);\n        }\n    }\n    float3 _1036 = q - c;\n    float2 xy = float2(dot(_1036, ru), dot(_1036, uu));\n    if (shape > 0.5f)\n    {\n        float _1051 = length(xy);\n        if (_1051 > hx)\n        {\n            xy *= (hx / _1051);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _628 = abs(d);\n    float _630 = _628.x;\n    float _632 = _628.y;\n    bool _633 = _630 >= _632;\n    bool _641;\n    if (_633)\n    {\n        _641 = _630 >= _628.z;\n    }\n    else\n    {\n        _641 = _633;\n    }\n    int _642;\n    if (_641)\n    {\n        _642 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _655;\n        if (_632 >= _628.z)\n        {\n            _655 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _655 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _642 = _655;\n    }\n    return _642;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _842 = dot(d, right);\n    float _846 = dot(d, up);\n    float _857;\n    if (((_842 * _842) + (_846 * _846)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _857 = atan2(_846, _842) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _857 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_857 - floor(_857)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1089 = fa_light_base(param);\n    bool _1093 = _756_fa_ambient.w > 4.5f;\n    int param_1 = _1089;\n    float4 _1097 = fa_light_texel(param_1);\n    int param_2 = _1089 + 1;\n    float4 _1102 = fa_light_texel(param_2);\n    float _1105 = _1102.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1115 = _1093 && (_1105 > 2.5f);\n    fa_light_is_area = _1115;\n    bool _1117 = _1105 < 0.5f;\n    float3 l;\n    if (_1117)\n    {\n        l = normalize(_1097.xyz);\n        if (_1093)\n        {\n            int param_3 = _1089 + 6;\n            float4 _1131 = fa_light_texel(param_3);\n            if (_1131.z > 0.5f)\n            {\n                int param_4 = _1089 + 4;\n                float4 _1141 = fa_light_texel(param_4);\n                int param_5 = _1089 + 5;\n                float4 _1146 = fa_light_texel(param_5);\n                float2 param_6 = _1131.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1141.xyz) * _1141.w, (-dot(world_pos, _1146.xyz)) * _1146.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1176 = _1097.xyz;\n        float3 _1178 = _1176 - world_pos;\n        float3 to_light = _1178;\n        float _1181 = length(_1178);\n        float reach = _1181;\n        bool front = true;\n        if (_1115)\n        {\n            int param_8 = _1089 + 7;\n            reach = max(_1181 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1089 + 4;\n            float4 _1205 = fa_light_texel(param_9);\n            int param_10 = _1089 + 5;\n            float4 _1210 = fa_light_texel(param_10);\n            int param_11 = _1089 + 6;\n            float4 _1215 = fa_light_texel(param_11);\n            float _1216 = _1215.w;\n            int param_12 = _1089 + 2;\n            float3 _1223 = normalize(fa_light_texel(param_12).xyz);\n            bool _1225 = _1216 > 1.5f;\n            bool _1233;\n            if (!_1225)\n            {\n                _1233 = dot(_1223, to_light) < 0.0f;\n            }\n            else\n            {\n                _1233 = _1225;\n            }\n            front = _1233;\n            float3 r = 0.0f.xxx;\n            bool _1239 = _756_fa_stereo_px.x > 0.0f;\n            bool _1250;\n            if (_1239)\n            {\n                _1250 = gl_FragCoord.x >= _756_fa_stereo_px.x;\n            }\n            else\n            {\n                _1250 = _1239;\n            }\n            float4 _1251;\n            if (_1250)\n            {\n                _1251 = _756_fa_camera_pos_r;\n            }\n            else\n            {\n                _1251 = _756_fa_camera_pos;\n            }\n            float3 _1264 = _1251.xyz - world_pos;\n            bool _1268 = dot(n, n) > 0.5f;\n            bool _1276;\n            if (_1268)\n            {\n                _1276 = dot(_1264, _1264) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1276 = _1268;\n            }\n            if (_1276)\n            {\n                r = reflect(-normalize(_1264), normalize(n));\n            }\n            float3 param_13 = _1176;\n            float3 param_14 = _1223;\n            float3 param_15 = _1205.xyz;\n            float3 param_16 = _1210.xyz;\n            float param_17 = _1205.w;\n            float param_18 = _1210.w;\n            float param_19 = _1216;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1312 = length(to_light);\n        dist = _1312;\n        l = to_light / max(_1312, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1326 = reach / max(_1097.w, 0.001000000047497451305389404296875f);\n        float _1332 = clamp(1.0f - (_1326 * _1326), 0.0f, 1.0f);\n        float _1334;\n        if (front)\n        {\n            _1334 = _1332 * _1332;\n        }\n        else\n        {\n            _1334 = 0.0f;\n        }\n        atten = _1334;\n        bool _1345 = _1105 < 2.5f;\n        if ((_1105 > 1.5f) && _1345)\n        {\n            int param_22 = _1089 + 2;\n            float4 _1353 = fa_light_texel(param_22);\n            float _1363 = _1353.w;\n            int param_23 = _1089 + 3;\n            float4 _1368 = fa_light_texel(param_23);\n            float _1369 = _1368.x;\n            float cos_inner = _1369;\n            if (_1369 > 1.5f)\n            {\n                cos_inner = lerp(_1363, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1363, cos_inner, dot(-l, normalize(_1353.xyz)));\n        }\n        if (_1093 && (_1105 < 1.5f))\n        {\n            int param_24 = _1089 + 6;\n            float4 _1393 = fa_light_texel(param_24);\n            if (_1393.z > 0.5f)\n            {\n                float3 _1401 = -to_light;\n                int param_25 = _1089 + 4;\n                int param_26 = _1089 + 5;\n                float3 _1415 = fa_light_texel(param_25).xyz;\n                float3 _1419 = fa_light_texel(param_26).xyz;\n                float3 _1428 = float3(dot(_1401, _1415), dot(_1401, _1419), dot(_1401, cross(_1415, _1419)));\n                float3 param_27 = _1428;\n                int _1432 = fa_cube_face(param_27);\n                int param_28 = _1432;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1459 = float2(dot(_1428, cross(param_29, param_30)), dot(_1428, param_30)) / max(dot(_1428, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1463 = _1432 / 3;\n                float2 param_31 = _1393.xy + (float2(float(_1432 - (_1463 * 3)), float(_1463)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1459.x), 0.5f - (0.5f * _1459.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1089 + 7;\n            float4 _1493 = fa_light_texel(param_33);\n            if (_1493.z > 0.5f)\n            {\n                int param_34 = _1089 + 2;\n                int param_35 = _1089 + 4;\n                int param_36 = _1089 + 5;\n                float2 param_37 = _1493.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1093 && _1345)\n            {\n                int param_42 = _1089 + 6;\n                float4 _1540 = fa_light_texel(param_42);\n                int param_43 = _1089 + 7;\n                float4 _1545 = fa_light_texel(param_43);\n                bool _1548 = _1540.z > 0.5f;\n                bool _1555;\n                if (!_1548)\n                {\n                    _1555 = _1545.z > 0.5f;\n                }\n                else\n                {\n                    _1555 = _1548;\n                }\n                if (_1555)\n                {\n                    int param_44 = _1089 + 2;\n                    float4 _1562 = fa_light_texel(param_44);\n                    float3 _1566 = normalize(_1562.xyz);\n                    int param_45 = _1089 + 4;\n                    float4 _1571 = fa_light_texel(param_45);\n                    int param_46 = _1089 + 5;\n                    float4 _1576 = fa_light_texel(param_46);\n                    if (_1548)\n                    {\n                        float3 _1584 = -to_light;\n                        float _1591 = _1562.w;\n                        float _1607 = 0.5f / max(dot(_1584, _1566) * (sqrt(max(1.0f - (_1591 * _1591), 0.0f)) / max(_1591, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1540.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1584, _1571.xyz) * _1607), 0.5f - (dot(_1584, _1576.xyz) * _1607));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1545.z > 0.5f)\n                    {\n                        float2 param_49 = _1545.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1566;\n                        float3 param_52 = _1571.xyz;\n                        float3 param_53 = _1576.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _12446 = _1102.xyz * atten;\n    if (_1093)\n    {\n        _12446 *= fa_light_tint;\n    }\n    int _1676;\n    if (_1117)\n    {\n        _1676 = 0;\n    }\n    else\n    {\n        _1676 = ((_1105 > 1.5f) && (_1105 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _12457 = { l, _12446, atten, 1.0f, dist, _1676 };\n    return _12457;\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7535 = n < 0;\n    bool _7542;\n    if (!_7535)\n    {\n        _7542 = n >= fa_light_count();\n    }\n    else\n    {\n        _7542 = _7535;\n    }\n    if (_7542)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7550 = fa_cl_light(param);\n    int param_1 = _7550;\n    float _7554 = fa_baked_keep(param_1);\n    if (_7554 <= 0.0f)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7550;\n    float3 param_3 = i.world_pos;\n    float3 param_4 = i.world_normal;\n    LightSample _7570 = fa_light_sample_n(param_2, param_3, param_4);\n    LightSample _12663 = { _7570.direction, _7570.color * _7554, _7570.attenuation * _7554, _7570.shadow, _7570._distance, _7570.type };\n    return _12663;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2420;\n    if (i == 0)\n    {\n        _2420 = _2432_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2438;\n        if (i == 1)\n        {\n            _2438 = _2432_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2446;\n            if (i == 2)\n            {\n                _2446 = _2432_fa_shadow_split.z;\n            }\n            else\n            {\n                _2446 = _2432_fa_shadow_split.w;\n            }\n            _2438 = _2446;\n        }\n        _2420 = _2438;\n    }\n    return _2420;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2432_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _2889 = fa_vsm_texel(param);\n    int _2892 = entry & 3;\n    float _2895;\n    if (_2892 == 0)\n    {\n        _2895 = _2889.x;\n    }\n    else\n    {\n        float _2903;\n        if (_2892 == 1)\n        {\n            _2903 = _2889.y;\n        }\n        else\n        {\n            float _2911;\n            if (_2892 == 2)\n            {\n                _2911 = _2889.z;\n            }\n            else\n            {\n                _2911 = _2889.w;\n            }\n            _2903 = _2911;\n        }\n        _2895 = _2903;\n    }\n    return _2895;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _2938 = 0.125f * exp2(float(level));\n    float _2944 = exp2(float(got - level));\n    float _2967 = _2938 * _2944;\n    return float4(_2432_fa_vsm_win[got].xy + (floor((page + floor(((_2432_fa_vsm_win[level].xy - _2432_fa_vsm_win[got].xy) / _2938.xx) + 0.5f.xx)) / _2944.xx) * _2967), _2967, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _2986 = 0.125f * exp2(float(level));\n    float2 _2995 = floor((at - _2432_fa_vsm_win[level].xy) / _2986.xx);\n    float _2997 = _2995.x;\n    bool _2998 = _2997 < 0.0f;\n    bool _3005;\n    if (!_2998)\n    {\n        _3005 = _2995.y < 0.0f;\n    }\n    else\n    {\n        _3005 = _2998;\n    }\n    bool _3012;\n    if (!_3005)\n    {\n        _3012 = _2997 >= 64.0f;\n    }\n    else\n    {\n        _3012 = _3005;\n    }\n    bool _3019;\n    if (!_3012)\n    {\n        _3019 = _2995.y >= 64.0f;\n    }\n    else\n    {\n        _3019 = _3012;\n    }\n    if (_3019)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3035 = (int2(_2432_fa_vsm_win[level].zw + 0.5f.xx) + int2(_2995)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3035.y * 64) + _3035.x;\n    float _3047 = fa_vsm_entry(param, param_1);\n    if (_3047 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3059 = (int(_3047 + 0.5f) >> 14) & 15;\n    if (_3059 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3059;\n        float2 param_4 = _2995;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3047);\n    }\n    return float4(_2432_fa_vsm_win[level].xy + (_2995 * _2986), _2986, _3047);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3096 = int(found.w + 0.5f);\n    int _3104 = (_3096 & 16383) - 1;\n    int _3110 = int(_2432_fa_vsm_az.w + 0.5f);\n    float _3114 = found.z * 0.0078125f;\n    float _3119;\n    if (_2432_fa_shadow_bias.y > 0.0f)\n    {\n        _3119 = _2432_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3119 = found.z * 0.01171875f;\n    }\n    float _3132 = _3119 * b.z;\n    int _3158 = _3104 / _3110;\n    float2 _3169 = float2(float(_3104 - (_3158 * _3110)), float(_3158)) * 136.0f;\n    uv = ((_3169 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3132)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2432_fa_vsm_atlas.xy;\n    rect = float4((_3169 + 0.5f.xx) / _2432_fa_vsm_atlas.xy, (_3169 + 135.5f.xx) / _2432_fa_vsm_atlas.xy);\n    float _3203 = max(_2432_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3208;\n    if (_2432_fa_shadow_bias.x > 0.0f)\n    {\n        _3208 = _2432_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3208 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3132)) - _2432_fa_vsm_ax.w) * _2432_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3208 * (1.0f + (0.5f * b.w))) / _3203), _3114, _3203, ((_3114 * min(b.w, 3.0f)) * 0.5f) / _3203);\n    fa_vsm_fresh = float(_3096 >> 18);\n    return (_3096 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2736 = max(_2432_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2741 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2747 = sqrt(1.0f - (_2741 * _2741));\n    float _2755 = min(_2747 / max(_2741, 0.20000000298023223876953125f), 4.0f);\n    float _2760;\n    if (_2432_fa_shadow_bias.y > 0.0f)\n    {\n        _2760 = _2432_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2760 = 1.5f * _2432_fa_shadow_info[ci].x;\n    }\n    float4 _2785 = mul(float4(world + (n * (_2760 * _2747)), 1.0f), _2432_fa_shadow_mat[ci]);\n    rect = _2432_fa_shadow_rect[ci];\n    uv = _2785.xy;\n    z = 0.0f.xxxx;\n    float _2793 = _2785.x;\n    bool _2796 = _2793 < rect.x;\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2793 > rect.z;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2814;\n    if (!_2805)\n    {\n        _2814 = _2785.y < rect.y;\n    }\n    else\n    {\n        _2814 = _2805;\n    }\n    bool _2823;\n    if (!_2814)\n    {\n        _2823 = _2785.y > rect.w;\n    }\n    else\n    {\n        _2823 = _2814;\n    }\n    bool _2830;\n    if (!_2823)\n    {\n        _2830 = _2785.z > 1.0f;\n    }\n    else\n    {\n        _2830 = _2823;\n    }\n    if (_2830)\n    {\n        return false;\n    }\n    float _2839;\n    if (_2432_fa_shadow_bias.x > 0.0f)\n    {\n        _2839 = _2432_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2839 = 1.5f * _2432_fa_shadow_info[ci].x;\n    }\n    z = float4(_2785.z - ((_2839 * (1.0f + (0.5f * _2755))) / _2736), _2432_fa_shadow_info[ci].x, _2736, ((_2432_fa_shadow_info[ci].x * min(_2755, 3.0f)) * 0.5f) / _2736);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2479 = fa_shadow_depth(param, param_1);\n    float _2483;\n    if (conv.x < 0.5f)\n    {\n        _2483 = _2479;\n    }\n    else\n    {\n        _2483 = (conv.y * conv.z) / (conv.z - (_2479 * (conv.z - conv.y)));\n    }\n    return _2483;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2381;\n    if (gl_FragCoord.x >= _756_fa_stereo_px.x)\n    {\n        _2381 = _756_fa_stereo_px.x;\n    }\n    else\n    {\n        _2381 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2381, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2529 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2535 = float2(cos(_2529), sin(_2529));\n    float2 dir = _2535;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2544;\n        if (k < 0.0f)\n        {\n            _2544 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2544 = k;\n        }\n        float _2567 = clamp((_2544 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5f) * 0.0625f) * _2567;\n            float2 param_3 = uv + (dir * (_2432_fa_shadow_bias.zw * _2585));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0f)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        fa_shadow_want = ((max(zr - _2627, 0.0f) * unit) * _2637) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2535;\n    }\n    float lit = 0.0f;\n    int _2671 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2671; i_1++)\n    {\n        float _2690 = sqrt((float(i_1) + 0.5f) / float(_2671)) * radius;\n        float2 param_7 = uv + (dir * (_2432_fa_shadow_bias.zw * _2690));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2690 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2671);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_756_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4192 = int(_2432_fa_shadow_cfg.x + 0.5f);\n    if (_4192 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4201 = _2432_fa_shadow_lcfg.y > 0.5f;\n    float _4211 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    float _4214;\n    if (_4201)\n    {\n        _4214 = _2432_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4192 - 1;\n        _4214 = fa_shadow_split_at(param);\n    }\n    if (_4211 > _4214)\n    {\n        return 1.0f;\n    }\n    int _4236 = int(_2432_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4201)\n    {\n        int _4253 = int(_2432_fa_vsm_sel.w + 0.5f);\n        float _4268 = log2(max(((_2432_fa_vsm_sel.x * _4211) + _2432_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2432_fa_vsm_sel.z;\n        int _4273 = clamp(int(floor(_4268)), 0, _4253);\n        own = _4273;\n        if (((_2432_fa_shadow_cfg.y > 0.0f) && (_4268 > 0.0f)) && (_4273 < _4253))\n        {\n            t = clamp((frac(_4268) - (1.0f - _2432_fa_shadow_cfg.y)) / _2432_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4298 = (_4236 == 2) && (own < _4253);\n        wide = _4298;\n        int _4300;\n        if (_4298)\n        {\n            _4300 = min((own + 2), _4253);\n        }\n        else\n        {\n            _4300 = own;\n        }\n        m = _4300;\n        end = _4253 + 1;\n        tries = _4253 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4316 = _4192 > 1;\n        bool _4323;\n        if (_4316)\n        {\n            _4323 = _4211 > _2432_fa_shadow_split.x;\n        }\n        else\n        {\n            _4323 = _4316;\n        }\n        if (_4323)\n        {\n            m = 1;\n        }\n        bool _4327 = _4192 > 2;\n        bool _4334;\n        if (_4327)\n        {\n            _4334 = _4211 > _2432_fa_shadow_split.y;\n        }\n        else\n        {\n            _4334 = _4327;\n        }\n        if (_4334)\n        {\n            m = 2;\n        }\n        bool _4338 = _4192 > 3;\n        bool _4345;\n        if (_4338)\n        {\n            _4345 = _4211 > _2432_fa_shadow_split.z;\n        }\n        else\n        {\n            _4345 = _4338;\n        }\n        if (_4345)\n        {\n            m = 3;\n        }\n        int _4349 = min(_4192, 4);\n        end = _4349;\n        tries = _4349;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4201)\n    {\n        pa = float4(dot(world, _2432_fa_vsm_ax.xyz), dot(world, _2432_fa_vsm_ay.xyz), dot(n, _2432_fa_vsm_ax.xyz), dot(n, _2432_fa_vsm_ay.xyz));\n        float _4385 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4391 = sqrt(1.0f - (_4385 * _4385));\n        pb = float4(dot(world, _2432_fa_vsm_az.xyz), dot(n, _2432_fa_vsm_az.xyz), _4391, min(_4391 / max(_4385, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4484;\n    int _4555;\n    float _4583;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4201)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4438 = fa_vsm_page_at(param_1, param_2);\n            float _4440 = _4438.w;\n            bool _4441 = _4440 >= 0.0f;\n            has = _4441;\n            none = (_4440 > (-1.5f)) && (!_4441);\n            if (_4441)\n            {\n                float4 param_3 = _4438;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4461 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4461;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4477 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4477;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4484 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4484 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4236;\n            float param_25 = _2432_fa_shadow_cfg.w;\n            float param_26 = _4484;\n            float _4526 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4526;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4555 = end;\n            }\n            else\n            {\n                _4555 = m + 1;\n            }\n            m = _4555;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4201)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2432_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4583 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4583 = _2432_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4602 = _2432_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4583, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4211 - (fa_shadow_split_at(param_29) - _4602)) / _4602, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4201)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4201)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4651 = max(_2432_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2432_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4211 - (_2432_fa_shadow_split.x - _4651)) / _4651, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4672;\n        if ((found + 1) < _4192)\n        {\n            _4672 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4672 = 1.0f;\n        }\n        s = lerp(s, _4672, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4862 = _756_fa_ct_b.y > 0.5f;\n    bool _4868;\n    if (_4862)\n    {\n        _4868 = _756_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4868 = _4862;\n    }\n    if (_4868)\n    {\n        float _4882 = dot(_756_fa_ct_fwd.xyz, fa_world_pos) + _756_fa_ct_fwd.w;\n        float4 _4890 = float4(fa_world_pos, 1.0f);\n        float _4896 = dot(_756_fa_ct_vpw, _4890);\n        if (_4896 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _4915 = float2(dot(_756_fa_ct_vpx, _4890), dot(_756_fa_ct_vpy, _4890)) / _4896.xx;\n            float _4920 = (_4915.x * 0.5f) + 0.5f;\n            float _4924;\n            if (_756_fa_ct_a.y > 0.5f)\n            {\n                _4924 = (_4915.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _4924 = 0.5f - (_4915.y * 0.5f);\n            }\n            bool _4940 = _4920 >= 0.0f;\n            bool _4946;\n            if (_4940)\n            {\n                _4946 = _4920 < 1.0f;\n            }\n            else\n            {\n                _4946 = _4940;\n            }\n            bool _4952;\n            if (_4946)\n            {\n                _4952 = _4924 >= 0.0f;\n            }\n            else\n            {\n                _4952 = _4946;\n            }\n            bool _4958;\n            if (_4952)\n            {\n                _4958 = _4924 < 1.0f;\n            }\n            else\n            {\n                _4958 = _4952;\n            }\n            if (_4958)\n            {\n                int2 _4974 = clamp(int2(float2(_4920, _4924) * _756_fa_ct_a.zw), int2(0, 0), int2(_756_fa_ct_a.zw) - int2(1, 1));\n                float4 _4982 = fa_screen_tex.Load(int3(_4974, 0));\n                bool _4985 = _4982.w > 0.5f;\n                bool _5001;\n                if (_4985)\n                {\n                    _5001 = abs(_4882 - _4982.x) <= (((0.00200000009499490261077880859375f * _4882) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5001 = _4985;\n                }\n                if (_5001)\n                {\n                    rt_hit = true;\n                    rt_vis = _4982.y;\n                    if (_756_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5021 = fa_screen_tex.Load(int3(_4974 + int2(int(_756_fa_ct_a.z), 0), 0));\n                        float _5022 = _5021.x;\n                        if (_5022 < 16777214.0f)\n                        {\n                            float param = _5022;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5035 = _756_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5035)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5048 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5048;\n    }\n    if (rt_hit)\n    {\n        float _5053;\n        if (_5035)\n        {\n            _5053 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5053 = rt_vis;\n        }\n        return _5053;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5071 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5078 = fa_screen_tex.Load(int3(_5071, 0));\n    bool _5081 = _5078.w > 0.5f;\n    bool _5091;\n    if (_5081)\n    {\n        _5091 = abs(d - _5078.x) <= tol;\n    }\n    else\n    {\n        _5091 = _5081;\n    }\n    if (_5091)\n    {\n        best = min(best, mod(floor(_5078.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5071;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3267 = int(face.y + 0.5f);\n    int _3278 = 32 >> _3267;\n    int _3281 = 32 >> ((want < _3267) ? _3267 : want);\n    int n = _3281;\n    float2 _3293 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3305 = int2(clamp(floor(_3293 * float(_3281)), 0.0f.xx, float(_3281 - 1).xx));\n    int2 page = _3305;\n    int _3323 = (((((_3278 * _3278) - (_3281 * _3281)) * 4) / 3) + (_3305.y * _3281)) + _3305.x;\n    int param = int(face.x + 0.5f) + (_3323 >> 2);\n    float4 _3333 = fa_light_texel(param);\n    int _3336 = _3323 & 3;\n    float _3340;\n    if (_3336 == 0)\n    {\n        _3340 = _3333.x;\n    }\n    else\n    {\n        float _3348;\n        if (_3336 == 1)\n        {\n            _3348 = _3333.y;\n        }\n        else\n        {\n            float _3356;\n            if (_3336 == 2)\n            {\n                _3356 = _3333.z;\n            }\n            else\n            {\n                _3356 = _3333.w;\n            }\n            _3348 = _3356;\n        }\n        _3340 = _3348;\n    }\n    if (_3340 < 0.5f)\n    {\n        return -1;\n    }\n    int _3375 = int(_3340 + 0.5f);\n    int _3379 = (_3375 >> 14) & 15;\n    int _3381 = 32 >> _3379;\n    n = _3381;\n    float _3384 = float(_3381);\n    page = int2(clamp(floor(_3293 * _3384), 0.0f.xx, float(_3381 - 1).xx));\n    int _3396 = (_3375 & 16383) - 1;\n    int _3401 = int(_2432_fa_vsm_az.w + 0.5f);\n    float _3412 = ((2.0f * face.z) * q.z) / (_3384 * 128.0f);\n    float _3417;\n    if (biases.y > 0.0f)\n    {\n        _3417 = biases.y;\n    }\n    else\n    {\n        _3417 = 1.5f * _3412;\n    }\n    float3 _3431 = q + (dq * _3417);\n    float _3439 = _3431.z;\n    int _3459 = _3396 / _3401;\n    float2 _3469 = float2(float(_3396 - (_3459 * _3401)), float(_3459)) * 136.0f;\n    uv = ((_3469 + 4.0f.xx) + clamp(((((_3431.xy / ((2.0f * face.z) * max(_3439, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2432_fa_vsm_atlas.xy;\n    rect = float4((_3469 + 0.5f.xx) / _2432_fa_vsm_atlas.xy, (_3469 + 135.5f.xx) / _2432_fa_vsm_atlas.xy);\n    float _3499;\n    if (biases.x > 0.0f)\n    {\n        _3499 = biases.x;\n    }\n    else\n    {\n        _3499 = 1.5f * _3412;\n    }\n    z = float4(_3439 - (_3499 * (1.0f + (0.5f * biases.z))), _3412, (_3412 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3375 >> 18);\n    return _3379;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3533 = _756_fa_pbr.z < 0.5f;\n    bool _3540;\n    if (!_3533)\n    {\n        _3540 = _2432_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3540 = _3533;\n    }\n    if (_3540)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3553 = fa_light_texel(param);\n    float _3554 = _3553.x;\n    if (_3554 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3563 = int(_3554 + 0.5f);\n    int param_1 = _3563;\n    float4 _3567 = fa_light_texel(param_1);\n    int param_2 = _3563 + 1;\n    float4 _3572 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3575 = _3567.y;\n    if (_3575 > 0.0f)\n    {\n        float _3592 = 1.0f - smoothstep(0.75f * _3575, _3575, length(world - _2432_fa_shadow_eye.xyz));\n        fade = _3592;\n        if (_3592 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3600 = _3567.x;\n    bool _3601 = _3600 > 2.5f;\n    int face = 0;\n    bool _3605 = _3600 > 3.5f;\n    bool _3617;\n    if (!_3605)\n    {\n        bool _3610 = !_3601;\n        bool _3616;\n        if (_3610)\n        {\n            _3616 = _3600 > 1.5f;\n        }\n        else\n        {\n            _3616 = _3610;\n        }\n        _3617 = _3616;\n    }\n    else\n    {\n        _3617 = _3605;\n    }\n    if (_3617)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3631 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3637 = sqrt(1.0f - (_3631 * _3631));\n    int _3642 = int(_3567.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3601)\n    {\n        int param_4 = _3563 + 2;\n        float4 _3661 = fa_light_texel(param_4);\n        int param_5 = (_3563 + 3) + face;\n        float4 _3668 = fa_light_texel(param_5);\n        if (_3668.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3679 = world - lpos;\n        float3 axis;\n        if (_3605)\n        {\n            int param_6 = face;\n            float3 param_7 = _3679;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3637;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3563 + 4;\n            float3 _3709 = fa_light_texel(param_12).xyz;\n            int param_13 = _3563 + 5;\n            float3 _3715 = fa_light_texel(param_13).xyz;\n            int param_14 = _3563 + 6;\n            float3 _3721 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3679, _3709), dot(_3679, _3715), dot(_3679, _3721));\n            float3 _3741 = float3(dot(n, _3709), dot(n, _3715), dot(n, _3721));\n            axis = _3741;\n            dq = _3741 * _3637;\n        }\n        planes = _3661.xy;\n        bool _3751 = q.z < _3661.x;\n        bool _3760;\n        if (!_3751)\n        {\n            _3760 = q.z > planes.y;\n        }\n        else\n        {\n            _3760 = _3751;\n        }\n        bool _3773;\n        if (!_3760)\n        {\n            _3773 = abs(q.x) > (_3661.w * q.z);\n        }\n        else\n        {\n            _3773 = _3760;\n        }\n        bool _3786;\n        if (!_3773)\n        {\n            _3786 = abs(q.y) > (_3661.w * q.z);\n        }\n        else\n        {\n            _3786 = _3773;\n        }\n        if (_3786)\n        {\n            return 1.0f;\n        }\n        float _3793 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3572.xy, min(sqrt(1.0f - (_3793 * _3793)) / max(abs(dot(n, _3679)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3668.xy, _3661.w, 0.0f);\n        int _3866 = clamp(int(floor(log2(max(max((_2432_fa_vsm_sel.x * dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz)) + _2432_fa_vsm_sel.y, 0.0f) / max(_3661.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3572.z)), int(_3668.z + 0.5f), 5);\n        own = _3866;\n        bool _3871 = (_3642 == 2) && (_3866 < 5);\n        wide = _3871;\n        tries = _3871 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _3880 = (_3563 + 2) + (face * 6);\n        int param_15 = _3880;\n        int param_16 = _3880 + 1;\n        int param_17 = _3880 + 3;\n        float4 _3894 = fa_light_texel(param_17);\n        int param_18 = _3880 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3880 + 5;\n        float4 _3903 = fa_light_texel(param_19);\n        float _3915 = _3903.x * max(dot(_3894, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _3932 = clamp(dot(n, _3894.xyz), -1.0f, 1.0f);\n        float _3951 = min(sqrt(1.0f - (_3932 * _3932)) / max(abs(dot(n, world - lpos)) / max(dot(_3894, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _3954 = _3572.y;\n        float _3956;\n        if (_3954 > 0.0f)\n        {\n            _3956 = _3954;\n        }\n        else\n        {\n            _3956 = 1.5f * _3915;\n        }\n        float4 _3976 = float4(world + (n * (_3956 * _3637)), 1.0f);\n        float _3980 = dot(_3894, _3976);\n        if (_3980 < _3903.y)\n        {\n            return 1.0f;\n        }\n        float2 _3997 = float2(dot(fa_light_texel(param_15), _3976), dot(fa_light_texel(param_16), _3976)) / _3980.xx;\n        uv = _3997;\n        bool _4002 = _3997.x < rect.x;\n        bool _4011;\n        if (!_4002)\n        {\n            _4011 = uv.x > rect.z;\n        }\n        else\n        {\n            _4011 = _4002;\n        }\n        bool _4020;\n        if (!_4011)\n        {\n            _4020 = uv.y < rect.y;\n        }\n        else\n        {\n            _4020 = _4011;\n        }\n        bool _4029;\n        if (!_4020)\n        {\n            _4029 = uv.y > rect.w;\n        }\n        else\n        {\n            _4029 = _4020;\n        }\n        if (_4029)\n        {\n            return 1.0f;\n        }\n        float _4035 = _3572.x;\n        float _4037;\n        if (_4035 > 0.0f)\n        {\n            _4037 = _4035;\n        }\n        else\n        {\n            _4037 = 1.5f * _3915;\n        }\n        z = float4(_3980 - (_4037 * (1.0f + (0.5f * _3951))), _3915, (_3915 * min(_3951, 3.0f)) * 0.5f, 0.0f);\n        planes = _3903.yz;\n    }\n    float s = -1.0f;\n    int _4077;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4109;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3601)\n        {\n            if (wide)\n            {\n                _4077 = min((own + 2), 5);\n            }\n            else\n            {\n                _4077 = own;\n            }\n            int param_20 = _4077;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4098 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4098;\n            if (_4098 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4109 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4109 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3642;\n        float param_37 = _3567.w;\n        float param_38 = _4109;\n        float _4152 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4152 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4152;\n        if (_3601)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4172;\n    if (s < 0.0f)\n    {\n        _4172 = 1.0f;\n    }\n    else\n    {\n        _4172 = lerp(1.0f, s, fade);\n    }\n    return _4172;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5111 = _756_fa_ct_b.w > 0.5f;\n    bool _5117;\n    if (_5111)\n    {\n        _5117 = _756_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5117 = _5111;\n    }\n    bool _5123;\n    if (_5117)\n    {\n        _5123 = _2432_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5123 = _5117;\n    }\n    if (_5123)\n    {\n        int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5135 = fa_light_texel(param);\n        float _5136 = _5135.z;\n        if (_5136 > 0.5f)\n        {\n            traced = true;\n            float _5149 = dot(_756_fa_ct_fwd.xyz, world) + _756_fa_ct_fwd.w;\n            float _5154 = fa_rt_slope;\n            float _5155 = ((0.00200000009499490261077880859375f * _5149) + 0.00999999977648258209228515625f) + _5154;\n            float4 _5161 = float4(world, 1.0f);\n            float _5166 = dot(_756_fa_ct_vpw, _5161);\n            if (_5166 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5183 = float2(dot(_756_fa_ct_vpx, _5161), dot(_756_fa_ct_vpy, _5161)) / _5166.xx;\n                float _5188 = (_5183.x * 0.5f) + 0.5f;\n                float _5192;\n                if (_756_fa_ct_a.y > 0.5f)\n                {\n                    _5192 = (_5183.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5192 = 0.5f - (_5183.y * 0.5f);\n                }\n                bool _5208 = _5188 >= 0.0f;\n                bool _5214;\n                if (_5208)\n                {\n                    _5214 = _5188 < 1.0f;\n                }\n                else\n                {\n                    _5214 = _5208;\n                }\n                bool _5220;\n                if (_5214)\n                {\n                    _5220 = _5192 >= 0.0f;\n                }\n                else\n                {\n                    _5220 = _5214;\n                }\n                bool _5226;\n                if (_5220)\n                {\n                    _5226 = _5192 < 1.0f;\n                }\n                else\n                {\n                    _5226 = _5220;\n                }\n                if (_5226)\n                {\n                    int2 _5233 = int2(_756_fa_ct_a.zw);\n                    int2 _5244 = clamp(int2(float2(_5188, _5192) * _756_fa_ct_a.zw), int2(0, 0), _5233 - int2(1, 1));\n                    bool _5247 = _5136 < 1.5f;\n                    float _5248;\n                    if (_5247)\n                    {\n                        _5248 = 1.0f;\n                    }\n                    else\n                    {\n                        _5248 = (_5136 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5262 = fa_screen_tex.Load(int3(_5244, 0));\n                    bool _5265 = _5262.w > 0.5f;\n                    bool _5275;\n                    if (_5265)\n                    {\n                        _5275 = abs(_5149 - _5262.x) <= _5155;\n                    }\n                    else\n                    {\n                        _5275 = _5265;\n                    }\n                    if (_5275)\n                    {\n                        best = mod(floor(_5262.z / _5248), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5244;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5244 + int2(-1, -1);\n                        int2 param_2 = _5233;\n                        float param_3 = _5149;\n                        float param_4 = _5155;\n                        float param_5 = _5248;\n                        float param_6 = best;\n                        float _5300 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5300;\n                        int2 param_7 = _5244 + int2(0, -1);\n                        int2 param_8 = _5233;\n                        float param_9 = _5149;\n                        float param_10 = _5155;\n                        float param_11 = _5248;\n                        float param_12 = _5300;\n                        float _5315 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5315;\n                        int2 param_13 = _5244 + int2(1, -1);\n                        int2 param_14 = _5233;\n                        float param_15 = _5149;\n                        float param_16 = _5155;\n                        float param_17 = _5248;\n                        float param_18 = _5315;\n                        float _5330 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5330;\n                        int2 param_19 = _5244 + int2(-1, 0);\n                        int2 param_20 = _5233;\n                        float param_21 = _5149;\n                        float param_22 = _5155;\n                        float param_23 = _5248;\n                        float param_24 = _5330;\n                        float _5345 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5345;\n                        int2 param_25 = _5244 + int2(1, 0);\n                        int2 param_26 = _5233;\n                        float param_27 = _5149;\n                        float param_28 = _5155;\n                        float param_29 = _5248;\n                        float param_30 = _5345;\n                        float _5360 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5360;\n                        int2 param_31 = _5244 + int2(-1, 1);\n                        int2 param_32 = _5233;\n                        float param_33 = _5149;\n                        float param_34 = _5155;\n                        float param_35 = _5248;\n                        float param_36 = _5360;\n                        float _5375 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5375;\n                        int2 param_37 = _5244 + int2(0, 1);\n                        int2 param_38 = _5233;\n                        float param_39 = _5149;\n                        float param_40 = _5155;\n                        float param_41 = _5248;\n                        float param_42 = _5375;\n                        float _5390 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5390;\n                        int2 param_43 = _5244 + int2(1, 1);\n                        int2 param_44 = _5233;\n                        float param_45 = _5149;\n                        float param_46 = _5155;\n                        float param_47 = _5248;\n                        float param_48 = _5390;\n                        float _5405 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5405;\n                    }\n                    if ((_756_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5424 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5233.x, 0), 0));\n                        float _5428;\n                        if (_5247)\n                        {\n                            _5428 = _5424.y;\n                        }\n                        else\n                        {\n                            float _5436;\n                            if (_5136 < 2.5f)\n                            {\n                                _5436 = _5424.z;\n                            }\n                            else\n                            {\n                                _5436 = _5424.w;\n                            }\n                            _5428 = _5436;\n                        }\n                        if (_5428 < 16777214.0f)\n                        {\n                            float param_49 = _5428;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5455 = !traced;\n    bool _5462;\n    if (!_5455)\n    {\n        _5462 = _756_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5462 = _5455;\n    }\n    if (_5462)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5475 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5475;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6910 = _756_fa_ct_a.x < 0.5f;\n    bool _6917;\n    if (!_6910)\n    {\n        _6917 = _2432_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6917 = _6910;\n    }\n    if (_6917)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2432_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6930 = fa_light_texel(param);\n    float _6931 = _6930.y;\n    float len = _6931;\n    if (_6931 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6941 = _756_fa_stereo_px.x > 0.0f;\n    bool _6949;\n    if (_6941)\n    {\n        _6949 = gl_FragCoord.x >= _756_fa_stereo_px.x;\n    }\n    else\n    {\n        _6949 = _6941;\n    }\n    float4 _6950;\n    if (_6949)\n    {\n        _6950 = _756_fa_camera_pos_r;\n    }\n    else\n    {\n        _6950 = _756_fa_camera_pos;\n    }\n    float _6961 = length(world - _6950.xyz);\n    float _6970 = 1.0f - smoothstep(0.5f * _756_fa_ct_b.x, _756_fa_ct_b.x, _6961);\n    if (_6970 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6976 = len;\n    float _6979 = min(_6976, 0.89999997615814208984375f * dist);\n    len = _6979;\n    float _6984 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6961);\n    float _6989 = _6984 + (0.5f * _6979);\n    float3 _6995 = world + (gn * _6984);\n    float _6997 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7058;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7012 = (float(k) + _6997) * 0.083333335816860198974609375f;\n        float3 _7020 = _6995 + (l * (_7012 * len));\n        float4 _7026 = float4(_7020, 1.0f);\n        float _7031 = dot(_756_fa_ct_vpw, _7026);\n        if (_7031 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7049 = float2(dot(_756_fa_ct_vpx, _7026), dot(_756_fa_ct_vpy, _7026)) / _7031.xx;\n        float _7053 = _7049.x * 0.5f;\n        float _7054 = _7053 + 0.5f;\n        if (_756_fa_ct_a.y > 0.5f)\n        {\n            _7058 = (_7049.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7058 = 0.5f - (_7049.y * 0.5f);\n        }\n        bool _7074 = _7054 < 0.0f;\n        bool _7081;\n        if (!_7074)\n        {\n            _7081 = _7054 >= 1.0f;\n        }\n        else\n        {\n            _7081 = _7074;\n        }\n        bool _7088;\n        if (!_7081)\n        {\n            _7088 = _7058 < 0.0f;\n        }\n        else\n        {\n            _7088 = _7081;\n        }\n        bool _7095;\n        if (!_7088)\n        {\n            _7095 = _7058 >= 1.0f;\n        }\n        else\n        {\n            _7095 = _7088;\n        }\n        if (_7095)\n        {\n            break;\n        }\n        float4 _7119 = fa_screen_tex.Load(int3(clamp(int2(float2(_7054, _7058) * _756_fa_ct_a.zw), int2(0, 0), int2(_756_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7119.w < 0.5f)\n        {\n            continue;\n        }\n        float _7137 = (dot(_756_fa_ct_fwd.xyz, _7020) + _756_fa_ct_fwd.w) - _7119.x;\n        if ((_7137 > _6984) && (_7137 < _6989))\n        {\n            occ = max(occ, (1.0f - (_7012 * _7012)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7054, 0.5f - _7053), min(_7058, 1.0f - _7058))));\n        }\n    }\n    return 1.0f - (occ * _6970);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7307 = fa_baked_keep(param);\n    if (_7307 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _12625 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _12625;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7333 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _12627 = _7333.color;\n    float _12628 = _7333.attenuation;\n    float _12629 = _7333.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7337 = shadow_always || fa_light_is_area;\n    bool _7344;\n    if (!_7337)\n    {\n        _7344 = _2432_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _7344 = _7337;\n    }\n    bool _7353;\n    if (!_7344)\n    {\n        _7353 = dot(seen, _7333.direction) > 0.0f;\n    }\n    else\n    {\n        _7353 = _7344;\n    }\n    bool _7362;\n    if (!_7353)\n    {\n        _7362 = dot(coat, _7333.direction) > 0.0f;\n    }\n    else\n    {\n        _7362 = _7353;\n    }\n    bool _7369;\n    if (_7362)\n    {\n        _7369 = _7333.type == 0;\n    }\n    else\n    {\n        _7369 = _7362;\n    }\n    if (_7369 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7333.direction;\n        float _7380 = fa_shadow_factor(param_5, param_6);\n        _12629 = _7380;\n        _12627 = (_12627 * _7380) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7397;\n        if (_7362)\n        {\n            _7397 = _7333.type != 0;\n        }\n        else\n        {\n            _7397 = _7362;\n        }\n        bool _7403;\n        if (_7397)\n        {\n            _7403 = _12628 > 0.0f;\n        }\n        else\n        {\n            _7403 = _7397;\n        }\n        if (_7403)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7333.direction;\n            float _7422 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12629 = _7422;\n            _12627 = (_12627 * _7422) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7441;\n    if (_7362)\n    {\n        _7441 = _756_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _7441 = _7362;\n    }\n    bool _7447;\n    if (_7441)\n    {\n        _7447 = _12628 > 0.0f;\n    }\n    else\n    {\n        _7447 = _7441;\n    }\n    if (_7447)\n    {\n        float _7454;\n        if (_7333.type == 0)\n        {\n            _7454 = 1000000000.0f;\n        }\n        else\n        {\n            _7454 = _7333._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7333.direction;\n        float param_18 = _7454;\n        float _7472 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12629 *= _7472;\n        _12627 *= _7472;\n    }\n    float _7485 = _12628;\n    float _7486 = _7485 * _7307;\n    _12628 = _7486;\n    float3 _7490 = _12627;\n    float3 _7491 = _7490 * _7307;\n    _12627 = _7491;\n    LightSample _12644 = { _7333.direction, _7491, _7486, _12629, _7333._distance, _7333.type };\n    return _12644;\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7502 = n < 0;\n    bool _7509;\n    if (!_7502)\n    {\n        _7509 = n >= fa_light_count();\n    }\n    else\n    {\n        _7509 = _7502;\n    }\n    if (_7509)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    float3 param_2 = i.world_pos;\n    float3 param_3 = i.world_normal;\n    float3 param_4 = i.world_normal;\n    float3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7531 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7531;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6147 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6155 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6158 = int(_6147);\n    int _6161 = int(_6155);\n    float _6171 = _6155 - float(_6161);\n    int _6226 = (_6158 * 9) + _6161;\n    int _6246 = ((_6158 + 1) * 9) + _6161;\n    return lerp(lerp(_6222[_6226], _6222[_6226 + 1], _6171), lerp(_6222[_6246], _6222[_6246 + 1], _6171), _6147 - float(_6158));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _12458 = false;\n    float _12459 = 1.0f;\n    float _12460 = 1.0f;\n    float _12461 = 1.0f;\n    float _12462 = 0.0f;\n    float _12463 = 0.0f;\n    float _12464 = 0.0f;\n    float _12465 = 0.0f;\n    float _12467 = 1.0f;\n    bool _12468 = false;\n    float3 _12469 = 0.0f.xxx;\n    float _12470 = 1.0f;\n    float _12471 = 1.0f;\n    float _12472 = 1.0f;\n    float _12473 = 0.0f;\n    float _12474 = 0.0f;\n    float3 _12475 = float3(1.0f, 0.0f, 0.0f);\n    float3 _12476 = float3(0.0f, 0.0f, 1.0f);\n    float _12477 = 1.0f;\n    float _12478 = 1.0f;\n    bool _12479 = false;\n    float _12480 = 0.0f;\n    float3 _12481 = float3(1.0f, 0.0f, 0.0f);\n    float _12482 = 0.0f;\n    float _12483 = 0.0f;\n    float3 _12484 = 1.0f.xxx;\n    float _12485 = 0.0f;\n    float _6305 = clamp(s.specular, 0.0f, 1.0f);\n    float _6309 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6314 = (_6305 != 1.0f) || (_6309 != 1.5f);\n    bool _6322;\n    if (!_6314)\n    {\n        _6322 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6322 = _6314;\n    }\n    if (_6322)\n    {\n        float _6330 = (_6309 - 1.0f) / (_6309 + 1.0f);\n        f0 = lerp(min((_6330 * _6330).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6305, s.albedo, metallic.xxx);\n        _12459 = lerp(_6305, 1.0f, metallic);\n        _12458 = true;\n    }\n    float _6357 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6357 > 0.0f)\n    {\n        float _6365 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _12462 = _6357;\n        _12463 = _6365;\n        float _6372 = _6365 * _6365;\n        _12464 = _6372;\n        _12465 = _6372 * _6372;\n        float _6384 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _12467 = _6384;\n        _12460 = 1.0f - (_6357 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6384, 0.0f, 1.0f), 5.0f))));\n        _12458 = true;\n    }\n    float3 _6403 = max(s.sheen_color, 0.0f.xxx);\n    float _6412 = max(_6403.x, max(_6403.y, _6403.z));\n    if (_6412 > 0.0f)\n    {\n        float _6420 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _12468 = true;\n        _12469 = _6403;\n        _12470 = _6420;\n        _12471 = _6420 * _6420;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6420;\n        float _6437 = fa_sheen_albedo(param, param_1);\n        _12473 = _6437;\n        _12472 = 1.0f - min(_6412 * _6437, 1.0f);\n        _12458 = true;\n    }\n    _12461 = _12460 * _12472;\n    float _6456 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6456 != 0.0f)\n    {\n        float3 _6471 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6471;\n        if (dot(_6471, _6471) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6483 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6483.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6483.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6483.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6487 = t;\n        float3 _6488 = normalize(_6487);\n        t = _6488;\n        float3 _6513 = normalize((_6488 * cos(s.anisotropy_rotation)) + ((cross(n, _6488) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _12475 = _6513;\n        _12476 = cross(n, _6513);\n        float _6523 = roughness * roughness;\n        float _6529 = lerp(_6523, 1.0f, _6456 * _6456);\n        bool _6531 = _6456 > 0.0f;\n        _12477 = _6531 ? _6529 : _6523;\n        _12478 = _6531 ? _6523 : _6529;\n        _12474 = _6456;\n        _12458 = true;\n    }\n    float _6548 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6548 > 0.0f)\n    {\n        float3 _6563 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6563;\n        if (dot(_6563, _6563) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6574 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6574.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6574.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6574.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6578 = t_1;\n        float3 _6579 = normalize(_6578);\n        t_1 = _6579;\n        float3 _6588 = cross(n, _6579) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _12481 = normalize((t_1 * s.hair_flow.x) + (_6588 * s.hair_flow.y));\n        }\n        else\n        {\n            _12481 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6588 * sin(s.anisotropy_rotation)));\n        }\n        _12479 = true;\n        _12480 = _6548;\n        _12482 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _12483 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _12484 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _12485 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6548;\n        _12458 = true;\n    }\n    FaLayers _12514 = { _12458, _12459, _12460, _12461, _12462, _12463, _12464, _12465, i.world_normal, _12467, _12468, _12469, _12470, _12471, _12472, _12473, _12474, _12475, _12476, _12477, _12478, _12479, _12480, _12481, _12482, _12483, _12484, _12485 };\n    return _12514;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6111 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6114 = _6111.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6114 * _6114, exp2((-9.27999973297119140625f) * ndv)) * _6114) + _6111.y)) + _6111.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5692 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5699 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5706 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5712 = dot(bx.xyz, d);\n    float _5716 = dot(by.xyz, d);\n    float _5720 = dot(bz.xyz, d);\n    float _5726;\n    if (_5712 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5726 = (1.0f - _5692) / _5712;\n    }\n    else\n    {\n        float _5740;\n        if (_5712 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5740 = ((-1.0f) - _5692) / _5712;\n        }\n        else\n        {\n            _5740 = 1000000015047466219876688855040.0f;\n        }\n        _5726 = _5740;\n    }\n    float tx = _5726;\n    float _5757;\n    if (_5716 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5757 = (1.0f - _5699) / _5716;\n    }\n    else\n    {\n        float _5770;\n        if (_5716 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5770 = ((-1.0f) - _5699) / _5716;\n        }\n        else\n        {\n            _5770 = 1000000015047466219876688855040.0f;\n        }\n        _5757 = _5770;\n    }\n    float ty = _5757;\n    float _5786;\n    if (_5720 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5786 = (1.0f - _5706) / _5720;\n    }\n    else\n    {\n        float _5799;\n        if (_5720 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5799 = ((-1.0f) - _5706) / _5720;\n        }\n        else\n        {\n            _5799 = 1000000015047466219876688855040.0f;\n        }\n        _5786 = _5799;\n    }\n    float _5811 = tx;\n    float _5814 = (_5811 > 0.0f) ? _5811 : 1000000015047466219876688855040.0f;\n    tx = _5814;\n    float _5815 = ty;\n    float _5818 = (_5815 > 0.0f) ? _5815 : 1000000015047466219876688855040.0f;\n    ty = _5818;\n    float _5828 = min(_5814, min(_5818, (_5786 > 0.0f) ? _5786 : 1000000015047466219876688855040.0f));\n    if (_5828 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _5844 = (fa_world_pos + (d * _5828)) - posw.xyz;\n    float3 _5849;\n    if (dot(_5844, _5844) > 1.0000000133514319600180897396058e-10f)\n    {\n        _5849 = normalize(_5844);\n    }\n    else\n    {\n        _5849 = d;\n    }\n    return _5849;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5558;\n    if (lv == 0)\n    {\n        _5558 = 0.0f;\n    }\n    else\n    {\n        _5558 = res + 2.0f;\n    }\n    float _5568;\n    if (lv == 0)\n    {\n        _5568 = 0.0f;\n    }\n    else\n    {\n        _5568 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5558, _5568)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5614;\n    if (res > 64.5f)\n    {\n        _5614 = 5.0f;\n    }\n    else\n    {\n        _5614 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5629 = clamp(rough, 0.0f, 1.0f) * (_5614 - 1.0f);\n    int _5636 = int(min(floor(_5629), _5614 - 2.0f));\n    float _5641 = _5629 - float(_5636);\n    float3 param = d;\n    float2 _5645 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5636;\n    float2 param_4 = _5645;\n    float3 _5655 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5641 < 0.00200000009499490261077880859375f)\n    {\n        return _5655;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5636 + 1;\n    float2 param_8 = _5645;\n    return lerp(_5655, fa_probe_level(param_5, param_6, param_7, param_8), _5641.xxx);\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_756_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _5875 = (1.0f - _756_fa_rpa_tile.w) - _756_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _5879 = _5875 > 0.0005000000237487256526947021484375f;\n    bool _5885;\n    if (_5879)\n    {\n        _5885 = _756_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _5885 = _5879;\n    }\n    if (_5885)\n    {\n        float _5891 = rough * rough;\n        float _5920 = 0.60000002384185791015625f * _5891;\n        outc = lerp(lerp(_756_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_756_fa_env_horizon.xyz, _756_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _5891)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _5920, 0.0500000007450580596923828125f + _5920, d.y).xxx), ((_756_fa_env_sky.xyz + _756_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_5891 * 0.60000002384185791015625f).xxx) * _5875;\n    }\n    float4 _5985;\n    float4 _6006;\n    float4 _6020;\n    float4 _6034;\n    float4 _6048;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _756_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _5875;\n        bool _5975;\n        if (_5879)\n        {\n            _5975 = _756_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5975 = _5879;\n        }\n        bool run = _5975;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5985 = _756_fa_rpa_tile;\n            }\n            else\n            {\n                _5985 = _756_fa_rpb_tile;\n            }\n            origin = _5985.xy;\n            res = _5985.z;\n            wgt = _5985.w;\n            run = _5985.w > 0.0f;\n            if (t == 1)\n            {\n                _6006 = _756_fa_rpa_pos;\n            }\n            else\n            {\n                _6006 = _756_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6020 = _756_fa_rpa_bx;\n            }\n            else\n            {\n                _6020 = _756_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6034 = _756_fa_rpa_by;\n            }\n            else\n            {\n                _6034 = _756_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6048 = _756_fa_rpa_bz;\n            }\n            else\n            {\n                _6048 = _756_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6006;\n                float4 param_2 = _6020;\n                float4 param_3 = _6034;\n                float4 param_4 = _6048;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _6667 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6667, _6667) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_6667), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _6695;\n            if (L.aniso >= 0.0f)\n            {\n                _6695 = L.b;\n            }\n            else\n            {\n                _6695 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_6695, v), _6695), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _6726 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _6726.x) + (L.f90.xxx * _6726.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6796 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6796.x) + _6796.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6857 = clamp(s.metallic, 0.0f, 1.0f);\n    float _6861 = clamp(s.roughness, 0.0500000007450580596923828125f, 1.0f);\n    float3 _6872 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    float3 param_2 = _6872;\n    float3 param_3 = i.view_dir;\n    float param_4 = _6857;\n    float param_5 = _6861;\n    float3 param_6 = lerp(0.039999999105930328369140625f.xxx, s.albedo, _6857.xxx);\n    FaLayers _6889 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6889;\n    float3 param_8 = _6872;\n    float3 param_9 = i.view_dir;\n    float3 param_10 = param_6;\n    float param_11 = _6861;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nfloat3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0f;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7600 = fa_light_unshadowed(param, param_1);\n        float _7608 = dot(_7600.color, float3(0.2989999949932098388671875f, 0.58700001239776611328125f, 0.114000000059604644775390625f));\n        if (_7608 > bestPower)\n        {\n            bestPower = _7608;\n            best = n;\n        }\n    }\n    float3 lit = (_756_fa_ambient.xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7637 = fa_light(param_2, param_3);\n        float _7645;\n        if (dot(s.normal, _7637.direction) > 0.5f)\n        {\n            _7645 = 1.0f;\n        }\n        else\n        {\n            _7645 = _7651_dark;\n        }\n        lit += ((s.albedo * _7637.color) * _7645);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * _7651_skyAmount);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2432_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2432_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4716 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4719;\n            if (_4716 == 0)\n            {\n                _4719 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4727;\n                if (_4716 == 1)\n                {\n                    _4727 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4735;\n                    if (_4716 == 2)\n                    {\n                        _4735 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4743;\n                        if (_4716 == 3)\n                        {\n                            _4743 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4753 = (_4716 == 4).xxx;\n                            _4743 = float3(_4753.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4753.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4753.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4735 = _4743;\n                    }\n                    _4727 = _4735;\n                }\n                _4719 = _4727;\n            }\n            paint = lerp(_4719, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4775 = int(_2432_fa_shadow_cfg.x + 0.5f);\n    float _4785 = dot(world - _2432_fa_shadow_eye.xyz, _2432_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4788 = _4775 > 0;\n    bool _4797;\n    if (_4788)\n    {\n        int param = _4775 - 1;\n        _4797 = _4785 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4797 = _4788;\n    }\n    if (_4797)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4801 = _4775 > 1;\n        bool _4808;\n        if (_4801)\n        {\n            _4808 = _4785 > _2432_fa_shadow_split.x;\n        }\n        else\n        {\n            _4808 = _4801;\n        }\n        if (_4808)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4812 = _4775 > 2;\n        bool _4819;\n        if (_4812)\n        {\n            _4819 = _4785 > _2432_fa_shadow_split.y;\n        }\n        else\n        {\n            _4819 = _4812;\n        }\n        if (_4819)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4823 = _4775 > 3;\n        bool _4830;\n        if (_4823)\n        {\n            _4830 = _4785 > _2432_fa_shadow_split.z;\n        }\n        else\n        {\n            _4830 = _4823;\n        }\n        if (_4830)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_756_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _10969 = int(fa_pv_info.x + 0.5f);\n    float3 _10973;\n    if (_10969 == 0)\n    {\n        _10973 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _10980;\n        if (_10969 == 1)\n        {\n            _10980 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _10990 = (_10969 == 2).xxx;\n            _10980 = float3(_10990.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _10990.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _10990.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _10973 = _10980;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _10973 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8139 = int2(frag) & int2(3, 3);\n    int _8142 = _8139.x;\n    int _8145 = _8139.y;\n    int _8146 = _8145 & 1;\n    int _8159 = _8145 >> 1;\n    return (float((4 * ((2 * ((_8142 & 1) ^ _8146)) + _8146)) + ((2 * ((_8142 >> 1) ^ _8159)) + _8159)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8182 = _756_fa_retro.z > 0.5f;\n    if (_8182)\n    {\n        float3 param = c;\n        float3 _8187 = fa_linear_to_srgb(param);\n        c = _8187;\n    }\n    float _8192 = exp2(_756_fa_retro.x) - 1.0f;\n    float _8197;\n    if (_756_fa_retro.y > 0.5f)\n    {\n        float _8207;\n        if (gl_FragCoord.x >= _756_fa_stereo_px.x)\n        {\n            _8207 = _756_fa_stereo_px.x;\n        }\n        else\n        {\n            _8207 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8207, 0.0f);\n        _8197 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8197 = 0.5f;\n    }\n    c = floor((c * _8192) + _8197.xxx) / _8192.xxx;\n    if (_8182)\n    {\n        float3 param_2 = c;\n        float3 _8237 = fa_srgb_to_linear(param_2);\n        c = _8237;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _12176 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12176 = -_12176;\n    }\n    float2 param = fa_uv;\n    float2 _11708 = fa_retro_uv(param);\n    bool _11715 = _756_fa_stereo_px.x > 0.0f;\n    bool _11723;\n    if (_11715)\n    {\n        _11723 = gl_FragCoord.x >= _756_fa_stereo_px.x;\n    }\n    else\n    {\n        _11723 = _11715;\n    }\n    float4 _11724;\n    if (_11723)\n    {\n        _11724 = _756_fa_camera_pos_r;\n    }\n    else\n    {\n        _11724 = _756_fa_camera_pos;\n    }\n    float3 _11736 = normalize(_11724.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _12189 = { fa_world_pos, _12176, fa_world_tangent, _11708, fa_vertex_color, _11736, gl_FrontFacing };\n    SurfaceInput param_2 = _12189;\n    Surface _11744 = fa_standard_surface(param_2);\n    float3 _12207 = _11744.albedo;\n    float _12208 = _11744.alpha;\n    float3 _12209 = _11744.normal;\n    float _12210 = _11744.metallic;\n    float _12211 = _11744.roughness;\n    float _12212 = _11744.occlusion;\n    float3 _12213 = _11744.emission;\n    float _12214 = _11744.clearcoat;\n    float _12215 = _11744.clearcoat_roughness;\n    float3 _12216 = _11744.sheen_color;\n    float _12217 = _11744.sheen_roughness;\n    float _12218 = _11744.anisotropy;\n    float _12219 = _11744.anisotropy_rotation;\n    float _12220 = _11744.specular;\n    float _12221 = _11744.ior;\n    float3 _12222 = _11744.specular_color;\n    float _12223 = _11744.transmission;\n    float _12224 = _11744.thickness;\n    float3 _12225 = _11744.attenuation_color;\n    float _12226 = _11744.attenuation_distance;\n    float _12227 = _11744.hair;\n    float _12228 = _11744.hair_shift;\n    float _12229 = _11744.hair_secondary_shift;\n    float3 _12230 = _11744.hair_secondary_color;\n    float _12231 = _11744.hair_wrap;\n    float2 _12232 = _11744.hair_flow;\n    SurfaceInput _12197 = { fa_world_pos, _12176, fa_world_tangent, _11708, fa_vertex_color, _11736, gl_FrontFacing };\n    SurfaceInput param_3 = _12197;\n    Surface param_4 = _11744;\n    surface(param_3, param_4);\n    _12207 = param_4.albedo;\n    _12208 = param_4.alpha;\n    _12209 = param_4.normal;\n    _12210 = param_4.metallic;\n    _12211 = param_4.roughness;\n    _12212 = param_4.occlusion;\n    _12213 = param_4.emission;\n    _12214 = param_4.clearcoat;\n    _12215 = param_4.clearcoat_roughness;\n    _12216 = param_4.sheen_color;\n    _12217 = param_4.sheen_roughness;\n    _12218 = param_4.anisotropy;\n    _12219 = param_4.anisotropy_rotation;\n    _12220 = param_4.specular;\n    _12221 = param_4.ior;\n    _12222 = param_4.specular_color;\n    _12223 = param_4.transmission;\n    _12224 = param_4.thickness;\n    _12225 = param_4.attenuation_color;\n    _12226 = param_4.attenuation_distance;\n    _12227 = param_4.hair;\n    _12228 = param_4.hair_shift;\n    _12229 = param_4.hair_secondary_shift;\n    _12230 = param_4.hair_secondary_color;\n    _12231 = param_4.hair_wrap;\n    _12232 = param_4.hair_flow;\n    if (_756_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _12338 = { _12207, _12208, _12209, _12210, _12211, _12212, _12213, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232 };\n        Surface param_6 = _12338;\n        fa_ground_blend(param_5, param_6);\n        _12207 = param_6.albedo;\n        _12208 = param_6.alpha;\n        _12209 = param_6.normal;\n        _12210 = param_6.metallic;\n        _12211 = param_6.roughness;\n        _12212 = param_6.occlusion;\n        _12213 = param_6.emission;\n        _12214 = param_6.clearcoat;\n        _12215 = param_6.clearcoat_roughness;\n        _12216 = param_6.sheen_color;\n        _12217 = param_6.sheen_roughness;\n        _12218 = param_6.anisotropy;\n        _12219 = param_6.anisotropy_rotation;\n        _12220 = param_6.specular;\n        _12221 = param_6.ior;\n        _12222 = param_6.specular_color;\n        _12223 = param_6.transmission;\n        _12224 = param_6.thickness;\n        _12225 = param_6.attenuation_color;\n        _12226 = param_6.attenuation_distance;\n        _12227 = param_6.hair;\n        _12228 = param_6.hair_shift;\n        _12229 = param_6.hair_secondary_shift;\n        _12230 = param_6.hair_secondary_color;\n        _12231 = param_6.hair_wrap;\n        _12232 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _12176;\n    float3 param_9 = _12207;\n    float3 param_10 = _12209;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12207 = param_9;\n    _12209 = param_10;\n    if (_756_fa_emissive.w < 0.5f)\n    {\n        Surface _12391 = { _12207, _12208, _12209, _12210, _12211, _12212, _12213, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232 };\n        Surface param_11 = _12391;\n        float3 param_12 = _12176;\n        fa_apply_weather(param_11, param_12);\n        _12207 = param_11.albedo;\n        _12208 = param_11.alpha;\n        _12209 = param_11.normal;\n        _12210 = param_11.metallic;\n        _12211 = param_11.roughness;\n        _12212 = param_11.occlusion;\n        _12213 = param_11.emission;\n        _12214 = param_11.clearcoat;\n        _12215 = param_11.clearcoat_roughness;\n        _12216 = param_11.sheen_color;\n        _12217 = param_11.sheen_roughness;\n        _12218 = param_11.anisotropy;\n        _12219 = param_11.anisotropy_rotation;\n        _12220 = param_11.specular;\n        _12221 = param_11.ior;\n        _12222 = param_11.specular_color;\n        _12223 = param_11.transmission;\n        _12224 = param_11.thickness;\n        _12225 = param_11.attenuation_color;\n        _12226 = param_11.attenuation_distance;\n        _12227 = param_11.hair;\n        _12228 = param_11.hair_shift;\n        _12229 = param_11.hair_secondary_shift;\n        _12230 = param_11.hair_secondary_color;\n        _12231 = param_11.hair_wrap;\n        _12232 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_756_fa_emissive.w > 0.5f)\n    {\n        result = _12207;\n    }\n    else\n    {\n        float3 _11807 = _12209;\n        float3 _11808 = normalize(_11807);\n        bool _11814 = _756_fa_pv.y > 0.5f;\n        bool _11820;\n        if (_11814)\n        {\n            _11820 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _11820 = _11814;\n        }\n        if (_11820)\n        {\n            float3 param_13 = _11808;\n            float3 param_14 = _11736;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12209 = _11808;\n        SurfaceInput _12205 = { fa_world_pos, _12176, fa_world_tangent, _11708, fa_vertex_color, _11736, gl_FrontFacing };\n        SurfaceInput param_15 = _12205;\n        Surface _12444 = { _12207, _12208, _11808, _12210, _12211, _12212, _12213, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232 };\n        Surface param_16 = _12444;\n        float3 _11835 = lighting(param_15, param_16);\n        result = _11835;\n    }\n    float3 _11839 = result;\n    float3 _11840 = _11839 + _12213;\n    result = _11840;\n    float3 param_17 = _11840;\n    float3 param_18 = fa_world_pos;\n    float3 _11846 = fa_shadow_debug(param_17, param_18);\n    result = _11846;\n    float3 param_19 = _11846;\n    result = fa_pv_debug(param_19);\n    bool _11852 = _756_fa_fog.w > 0.0f;\n    bool _11859;\n    if (!_11852)\n    {\n        _11859 = _756_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11859 = _11852;\n    }\n    if (_11859)\n    {\n        bool _11875;\n        if (_11715)\n        {\n            _11875 = gl_FragCoord.x >= _756_fa_stereo_px.x;\n        }\n        else\n        {\n            _11875 = _11715;\n        }\n        float4 _11876;\n        if (_11875)\n        {\n            _11876 = _756_fa_camera_pos_r;\n        }\n        else\n        {\n            _11876 = _756_fa_camera_pos;\n        }\n        float3 _11886 = fa_world_pos - _11876.xyz;\n        float _11892 = dot(_11886, _756_fa_fog_c.xyz);\n        bool _11896 = _756_fa_fog_c.w > 0.5f;\n        float _11897;\n        if (_11896)\n        {\n            _11897 = _11892;\n        }\n        else\n        {\n            _11897 = length(_11886);\n        }\n        float _11909 = _11897 - _756_fa_fog_b.x;\n        if (_11909 > 0.0f)\n        {\n            float _11918 = _756_fa_fog.w * _11909;\n            float tau = _11918 * _11918;\n            if (_756_fa_fog_b.y > 0.0f)\n            {\n                float _11934;\n                if (_11896)\n                {\n                    _11934 = fa_world_pos.y - (_756_fa_fog_c.y * _11892);\n                }\n                else\n                {\n                    bool _11954;\n                    if (_11715)\n                    {\n                        _11954 = gl_FragCoord.x >= _756_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11954 = _11715;\n                    }\n                    float4 _11955;\n                    if (_11954)\n                    {\n                        _11955 = _756_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11955 = _756_fa_camera_pos;\n                    }\n                    _11934 = _11955.y;\n                }\n                float _11974 = lerp(_11934, fa_world_pos.y, clamp(_756_fa_fog_b.x / _11897, 0.0f, 1.0f));\n                float _11978 = fa_world_pos.y - _11974;\n                float _11983 = _11974 - _756_fa_fog_b.z;\n                float _11988 = fa_world_pos.y - _756_fa_fog_b.z;\n                bool _11991 = _11983 <= 0.0f;\n                bool _11992 = !_11991;\n                bool _11998;\n                if (_11992)\n                {\n                    _11998 = _756_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11998 = _11991;\n                }\n                float _11999;\n                if (_11998)\n                {\n                    _11999 = _756_fa_fog_b.y;\n                }\n                else\n                {\n                    _11999 = _756_fa_fog_b.y * exp(-min(_756_fa_fog_b.w * _11983, 80.0f));\n                }\n                bool _12026;\n                if (_11992)\n                {\n                    _12026 = _756_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12026 = _11991;\n                }\n                float _12027;\n                if (_12026)\n                {\n                    _12027 = _756_fa_fog_b.y * _11983;\n                }\n                else\n                {\n                    _12027 = (_756_fa_fog_b.y * (1.0f - exp(-min(_756_fa_fog_b.w * _11983, 80.0f)))) / _756_fa_fog_b.w;\n                }\n                bool _12052 = _11988 <= 0.0f;\n                bool _12059;\n                if (!_12052)\n                {\n                    _12059 = _756_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12059 = _12052;\n                }\n                float _12060;\n                if (_12059)\n                {\n                    _12060 = _756_fa_fog_b.y * _11988;\n                }\n                else\n                {\n                    _12060 = (_756_fa_fog_b.y * (1.0f - exp(-min(_756_fa_fog_b.w * _11988, 80.0f)))) / _756_fa_fog_b.w;\n                }\n                float _12087;\n                if (abs(_11978) < 0.001000000047497451305389404296875f)\n                {\n                    _12087 = _11999;\n                }\n                else\n                {\n                    _12087 = (_12060 - _12027) / _11978;\n                }\n                tau += (_11909 * max(_12087, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_756_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11897 - _756_fa_retro_b.x) / max(_756_fa_retro_b.y - _756_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _756_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _12135 = fa_tr_blend;\n    float _12139 = max(_12135, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _12139;\n    if (_12139 > 0.0f)\n    {\n        float _12145 = 1.0f - fa_tr_blend;\n        result /= _12145.xxx;\n        _12208 *= _12145;\n    }\n    if (_756_fa_retro.x > 0.0f)\n    {\n        float3 param_20 = result;\n        float3 _12162 = fa_retro_depth(param_20);\n        result = _12162;\n    }\n    fa_frag_color = float4(result, _12208);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_756",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7651",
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
            "inst_name": "_756",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7651",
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
            "inst_name": "_756",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7651",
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
            "inst_name": "_756",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2432",
            "hlsl_register_b_n": 7
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_7651",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _663_fa_camera_pos : packoffset(c0);\n    float4 _663_fa_ambient : packoffset(c1);\n    float4 _663_fa_base_color : packoffset(c2);\n    float4 _663_fa_emissive : packoffset(c3);\n    float4 _663_fa_model_emissive : packoffset(c4);\n    float4 _663_fa_pbr : packoffset(c5);\n    float4 _663_fa_maps : packoffset(c6);\n    float4 _663_fa_fog : packoffset(c7);\n    float4 _663_fa_fog_b : packoffset(c8);\n    float4 _663_fa_fog_c : packoffset(c9);\n    float4 _663_fa_counts : packoffset(c10);\n    float4 _663_fa_env_sky : packoffset(c11);\n    float4 _663_fa_env_horizon : packoffset(c12);\n    float4 _663_fa_time : packoffset(c13);\n    float4 _663_fa_cl_vpx : packoffset(c14);\n    float4 _663_fa_cl_vpy : packoffset(c15);\n    float4 _663_fa_cl_vpw : packoffset(c16);\n    float4 _663_fa_cl_fwd : packoffset(c17);\n    float4 _663_fa_cl_grid : packoffset(c18);\n    float4 _663_fa_cl_info : packoffset(c19);\n    float4 _663_fa_layers_a : packoffset(c20);\n    float4 _663_fa_layers_b : packoffset(c21);\n    float4 _663_fa_layers_c : packoffset(c22);\n    float4 _663_fa_layers_d : packoffset(c23);\n    float4 _663_fa_ct_a : packoffset(c24);\n    float4 _663_fa_ct_b : packoffset(c25);\n    float4 _663_fa_ct_vpx : packoffset(c26);\n    float4 _663_fa_ct_vpy : packoffset(c27);\n    float4 _663_fa_ct_vpw : packoffset(c28);\n    float4 _663_fa_ct_fwd : packoffset(c29);\n    float4 _663_fa_tr_a : packoffset(c30);\n    float4 _663_fa_tr_b : packoffset(c31);\n    float4 _663_fa_probe_sh[9] : packoffset(c32);\n    float4 _663_fa_atlas : packoffset(c41);\n    float4 _663_fa_rpa_tile : packoffset(c42);\n    float4 _663_fa_rpa_pos : packoffset(c43);\n    float4 _663_fa_rpa_bx : packoffset(c44);\n    float4 _663_fa_rpa_by : packoffset(c45);\n    float4 _663_fa_rpa_bz : packoffset(c46);\n    float4 _663_fa_rpb_tile : packoffset(c47);\n    float4 _663_fa_rpb_pos : packoffset(c48);\n    float4 _663_fa_rpb_bx : packoffset(c49);\n    float4 _663_fa_rpb_by : packoffset(c50);\n    float4 _663_fa_rpb_bz : packoffset(c51);\n    float4 _663_fa_gi : packoffset(c52);\n    float4 _663_fa_gi_px : packoffset(c53);\n    float4 _663_fa_pv : packoffset(c54);\n    float4 _663_fa_retro : packoffset(c55);\n    float4 _663_fa_retro_b : packoffset(c56);\n    float4 _663_fa_layers_e : packoffset(c57);\n    float4 _663_fa_layers_f : packoffset(c58);\n    float4 _663_fa_leaf_a : packoffset(c59);\n    float4 _663_fa_leaf_b : packoffset(c60);\n    float4 _663_fa_weather : packoffset(c61);\n    float4 _663_fa_weather2 : packoffset(c62);\n    float4 _663_fa_vt[5] : packoffset(c63);\n    float4 _663_fa_weather3 : packoffset(c68);\n    float4 _663_fa_weather4 : packoffset(c69);\n    float4 _663_fa_camera_pos_r : packoffset(c70);\n    float4 _663_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _669;\n    if (_663_fa_retro_b.z > 0.5f)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0f)\n    {\n        _201 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    float4 _220 = fa_vt_texel(param);\n    float2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    float2 _246 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _249 = frac(uv);\n    float2 _264 = min(floor((_249 * _246) * 0.0078125f.xx), ceil(_246 * 0.0078125f.xx) - 1.0f.xx);\n    int _280 = (int(_225.x) + (int(_264.y) * int(_225.y))) + int(_264.x);\n    int param_1 = (_213 + 8) + (_280 >> 2);\n    float4 _289 = fa_vt_texel(param_1);\n    int _293 = _280 & 3;\n    float _297;\n    if (_293 == 0)\n    {\n        _297 = _289.x;\n    }\n    else\n    {\n        float _305;\n        if (_293 == 1)\n        {\n            _305 = _289.y;\n        }\n        else\n        {\n            float _313;\n            if (_293 == 2)\n            {\n                _313 = _289.z;\n            }\n            else\n            {\n                _313 = _289.w;\n            }\n            _305 = _313;\n        }\n        _297 = _305;\n    }\n    float _327 = max(_297 - 1.0f, 0.0f);\n    float _332 = floor(_327 * 0.000244140625f);\n    float _337 = _327 - (_332 * 4096.0f);\n    float _342 = floor(_337 * 0.015625f);\n    int _352 = int(_332);\n    float2 _363 = float2(max((int2(info.yz + 0.5f.xx) >> _352.xx), int2(1, 1)));\n    return float4((((float2(_337 - (_342 * 64.0f), _342) * 136.0f) + 4.0f.xx) + clamp((_249 * _363) - (min(float2(int2(_264 + 0.5f.xx) >> max((_352 - level), 0).xx), ceil(_363 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _363 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _423 = dx * info.yz;\n    float2 _428 = dy * info.yz;\n    float _432 = dot(_423, _423);\n    float _436 = dot(_428, _428);\n    float _458 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _468 = clamp((0.5f * log2(max(max(min(_432, _436), max(_432, _436) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _458);\n    float _471 = floor(_468);\n    weight = _468 - _471;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_471);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_471 + 1.0f, _458));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _498 = dx * tap.zw;\n    float2 _503 = dy * tap.zw;\n    float _511 = max(length(_498), length(_503)) * side;\n    float _515;\n    if (_511 > 4.0f)\n    {\n        _515 = 4.0f / _511;\n    }\n    else\n    {\n        _515 = 1.0f;\n    }\n    return float4(_498 * _515, _503 * _515);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _557 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _563 = min(_557, 128.0f.xx - _557);\n    float3 _578 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _588 = (min(_563.x, _563.y) < 2.0f).xxx;\n    return float4(float3(_588.x ? 0.0f.xxx.x : _578.x, _588.y ? 0.0f.xxx.y : _578.y, _588.z ? 0.0f.xxx.z : _578.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _696 = ddx(i.uv);\n    float2 _700 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_663_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _663_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _696;\n        float2 param_3 = _700;\n        float param_4 = _663_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _696;\n        float2 param_9 = _700;\n        float4 param_10 = param_5;\n        float param_11 = _663_fa_vt[0].w;\n        float4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _696;\n        float2 param_13 = _700;\n        float4 param_14 = param_6;\n        float param_15 = _663_fa_vt[0].w;\n        float4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _742.xy, _742.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _753.xy, _753.zw), param_7.xxxx);\n        if (_663_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _663_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    float param_19 = _663_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _812 = fa_tex_fix(param_21, param_22);\n    float4 _1972 = base_t;\n    _1972.x = _812.x;\n    _1972.y = _812.y;\n    _1972.z = _812.z;\n    base_t = _1972;\n    float4 _827 = (_1972 * _663_fa_base_color) * i.vertex_color;\n    float3 _1904 = i.world_normal;\n    float2 _1927 = 0.0f.xx;\n    if (_663_fa_maps.z > 0.5f)\n    {\n        float2 _849 = ddx(i.uv);\n        float2 _853 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_663_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _663_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _849;\n            float2 param_26 = _853;\n            float param_27 = _663_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _849;\n            float2 param_32 = _853;\n            float4 param_33 = param_28;\n            float param_34 = _663_fa_vt[1].w;\n            float4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _849;\n            float2 param_36 = _853;\n            float4 param_37 = param_29;\n            float param_38 = _663_fa_vt[1].w;\n            float4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _892.xy, _892.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _903.xy, _903.zw), param_30.xxxx);\n            if (_663_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _663_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n        }\n        float param_42 = _663_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _962 = fa_tex_fix(param_44, param_45);\n        float3 m = (_962 * 2.0f) - 1.0f.xxx;\n        bool _969 = _663_fa_layers_f.w > 0.5f;\n        bool _976;\n        if (_969)\n        {\n            _976 = _663_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1927 = m.xy;\n        }\n        else\n        {\n            float3 _985 = m;\n            float2 _987 = _985.xy * _663_fa_maps.x;\n            float3 _1981 = _985;\n            _1981.x = _987.x;\n            _1981.y = _987.y;\n            m = _1981;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1981;\n            _1904 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1001 = ddx(i.uv);\n    float2 _1005 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_663_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _663_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1001;\n        float2 param_51 = _1005;\n        float param_52 = _663_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1001;\n        float2 param_57 = _1005;\n        float4 param_58 = param_53;\n        float param_59 = _663_fa_vt[2].w;\n        float4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1001;\n        float2 param_61 = _1005;\n        float4 param_62 = param_54;\n        float param_63 = _663_fa_vt[2].w;\n        float4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1044.xy, _1044.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1055.xy, _1055.zw), param_55.xxxx);\n        if (_663_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _663_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    float param_67 = _663_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1113 = fa_tex_fix(param_69, param_70);\n    float4 _1985 = mrt;\n    _1985.x = _1113.x;\n    _1985.y = _1113.y;\n    _1985.z = _1113.z;\n    mrt = _1985;\n    float2 _1139 = ddx(i.uv);\n    float2 _1143 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_663_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _663_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1139;\n        float2 param_74 = _1143;\n        float param_75 = _663_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1139;\n        float2 param_80 = _1143;\n        float4 param_81 = param_76;\n        float param_82 = _663_fa_vt[3].w;\n        float4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1139;\n        float2 param_84 = _1143;\n        float4 param_85 = param_77;\n        float param_86 = _663_fa_vt[3].w;\n        float4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1182.xy, _1182.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1193.xy, _1193.zw), param_78.xxxx);\n        if (_663_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _663_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    float param_90 = _663_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1253 = fa_tex_fix(param_92, param_93);\n    float2 _1265 = ddx(i.uv);\n    float2 _1269 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_663_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _663_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1265;\n        float2 param_97 = _1269;\n        float param_98 = _663_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1265;\n        float2 param_103 = _1269;\n        float4 param_104 = param_99;\n        float param_105 = _663_fa_vt[4].w;\n        float4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1265;\n        float2 param_107 = _1269;\n        float4 param_108 = param_100;\n        float param_109 = _663_fa_vt[4].w;\n        float4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1308.xy, _1308.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1319.xy, _1319.zw), param_101.xxxx);\n        if (_663_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _663_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _663_fa_env_horizon.w);\n    }\n    if (_663_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _663_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1389 = fa_tex_fix(param_115, param_116);\n    float _1909 = _663_fa_layers_a.x;\n    float _1910 = _663_fa_layers_a.y;\n    float _1913 = _663_fa_layers_a.z;\n    float _1912 = _663_fa_layers_b.w;\n    float _1915 = _663_fa_layers_c.x;\n    if (_663_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_663_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1909 *= _1253.y;\n            _1910 *= _1253.z;\n            _1912 *= occ_t.w;\n        }\n        if (_663_fa_layers_c.z > 1.5f)\n        {\n            _1913 *= mrt.x;\n            _1915 *= mrt.w;\n        }\n    }\n    Surface _1954 = { _827.xyz, _827.w, _1904, clamp(_663_fa_pbr.x * _1113.z, 0.0f, 1.0f), clamp(_663_fa_pbr.y * _1113.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_663_fa_maps.y * (_1253.x - 1.0f)), _663_fa_emissive.xyz + (_663_fa_model_emissive.xyz * _1389), _1909, _1910, _663_fa_layers_b.xyz, _1912, _1913, _663_fa_layers_a.w, _1915, _663_fa_layers_c.y, _663_fa_layers_d.xyz, _663_fa_tr_a.x, _663_fa_tr_a.y, _663_fa_tr_b.xyz, _663_fa_tr_a.z, _663_fa_layers_e.x, _663_fa_layers_e.y, _663_fa_layers_e.z, _663_fa_layers_f.xyz, _663_fa_layers_e.w, _1927 };\n    return _1954;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1775 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1775 = -_1775;\n    }\n    float2 param = fa_uv;\n    float2 _1557 = fa_retro_uv(param);\n    bool _1565 = _663_fa_stereo_px.x > 0.0f;\n    bool _1573;\n    if (_1565)\n    {\n        _1573 = gl_FragCoord.x >= _663_fa_stereo_px.x;\n    }\n    else\n    {\n        _1573 = _1565;\n    }\n    float4 _1574;\n    if (_1573)\n    {\n        _1574 = _663_fa_camera_pos_r;\n    }\n    else\n    {\n        _1574 = _663_fa_camera_pos;\n    }\n    float3 _1587 = normalize(_1574.xyz - fa_world_pos);\n    SurfaceInput _1788 = { fa_world_pos, _1775, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing };\n    SurfaceInput param_1 = _1788;\n    SurfaceInput _1796 = { fa_world_pos, _1775, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing };\n    SurfaceInput param_2 = _1796;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1602 = normalize(param_3.normal);\n    float3 _1617 = normalize(float3(dot(fa_pre_r0, _1602), dot(fa_pre_r1, _1602), dot(fa_pre_r2, _1602)));\n    float _1629 = _1617.z;\n    float2 e = _1617.xy / ((abs(_1617.x) + abs(_1617.y)) + abs(_1629)).xx;\n    if (_1629 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1672 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1679;\n    if (_1672)\n    {\n        _1679 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    if (_1679)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_663",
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
            "inst_name": "_663",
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
            "inst_name": "_663",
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
            "inst_name": "_663",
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
