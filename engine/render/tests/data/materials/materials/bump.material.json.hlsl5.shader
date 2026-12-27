{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "7f3b0b3d6bb5d58a4b783631f6bade96f0a022212560f4018ca1fa498a1894aa",
  "slang": "hlsl5",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _214_lift : packoffset(c0);\n    float _214_fa_pad0 : packoffset(c0.y);\n    float _214_fa_pad1 : packoffset(c0.z);\n    float _214_fa_pad2 : packoffset(c0.w);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _249 = cross(model[1].xyz, model[2].xyz);\n    float _253 = (dot(model[0].xyz, _249) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _504 = { mul(float4(position, 1.0f), model).xyz, (((_249 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _253, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _253), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _504;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _214_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _76 = _67_fa_stereo.x > 0.5f;\n    bool _86;\n    if (_76)\n    {\n        _86 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67_fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67_fa_view_proj;\n    }\n    return _88;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _105 = _67_fa_retro.x > 0.0f;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0f;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / _129.xx) * _125) + 0.5f.xx) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _153;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _337 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _508 = _337.uv;\n    VertexData param_6 = _337;\n    vertex(param_6);\n    _508 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _366 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _366;\n    float4 param_7 = _366;\n    float4 _369 = fa_retro_snap(param_7);\n    clip = _369;\n    float2 param_8 = _508;\n    float4 param_9 = _369;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_67_fa_stereo.x > 0.5f)\n    {\n        float _388 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _530 = clip;\n        inside = _530.w + (_388 * _530.x);\n        _530.x = (0.5f * _530.x) + ((0.5f * _388) * _530.w);\n        clip = _530;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7017[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _923_fa_camera_pos : packoffset(c0);\n    float4 _923_fa_ambient : packoffset(c1);\n    float4 _923_fa_base_color : packoffset(c2);\n    float4 _923_fa_emissive : packoffset(c3);\n    float4 _923_fa_model_emissive : packoffset(c4);\n    float4 _923_fa_pbr : packoffset(c5);\n    float4 _923_fa_maps : packoffset(c6);\n    float4 _923_fa_fog : packoffset(c7);\n    float4 _923_fa_fog_b : packoffset(c8);\n    float4 _923_fa_fog_c : packoffset(c9);\n    float4 _923_fa_counts : packoffset(c10);\n    float4 _923_fa_env_sky : packoffset(c11);\n    float4 _923_fa_env_horizon : packoffset(c12);\n    float4 _923_fa_time : packoffset(c13);\n    float4 _923_fa_cl_vpx : packoffset(c14);\n    float4 _923_fa_cl_vpy : packoffset(c15);\n    float4 _923_fa_cl_vpw : packoffset(c16);\n    float4 _923_fa_cl_fwd : packoffset(c17);\n    float4 _923_fa_cl_grid : packoffset(c18);\n    float4 _923_fa_cl_info : packoffset(c19);\n    float4 _923_fa_layers_a : packoffset(c20);\n    float4 _923_fa_layers_b : packoffset(c21);\n    float4 _923_fa_layers_c : packoffset(c22);\n    float4 _923_fa_layers_d : packoffset(c23);\n    float4 _923_fa_ct_a : packoffset(c24);\n    float4 _923_fa_ct_b : packoffset(c25);\n    float4 _923_fa_ct_vpx : packoffset(c26);\n    float4 _923_fa_ct_vpy : packoffset(c27);\n    float4 _923_fa_ct_vpw : packoffset(c28);\n    float4 _923_fa_ct_fwd : packoffset(c29);\n    float4 _923_fa_tr_a : packoffset(c30);\n    float4 _923_fa_tr_b : packoffset(c31);\n    float4 _923_fa_probe_sh[9] : packoffset(c32);\n    float4 _923_fa_atlas : packoffset(c41);\n    float4 _923_fa_rpa_tile : packoffset(c42);\n    float4 _923_fa_rpa_pos : packoffset(c43);\n    float4 _923_fa_rpa_bx : packoffset(c44);\n    float4 _923_fa_rpa_by : packoffset(c45);\n    float4 _923_fa_rpa_bz : packoffset(c46);\n    float4 _923_fa_rpb_tile : packoffset(c47);\n    float4 _923_fa_rpb_pos : packoffset(c48);\n    float4 _923_fa_rpb_bx : packoffset(c49);\n    float4 _923_fa_rpb_by : packoffset(c50);\n    float4 _923_fa_rpb_bz : packoffset(c51);\n    float4 _923_fa_gi : packoffset(c52);\n    float4 _923_fa_gi_px : packoffset(c53);\n    float4 _923_fa_pv : packoffset(c54);\n    float4 _923_fa_retro : packoffset(c55);\n    float4 _923_fa_retro_b : packoffset(c56);\n    float4 _923_fa_layers_e : packoffset(c57);\n    float4 _923_fa_layers_f : packoffset(c58);\n    float4 _923_fa_leaf_a : packoffset(c59);\n    float4 _923_fa_leaf_b : packoffset(c60);\n    float4 _923_fa_weather : packoffset(c61);\n    float4 _923_fa_weather2 : packoffset(c62);\n    float4 _923_fa_weather3 : packoffset(c63);\n    float4 _923_fa_weather4 : packoffset(c64);\n    float4 _923_fa_camera_pos_r : packoffset(c65);\n    float4 _923_fa_stereo_px : packoffset(c66);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2619_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2619_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2619_fa_shadow_info[4] : packoffset(c20);\n    float4 _2619_fa_shadow_split : packoffset(c24);\n    float4 _2619_fa_shadow_cfg : packoffset(c25);\n    float4 _2619_fa_shadow_bias : packoffset(c26);\n    float4 _2619_fa_shadow_eye : packoffset(c27);\n    float4 _2619_fa_shadow_fwd : packoffset(c28);\n    float4 _2619_fa_shadow_lcfg : packoffset(c29);\n    float4 _2619_fa_vsm_win[12] : packoffset(c30);\n    float4 _2619_fa_vsm_ax : packoffset(c42);\n    float4 _2619_fa_vsm_ay : packoffset(c43);\n    float4 _2619_fa_vsm_az : packoffset(c44);\n    float4 _2619_fa_vsm_sel : packoffset(c45);\n    float4 _2619_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> height : register(t6);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10301;\n    if (_923_fa_retro_b.z > 0.5f)\n    {\n        _10301 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10301 = uv;\n    }\n    return _10301;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1881 = _923_fa_cl_info.x < 0.0f;\n    bool _1888;\n    if (!_1881)\n    {\n        _1888 = _923_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1888 = _1881;\n    }\n    bool _1896;\n    if (!_1888)\n    {\n        _1896 = _923_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1896 = _1888;\n    }\n    bool _1903;\n    if (!_1896)\n    {\n        _1903 = _923_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1903 = _1896;\n    }\n    bool _1910;\n    if (!_1903)\n    {\n        _1910 = _923_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1910 = _1903;\n    }\n    if (_1910)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1920 = float4(world_pos, 1.0f);\n    float _1926 = dot(_923_fa_cl_vpw, _1920);\n    if (!(_1926 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1948 = float2(dot(_923_fa_cl_vpx, _1920), dot(_923_fa_cl_vpy, _1920)) / _1926.xx;\n    int _1952 = int(_923_fa_cl_grid.x);\n    int _1956 = int(_923_fa_cl_grid.y);\n    int param = (int(_923_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_923_fa_cl_fwd.xyz, world_pos) + _923_fa_cl_fwd.w, _923_fa_cl_grid.w) / _923_fa_cl_grid.w) * _923_fa_cl_grid.z)), 0, int(_923_fa_cl_info.y) - 1) * _1956) + clamp(int(floor(((_1948.y * 0.5f) + 0.5f) * _923_fa_cl_grid.y)), 0, _1956 - 1)) * _1952)) + clamp(int(floor(((_1948.x * 0.5f) + 0.5f) * _923_fa_cl_grid.x)), 0, _1952 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2032 = fa_cluster_texel(param);\n    return int2(int(_2032.x), int(_2032.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8999 = dot(_923_fa_ct_fwd.xyz, world_pos) + _923_fa_ct_fwd.w;\n    float _9002 = fwidth(_8999);\n    bool _9005 = _923_fa_ct_b.y > 0.5f;\n    bool _9012;\n    if (!_9005)\n    {\n        _9012 = _923_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9012 = _9005;\n    }\n    if (_9012)\n    {\n        fa_rt_slope = min(1.5f * _9002, 0.100000001490116119384765625f * _8999);\n    }\n    fa_cl_ndir = int(_923_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9027 = fa_cluster_lookup(param);\n    fa_cl_slot = _9027.x;\n    fa_cl_local = _9027.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10285 = fa_linear_to_srgb(param);\n        c = _10285;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10293 = fa_srgb_to_linear(param_1);\n            c = _10293;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _732;\n    if (i.front_facing)\n    {\n        _732 = i.world_normal;\n    }\n    else\n    {\n        _732 = -i.world_normal;\n    }\n    float3 _756 = normalize(i.world_tangent.xyz - (_732 * dot(_732, i.world_tangent.xyz)));\n    float3 _783 = normalize(((_756 * m.x) + ((cross(_732, _756) * i.world_tangent.w) * m.y)) + (_732 * m.z));\n    float3 _786;\n    if (i.front_facing)\n    {\n        _786 = _783;\n    }\n    else\n    {\n        _786 = -_783;\n    }\n    return _786;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _923_fa_env_horizon.w);\n    float param = _923_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10447 = fa_tex_fix(param_2, param_3);\n    float4 _15341 = base_t;\n    _15341.x = _10447.x;\n    _15341.y = _10447.y;\n    _15341.z = _10447.z;\n    base_t = _15341;\n    float4 _10461 = (_15341 * _923_fa_base_color) * i.vertex_color;\n    float3 _15001 = i.world_normal;\n    float2 _15024 = 0.0f.xx;\n    if (_923_fa_maps.z > 0.5f)\n    {\n        float param_4 = _923_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _923_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10496 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10496 * 2.0f) - 1.0f.xxx;\n        bool _10503 = _923_fa_layers_f.w > 0.5f;\n        bool _10510;\n        if (_10503)\n        {\n            _10510 = _923_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10510 = _10503;\n        }\n        if (_10510)\n        {\n            _15024 = m.xy;\n        }\n        else\n        {\n            float3 _10519 = m;\n            float2 _10521 = _10519.xy * _923_fa_maps.x;\n            float3 _15349 = _10519;\n            _15349.x = _10521.x;\n            _15349.y = _10521.y;\n            m = _15349;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _15349;\n            _15001 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _923_fa_env_horizon.w);\n    float param_10 = _923_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10551 = fa_tex_fix(param_12, param_13);\n    float4 _15352 = mrt;\n    _15352.x = _10551.x;\n    _15352.y = _10551.y;\n    _15352.z = _10551.z;\n    mrt = _15352;\n    float4 _10581 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _923_fa_env_horizon.w);\n    float param_14 = _923_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10581.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10592 = fa_tex_fix(param_16, param_17);\n    float param_18 = _923_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _923_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10624 = fa_tex_fix(param_20, param_21);\n    float _15006 = _923_fa_layers_a.x;\n    float _15007 = _923_fa_layers_a.y;\n    float _15010 = _923_fa_layers_a.z;\n    float _15009 = _923_fa_layers_b.w;\n    float _15012 = _923_fa_layers_c.x;\n    if (_923_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_923_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _15006 *= _10592.y;\n            _15007 *= _10592.z;\n            _15009 *= _10581.w;\n        }\n        if (_923_fa_layers_c.z > 1.5f)\n        {\n            _15010 *= mrt.x;\n            _15012 *= mrt.w;\n        }\n    }\n    Surface _15051 = { _10461.xyz, _10461.w, _15001, clamp(_923_fa_pbr.x * _10551.z, 0.0f, 1.0f), clamp(_923_fa_pbr.y * _10551.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_923_fa_maps.y * (_10592.x - 1.0f)), _923_fa_emissive.xyz + (_923_fa_model_emissive.xyz * _10624), _15006, _15007, _923_fa_layers_b.xyz, _15009, _15010, _923_fa_layers_a.w, _15012, _923_fa_layers_c.y, _923_fa_layers_d.xyz, _923_fa_tr_a.x, _923_fa_tr_a.y, _923_fa_tr_b.xyz, _923_fa_tr_a.z, _923_fa_layers_e.x, _923_fa_layers_e.y, _923_fa_layers_e.z, _923_fa_layers_f.xyz, _923_fa_layers_e.w, _15024 };\n    return _15051;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2112 = rect.zw - rect.xy;\n    float2 _2116 = _2112 * atlas;\n    float2 _2120 = ddx * _2116;\n    float2 _2124 = ddy * _2116;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2112), clamp(0.5f * log2(max(max(dot(_2120, _2120), dot(_2124, _2124)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2157 = _923_fa_counts.y < 0.5f;\n    bool _2164;\n    if (!_2157)\n    {\n        _2164 = _923_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2164 = _2157;\n    }\n    if (_2164)\n    {\n        return;\n    }\n    float3 _2170 = ddx(world_pos);\n    float3 _2173 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2177 = fa_cluster_texel(param);\n    int _2181 = int(_2177.w);\n    if (_2181 < 1)\n    {\n        return;\n    }\n    int _2191 = int(_923_fa_counts.y + 0.5f);\n    int param_1 = _2191;\n    float4 _2195 = fa_light_texel(param_1);\n    float2 _2198 = _2195.yz;\n    int _2202 = int(_2195.w);\n    int param_2 = _2191 + 1;\n    float4 _2207 = fa_light_texel(param_2);\n    float _2208 = _2207.x;\n    int _2214 = int(_923_fa_counts.w + 0.5f) - 1;\n    int _2218 = int(_2177.z);\n    float3 _2483;\n    for (int k = 0; k < _2181; k++)\n    {\n        int _2231 = _2218 + k;\n        int param_3 = _2202 + (_2231 >> 2);\n        int _2248 = (_2191 + 2) + (int(fa_light_texel(param_3)[_2231 & 3]) * 7);\n        int param_4 = _2248 + 6;\n        float4 _2253 = fa_light_texel(param_4);\n        if (((int(_2253.w + 0.5f) >> _2214) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2248;\n        float4 _2268 = fa_light_texel(param_5);\n        int param_6 = _2248 + 1;\n        float4 _2273 = fa_light_texel(param_6);\n        int param_7 = _2248 + 2;\n        float4 _2278 = fa_light_texel(param_7);\n        float3 _2281 = _2268.xyz;\n        float _2286 = dot(_2281, world_pos) + _2268.w;\n        float3 _2288 = _2273.xyz;\n        float _2293 = dot(_2288, world_pos) + _2273.w;\n        float3 _2295 = _2278.xyz;\n        float _2300 = dot(_2295, world_pos) + _2278.w;\n        bool _2305 = abs(_2286) > 0.5f;\n        bool _2313;\n        if (!_2305)\n        {\n            _2313 = abs(_2293) > 0.5f;\n        }\n        else\n        {\n            _2313 = _2305;\n        }\n        bool _2321;\n        if (!_2313)\n        {\n            _2321 = abs(_2300) > 0.5f;\n        }\n        else\n        {\n            _2321 = _2313;\n        }\n        if (_2321)\n        {\n            continue;\n        }\n        float _2336 = clamp(dot(geo_normal, normalize(_2295)) * _2253.z, 0.0f, 1.0f);\n        if (_2336 <= 0.0f)\n        {\n            continue;\n        }\n        float _2356 = (clamp((0.5f - abs(_2300)) * 10.0f, 0.0f, 1.0f) * _2336) * _2253.x;\n        float2 _2364 = float2(_2286 + 0.5f, 0.5f - _2293);\n        float2 _2374 = float2(dot(_2281, _2170), dot(_2288, _2170));\n        float2 _2384 = float2(dot(_2281, _2173), dot(_2288, _2173));\n        int param_8 = _2248 + 5;\n        float4 _2389 = fa_light_texel(param_8);\n        int param_9 = _2248 + 3;\n        float4 _2394 = fa_light_texel(param_9);\n        int param_10 = _2248 + 4;\n        float4 _2399 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2389.xyz;\n        bool _2409 = _2394.z > _2394.x;\n        if (_2409)\n        {\n            float4 param_11 = _2394;\n            float2 param_12 = _2364;\n            float2 param_13 = _2198;\n            float2 param_14 = _2374;\n            float2 param_15 = _2384;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2208 > 0.5f) && (_2208 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2435 = fa_dc_to_linear(param_16);\n                float4 _15102 = tx;\n                _15102.x = _2435.x;\n                _15102.y = _2435.y;\n                _15102.z = _2435.z;\n                tx = _15102;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2356 * tex_a) * _2389.w, 0.0f, 1.0f).xxx);\n        if (_2399.z > _2399.x)\n        {\n            float4 param_17 = _2399;\n            float2 param_18 = _2364;\n            float2 param_19 = _2198;\n            float2 param_20 = _2374;\n            float2 param_21 = _2384;\n            float4 _2479 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2208 > 1.5f)\n            {\n                float3 param_22 = _2479.xyz;\n                float3 _2489 = fa_dc_to_srgb(param_22);\n                _2483 = _2489;\n            }\n            else\n            {\n                _2483 = _2479.xyz;\n            }\n            float3 _2498 = (_2483 * 2.0f) - 1.0f.xxx;\n            float2 _2503 = _2498.xy * _2253.y;\n            float3 _2525 = (normalize(_2281) * _2503.x) + (normalize(_2288) * _2503.y);\n            float3 _2528 = normalize(normal);\n            normal = normalize(lerp(_2528, normalize((_2528 * max(_2498.z, 0.0500000007450580596923828125f)) + (_2525 - (_2528 * dot(_2528, _2525)))), clamp(_2356 * (_2409 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10953 = ix < org.x;\n    bool _10962;\n    if (!_10953)\n    {\n        _10962 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10962 = _10953;\n    }\n    bool _10970;\n    if (!_10962)\n    {\n        _10970 = iz < org.y;\n    }\n    else\n    {\n        _10970 = _10962;\n    }\n    bool _10979;\n    if (!_10970)\n    {\n        _10979 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10979 = _10970;\n    }\n    if (_10979)\n    {\n        return 0.0f;\n    }\n    int _10989 = ((ix & 31) * 32) + (iz & 31);\n    int _10994 = base + (_10989 >> 2);\n    float4 _11005 = fa_light_tex.Load(int3(int2(_10994 & 1023, _10994 >> 10), 0));\n    int _11008 = _10989 & 3;\n    float _11012;\n    if (_11008 == 0)\n    {\n        _11012 = _11005.x;\n    }\n    else\n    {\n        float _11020;\n        if (_11008 == 1)\n        {\n            _11020 = _11005.y;\n        }\n        else\n        {\n            float _11028;\n            if (_11008 == 2)\n            {\n                _11028 = _11005.z;\n            }\n            else\n            {\n                _11028 = _11005.w;\n            }\n            _11020 = _11028;\n        }\n        _11012 = _11020;\n    }\n    return float(y < (_11012 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_923_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11058 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11063 = _11058.xz - 0.5f.xx;\n    float2 _11066 = floor(_11063);\n    float2 _11070 = _11063 - _11066;\n    int _11074 = int(_11066.x);\n    int _11078 = int(_11066.y);\n    int _11082 = int(_923_fa_weather3.x);\n    int2 _11090 = int2(int(_923_fa_weather3.y), int(_923_fa_weather3.z));\n    int param = _11074;\n    int param_1 = _11078;\n    float _11098 = _11058.y;\n    float param_2 = _11098;\n    int param_3 = _11082;\n    int2 param_4 = _11090;\n    int _11106 = _11074 + 1;\n    int param_5 = _11106;\n    int param_6 = _11078;\n    float param_7 = _11098;\n    int param_8 = _11082;\n    int2 param_9 = _11090;\n    int _11120 = _11078 + 1;\n    int param_10 = _11074;\n    int param_11 = _11120;\n    float param_12 = _11098;\n    int param_13 = _11082;\n    int2 param_14 = _11090;\n    int param_15 = _11106;\n    int param_16 = _11120;\n    float param_17 = _11098;\n    int param_18 = _11082;\n    int2 param_19 = _11090;\n    float _11150 = _11070.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11150), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11150), _11070.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _923_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10740 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10750 = _10740 + dot(_10740, _10740.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10750.x + _10750.y) * _10750.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10764 = floor(p);\n    float2 _10767 = frac(p);\n    float2 _10775 = (_10767 * _10767) * (3.0f.xx - (_10767 * 2.0f));\n    float2 _10780 = mod(_10764, period.xx);\n    float2 _10787 = mod(_10764 + 1.0f.xx, period.xx);\n    float2 param = _10780;\n    float2 param_1 = float2(_10787.x, _10780.y);\n    float _10799 = _10775.x;\n    float2 param_2 = float2(_10780.x, _10787.y);\n    float2 param_3 = _10787;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10799), lerp(fa_hash21(param_2), fa_hash21(param_3), _10799), _10775.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10842 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10842 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10850 = xz * 3.0f;\n    float2 _10856 = mod(floor(_10850), 3840.0f.xx);\n    float2 param = _10856 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10874 = frac(_10850) - 0.5f.xx;\n    float2 param_1 = _10856 + 3.0f.xx;\n    float2 param_2 = _10856 + 29.0f.xx;\n    float2 _10892 = _10874 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10856 + 17.0f.xx;\n    float _10904 = frac((_923_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10907 = length(_10892);\n    float _10912 = _10907 - (_10904 * 0.3499999940395355224609375f);\n    return (_10892 / max(_10907, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10912 * 70.0f) * (((1.0f - _10904) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10912)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10874.x), abs(_10874.y))))) * _10842);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _11166 = clamp(_923_fa_weather.x, 0.0f, 1.0f);\n    float wet = _11166;\n    float _11170 = clamp(_923_fa_weather.y, 0.0f, 1.0f);\n    float snow = _11170;\n    float _11174 = clamp(_923_fa_weather.w, 0.0f, 1.0f);\n    float pud = _11174;\n    if (((_11166 <= 0.0f) && (_11170 <= 0.0f)) && (_11174 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11192 = 1.0f - fa_shelter(param);\n    float _11194 = wet;\n    float _11195 = _11194 * _11192;\n    wet = _11195;\n    float _11197 = snow;\n    float _11198 = _11197 * _11192;\n    snow = _11198;\n    float _11200 = pud;\n    float _11201 = _11200 * _11192;\n    pud = _11201;\n    if (((_11195 <= 0.0f) && (_11198 <= 0.0f)) && (_11201 <= 0.0f))\n    {\n        return;\n    }\n    float3 _11216 = s.normal;\n    float _11220 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_11216).y);\n    float _11223 = s.metallic;\n    float _11225 = 1.0f - clamp(_11223, 0.0f, 1.0f);\n    float _11229 = 1.0f - _11220;\n    float _11230 = wet * _11229;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _11230) * _11225));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _11230);\n    float _11253 = (0.300000011920928955078125f * _11230) * _11225;\n    if (_11253 > s.clearcoat)\n    {\n        s.clearcoat = _11253;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _11266;\n    if (pud > 0.0f)\n    {\n        _11266 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _11266 = 0.0f;\n    }\n    if (_11266 > 0.0f)\n    {\n        float2 _11284 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _11284 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_11284 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _11317 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _11266) * _11229;\n        if (_11317 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _11317.xxx);\n            float _11332 = clamp(_923_fa_weather2.x, 0.0f, 1.0f);\n            if (_11332 > 0.0f)\n            {\n                float2 param_5 = _11284;\n                float param_6 = _11332;\n                float param_7 = fa_footprint;\n                float2 _11344 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_11344.x, 0.0f, _11344.y) * _11317);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _11317));\n            s.metallic *= (1.0f - _11317);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _11317);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _11317);\n            s.clearcoat = max(s.clearcoat, _11317);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_923_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_11220 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _11229;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _11220);\n    s.clearcoat *= _11229;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12046 = float(3 << rootLevel);\n    float span = _12046;\n    float3 _12052 = floor(rel / _12046.xxx);\n    bool _12055 = any(bool3(_12052.x < 0.0f.xxx.x, _12052.y < 0.0f.xxx.y, _12052.z < 0.0f.xxx.z));\n    bool _12063;\n    if (!_12055)\n    {\n        _12063 = any(bool3(_12052.x >= dims.x, _12052.y >= dims.y, _12052.z >= dims.z));\n    }\n    else\n    {\n        _12063 = _12055;\n    }\n    if (_12063)\n    {\n        return 0;\n    }\n    int _12083 = int((_12052.x + (dims.x * (_12052.y + (dims.y * _12052.z)))) + 0.5f);\n    int param = base + (_12083 / 4);\n    int code = int(fa_light_texel(param)[_12083 & 3]);\n    float3 org = _12052 * span;\n    int _12101 = rootLevel + 2;\n    for (int k = 0; (k < _12101) && (code > 0); k++)\n    {\n        float _12114 = span;\n        float _12115 = _12114 * 0.5f;\n        span = _12115;\n        float3 _12117 = org;\n        float3 _12122 = step(_12117 + _12115.xxx, rel);\n        org = _12117 + (_12122 * _12115);\n        int _12140 = int(((_12122.x + (2.0f * _12122.y)) + (4.0f * _12122.z)) + 0.5f);\n        int param_1 = (base + code) + (_12140 / 4);\n        code = int(fa_light_texel(param_1)[_12140 & 3]);\n    }\n    int _12157;\n    if (code < 0)\n    {\n        _12157 = -code;\n    }\n    else\n    {\n        _12157 = 0;\n    }\n    return _12157;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6162_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6162_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6123 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6126 = _6123.x;\n    float _6128 = _6123.z;\n    float2 e = float2(_6126, _6128);\n    if (_6123.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6128)) * ((_6126 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6126)) * ((_6128 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _12172 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _12180 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _12188 = fa_light_texel(param_2);\n    float _12192 = max(_12172.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12200 = (fa_world_pos - _12172.xyz) / _12192.xxx;\n    int _12207 = region + int(_12188.x + 0.5f);\n    int param_3 = _12207;\n    float3 param_4 = _12200;\n    float3 param_5 = _12180.xyz;\n    int param_6 = int(_12180.w + 0.5f);\n    int _12221 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_12221 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _12235 = _12200 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _12239 = _12207 + _12221;\n    int param_7 = _12239;\n    float4 _12241 = fa_light_texel(param_7);\n    bool _12245 = _12241.x < 0.0f;\n    int _12248;\n    if (_12245)\n    {\n        _12248 = min(int(_12241.y + 0.5f), 8);\n    }\n    else\n    {\n        _12248 = 1;\n    }\n    float _12262 = 0.3257350027561187744140625f * n.y;\n    float _12266 = 0.3257350027561187744140625f * n.z;\n    float _12270 = 0.3257350027561187744140625f * n.x;\n    float _12277 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12284 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12293 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12300 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12313 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _12323 = 8 + int(_12188.w);\n    int _12335;\n    float _12491;\n    float _12504;\n    float _12518;\n    for (int i = 0; i < _12248; i++)\n    {\n        if (_12245)\n        {\n            int param_8 = (_12239 + 1) + (i / 4);\n            _12335 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _12335 = _12221;\n        }\n        float4 brick = _12241;\n        if (_12245)\n        {\n            int param_9 = _12207 + _12335;\n            brick = fa_light_texel(param_9);\n        }\n        int _12368 = int(brick.x + 0.5f);\n        int _12371 = _12368 & 15;\n        float _12375 = float(1 << _12371);\n        bool _12378 = !_12245;\n        bool _12384;\n        if (_12378)\n        {\n            _12384 = (_12368 & 16) != 0;\n        }\n        else\n        {\n            _12384 = _12378;\n        }\n        bool _12388 = (_12368 & 32) != 0;\n        float3 spot = _12200;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_12245)\n        {\n            float3 _12397 = spot;\n            float3 _12406 = clamp(_12397, brick.yzw, brick.yzw + (3.0f * _12375).xxx);\n            float _12413 = 1.0f - (length(_12397 - _12406) / _12375);\n            within = _12413;\n            spot = _12406;\n            if (!(_12413 > 0.0f))\n            {\n                continue;\n            }\n            float _12423 = 1.0f - within;\n            pull = within / max(_12423 * _12423, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _12192 * _12375;\n            info.x = float(_12371);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _12450 = (spot - brick.yzw) / _12375.xxx;\n        float3 _12453 = floor(_12450);\n        float3 _12454 = clamp(_12453, 0.0f.xxx, 2.0f.xxx);\n        float3 _12459 = clamp(_12450 - _12454, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _12323; k++)\n        {\n            float _12477 = float(k & 1);\n            float _12481 = float((k >> 1) & 1);\n            float _12485 = float((k >> 2) & 1);\n            if (_12477 > 0.5f)\n            {\n                _12491 = _12459.x;\n            }\n            else\n            {\n                _12491 = 1.0f - _12459.x;\n            }\n            if (_12481 > 0.5f)\n            {\n                _12504 = _12459.y;\n            }\n            else\n            {\n                _12504 = 1.0f - _12459.y;\n            }\n            if (_12485 > 0.5f)\n            {\n                _12518 = _12459.z;\n            }\n            else\n            {\n                _12518 = 1.0f - _12459.z;\n            }\n            float w = (_12491 * _12504) * _12518;\n            float3 _12532 = _12454 + float3(_12477, _12481, _12485);\n            int _12545 = int(((_12532.x + (4.0f * _12532.y)) + (16.0f * _12532.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_12207 + _12335) + 1) + (_12545 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12565 = int(blocks[_12545 & 3]);\n            if (_12565 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12565 < 0))\n            {\n                continue;\n            }\n            float2 _12592 = float2(float(_12565 % 102) * 10.0f, 1024.0f + (float(_12565 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_12388)\n            {\n                float2 param_11 = _12592 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _12615 = ((_12235 - (brick.yzw + (_12532 * _12375))) * _12192) - moved;\n            float _12618 = length(_12615);\n            if (_12618 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12627 = _12615 / _12618.xxx;\n                float _12634 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12627, n)) * 0.5f);\n                w *= (_12634 * _12634);\n                if (!_12384)\n                {\n                    float3 param_12 = _12627;\n                    float2 param_13 = (_12592 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _12655 = fa_gi_fetch(param_13);\n                    float _12662 = min(_12618 / _12188.y, 1.0f);\n                    float _12665 = _12655.x;\n                    if (_12662 > _12665)\n                    {\n                        float _12678 = max(_12655.y - (_12665 * _12665), 0.0f);\n                        float _12683 = _12662 - _12665;\n                        float _12692 = _12678 / max(_12678 + (_12683 * _12683), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_12692 * _12692) * _12692);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12592 + float2(0.5f, 10.5f);\n            float4 _12712 = fa_gi_fetch(param_14);\n            float2 param_15 = _12592 + float2(1.5f, 10.5f);\n            float4 _12717 = fa_gi_fetch(param_15);\n            float2 param_16 = _12592 + float2(2.5f, 10.5f);\n            float4 _12722 = fa_gi_fetch(param_16);\n            float2 param_17 = _12592 + float2(3.5f, 10.5f);\n            float4 _12727 = fa_gi_fetch(param_17);\n            float2 param_18 = _12592 + float2(4.5f, 10.5f);\n            float4 _12732 = fa_gi_fetch(param_18);\n            float2 param_19 = _12592 + float2(5.5f, 10.5f);\n            float4 _12737 = fa_gi_fetch(param_19);\n            float2 param_20 = _12592 + float2(6.5f, 10.5f);\n            here += ((((((((((_12712.xyz * 0.2820948064327239990234375f) + (float3(_12712.w, _12717.xy) * _12262)) + (float3(_12717.zw, _12722.x) * _12266)) + (_12722.yzw * _12270)) + (_12727.xyz * _12277)) + (float3(_12727.w, _12732.xy) * _12284)) + (float3(_12732.zw, _12737.x) * _12293)) + (_12737.yzw * _12300)) + (fa_gi_fetch(param_20).xyz * _12313)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12828 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12828 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12828 / total));\n        weights += _12828;\n        if (_12378 || (_12828 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_12453, 1.0f.xxx), 2.0f);\n        }\n        if (_12245 && (_12828 > strongest))\n        {\n            strongest = _12828;\n            spacing = _12192 * _12375;\n            info.x = float(_12371);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _12188.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _12902 = !moving;\n    bool _12909;\n    if (_12902)\n    {\n        _12909 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12909 = _12902;\n    }\n    if (_12909)\n    {\n        return;\n    }\n    float4 _12914 = slot;\n    float _12916 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12914;\n    spacing = _12916;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _12925 = left * layer.w;\n    bool _12928 = !(left > 0.001000000047497451305389404296875f);\n    bool _12935;\n    if (!_12928)\n    {\n        _12935 = !(_12925 > 0.0f);\n    }\n    else\n    {\n        _12935 = _12928;\n    }\n    if (_12935)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12925);\n    left -= _12925;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12953 = int(_923_fa_pv.x + 0.5f);\n    int _12958 = int(_923_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _12958) && (i < 8); i++)\n    {\n        int param = _12953;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13000 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13000;\n        if (!(_13000.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12958 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6943 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6951 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6954 = int(_6943);\n    int _6957 = int(_6951);\n    float _6967 = _6951 - float(_6957);\n    int _7021 = (_6954 * 9) + _6957;\n    int _7041 = ((_6954 + 1) * 9) + _6957;\n    return lerp(lerp(_7017[_7021], _7017[_7021 + 1], _6967), lerp(_7017[_7041], _7017[_7041 + 1], _6967), _6943 - float(_6954));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14910 = false;\n    float _14911 = 1.0f;\n    float _14912 = 1.0f;\n    float _14913 = 1.0f;\n    float _14914 = 0.0f;\n    float _14915 = 0.0f;\n    float _14916 = 0.0f;\n    float _14917 = 0.0f;\n    float _14919 = 1.0f;\n    bool _14920 = false;\n    float3 _14921 = 0.0f.xxx;\n    float _14922 = 1.0f;\n    float _14923 = 1.0f;\n    float _14924 = 1.0f;\n    float _14925 = 0.0f;\n    float _14926 = 0.0f;\n    float3 _14927 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14928 = float3(0.0f, 0.0f, 1.0f);\n    float _14929 = 1.0f;\n    float _14930 = 1.0f;\n    bool _14931 = false;\n    float _14932 = 0.0f;\n    float3 _14933 = float3(1.0f, 0.0f, 0.0f);\n    float _14934 = 0.0f;\n    float _14935 = 0.0f;\n    float3 _14936 = 1.0f.xxx;\n    float _14937 = 0.0f;\n    float _7100 = clamp(s.specular, 0.0f, 1.0f);\n    float _7104 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7109 = (_7100 != 1.0f) || (_7104 != 1.5f);\n    bool _7117;\n    if (!_7109)\n    {\n        _7117 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7117 = _7109;\n    }\n    if (_7117)\n    {\n        float _7125 = (_7104 - 1.0f) / (_7104 + 1.0f);\n        f0 = lerp(min((_7125 * _7125).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7100, s.albedo, metallic.xxx);\n        _14911 = lerp(_7100, 1.0f, metallic);\n        _14910 = true;\n    }\n    float _7152 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7152 > 0.0f)\n    {\n        float _7160 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14914 = _7152;\n        _14915 = _7160;\n        float _7167 = _7160 * _7160;\n        _14916 = _7167;\n        _14917 = _7167 * _7167;\n        float _7179 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14919 = _7179;\n        _14912 = 1.0f - (_7152 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7179, 0.0f, 1.0f), 5.0f))));\n        _14910 = true;\n    }\n    float3 _7198 = max(s.sheen_color, 0.0f.xxx);\n    float _7207 = max(_7198.x, max(_7198.y, _7198.z));\n    if (_7207 > 0.0f)\n    {\n        float _7215 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14920 = true;\n        _14921 = _7198;\n        _14922 = _7215;\n        _14923 = _7215 * _7215;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7215;\n        float _7232 = fa_sheen_albedo(param, param_1);\n        _14925 = _7232;\n        _14924 = 1.0f - min(_7207 * _7232, 1.0f);\n        _14910 = true;\n    }\n    _14913 = _14912 * _14924;\n    float _7251 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7251 != 0.0f)\n    {\n        float3 _7266 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7266;\n        if (dot(_7266, _7266) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7278 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7278.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7278.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7278.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7282 = t;\n        float3 _7283 = normalize(_7282);\n        t = _7283;\n        float3 _7308 = normalize((_7283 * cos(s.anisotropy_rotation)) + ((cross(n, _7283) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14927 = _7308;\n        _14928 = cross(n, _7308);\n        float _7318 = roughness * roughness;\n        float _7324 = lerp(_7318, 1.0f, _7251 * _7251);\n        bool _7326 = _7251 > 0.0f;\n        _14929 = _7326 ? _7324 : _7318;\n        _14930 = _7326 ? _7318 : _7324;\n        _14926 = _7251;\n        _14910 = true;\n    }\n    float _7343 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7343 > 0.0f)\n    {\n        float3 _7358 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7358;\n        if (dot(_7358, _7358) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7369 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7369.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7369.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7369.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7373 = t_1;\n        float3 _7374 = normalize(_7373);\n        t_1 = _7374;\n        float3 _7383 = cross(n, _7374) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14933 = normalize((t_1 * s.hair_flow.x) + (_7383 * s.hair_flow.y));\n        }\n        else\n        {\n            _14933 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7383 * sin(s.anisotropy_rotation)));\n        }\n        _14931 = true;\n        _14932 = _7343;\n        _14934 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14935 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14936 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14937 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7343;\n        _14910 = true;\n    }\n    FaLayers _14966 = { _14910, _14911, _14912, _14913, _14914, _14915, _14916, _14917, i.world_normal, _14919, _14920, _14921, _14922, _14923, _14924, _14925, _14926, _14927, _14928, _14929, _14930, _14931, _14932, _14933, _14934, _14935, _14936, _14937 };\n    return _14966;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_923_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6103 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6103;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_923_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6755 = (1.0f - _923_fa_rpa_tile.w) - _923_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6760 = _923_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6755 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6760)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _923_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6755;\n            }\n        }\n        else\n        {\n            amb = _923_fa_ambient.xyz * _6755;\n        }\n    }\n    bool _6810 = _923_fa_rpa_tile.w > 0.0f;\n    if (_6810)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _923_fa_rpa_tile.xy;\n            float param_4 = _923_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _923_fa_rpa_tile.w);\n        }\n    }\n    bool _6841 = _923_fa_rpb_tile.w > 0.0f;\n    if (_6841)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _923_fa_rpb_tile.xy;\n            float param_7 = _923_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _923_fa_rpb_tile.w);\n        }\n    }\n    if ((_6760 || _6810) || _6841)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11432 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11437 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11442 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11447 = fa_light_texel(param_3);\n    bool _11450 = _11447.z < 0.5f;\n    bool _11458;\n    if (!_11450)\n    {\n        _11458 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11458 = _11450;\n    }\n    if (_11458)\n    {\n        return 0.0f.xxx;\n    }\n    float _11465 = max(_11432.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11468 = _11437.xyz;\n    float3 _11472 = _11432.xyz;\n    float3 _11476 = (fa_world_pos - _11472) / _11465.xxx;\n    float3 _11485 = min(_11476 + 0.5f.xxx, (_11468 - 0.5f.xxx) - _11476);\n    float _11494 = min(_11485.x, min(_11485.y, _11485.z));\n    if (!(_11494 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11509 = _11468 - 1.0f.xxx;\n    float3 _11510 = clamp(_11476, 0.0f.xxx, _11509);\n    float3 _11518 = min(floor(_11510), max(_11468 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11522 = _11510 - _11518;\n    float3 _11533 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11465));\n    int _11538 = int(_11442.y + 0.5f);\n    float _11543 = 0.3257350027561187744140625f * n.y;\n    float _11547 = 0.3257350027561187744140625f * n.z;\n    float _11551 = 0.3257350027561187744140625f * n.x;\n    float _11558 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11565 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11574 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11581 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11594 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11601 = 8 + int(_11447.w);\n    float _11628;\n    float _11641;\n    float _11655;\n    for (int k = 0; k < _11601; k++)\n    {\n        float _11614 = float(k & 1);\n        float _11618 = float((k >> 1) & 1);\n        float _11622 = float((k >> 2) & 1);\n        if (_11614 > 0.5f)\n        {\n            _11628 = _11522.x;\n        }\n        else\n        {\n            _11628 = 1.0f - _11522.x;\n        }\n        if (_11618 > 0.5f)\n        {\n            _11641 = _11522.y;\n        }\n        else\n        {\n            _11641 = 1.0f - _11522.y;\n        }\n        if (_11622 > 0.5f)\n        {\n            _11655 = _11522.z;\n        }\n        else\n        {\n            _11655 = 1.0f - _11522.z;\n        }\n        float _11665 = (_11628 * _11641) * _11655;\n        if (!(_11665 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11678 = min(_11518 + float3(_11614, _11618, _11622), _11509);\n        int _11698 = int(((_11442.x + _11678.x) + (_11437.x * (_11678.y + (_11437.y * _11678.z)))) + 0.5f);\n        float2 _11712 = float2(float(_11698 % _11538) * 10.0f, 1024.0f + (float(_11698 / _11538) * 11.0f));\n        float2 param_4 = _11712 + float2(9.5f, 10.5f);\n        float4 _11720 = fa_gi_fetch(param_4);\n        bool _11723 = _11720.y < 0.5f;\n        bool _11732;\n        if (!_11723)\n        {\n            _11732 = _11720.x > _11447.y;\n        }\n        else\n        {\n            _11732 = _11723;\n        }\n        if (_11732)\n        {\n            continue;\n        }\n        float3 _11744 = _11533 - (_11472 + (_11678 * _11465));\n        float _11747 = length(_11744);\n        float3 _11753 = _11744 / max(_11747, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11763 = max(9.9999997473787516355514526367188e-05f, (dot(-_11753, n) + 1.0f) * 0.5f);\n        float w = _11665 * (_11763 * _11763);\n        float3 param_5 = _11753;\n        float2 param_6 = (_11712 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11782 = fa_gi_fetch(param_6);\n        float _11789 = _11747 / max(_11442.z, 9.9999997473787516355514526367188e-05f);\n        float _11792 = _11782.x;\n        if (_11789 > _11792)\n        {\n            float _11805 = max(_11782.y - (_11792 * _11792), 0.0f);\n            float _11810 = _11789 - _11792;\n            float _11819 = _11805 / max(_11805 + (_11810 * _11810), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11819 * _11819) * _11819);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11712 + float2(0.5f, 10.5f);\n        float2 param_8 = _11712 + float2(1.5f, 10.5f);\n        float2 param_9 = _11712 + float2(2.5f, 10.5f);\n        float2 param_10 = _11712 + float2(3.5f, 10.5f);\n        float2 param_11 = _11712 + float2(4.5f, 10.5f);\n        float2 param_12 = _11712 + float2(5.5f, 10.5f);\n        float2 param_13 = _11712 + float2(6.5f, 10.5f);\n        float2 param_14 = _11712 + float2(7.5f, 10.5f);\n        float2 param_15 = _11712 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11543)) + (fa_gi_fetch(param_9).xyz * _11547)) + (fa_gi_fetch(param_10).xyz * _11551)) + (fa_gi_fetch(param_11).xyz * _11558)) + (fa_gi_fetch(param_12).xyz * _11565)) + (fa_gi_fetch(param_13).xyz * _11574)) + (fa_gi_fetch(param_14).xyz * _11581)) + (fa_gi_fetch(param_15).xyz * _11594)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11494 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11943;\n    if (_923_fa_gi.z > 0.5f)\n    {\n        _11943 = _11447.x;\n    }\n    else\n    {\n        _11943 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11442.w * _11943);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11963 = _923_fa_stereo_px.x > 0.0f;\n    bool _11971;\n    if (_11963)\n    {\n        _11971 = gl_FragCoord.x >= _923_fa_stereo_px.x;\n    }\n    else\n    {\n        _11971 = _11963;\n    }\n    float4 _11972;\n    if (_11971)\n    {\n        _11972 = _923_fa_camera_pos_r;\n    }\n    else\n    {\n        _11972 = _923_fa_camera_pos;\n    }\n    float3 _11984 = normalize(_11972.xyz - fa_world_pos);\n    int _11989 = int(_923_fa_gi.x + 0.5f);\n    int _11994 = int(_923_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11994) && (k < 8); k++)\n    {\n        int param = _11989 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11984;\n        float3 _12019 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12024 = param_3 * left;\n        acc += (_12019 * _12024);\n        left -= _12024;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _13337 = 1.0f - fa_pv_cover;\n    float left = _13337;\n    if ((_923_fa_gi.y > 0.5f) && (_13337 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _13352 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _13352;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_923_fa_gi_px.x > 0.5f)\n    {\n        float4 _13393 = float4(fa_world_pos, 1.0f);\n        float2 _13412 = float2(dot(_923_fa_ct_vpx, _13393), dot(_923_fa_ct_vpy, _13393)) / max(dot(_923_fa_ct_vpw, _13393), 9.9999997473787516355514526367188e-05f).xx;\n        float _13421;\n        if (_923_fa_ct_a.y > 0.5f)\n        {\n            _13421 = (_13412.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _13421 = 0.5f - (_13412.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_13412.x * 0.5f) + 0.5f, _13421) * _923_fa_ct_a.zw), int2(0, 0), int2(_923_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_923_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _923_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_923_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_923_fa_cl_info.x) + int(_923_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_923_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8929;\n    if (fa_lm.z > 0.5f)\n    {\n        _8929 = 0.0f;\n    }\n    else\n    {\n        _8929 = (1.0f - clamp(_923_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8945 = _923_fa_gi_px.y > 0.5f;\n    if ((_8929 >= 1.0f) && (!_8945))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8960 = fa_light_texel(param_1);\n    bool _8975;\n    if (_8945)\n    {\n        _8975 = (int(_8960.y + 0.5f) & (int(_923_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8975 = _8945;\n    }\n    if (_8975)\n    {\n        return 0.0f;\n    }\n    bool _8980 = _8929 < 1.0f;\n    bool _8986;\n    if (_8980)\n    {\n        _8986 = _8960.w > 0.5f;\n    }\n    else\n    {\n        _8986 = _8980;\n    }\n    return _8986 ? _8929 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9248 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9254;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9254 = normalize(_9248);\n    }\n    else\n    {\n        _9254 = normalize(_9248 - world_pos);\n    }\n    float3 _9269;\n    if (dot(gn, _9254) < 0.0f)\n    {\n        _9269 = -gn;\n    }\n    else\n    {\n        _9269 = gn;\n    }\n    return _9269;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _991_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _991_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1110 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1123 = (c - (ru * hx)) - p;\n        float3 _1129 = ru * (2.0f * hx);\n        float _1135 = max(dot(_1129, _1129), 9.9999999392252902907785028219223e-09f);\n        float _1139 = dot(_1123, _1129);\n        float t = clamp((-_1139) / _1135, 0.0f, 1.0f);\n        if (_1110)\n        {\n            float _1154 = dot(r, _1129);\n            float _1160 = _1135 - (_1154 * _1154);\n            if (abs(_1160) > (9.9999997473787516355514526367188e-06f * _1135))\n            {\n                t = clamp(((dot(r, _1123) * _1154) - _1139) / _1160, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1123) + (_1129 * t);\n    }\n    float3 q = p;\n    float _1192 = dot(r, axis);\n    bool _1200;\n    if (_1110)\n    {\n        _1200 = abs(_1192) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1200 = _1110;\n    }\n    if (_1200)\n    {\n        float _1210 = dot(c - p, axis) / _1192;\n        if (_1210 > 0.0f)\n        {\n            q = p + (r * _1210);\n        }\n    }\n    float3 _1223 = q - c;\n    float2 xy = float2(dot(_1223, ru), dot(_1223, uu));\n    if (shape > 0.5f)\n    {\n        float _1238 = length(xy);\n        if (_1238 > hx)\n        {\n            xy *= (hx / _1238);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _798 = abs(d);\n    float _800 = _798.x;\n    float _802 = _798.y;\n    bool _803 = _800 >= _802;\n    bool _811;\n    if (_803)\n    {\n        _811 = _800 >= _798.z;\n    }\n    else\n    {\n        _811 = _803;\n    }\n    int _812;\n    if (_811)\n    {\n        _812 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _825;\n        if (_802 >= _798.z)\n        {\n            _825 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _825 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _812 = _825;\n    }\n    return _812;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1029 = dot(d, right);\n    float _1033 = dot(d, up);\n    float _1044;\n    if (((_1029 * _1029) + (_1033 * _1033)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1044 = atan2(_1033, _1029) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1044 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1044 - floor(_1044)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1276 = fa_light_base(param);\n    bool _1280 = _923_fa_ambient.w > 4.5f;\n    int param_1 = _1276;\n    float4 _1284 = fa_light_texel(param_1);\n    int param_2 = _1276 + 1;\n    float4 _1289 = fa_light_texel(param_2);\n    float _1292 = _1289.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1302 = _1280 && (_1292 > 2.5f);\n    fa_light_is_area = _1302;\n    bool _1304 = _1292 < 0.5f;\n    float3 l;\n    if (_1304)\n    {\n        l = normalize(_1284.xyz);\n        if (_1280)\n        {\n            int param_3 = _1276 + 6;\n            float4 _1318 = fa_light_texel(param_3);\n            if (_1318.z > 0.5f)\n            {\n                int param_4 = _1276 + 4;\n                float4 _1328 = fa_light_texel(param_4);\n                int param_5 = _1276 + 5;\n                float4 _1333 = fa_light_texel(param_5);\n                float2 param_6 = _1318.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1328.xyz) * _1328.w, (-dot(world_pos, _1333.xyz)) * _1333.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1363 = _1284.xyz;\n        float3 _1365 = _1363 - world_pos;\n        float3 to_light = _1365;\n        float _1368 = length(_1365);\n        float reach = _1368;\n        bool front = true;\n        if (_1302)\n        {\n            int param_8 = _1276 + 7;\n            reach = max(_1368 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1276 + 4;\n            float4 _1392 = fa_light_texel(param_9);\n            int param_10 = _1276 + 5;\n            float4 _1397 = fa_light_texel(param_10);\n            int param_11 = _1276 + 6;\n            float4 _1402 = fa_light_texel(param_11);\n            float _1403 = _1402.w;\n            int param_12 = _1276 + 2;\n            float3 _1410 = normalize(fa_light_texel(param_12).xyz);\n            bool _1412 = _1403 > 1.5f;\n            bool _1420;\n            if (!_1412)\n            {\n                _1420 = dot(_1410, to_light) < 0.0f;\n            }\n            else\n            {\n                _1420 = _1412;\n            }\n            front = _1420;\n            float3 r = 0.0f.xxx;\n            bool _1426 = _923_fa_stereo_px.x > 0.0f;\n            bool _1437;\n            if (_1426)\n            {\n                _1437 = gl_FragCoord.x >= _923_fa_stereo_px.x;\n            }\n            else\n            {\n                _1437 = _1426;\n            }\n            float4 _1438;\n            if (_1437)\n            {\n                _1438 = _923_fa_camera_pos_r;\n            }\n            else\n            {\n                _1438 = _923_fa_camera_pos;\n            }\n            float3 _1451 = _1438.xyz - world_pos;\n            bool _1455 = dot(n, n) > 0.5f;\n            bool _1463;\n            if (_1455)\n            {\n                _1463 = dot(_1451, _1451) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1463 = _1455;\n            }\n            if (_1463)\n            {\n                r = reflect(-normalize(_1451), normalize(n));\n            }\n            float3 param_13 = _1363;\n            float3 param_14 = _1410;\n            float3 param_15 = _1392.xyz;\n            float3 param_16 = _1397.xyz;\n            float param_17 = _1392.w;\n            float param_18 = _1397.w;\n            float param_19 = _1403;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1499 = length(to_light);\n        dist = _1499;\n        l = to_light / max(_1499, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1513 = reach / max(_1284.w, 0.001000000047497451305389404296875f);\n        float _1519 = clamp(1.0f - (_1513 * _1513), 0.0f, 1.0f);\n        float _1521;\n        if (front)\n        {\n            _1521 = _1519 * _1519;\n        }\n        else\n        {\n            _1521 = 0.0f;\n        }\n        atten = _1521;\n        bool _1532 = _1292 < 2.5f;\n        if ((_1292 > 1.5f) && _1532)\n        {\n            int param_22 = _1276 + 2;\n            float4 _1540 = fa_light_texel(param_22);\n            float _1550 = _1540.w;\n            int param_23 = _1276 + 3;\n            float4 _1555 = fa_light_texel(param_23);\n            float _1556 = _1555.x;\n            float cos_inner = _1556;\n            if (_1556 > 1.5f)\n            {\n                cos_inner = lerp(_1550, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1550, cos_inner, dot(-l, normalize(_1540.xyz)));\n        }\n        if (_1280 && (_1292 < 1.5f))\n        {\n            int param_24 = _1276 + 6;\n            float4 _1580 = fa_light_texel(param_24);\n            if (_1580.z > 0.5f)\n            {\n                float3 _1588 = -to_light;\n                int param_25 = _1276 + 4;\n                int param_26 = _1276 + 5;\n                float3 _1602 = fa_light_texel(param_25).xyz;\n                float3 _1606 = fa_light_texel(param_26).xyz;\n                float3 _1615 = float3(dot(_1588, _1602), dot(_1588, _1606), dot(_1588, cross(_1602, _1606)));\n                float3 param_27 = _1615;\n                int _1619 = fa_cube_face(param_27);\n                int param_28 = _1619;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1646 = float2(dot(_1615, cross(param_29, param_30)), dot(_1615, param_30)) / max(dot(_1615, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1650 = _1619 / 3;\n                float2 param_31 = _1580.xy + (float2(float(_1619 - (_1650 * 3)), float(_1650)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1646.x), 0.5f - (0.5f * _1646.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1276 + 7;\n            float4 _1680 = fa_light_texel(param_33);\n            if (_1680.z > 0.5f)\n            {\n                int param_34 = _1276 + 2;\n                int param_35 = _1276 + 4;\n                int param_36 = _1276 + 5;\n                float2 param_37 = _1680.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1280 && _1532)\n            {\n                int param_42 = _1276 + 6;\n                float4 _1727 = fa_light_texel(param_42);\n                int param_43 = _1276 + 7;\n                float4 _1732 = fa_light_texel(param_43);\n                bool _1735 = _1727.z > 0.5f;\n                bool _1742;\n                if (!_1735)\n                {\n                    _1742 = _1732.z > 0.5f;\n                }\n                else\n                {\n                    _1742 = _1735;\n                }\n                if (_1742)\n                {\n                    int param_44 = _1276 + 2;\n                    float4 _1749 = fa_light_texel(param_44);\n                    float3 _1753 = normalize(_1749.xyz);\n                    int param_45 = _1276 + 4;\n                    float4 _1758 = fa_light_texel(param_45);\n                    int param_46 = _1276 + 5;\n                    float4 _1763 = fa_light_texel(param_46);\n                    if (_1735)\n                    {\n                        float3 _1771 = -to_light;\n                        float _1778 = _1749.w;\n                        float _1794 = 0.5f / max(dot(_1771, _1753) * (sqrt(max(1.0f - (_1778 * _1778), 0.0f)) / max(_1778, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1727.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1771, _1758.xyz) * _1794), 0.5f - (dot(_1771, _1763.xyz) * _1794));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1732.z > 0.5f)\n                    {\n                        float2 param_49 = _1732.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1753;\n                        float3 param_52 = _1758.xyz;\n                        float3 param_53 = _1763.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14898 = _1289.xyz * atten;\n    if (_1280)\n    {\n        _14898 *= fa_light_tint;\n    }\n    int _1863;\n    if (_1304)\n    {\n        _1863 = 0;\n    }\n    else\n    {\n        _1863 = ((_1292 > 1.5f) && (_1292 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14909 = { l, _14898, atten, 1.0f, dist, _1863 };\n    return _14909;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2607;\n    if (i == 0)\n    {\n        _2607 = _2619_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2625;\n        if (i == 1)\n        {\n            _2625 = _2619_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2633;\n            if (i == 2)\n            {\n                _2633 = _2619_fa_shadow_split.z;\n            }\n            else\n            {\n                _2633 = _2619_fa_shadow_split.w;\n            }\n            _2625 = _2633;\n        }\n        _2607 = _2625;\n    }\n    return _2607;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2619_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3075 = fa_vsm_texel(param);\n    int _3078 = entry & 3;\n    float _3081;\n    if (_3078 == 0)\n    {\n        _3081 = _3075.x;\n    }\n    else\n    {\n        float _3089;\n        if (_3078 == 1)\n        {\n            _3089 = _3075.y;\n        }\n        else\n        {\n            float _3097;\n            if (_3078 == 2)\n            {\n                _3097 = _3075.z;\n            }\n            else\n            {\n                _3097 = _3075.w;\n            }\n            _3089 = _3097;\n        }\n        _3081 = _3089;\n    }\n    return _3081;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3124 = 0.125f * exp2(float(level));\n    float _3130 = exp2(float(got - level));\n    float _3153 = _3124 * _3130;\n    return float4(_2619_fa_vsm_win[got].xy + (floor((page + floor(((_2619_fa_vsm_win[level].xy - _2619_fa_vsm_win[got].xy) / _3124.xx) + 0.5f.xx)) / _3130.xx) * _3153), _3153, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3172 = 0.125f * exp2(float(level));\n    float2 _3181 = floor((at - _2619_fa_vsm_win[level].xy) / _3172.xx);\n    float _3183 = _3181.x;\n    bool _3184 = _3183 < 0.0f;\n    bool _3191;\n    if (!_3184)\n    {\n        _3191 = _3181.y < 0.0f;\n    }\n    else\n    {\n        _3191 = _3184;\n    }\n    bool _3198;\n    if (!_3191)\n    {\n        _3198 = _3183 >= 64.0f;\n    }\n    else\n    {\n        _3198 = _3191;\n    }\n    bool _3205;\n    if (!_3198)\n    {\n        _3205 = _3181.y >= 64.0f;\n    }\n    else\n    {\n        _3205 = _3198;\n    }\n    if (_3205)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3221 = (int2(_2619_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3181)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3221.y * 64) + _3221.x;\n    float _3233 = fa_vsm_entry(param, param_1);\n    if (_3233 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3245 = (int(_3233 + 0.5f) >> 14) & 15;\n    if (_3245 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3245;\n        float2 param_4 = _3181;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3233);\n    }\n    return float4(_2619_fa_vsm_win[level].xy + (_3181 * _3172), _3172, _3233);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3282 = int(found.w + 0.5f);\n    int _3290 = (_3282 & 16383) - 1;\n    int _3296 = int(_2619_fa_vsm_az.w + 0.5f);\n    float _3300 = found.z * 0.0078125f;\n    float _3305;\n    if (_2619_fa_shadow_bias.y > 0.0f)\n    {\n        _3305 = _2619_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3305 = found.z * 0.01171875f;\n    }\n    float _3318 = _3305 * b.z;\n    int _3344 = _3290 / _3296;\n    float2 _3355 = float2(float(_3290 - (_3344 * _3296)), float(_3344)) * 136.0f;\n    uv = ((_3355 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3318)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2619_fa_vsm_atlas.xy;\n    rect = float4((_3355 + 0.5f.xx) / _2619_fa_vsm_atlas.xy, (_3355 + 135.5f.xx) / _2619_fa_vsm_atlas.xy);\n    float _3389 = max(_2619_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3394;\n    if (_2619_fa_shadow_bias.x > 0.0f)\n    {\n        _3394 = _2619_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3394 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3318)) - _2619_fa_vsm_ax.w) * _2619_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3394 * (1.0f + (0.5f * b.w))) / _3389), _3300, _3389, ((_3300 * min(b.w, 3.0f)) * 0.5f) / _3389);\n    fa_vsm_fresh = float(_3282 >> 18);\n    return (_3282 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2922 = max(_2619_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2927 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2933 = sqrt(1.0f - (_2927 * _2927));\n    float _2941 = min(_2933 / max(_2927, 0.20000000298023223876953125f), 4.0f);\n    float _2946;\n    if (_2619_fa_shadow_bias.y > 0.0f)\n    {\n        _2946 = _2619_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2946 = 1.5f * _2619_fa_shadow_info[ci].x;\n    }\n    float4 _2971 = mul(float4(world + (n * (_2946 * _2933)), 1.0f), _2619_fa_shadow_mat[ci]);\n    rect = _2619_fa_shadow_rect[ci];\n    uv = _2971.xy;\n    z = 0.0f.xxxx;\n    float _2979 = _2971.x;\n    bool _2982 = _2979 < rect.x;\n    bool _2991;\n    if (!_2982)\n    {\n        _2991 = _2979 > rect.z;\n    }\n    else\n    {\n        _2991 = _2982;\n    }\n    bool _3000;\n    if (!_2991)\n    {\n        _3000 = _2971.y < rect.y;\n    }\n    else\n    {\n        _3000 = _2991;\n    }\n    bool _3009;\n    if (!_3000)\n    {\n        _3009 = _2971.y > rect.w;\n    }\n    else\n    {\n        _3009 = _3000;\n    }\n    bool _3016;\n    if (!_3009)\n    {\n        _3016 = _2971.z > 1.0f;\n    }\n    else\n    {\n        _3016 = _3009;\n    }\n    if (_3016)\n    {\n        return false;\n    }\n    float _3025;\n    if (_2619_fa_shadow_bias.x > 0.0f)\n    {\n        _3025 = _2619_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3025 = 1.5f * _2619_fa_shadow_info[ci].x;\n    }\n    z = float4(_2971.z - ((_3025 * (1.0f + (0.5f * _2941))) / _2922), _2619_fa_shadow_info[ci].x, _2922, ((_2619_fa_shadow_info[ci].x * min(_2941, 3.0f)) * 0.5f) / _2922);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2666 = fa_shadow_depth(param, param_1);\n    float _2670;\n    if (conv.x < 0.5f)\n    {\n        _2670 = _2666;\n    }\n    else\n    {\n        _2670 = (conv.y * conv.z) / (conv.z - (_2666 * (conv.z - conv.y)));\n    }\n    return _2670;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2568;\n    if (gl_FragCoord.x >= _923_fa_stereo_px.x)\n    {\n        _2568 = _923_fa_stereo_px.x;\n    }\n    else\n    {\n        _2568 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2568, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2716 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2722 = float2(cos(_2716), sin(_2716));\n    float2 dir = _2722;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2731;\n        if (k < 0.0f)\n        {\n            _2731 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2731 = k;\n        }\n        float _2753 = clamp((_2731 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2771 = sqrt((float(i) + 0.5f) * 0.0625f) * _2753;\n            float2 param_3 = uv + (dir * (_2619_fa_shadow_bias.zw * _2771));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2785 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2785 < (zr - (_2771 * plane)))\n            {\n                sum += _2785;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2813 = sum / cnt;\n        float _2823;\n        if (k < 0.0f)\n        {\n            _2823 = (-k) / max(_2813, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2823 = k;\n        }\n        fa_shadow_want = ((max(zr - _2813, 0.0f) * unit) * _2823) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2722;\n    }\n    float lit = 0.0f;\n    int _2857 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2857; i_1++)\n    {\n        float _2876 = sqrt((float(i_1) + 0.5f) / float(_2857)) * radius;\n        float2 param_7 = uv + (dir * (_2619_fa_shadow_bias.zw * _2876));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2876 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2857);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_923_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4378 = int(_2619_fa_shadow_cfg.x + 0.5f);\n    if (_4378 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4387 = _2619_fa_shadow_lcfg.y > 0.5f;\n    float _4397 = dot(world - _2619_fa_shadow_eye.xyz, _2619_fa_shadow_fwd.xyz);\n    float _4400;\n    if (_4387)\n    {\n        _4400 = _2619_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4378 - 1;\n        _4400 = fa_shadow_split_at(param);\n    }\n    if (_4397 > _4400)\n    {\n        return 1.0f;\n    }\n    int _4422 = int(_2619_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4387)\n    {\n        int _4439 = int(_2619_fa_vsm_sel.w + 0.5f);\n        float _4454 = log2(max(((_2619_fa_vsm_sel.x * _4397) + _2619_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2619_fa_vsm_sel.z;\n        int _4459 = clamp(int(floor(_4454)), 0, _4439);\n        own = _4459;\n        if (((_2619_fa_shadow_cfg.y > 0.0f) && (_4454 > 0.0f)) && (_4459 < _4439))\n        {\n            t = clamp((frac(_4454) - (1.0f - _2619_fa_shadow_cfg.y)) / _2619_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4484 = (_4422 == 2) && (own < _4439);\n        wide = _4484;\n        int _4486;\n        if (_4484)\n        {\n            _4486 = min((own + 2), _4439);\n        }\n        else\n        {\n            _4486 = own;\n        }\n        m = _4486;\n        end = _4439 + 1;\n        tries = _4439 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4502 = _4378 > 1;\n        bool _4509;\n        if (_4502)\n        {\n            _4509 = _4397 > _2619_fa_shadow_split.x;\n        }\n        else\n        {\n            _4509 = _4502;\n        }\n        if (_4509)\n        {\n            m = 1;\n        }\n        bool _4513 = _4378 > 2;\n        bool _4520;\n        if (_4513)\n        {\n            _4520 = _4397 > _2619_fa_shadow_split.y;\n        }\n        else\n        {\n            _4520 = _4513;\n        }\n        if (_4520)\n        {\n            m = 2;\n        }\n        bool _4524 = _4378 > 3;\n        bool _4531;\n        if (_4524)\n        {\n            _4531 = _4397 > _2619_fa_shadow_split.z;\n        }\n        else\n        {\n            _4531 = _4524;\n        }\n        if (_4531)\n        {\n            m = 3;\n        }\n        int _4535 = min(_4378, 4);\n        end = _4535;\n        tries = _4535;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4387)\n    {\n        pa = float4(dot(world, _2619_fa_vsm_ax.xyz), dot(world, _2619_fa_vsm_ay.xyz), dot(n, _2619_fa_vsm_ax.xyz), dot(n, _2619_fa_vsm_ay.xyz));\n        float _4571 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4577 = sqrt(1.0f - (_4571 * _4571));\n        pb = float4(dot(world, _2619_fa_vsm_az.xyz), dot(n, _2619_fa_vsm_az.xyz), _4577, min(_4577 / max(_4571, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4670;\n    int _4741;\n    float _4769;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4387)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4624 = fa_vsm_page_at(param_1, param_2);\n            float _4626 = _4624.w;\n            bool _4627 = _4626 >= 0.0f;\n            has = _4627;\n            none = (_4626 > (-1.5f)) && (!_4627);\n            if (_4627)\n            {\n                float4 param_3 = _4624;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4647 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4647;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4663 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4663;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4670 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4670 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4422;\n            float param_25 = _2619_fa_shadow_cfg.w;\n            float param_26 = _4670;\n            float _4712 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4712;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4741 = end;\n            }\n            else\n            {\n                _4741 = m + 1;\n            }\n            m = _4741;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4387)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2619_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4769 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4769 = _2619_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4788 = _2619_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4769, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4397 - (fa_shadow_split_at(param_29) - _4788)) / _4788, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4387)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4387)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4837 = max(_2619_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2619_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4397 - (_2619_fa_shadow_split.x - _4837)) / _4837, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4858;\n        if ((found + 1) < _4378)\n        {\n            _4858 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4858 = 1.0f;\n        }\n        s = lerp(s, _4858, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5048 = _923_fa_ct_b.y > 0.5f;\n    bool _5054;\n    if (_5048)\n    {\n        _5054 = _923_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5054 = _5048;\n    }\n    if (_5054)\n    {\n        float _5068 = dot(_923_fa_ct_fwd.xyz, fa_world_pos) + _923_fa_ct_fwd.w;\n        float4 _5076 = float4(fa_world_pos, 1.0f);\n        float _5082 = dot(_923_fa_ct_vpw, _5076);\n        if (_5082 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5101 = float2(dot(_923_fa_ct_vpx, _5076), dot(_923_fa_ct_vpy, _5076)) / _5082.xx;\n            float _5106 = (_5101.x * 0.5f) + 0.5f;\n            float _5110;\n            if (_923_fa_ct_a.y > 0.5f)\n            {\n                _5110 = (_5101.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5110 = 0.5f - (_5101.y * 0.5f);\n            }\n            bool _5126 = _5106 >= 0.0f;\n            bool _5132;\n            if (_5126)\n            {\n                _5132 = _5106 < 1.0f;\n            }\n            else\n            {\n                _5132 = _5126;\n            }\n            bool _5138;\n            if (_5132)\n            {\n                _5138 = _5110 >= 0.0f;\n            }\n            else\n            {\n                _5138 = _5132;\n            }\n            bool _5144;\n            if (_5138)\n            {\n                _5144 = _5110 < 1.0f;\n            }\n            else\n            {\n                _5144 = _5138;\n            }\n            if (_5144)\n            {\n                int2 _5160 = clamp(int2(float2(_5106, _5110) * _923_fa_ct_a.zw), int2(0, 0), int2(_923_fa_ct_a.zw) - int2(1, 1));\n                float4 _5168 = fa_screen_tex.Load(int3(_5160, 0));\n                bool _5171 = _5168.w > 0.5f;\n                bool _5187;\n                if (_5171)\n                {\n                    _5187 = abs(_5068 - _5168.x) <= (((0.00200000009499490261077880859375f * _5068) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5187 = _5171;\n                }\n                if (_5187)\n                {\n                    rt_hit = true;\n                    rt_vis = _5168.y;\n                    if (_923_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5207 = fa_screen_tex.Load(int3(_5160 + int2(int(_923_fa_ct_a.z), 0), 0));\n                        float _5208 = _5207.x;\n                        if (_5208 < 16777214.0f)\n                        {\n                            float param = _5208;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5221 = _923_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5221)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5234 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5234;\n    }\n    if (rt_hit)\n    {\n        float _5239;\n        if (_5221)\n        {\n            _5239 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5239 = rt_vis;\n        }\n        return _5239;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5257 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5264 = fa_screen_tex.Load(int3(_5257, 0));\n    bool _5267 = _5264.w > 0.5f;\n    bool _5277;\n    if (_5267)\n    {\n        _5277 = abs(d - _5264.x) <= tol;\n    }\n    else\n    {\n        _5277 = _5267;\n    }\n    if (_5277)\n    {\n        best = min(best, mod(floor(_5264.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5257;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3453 = int(face.y + 0.5f);\n    int _3464 = 32 >> _3453;\n    int _3467 = 32 >> ((want < _3453) ? _3453 : want);\n    int n = _3467;\n    float2 _3479 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3491 = int2(clamp(floor(_3479 * float(_3467)), 0.0f.xx, float(_3467 - 1).xx));\n    int2 page = _3491;\n    int _3509 = (((((_3464 * _3464) - (_3467 * _3467)) * 4) / 3) + (_3491.y * _3467)) + _3491.x;\n    int param = int(face.x + 0.5f) + (_3509 >> 2);\n    float4 _3519 = fa_light_texel(param);\n    int _3522 = _3509 & 3;\n    float _3526;\n    if (_3522 == 0)\n    {\n        _3526 = _3519.x;\n    }\n    else\n    {\n        float _3534;\n        if (_3522 == 1)\n        {\n            _3534 = _3519.y;\n        }\n        else\n        {\n            float _3542;\n            if (_3522 == 2)\n            {\n                _3542 = _3519.z;\n            }\n            else\n            {\n                _3542 = _3519.w;\n            }\n            _3534 = _3542;\n        }\n        _3526 = _3534;\n    }\n    if (_3526 < 0.5f)\n    {\n        return -1;\n    }\n    int _3561 = int(_3526 + 0.5f);\n    int _3565 = (_3561 >> 14) & 15;\n    int _3567 = 32 >> _3565;\n    n = _3567;\n    float _3570 = float(_3567);\n    page = int2(clamp(floor(_3479 * _3570), 0.0f.xx, float(_3567 - 1).xx));\n    int _3582 = (_3561 & 16383) - 1;\n    int _3587 = int(_2619_fa_vsm_az.w + 0.5f);\n    float _3598 = ((2.0f * face.z) * q.z) / (_3570 * 128.0f);\n    float _3603;\n    if (biases.y > 0.0f)\n    {\n        _3603 = biases.y;\n    }\n    else\n    {\n        _3603 = 1.5f * _3598;\n    }\n    float3 _3617 = q + (dq * _3603);\n    float _3625 = _3617.z;\n    int _3645 = _3582 / _3587;\n    float2 _3655 = float2(float(_3582 - (_3645 * _3587)), float(_3645)) * 136.0f;\n    uv = ((_3655 + 4.0f.xx) + clamp(((((_3617.xy / ((2.0f * face.z) * max(_3625, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2619_fa_vsm_atlas.xy;\n    rect = float4((_3655 + 0.5f.xx) / _2619_fa_vsm_atlas.xy, (_3655 + 135.5f.xx) / _2619_fa_vsm_atlas.xy);\n    float _3685;\n    if (biases.x > 0.0f)\n    {\n        _3685 = biases.x;\n    }\n    else\n    {\n        _3685 = 1.5f * _3598;\n    }\n    z = float4(_3625 - (_3685 * (1.0f + (0.5f * biases.z))), _3598, (_3598 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3561 >> 18);\n    return _3565;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3719 = _923_fa_pbr.z < 0.5f;\n    bool _3726;\n    if (!_3719)\n    {\n        _3726 = _2619_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3726 = _3719;\n    }\n    if (_3726)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2619_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3739 = fa_light_texel(param);\n    float _3740 = _3739.x;\n    if (_3740 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3749 = int(_3740 + 0.5f);\n    int param_1 = _3749;\n    float4 _3753 = fa_light_texel(param_1);\n    int param_2 = _3749 + 1;\n    float4 _3758 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3761 = _3753.y;\n    if (_3761 > 0.0f)\n    {\n        float _3778 = 1.0f - smoothstep(0.75f * _3761, _3761, length(world - _2619_fa_shadow_eye.xyz));\n        fade = _3778;\n        if (_3778 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3786 = _3753.x;\n    bool _3787 = _3786 > 2.5f;\n    int face = 0;\n    bool _3791 = _3786 > 3.5f;\n    bool _3803;\n    if (!_3791)\n    {\n        bool _3796 = !_3787;\n        bool _3802;\n        if (_3796)\n        {\n            _3802 = _3786 > 1.5f;\n        }\n        else\n        {\n            _3802 = _3796;\n        }\n        _3803 = _3802;\n    }\n    else\n    {\n        _3803 = _3791;\n    }\n    if (_3803)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3817 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3823 = sqrt(1.0f - (_3817 * _3817));\n    int _3828 = int(_3753.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3787)\n    {\n        int param_4 = _3749 + 2;\n        float4 _3847 = fa_light_texel(param_4);\n        int param_5 = (_3749 + 3) + face;\n        float4 _3854 = fa_light_texel(param_5);\n        if (_3854.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3865 = world - lpos;\n        float3 axis;\n        if (_3791)\n        {\n            int param_6 = face;\n            float3 param_7 = _3865;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3823;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3749 + 4;\n            float3 _3895 = fa_light_texel(param_12).xyz;\n            int param_13 = _3749 + 5;\n            float3 _3901 = fa_light_texel(param_13).xyz;\n            int param_14 = _3749 + 6;\n            float3 _3907 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3865, _3895), dot(_3865, _3901), dot(_3865, _3907));\n            float3 _3927 = float3(dot(n, _3895), dot(n, _3901), dot(n, _3907));\n            axis = _3927;\n            dq = _3927 * _3823;\n        }\n        planes = _3847.xy;\n        bool _3937 = q.z < _3847.x;\n        bool _3946;\n        if (!_3937)\n        {\n            _3946 = q.z > planes.y;\n        }\n        else\n        {\n            _3946 = _3937;\n        }\n        bool _3959;\n        if (!_3946)\n        {\n            _3959 = abs(q.x) > (_3847.w * q.z);\n        }\n        else\n        {\n            _3959 = _3946;\n        }\n        bool _3972;\n        if (!_3959)\n        {\n            _3972 = abs(q.y) > (_3847.w * q.z);\n        }\n        else\n        {\n            _3972 = _3959;\n        }\n        if (_3972)\n        {\n            return 1.0f;\n        }\n        float _3979 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3758.xy, min(sqrt(1.0f - (_3979 * _3979)) / max(abs(dot(n, _3865)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3854.xy, _3847.w, 0.0f);\n        int _4052 = clamp(int(floor(log2(max(max((_2619_fa_vsm_sel.x * dot(world - _2619_fa_shadow_eye.xyz, _2619_fa_shadow_fwd.xyz)) + _2619_fa_vsm_sel.y, 0.0f) / max(_3847.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3758.z)), int(_3854.z + 0.5f), 5);\n        own = _4052;\n        bool _4057 = (_3828 == 2) && (_4052 < 5);\n        wide = _4057;\n        tries = _4057 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4066 = (_3749 + 2) + (face * 6);\n        int param_15 = _4066;\n        int param_16 = _4066 + 1;\n        int param_17 = _4066 + 3;\n        float4 _4080 = fa_light_texel(param_17);\n        int param_18 = _4066 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4066 + 5;\n        float4 _4089 = fa_light_texel(param_19);\n        float _4101 = _4089.x * max(dot(_4080, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4118 = clamp(dot(n, _4080.xyz), -1.0f, 1.0f);\n        float _4137 = min(sqrt(1.0f - (_4118 * _4118)) / max(abs(dot(n, world - lpos)) / max(dot(_4080, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4140 = _3758.y;\n        float _4142;\n        if (_4140 > 0.0f)\n        {\n            _4142 = _4140;\n        }\n        else\n        {\n            _4142 = 1.5f * _4101;\n        }\n        float4 _4162 = float4(world + (n * (_4142 * _3823)), 1.0f);\n        float _4166 = dot(_4080, _4162);\n        if (_4166 < _4089.y)\n        {\n            return 1.0f;\n        }\n        float2 _4183 = float2(dot(fa_light_texel(param_15), _4162), dot(fa_light_texel(param_16), _4162)) / _4166.xx;\n        uv = _4183;\n        bool _4188 = _4183.x < rect.x;\n        bool _4197;\n        if (!_4188)\n        {\n            _4197 = uv.x > rect.z;\n        }\n        else\n        {\n            _4197 = _4188;\n        }\n        bool _4206;\n        if (!_4197)\n        {\n            _4206 = uv.y < rect.y;\n        }\n        else\n        {\n            _4206 = _4197;\n        }\n        bool _4215;\n        if (!_4206)\n        {\n            _4215 = uv.y > rect.w;\n        }\n        else\n        {\n            _4215 = _4206;\n        }\n        if (_4215)\n        {\n            return 1.0f;\n        }\n        float _4221 = _3758.x;\n        float _4223;\n        if (_4221 > 0.0f)\n        {\n            _4223 = _4221;\n        }\n        else\n        {\n            _4223 = 1.5f * _4101;\n        }\n        z = float4(_4166 - (_4223 * (1.0f + (0.5f * _4137))), _4101, (_4101 * min(_4137, 3.0f)) * 0.5f, 0.0f);\n        planes = _4089.yz;\n    }\n    float s = -1.0f;\n    int _4263;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4295;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3787)\n        {\n            if (wide)\n            {\n                _4263 = min((own + 2), 5);\n            }\n            else\n            {\n                _4263 = own;\n            }\n            int param_20 = _4263;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4284 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4284;\n            if (_4284 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4295 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4295 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3828;\n        float param_37 = _3753.w;\n        float param_38 = _4295;\n        float _4338 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4338 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4338;\n        if (_3787)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4358;\n    if (s < 0.0f)\n    {\n        _4358 = 1.0f;\n    }\n    else\n    {\n        _4358 = lerp(1.0f, s, fade);\n    }\n    return _4358;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5640 = _923_fa_ct_b.w > 0.5f;\n    bool _5646;\n    if (_5640)\n    {\n        _5646 = _923_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5646 = _5640;\n    }\n    bool _5652;\n    if (_5646)\n    {\n        _5652 = _2619_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5652 = _5646;\n    }\n    if (_5652)\n    {\n        int param = (int(_2619_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5664 = fa_light_texel(param);\n        float _5665 = _5664.z;\n        if (_5665 > 0.5f)\n        {\n            traced = true;\n            float _5678 = dot(_923_fa_ct_fwd.xyz, world) + _923_fa_ct_fwd.w;\n            float _5683 = fa_rt_slope;\n            float _5684 = ((0.00200000009499490261077880859375f * _5678) + 0.00999999977648258209228515625f) + _5683;\n            float4 _5690 = float4(world, 1.0f);\n            float _5695 = dot(_923_fa_ct_vpw, _5690);\n            if (_5695 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5712 = float2(dot(_923_fa_ct_vpx, _5690), dot(_923_fa_ct_vpy, _5690)) / _5695.xx;\n                float _5717 = (_5712.x * 0.5f) + 0.5f;\n                float _5721;\n                if (_923_fa_ct_a.y > 0.5f)\n                {\n                    _5721 = (_5712.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5721 = 0.5f - (_5712.y * 0.5f);\n                }\n                bool _5737 = _5717 >= 0.0f;\n                bool _5743;\n                if (_5737)\n                {\n                    _5743 = _5717 < 1.0f;\n                }\n                else\n                {\n                    _5743 = _5737;\n                }\n                bool _5749;\n                if (_5743)\n                {\n                    _5749 = _5721 >= 0.0f;\n                }\n                else\n                {\n                    _5749 = _5743;\n                }\n                bool _5755;\n                if (_5749)\n                {\n                    _5755 = _5721 < 1.0f;\n                }\n                else\n                {\n                    _5755 = _5749;\n                }\n                if (_5755)\n                {\n                    int2 _5762 = int2(_923_fa_ct_a.zw);\n                    int2 _5773 = clamp(int2(float2(_5717, _5721) * _923_fa_ct_a.zw), int2(0, 0), _5762 - int2(1, 1));\n                    bool _5776 = _5665 < 1.5f;\n                    float _5777;\n                    if (_5776)\n                    {\n                        _5777 = 1.0f;\n                    }\n                    else\n                    {\n                        _5777 = (_5665 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5791 = fa_screen_tex.Load(int3(_5773, 0));\n                    bool _5794 = _5791.w > 0.5f;\n                    bool _5804;\n                    if (_5794)\n                    {\n                        _5804 = abs(_5678 - _5791.x) <= _5684;\n                    }\n                    else\n                    {\n                        _5804 = _5794;\n                    }\n                    if (_5804)\n                    {\n                        best = mod(floor(_5791.z / _5777), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5773;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5773 + int2(-1, -1);\n                        int2 param_2 = _5762;\n                        float param_3 = _5678;\n                        float param_4 = _5684;\n                        float param_5 = _5777;\n                        float param_6 = best;\n                        float _5829 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5829;\n                        int2 param_7 = _5773 + int2(0, -1);\n                        int2 param_8 = _5762;\n                        float param_9 = _5678;\n                        float param_10 = _5684;\n                        float param_11 = _5777;\n                        float param_12 = _5829;\n                        float _5843 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5843;\n                        int2 param_13 = _5773 + int2(1, -1);\n                        int2 param_14 = _5762;\n                        float param_15 = _5678;\n                        float param_16 = _5684;\n                        float param_17 = _5777;\n                        float param_18 = _5843;\n                        float _5857 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5857;\n                        int2 param_19 = _5773 + int2(-1, 0);\n                        int2 param_20 = _5762;\n                        float param_21 = _5678;\n                        float param_22 = _5684;\n                        float param_23 = _5777;\n                        float param_24 = _5857;\n                        float _5871 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5871;\n                        int2 param_25 = _5773 + int2(1, 0);\n                        int2 param_26 = _5762;\n                        float param_27 = _5678;\n                        float param_28 = _5684;\n                        float param_29 = _5777;\n                        float param_30 = _5871;\n                        float _5885 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5885;\n                        int2 param_31 = _5773 + int2(-1, 1);\n                        int2 param_32 = _5762;\n                        float param_33 = _5678;\n                        float param_34 = _5684;\n                        float param_35 = _5777;\n                        float param_36 = _5885;\n                        float _5899 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5899;\n                        int2 param_37 = _5773 + int2(0, 1);\n                        int2 param_38 = _5762;\n                        float param_39 = _5678;\n                        float param_40 = _5684;\n                        float param_41 = _5777;\n                        float param_42 = _5899;\n                        float _5913 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5913;\n                        int2 param_43 = _5773 + int2(1, 1);\n                        int2 param_44 = _5762;\n                        float param_45 = _5678;\n                        float param_46 = _5684;\n                        float param_47 = _5777;\n                        float param_48 = _5913;\n                        float _5927 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5927;\n                    }\n                    if ((_923_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5946 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5762.x, 0), 0));\n                        float _5950;\n                        if (_5776)\n                        {\n                            _5950 = _5946.y;\n                        }\n                        else\n                        {\n                            float _5958;\n                            if (_5665 < 2.5f)\n                            {\n                                _5958 = _5946.z;\n                            }\n                            else\n                            {\n                                _5958 = _5946.w;\n                            }\n                            _5950 = _5958;\n                        }\n                        if (_5950 < 16777214.0f)\n                        {\n                            float param_49 = _5950;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5977 = !traced;\n    bool _5984;\n    if (!_5977)\n    {\n        _5984 = _923_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5984 = _5977;\n    }\n    if (_5984)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5997 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5997;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8128 = _923_fa_ct_a.x < 0.5f;\n    bool _8135;\n    if (!_8128)\n    {\n        _8135 = _2619_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8135 = _8128;\n    }\n    if (_8135)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2619_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8148 = fa_light_texel(param);\n    float _8149 = _8148.y;\n    float len = _8149;\n    if (_8149 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8159 = _923_fa_stereo_px.x > 0.0f;\n    bool _8167;\n    if (_8159)\n    {\n        _8167 = gl_FragCoord.x >= _923_fa_stereo_px.x;\n    }\n    else\n    {\n        _8167 = _8159;\n    }\n    float4 _8168;\n    if (_8167)\n    {\n        _8168 = _923_fa_camera_pos_r;\n    }\n    else\n    {\n        _8168 = _923_fa_camera_pos;\n    }\n    float _8179 = length(world - _8168.xyz);\n    float _8188 = 1.0f - smoothstep(0.5f * _923_fa_ct_b.x, _923_fa_ct_b.x, _8179);\n    if (_8188 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8194 = len;\n    float _8197 = min(_8194, 0.89999997615814208984375f * dist);\n    len = _8197;\n    float _8202 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8179);\n    float _8207 = _8202 + (0.5f * _8197);\n    float3 _8213 = world + (gn * _8202);\n    float _8215 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8276;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8230 = (float(k) + _8215) * 0.083333335816860198974609375f;\n        float3 _8238 = _8213 + (l * (_8230 * len));\n        float4 _8244 = float4(_8238, 1.0f);\n        float _8249 = dot(_923_fa_ct_vpw, _8244);\n        if (_8249 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8267 = float2(dot(_923_fa_ct_vpx, _8244), dot(_923_fa_ct_vpy, _8244)) / _8249.xx;\n        float _8271 = _8267.x * 0.5f;\n        float _8272 = _8271 + 0.5f;\n        if (_923_fa_ct_a.y > 0.5f)\n        {\n            _8276 = (_8267.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8276 = 0.5f - (_8267.y * 0.5f);\n        }\n        bool _8292 = _8272 < 0.0f;\n        bool _8299;\n        if (!_8292)\n        {\n            _8299 = _8272 >= 1.0f;\n        }\n        else\n        {\n            _8299 = _8292;\n        }\n        bool _8306;\n        if (!_8299)\n        {\n            _8306 = _8276 < 0.0f;\n        }\n        else\n        {\n            _8306 = _8299;\n        }\n        bool _8313;\n        if (!_8306)\n        {\n            _8313 = _8276 >= 1.0f;\n        }\n        else\n        {\n            _8313 = _8306;\n        }\n        if (_8313)\n        {\n            break;\n        }\n        float4 _8337 = fa_screen_tex.Load(int3(clamp(int2(float2(_8272, _8276) * _923_fa_ct_a.zw), int2(0, 0), int2(_923_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8337.w < 0.5f)\n        {\n            continue;\n        }\n        float _8355 = (dot(_923_fa_ct_fwd.xyz, _8238) + _923_fa_ct_fwd.w) - _8337.x;\n        if ((_8355 > _8202) && (_8355 < _8207))\n        {\n            occ = max(occ, (1.0f - (_8230 * _8230)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8272, 0.5f - _8271), min(_8276, 1.0f - _8276))));\n        }\n    }\n    return 1.0f - (occ * _8188);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9053 = fa_baked_keep(param);\n    if (_9053 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14979 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14979;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9079 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14981 = _9079.color;\n    float _14982 = _9079.attenuation;\n    float _14983 = _9079.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9083 = shadow_always || fa_light_is_area;\n    bool _9090;\n    if (!_9083)\n    {\n        _9090 = _2619_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9090 = _9083;\n    }\n    bool _9099;\n    if (!_9090)\n    {\n        _9099 = dot(seen, _9079.direction) > 0.0f;\n    }\n    else\n    {\n        _9099 = _9090;\n    }\n    bool _9108;\n    if (!_9099)\n    {\n        _9108 = dot(coat, _9079.direction) > 0.0f;\n    }\n    else\n    {\n        _9108 = _9099;\n    }\n    bool _9115;\n    if (_9108)\n    {\n        _9115 = _9079.type == 0;\n    }\n    else\n    {\n        _9115 = _9108;\n    }\n    if (_9115 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9079.direction;\n        float _9126 = fa_shadow_factor(param_5, param_6);\n        _14983 = _9126;\n        _14981 = (_14981 * _9126) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9143;\n        if (_9108)\n        {\n            _9143 = _9079.type != 0;\n        }\n        else\n        {\n            _9143 = _9108;\n        }\n        bool _9149;\n        if (_9143)\n        {\n            _9149 = _14982 > 0.0f;\n        }\n        else\n        {\n            _9149 = _9143;\n        }\n        if (_9149)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9079.direction;\n            float _9168 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14983 = _9168;\n            _14981 = (_14981 * _9168) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9187;\n    if (_9108)\n    {\n        _9187 = _923_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9187 = _9108;\n    }\n    bool _9193;\n    if (_9187)\n    {\n        _9193 = _14982 > 0.0f;\n    }\n    else\n    {\n        _9193 = _9187;\n    }\n    if (_9193)\n    {\n        float _9200;\n        if (_9079.type == 0)\n        {\n            _9200 = 1000000000.0f;\n        }\n        else\n        {\n            _9200 = _9079._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9079.direction;\n        float param_18 = _9200;\n        float _9218 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14983 *= _9218;\n        _14981 *= _9218;\n    }\n    float _9231 = _14982;\n    float _9232 = _9231 * _9053;\n    _14982 = _9232;\n    float3 _9236 = _14981;\n    float3 _9237 = _9236 * _9053;\n    _14981 = _9237;\n    LightSample _14998 = { _9079.direction, _9237, _9232, _14983, _9079._distance, _9079.type };\n    return _14998;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9308 = v - (n * dot(v, n));\n    float3 t = _9308;\n    float _9312 = dot(_9308, _9308);\n    float l2 = _9312;\n    if (_9312 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9322;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9322 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9322 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9322;\n        l2 = dot(_9322, _9322);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9709;\n    if ((j == 0) || (j == 7))\n    {\n        _9709 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9719;\n        if ((j == 3) || (j == 4))\n        {\n            _9719 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9719 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9709 = _9719;\n    }\n    float _9740;\n    if ((j == 1) || (j == 2))\n    {\n        _9740 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9749;\n        if ((j == 5) || (j == 6))\n        {\n            _9749 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9749 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9740 = _9749;\n    }\n    return (pc + (ex * _9709)) + (ey * _9740);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9357 = dot(a, a);\n    float _9361 = dot(b, b);\n    if ((_9357 < 1.0000000195414813782625560981111e-24f) || (_9361 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9375 = a * rsqrt(_9357);\n    float3 _9380 = b * rsqrt(_9361);\n    float _9384 = dot(_9375, _9380);\n    float _9387 = abs(_9384);\n    float g = (((((((((((0.0416471660137176513671875f * _9387) - 0.1924748718738555908203125f) * _9387) + 0.4179156124591827392578125f) * _9387) - 0.616057217121124267578125f) * _9387) + 0.777722418308258056640625f) * _9387) - 0.999542415142059326171875f) * _9387) + 1.570791721343994140625f;\n    if (_9384 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9384 * _9384), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9375, _9380) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9444 = a.z > 0.0f;\n    bool _9448 = b.z > 0.0f;\n    if (_9444 && _9448)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9444 != _9448)\n        {\n            float3 _9483 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9483.z = 0.0f;\n            if (_9444)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9483;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9483;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9483;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9483;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9532 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9558 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9584 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9610 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9532;\n    float3 param_1 = _9558;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9558;\n    float3 param_7 = _9584;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9584;\n    float3 param_13 = _9610;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9610;\n    float3 param_19 = _9532;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9778 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9796;\n    for (int k = 0; k < (2 * _9778); k++)\n    {\n        bool _9793 = k >= _9778;\n        if (_9793)\n        {\n            _9796 = k - _9778;\n        }\n        else\n        {\n            _9796 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9778 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9842 = 2 * _9796;\n            int param_4 = _9842 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9842 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9842 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9879 = _9793.xxxx;\n        float4 param_16 = float4(_9879.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9879.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9879.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9879.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9890 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9793)\n        {\n            float2 _15318 = sum;\n            _15318.y = _15318.y + _9890;\n            sum = _15318;\n        }\n        else\n        {\n            float2 _15321 = sum;\n            _15321.x = _15321.x + _9890;\n            sum = _15321;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9914 = fa_light_base(param);\n    int param_1 = _9914;\n    int param_2 = _9914 + 1;\n    int param_3 = _9914 + 2;\n    int param_4 = _9914 + 4;\n    float4 _9936 = fa_light_texel(param_4);\n    int param_5 = _9914 + 5;\n    float4 _9941 = fa_light_texel(param_5);\n    int param_6 = _9914 + 6;\n    float4 _9946 = fa_light_texel(param_6);\n    float _9947 = _9946.w;\n    float3 _9952 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9954 = _9947 < 1.5f;\n    bool _9961;\n    if (_9954)\n    {\n        _9961 = dot(normalize(fa_light_texel(param_3).xyz), _9952) >= 0.0f;\n    }\n    else\n    {\n        _9961 = _9954;\n    }\n    if (_9961)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9970 = (_9947 > 0.5f) && _9954;\n    float _9974 = _9970 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9977 = _9936.xyz;\n    float _9979 = _9936.w;\n    float3 _9985 = _9941.xyz;\n    float _9987 = _9941.w;\n    float3 up = _9985 * (_9987 * _9974);\n    float _9993;\n    if (_9970)\n    {\n        _9993 = (3.1415927410125732421875f * _9979) * _9979;\n    }\n    else\n    {\n        _9993 = (4.0f * _9979) * _9987;\n    }\n    if (_9947 > 1.5f)\n    {\n        float3 _10019 = cross(_9977, -_9952);\n        float3 perp = _10019;\n        float _10023 = dot(_10019, _10019);\n        float3 _10026;\n        if (_10023 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10026 = perp * rsqrt(_10023);\n        }\n        else\n        {\n            _10026 = _9985;\n        }\n        perp = _10026;\n        up = _10026 * _9987;\n    }\n    float _10047 = max(_9993, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10057 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10057;\n    float3 param_10 = n;\n    float3 param_11 = _9952;\n    float3 param_12 = _10057;\n    float3 param_13 = n;\n    float3 param_14 = _9977 * (_9979 * _9974);\n    float3 param_15 = _10057;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10088 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10088;\n    float2 param_21 = _10088 + float2(64.0f, 0.0f);\n    float4 _10098 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9947;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10110 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10110.x) + (((f0 * _10098.x) + ((f90.xxx - f0) * _10098.y)) * _10110.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9952, _9952)) + _10047) / _10047) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7739 = 1.0f / alpha;\n    return ((2.0f + _7739) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7739)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7774 = max(dot(L.nc, l), 0.0f);\n    float _7780 = max(dot(L.nc, h), 0.0f);\n    float _7789 = ((_7780 * _7780) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7789) * _7789)) * (0.5f / max(lerp((2.0f * _7774) * L.coat_ndv, _7774 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7774)) * _7774;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10147;\n    if (L.sheen_on)\n    {\n        _10147 = L.sheen_scale;\n    }\n    else\n    {\n        _10147 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10147);\n    float3 _10160 = normalize(l + v);\n    int param = li;\n    float3 _10171 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10180 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10160), 0.0f);\n        float param_3 = _10180;\n        float param_4 = ndv;\n        result += ((L.sheen * _10171) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10180)) * _10180) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10160;\n        float param_8 = max(dot(v, _10160), 0.0f);\n        result += (_10171 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7642 = tdh / at;\n    float _7646 = bdh / ab;\n    float _7658 = ((_7642 * _7642) + (_7646 * _7646)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7658) * _7658);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7842 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7846 = max(_7842 * 0.25f, 1.0f);\n    float _7868 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7872 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7868) * pow(sqrt(max(1.0f - (_7868 * _7868), 0.0f)), _7842)) * (_7842 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7872) * pow(sqrt(max(1.0f - (_7872 * _7872), 0.0f)), _7846)) * (_7846 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7919 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7932 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7998 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7998) * _7998);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7932 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7919);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7932;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7932 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7919, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7919));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5298 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5305 = fa_screen_tex.Load(int3(_5298, 0));\n    float _5311 = abs(d - _5305.x);\n    if ((_5305.w > 0.5f) && (_5311 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5311;\n        fa_rt_many_px = _5298;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5328 = float4(world, 1.0f);\n    float2 _5347 = float2(dot(_923_fa_ct_vpx, _5328), dot(_923_fa_ct_vpy, _5328)) / max(dot(_923_fa_ct_vpw, _5328), 9.9999997473787516355514526367188e-05f).xx;\n    float _5356;\n    if (_923_fa_ct_a.y > 0.5f)\n    {\n        _5356 = (_5347.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5356 = 0.5f - (_5347.y * 0.5f);\n    }\n    int2 _5374 = int2(_923_fa_ct_a.zw);\n    int2 _5385 = clamp(int2(float2((_5347.x * 0.5f) + 0.5f, _5356) * _923_fa_ct_a.zw), int2(0, 0), _5374 - int2(1, 1));\n    float _5394 = dot(_923_fa_ct_fwd.xyz, world) + _923_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5385;\n    int2 param_1 = _5374;\n    float param_2 = _5394;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5394)))\n    {\n        int2 param_3 = _5385 + int2(-1, 0);\n        int2 param_4 = _5374;\n        float param_5 = _5394;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5385 + int2(1, 0);\n        int2 param_7 = _5374;\n        float param_8 = _5394;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5385 + int2(0, -1);\n        int2 param_10 = _5374;\n        float param_11 = _5394;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5385 + int2(0, 1);\n        int2 param_13 = _5374;\n        float param_14 = _5394;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5385 + int2(-1, -1);\n        int2 param_16 = _5374;\n        float param_17 = _5394;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5385 + int2(1, -1);\n        int2 param_19 = _5374;\n        float param_20 = _5394;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5385 + int2(-1, 1);\n        int2 param_22 = _5374;\n        float param_23 = _5394;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5385 + int2(1, 1);\n        int2 param_25 = _5374;\n        float param_26 = _5394;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5385 + int2(-2, 0);\n        int2 param_28 = _5374;\n        float param_29 = _5394;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5385 + int2(2, 0);\n        int2 param_31 = _5374;\n        float param_32 = _5394;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5385 + int2(0, -2);\n        int2 param_34 = _5374;\n        float param_35 = _5394;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5385 + int2(0, 2);\n        int2 param_37 = _5374;\n        float param_38 = _5394;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5385 + int2(-2, -2);\n        int2 param_40 = _5374;\n        float param_41 = _5394;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5385 + int2(2, -2);\n        int2 param_43 = _5374;\n        float param_44 = _5394;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5385 + int2(-2, 2);\n        int2 param_46 = _5374;\n        float param_47 = _5394;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5385 + int2(2, 2);\n        int2 param_49 = _5374;\n        float param_50 = _5394;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5385 + int2(-3, 0);\n        int2 param_52 = _5374;\n        float param_53 = _5394;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5385 + int2(3, 0);\n        int2 param_55 = _5374;\n        float param_56 = _5394;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5385 + int2(0, -3);\n        int2 param_58 = _5374;\n        float param_59 = _5394;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5385 + int2(0, 3);\n        int2 param_61 = _5374;\n        float param_62 = _5394;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5608 = _5374.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5608, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5608, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6907 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6910 = _6907.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6910 * _6910, exp2((-9.27999973297119140625f) * ndv)) * _6910) + _6907.y)) + _6907.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6342 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6349 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6356 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6362 = dot(bx.xyz, d);\n    float _6366 = dot(by.xyz, d);\n    float _6370 = dot(bz.xyz, d);\n    float _6376;\n    if (_6362 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6376 = (1.0f - _6342) / _6362;\n    }\n    else\n    {\n        float _6390;\n        if (_6362 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6390 = ((-1.0f) - _6342) / _6362;\n        }\n        else\n        {\n            _6390 = 1000000015047466219876688855040.0f;\n        }\n        _6376 = _6390;\n    }\n    float tx = _6376;\n    float _6407;\n    if (_6366 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6407 = (1.0f - _6349) / _6366;\n    }\n    else\n    {\n        float _6420;\n        if (_6366 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6420 = ((-1.0f) - _6349) / _6366;\n        }\n        else\n        {\n            _6420 = 1000000015047466219876688855040.0f;\n        }\n        _6407 = _6420;\n    }\n    float ty = _6407;\n    float _6436;\n    if (_6370 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6436 = (1.0f - _6356) / _6370;\n    }\n    else\n    {\n        float _6449;\n        if (_6370 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6449 = ((-1.0f) - _6356) / _6370;\n        }\n        else\n        {\n            _6449 = 1000000015047466219876688855040.0f;\n        }\n        _6436 = _6449;\n    }\n    float _6461 = tx;\n    float _6464 = (_6461 > 0.0f) ? _6461 : 1000000015047466219876688855040.0f;\n    tx = _6464;\n    float _6465 = ty;\n    float _6468 = (_6465 > 0.0f) ? _6465 : 1000000015047466219876688855040.0f;\n    ty = _6468;\n    float _6478 = min(_6464, min(_6468, (_6436 > 0.0f) ? _6436 : 1000000015047466219876688855040.0f));\n    if (_6478 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6494 = (fa_world_pos + (d * _6478)) - posw.xyz;\n    float3 _6499;\n    if (dot(_6494, _6494) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6499 = normalize(_6494);\n    }\n    else\n    {\n        _6499 = d;\n    }\n    return _6499;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6175;\n    if (lv == 0)\n    {\n        _6175 = 0.0f;\n    }\n    else\n    {\n        _6175 = res + 2.0f;\n    }\n    float _6185;\n    if (lv == 0)\n    {\n        _6185 = 0.0f;\n    }\n    else\n    {\n        _6185 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6175, _6185)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6231;\n    if (res > 64.5f)\n    {\n        _6231 = 5.0f;\n    }\n    else\n    {\n        _6231 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6246 = clamp(rough, 0.0f, 1.0f) * (_6231 - 1.0f);\n    int _6253 = int(min(floor(_6246), _6231 - 2.0f));\n    float _6258 = _6246 - float(_6253);\n    float3 param = d;\n    float2 _6262 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6253;\n    float2 param_4 = _6262;\n    float3 _6272 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6258 < 0.00200000009499490261077880859375f)\n    {\n        return _6272;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6253 + 1;\n    float2 param_8 = _6262;\n    return lerp(_6272, fa_probe_level(param_5, param_6, param_7, param_8), _6258.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6525 = (1.0f - _923_fa_rpa_tile.w) - _923_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6529 = _6525 > 0.0005000000237487256526947021484375f;\n    bool _6535;\n    if (_6529)\n    {\n        _6535 = _923_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6535 = _6529;\n    }\n    if (_6535)\n    {\n        float _6541 = rough * rough;\n        float _6570 = 0.60000002384185791015625f * _6541;\n        outc = lerp(lerp(_923_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_923_fa_env_horizon.xyz, _923_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6541)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6570, 0.0500000007450580596923828125f + _6570, d.y).xxx), ((_923_fa_env_sky.xyz + _923_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6541 * 0.60000002384185791015625f).xxx) * _6525;\n    }\n    float4 _6634;\n    float4 _6655;\n    float4 _6669;\n    float4 _6683;\n    float4 _6697;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _923_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6525;\n        bool _6624;\n        if (_6529)\n        {\n            _6624 = _923_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6624 = _6529;\n        }\n        bool run = _6624;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6634 = _923_fa_rpa_tile;\n            }\n            else\n            {\n                _6634 = _923_fa_rpb_tile;\n            }\n            origin = _6634.xy;\n            res = _6634.z;\n            wgt = _6634.w;\n            run = _6634.w > 0.0f;\n            if (t == 1)\n            {\n                _6655 = _923_fa_rpa_pos;\n            }\n            else\n            {\n                _6655 = _923_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6669 = _923_fa_rpa_bx;\n            }\n            else\n            {\n                _6669 = _923_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6683 = _923_fa_rpa_by;\n            }\n            else\n            {\n                _6683 = _923_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6697 = _923_fa_rpa_bz;\n            }\n            else\n            {\n                _6697 = _923_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6655;\n                float4 param_2 = _6669;\n                float4 param_3 = _6683;\n                float4 param_4 = _6697;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7462 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7462, _7462) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7462), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7490;\n            if (L.aniso >= 0.0f)\n            {\n                _7490 = L.b;\n            }\n            else\n            {\n                _7490 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7490, v), _7490), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7521 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7521.x) + (L.f90.xxx * _7521.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7591 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7591.x) + _7591.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _13234 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_13234 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _13234);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_923_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_923_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8458 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8462 = fa_xm_origin(param_1);\n    float2 _8468 = (uv * _8458) - 0.5f.xx;\n    float2 _8471 = frac(_8468);\n    float2 _8474 = floor(_8468);\n    float2 param_2 = _8458;\n    float2 param_3 = _8462;\n    float2 param_4 = _8474;\n    float2 param_5 = _8458;\n    float2 param_6 = _8462;\n    float2 param_7 = _8474 + float2(1.0f, 0.0f);\n    float2 param_8 = _8458;\n    float2 param_9 = _8462;\n    float2 param_10 = _8474 + float2(0.0f, 1.0f);\n    float2 param_11 = _8458;\n    float2 param_12 = _8462;\n    float2 param_13 = _8474 + 1.0f.xx;\n    float3 _8516 = _8471.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8516), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8516), _8471.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8535 = max(_923_fa_tr_b.w - 1.0f, 0.0f);\n    float _8539 = clamp(lod, 0.0f, _8535);\n    int _8543 = int(floor(_8539));\n    int param = _8543;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8553 = float(_8543);\n    float _8554 = _8539 - _8553;\n    bool _8556 = _8554 > 0.001000000047497451305389404296875f;\n    bool _8563;\n    if (_8556)\n    {\n        _8563 = _8553 < _8535;\n    }\n    else\n    {\n        _8563 = _8556;\n    }\n    if (_8563)\n    {\n        int param_2 = _8543 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8554.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8589 = fa_env_brdf(param, param_1);\n    float3 _8613 = ((1.0f.xxx - clamp((f0 * _8589.x) + (f90.xxx * _8589.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8613;\n    float _8619 = max(s.thickness, 0.0f);\n    bool _8624 = _8619 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8624)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8619);\n    }\n    bool _8649 = _923_fa_tr_a.w > 1.5f;\n    bool _8655;\n    if (_8649)\n    {\n        _8655 = _923_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8655 = _8649;\n    }\n    bool _8662;\n    if (!_8655)\n    {\n        _8662 = _923_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8662 = _8655;\n    }\n    if (_8662)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8677 = float4(fa_world_pos, 1.0f);\n    float _8682 = dot(_923_fa_ct_vpw, _8677);\n    float2 uv0 = 0.5f.xx;\n    if (_8682 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8700 = float2(dot(_923_fa_ct_vpx, _8677), dot(_923_fa_ct_vpy, _8677)) / _8682.xx;\n        float _8708;\n        if (_923_fa_ct_a.y > 0.5f)\n        {\n            _8708 = (_8700.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8708 = 0.5f - (_8700.y * 0.5f);\n        }\n        uv0 = float2((_8700.x * 0.5f) + 0.5f, _8708);\n    }\n    if (_923_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8729 = fa_xm_size(param_2);\n        float2 _8737 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8729);\n        if (fa_screen_tex.Load(int3(int2(_8737), 0)).w > 0.5f)\n        {\n            int _8757 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8779 = abs(dx) > _8757;\n                    bool _8787;\n                    if (!_8779)\n                    {\n                        _8787 = abs(dy) > _8757;\n                    }\n                    else\n                    {\n                        _8787 = _8779;\n                    }\n                    if (_8787)\n                    {\n                        continue;\n                    }\n                    float4 _8808 = fa_screen_tex.Load(int3(int2(clamp(_8737 + float2(float(dx), float(dy)), 0.0f.xx, _8729 - 1.0f.xx)), 0));\n                    if (_8808.w > 0.5f)\n                    {\n                        acc += _8808.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8613 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8624)\n    {\n        float4 _8856 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8619), 1.0f);\n        float _8861 = dot(_923_fa_ct_vpw, _8856);\n        uv = 0.5f.xx;\n        if (_8861 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8878 = float2(dot(_923_fa_ct_vpx, _8856), dot(_923_fa_ct_vpy, _8856)) / _8861.xx;\n            float _8886;\n            if (_923_fa_ct_a.y > 0.5f)\n            {\n                _8886 = (_8878.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8886 = 0.5f - (_8878.y * 0.5f);\n            }\n            uv = float2((_8878.x * 0.5f) + 0.5f, _8886);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_923_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2619_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2619_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4902 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4905;\n            if (_4902 == 0)\n            {\n                _4905 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4913;\n                if (_4902 == 1)\n                {\n                    _4913 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4921;\n                    if (_4902 == 2)\n                    {\n                        _4921 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4929;\n                        if (_4902 == 3)\n                        {\n                            _4929 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4939 = (_4902 == 4).xxx;\n                            _4929 = float3(_4939.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4939.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4939.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4921 = _4929;\n                    }\n                    _4913 = _4921;\n                }\n                _4905 = _4913;\n            }\n            paint = lerp(_4905, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4961 = int(_2619_fa_shadow_cfg.x + 0.5f);\n    float _4971 = dot(world - _2619_fa_shadow_eye.xyz, _2619_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4974 = _4961 > 0;\n    bool _4983;\n    if (_4974)\n    {\n        int param = _4961 - 1;\n        _4983 = _4971 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4983 = _4974;\n    }\n    if (_4983)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4987 = _4961 > 1;\n        bool _4994;\n        if (_4987)\n        {\n            _4994 = _4971 > _2619_fa_shadow_split.x;\n        }\n        else\n        {\n            _4994 = _4987;\n        }\n        if (_4994)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4998 = _4961 > 2;\n        bool _5005;\n        if (_4998)\n        {\n            _5005 = _4971 > _2619_fa_shadow_split.y;\n        }\n        else\n        {\n            _5005 = _4998;\n        }\n        if (_5005)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5009 = _4961 > 3;\n        bool _5016;\n        if (_5009)\n        {\n            _5016 = _4971 > _2619_fa_shadow_split.z;\n        }\n        else\n        {\n            _5016 = _5009;\n        }\n        if (_5016)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_923_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _13286 = int(fa_pv_info.x + 0.5f);\n    float3 _13290;\n    if (_13286 == 0)\n    {\n        _13290 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _13297;\n        if (_13286 == 1)\n        {\n            _13297 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _13307 = (_13286 == 2).xxx;\n            _13297 = float3(_13307.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _13307.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _13307.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _13290 = _13297;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _13290 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10317 = int2(frag) & int2(3, 3);\n    int _10320 = _10317.x;\n    int _10323 = _10317.y;\n    int _10324 = _10323 & 1;\n    int _10337 = _10323 >> 1;\n    return (float((4 * ((2 * ((_10320 & 1) ^ _10324)) + _10324)) + ((2 * ((_10320 >> 1) ^ _10337)) + _10337)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10360 = _923_fa_retro.z > 0.5f;\n    if (_10360)\n    {\n        float3 param = c;\n        float3 _10365 = fa_linear_to_srgb(param);\n        c = _10365;\n    }\n    float _10370 = exp2(_923_fa_retro.x) - 1.0f;\n    float _10375;\n    if (_923_fa_retro.y > 0.5f)\n    {\n        float _10385;\n        if (gl_FragCoord.x >= _923_fa_stereo_px.x)\n        {\n            _10385 = _923_fa_stereo_px.x;\n        }\n        else\n        {\n            _10385 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10385, 0.0f);\n        _10375 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10375 = 0.5f;\n    }\n    c = floor((c * _10370) + _10375.xxx) / _10370.xxx;\n    if (_10360)\n    {\n        float3 param_2 = c;\n        float3 _10415 = fa_srgb_to_linear(param_2);\n        c = _10415;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _14502 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _14502 = -_14502;\n    }\n    float2 param = fa_uv;\n    float2 _13539 = fa_retro_uv(param);\n    bool _13546 = _923_fa_stereo_px.x > 0.0f;\n    bool _13554;\n    if (_13546)\n    {\n        _13554 = gl_FragCoord.x >= _923_fa_stereo_px.x;\n    }\n    else\n    {\n        _13554 = _13546;\n    }\n    float4 _13555;\n    if (_13554)\n    {\n        _13555 = _923_fa_camera_pos_r;\n    }\n    else\n    {\n        _13555 = _923_fa_camera_pos;\n    }\n    float3 _13567 = normalize(_13555.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _14515 = { fa_world_pos, _14502, fa_world_tangent, _13539, fa_vertex_color, _13567, gl_FrontFacing };\n    SurfaceInput param_2 = _14515;\n    Surface _13575 = fa_standard_surface(param_2);\n    float3 _14533 = _13575.albedo;\n    float _14534 = _13575.alpha;\n    float3 _14535 = _13575.normal;\n    float _14536 = _13575.metallic;\n    float _14537 = _13575.roughness;\n    float _14538 = _13575.occlusion;\n    float3 _14539 = _13575.emission;\n    float _14540 = _13575.clearcoat;\n    float _14541 = _13575.clearcoat_roughness;\n    float3 _14542 = _13575.sheen_color;\n    float _14543 = _13575.sheen_roughness;\n    float _14544 = _13575.anisotropy;\n    float _14545 = _13575.anisotropy_rotation;\n    float _14546 = _13575.specular;\n    float _14547 = _13575.ior;\n    float3 _14548 = _13575.specular_color;\n    float _14549 = _13575.transmission;\n    float _14550 = _13575.thickness;\n    float3 _14551 = _13575.attenuation_color;\n    float _14552 = _13575.attenuation_distance;\n    float _14553 = _13575.hair;\n    float _14554 = _13575.hair_shift;\n    float _14555 = _13575.hair_secondary_shift;\n    float3 _14556 = _13575.hair_secondary_color;\n    float _14557 = _13575.hair_wrap;\n    float2 _14558 = _13575.hair_flow;\n    SurfaceInput _14523 = { fa_world_pos, _14502, fa_world_tangent, _13539, fa_vertex_color, _13567, gl_FrontFacing };\n    SurfaceInput param_3 = _14523;\n    Surface param_4 = _13575;\n    surface(param_3, param_4);\n    _14533 = param_4.albedo;\n    _14534 = param_4.alpha;\n    _14535 = param_4.normal;\n    _14536 = param_4.metallic;\n    _14537 = param_4.roughness;\n    _14538 = param_4.occlusion;\n    _14539 = param_4.emission;\n    _14540 = param_4.clearcoat;\n    _14541 = param_4.clearcoat_roughness;\n    _14542 = param_4.sheen_color;\n    _14543 = param_4.sheen_roughness;\n    _14544 = param_4.anisotropy;\n    _14545 = param_4.anisotropy_rotation;\n    _14546 = param_4.specular;\n    _14547 = param_4.ior;\n    _14548 = param_4.specular_color;\n    _14549 = param_4.transmission;\n    _14550 = param_4.thickness;\n    _14551 = param_4.attenuation_color;\n    _14552 = param_4.attenuation_distance;\n    _14553 = param_4.hair;\n    _14554 = param_4.hair_shift;\n    _14555 = param_4.hair_secondary_shift;\n    _14556 = param_4.hair_secondary_color;\n    _14557 = param_4.hair_wrap;\n    _14558 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _14502;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14533 = param_7;\n    _14535 = param_8;\n    if (_923_fa_emissive.w < 0.5f)\n    {\n        Surface _14664 = { _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544, _14545, _14546, _14547, _14548, _14549, _14550, _14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558 };\n        Surface param_9 = _14664;\n        float3 param_10 = _14502;\n        fa_apply_weather(param_9, param_10);\n        _14533 = param_9.albedo;\n        _14534 = param_9.alpha;\n        _14535 = param_9.normal;\n        _14536 = param_9.metallic;\n        _14537 = param_9.roughness;\n        _14538 = param_9.occlusion;\n        _14539 = param_9.emission;\n        _14540 = param_9.clearcoat;\n        _14541 = param_9.clearcoat_roughness;\n        _14542 = param_9.sheen_color;\n        _14543 = param_9.sheen_roughness;\n        _14544 = param_9.anisotropy;\n        _14545 = param_9.anisotropy_rotation;\n        _14546 = param_9.specular;\n        _14547 = param_9.ior;\n        _14548 = param_9.specular_color;\n        _14549 = param_9.transmission;\n        _14550 = param_9.thickness;\n        _14551 = param_9.attenuation_color;\n        _14552 = param_9.attenuation_distance;\n        _14553 = param_9.hair;\n        _14554 = param_9.hair_shift;\n        _14555 = param_9.hair_secondary_shift;\n        _14556 = param_9.hair_secondary_color;\n        _14557 = param_9.hair_wrap;\n        _14558 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_923_fa_emissive.w > 0.5f)\n    {\n        result = _14533;\n    }\n    else\n    {\n        float3 _13627 = normalize(_14535);\n        bool _13633 = _923_fa_pv.y > 0.5f;\n        bool _13639;\n        if (_13633)\n        {\n            _13639 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _13639 = _13633;\n        }\n        if (_13639)\n        {\n            float3 param_11 = _13627;\n            float3 param_12 = _13567;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13650 = clamp(_14536, 0.0f, 1.0f);\n        float _13654 = clamp(_14537, 0.0500000007450580596923828125f, 1.0f);\n        float _13658 = _13654 * _13654;\n        float _13662 = _13658 * _13658;\n        float _13667 = max(dot(_13627, _13567), 9.9999997473787516355514526367188e-05f);\n        float _13673 = 1.0f - _13650;\n        float _13674 = clamp(_14549, 0.0f, 1.0f) * _13673;\n        float3 _13683 = (_14533 * _13673) * (1.0f - _13674);\n        float3 _13690 = lerp(0.039999999105930328369140625f.xxx, _14533, _13650.xxx);\n        float3 f0 = _13690;\n        SurfaceInput _14531 = { fa_world_pos, _14502, fa_world_tangent, _13539, fa_vertex_color, _13567, gl_FrontFacing };\n        SurfaceInput param_13 = _14531;\n        Surface _14717 = { _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544, _14545, _14546, _14547, _14548, _14549, _14550, _14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558 };\n        Surface param_14 = _14717;\n        float3 param_15 = _13627;\n        float3 param_16 = _13567;\n        float param_17 = _13650;\n        float param_18 = _13654;\n        float3 param_19 = _13690;\n        FaLayers _13706 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _13627;\n        float3 lit = (fa_indirect_diffuse(param_20) * _13683) * _14538;\n        if (_13706.on)\n        {\n            lit *= _13706.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_923_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _13804;\n        float _13875;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _13747 = fa_cl_light(param_21);\n            int param_22 = _13747;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            bool _13761 = (_923_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _13768;\n            if (_13761)\n            {\n                int param_23 = _13747;\n                _13768 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _13768 = _13761;\n            }\n            if (_13768)\n            {\n                continue;\n            }\n            float3 sgn = _14502;\n            bool _13777 = _923_fa_leaf_a.x > 0.0f;\n            bool _13784;\n            if (_13777)\n            {\n                int param_24 = _13747;\n                _13784 = fa_light_type(param_24) < 2.5f;\n            }\n            else\n            {\n                _13784 = _13777;\n            }\n            if (_13784)\n            {\n                int param_25 = _13747;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _14502;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _13803;\n            if (_13706.on)\n            {\n                _13803 = _13706.coat > 0.0f;\n            }\n            else\n            {\n                _13803 = _13706.on;\n            }\n            if (_13803)\n            {\n                _13804 = _13706.nc;\n            }\n            else\n            {\n                _13804 = _13627;\n            }\n            bool _13824;\n            if (!_13777)\n            {\n                _13824 = _13706.on && _13706.hair_on;\n            }\n            else\n            {\n                _13824 = _13777;\n            }\n            int param_28 = _13747;\n            float3 param_29 = fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _13627;\n            float3 param_32 = _13804;\n            bool param_33 = _13824;\n            LightSample _13839 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _13846 = dot(_13627, _13839.direction);\n            float _13847 = max(_13846, 0.0f);\n            float _13853 = _13839.attenuation * _13839.shadow;\n            float3 _13858 = normalize(_13839.direction + _13567);\n            float _13863 = max(dot(_13627, _13858), 0.0f);\n            float _13868 = max(dot(_13567, _13858), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_13706.on)\n                {\n                    _13875 = _13706.f90;\n                }\n                else\n                {\n                    _13875 = 1.0f;\n                }\n                int param_34 = _13747;\n                float3 param_35 = fa_world_pos;\n                float3 param_36 = _13627;\n                float3 param_37 = _13567;\n                float3 param_38 = _13683;\n                float3 param_39 = f0;\n                float param_40 = _13875;\n                float param_41 = _13654;\n                float param_42 = _13667;\n                float param_43 = _13853;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_13706.on)\n                {\n                    FaLayers param_44 = _13706;\n                    float3 param_45 = area;\n                    int param_46 = _13747;\n                    float3 param_47 = _13627;\n                    float3 param_48 = _13567;\n                    float3 param_49 = _13839.direction;\n                    float param_50 = _13667;\n                    float param_51 = _13853;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_13706.on)\n                {\n                    FaLayers param_52 = _13706;\n                    float3 param_53 = _13683;\n                    float3 param_54 = f0;\n                    float3 param_55 = _13627;\n                    float3 param_56 = _13567;\n                    float3 param_57 = _13839.direction;\n                    float3 param_58 = _13858;\n                    float param_59 = _13847;\n                    float param_60 = _13667;\n                    float param_61 = _13863;\n                    float param_62 = _13868;\n                    float param_63 = _13658;\n                    float param_64 = _13662;\n                    int param_65 = _13747;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _13853));\n                }\n                else\n                {\n                    float _13979 = ((_13863 * _13863) * (_13662 - 1.0f)) + 1.0f;\n                    int param_66 = _13747;\n                    lit += (((_13683 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13868, 5.0f))) * (((_13662 / ((3.1415927410125732421875f * _13979) * _13979)) * (0.5f / max(lerp((2.0f * _13847) * _13667, _13847 + _13667, _13658), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13847))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_13847 * _13853));\n                }\n            }\n            if (_13777 && (!fa_light_is_area))\n            {\n                float _14047 = clamp(-_13846, 0.0f, 1.0f);\n                if (_14047 > 0.0f)\n                {\n                    int param_67 = _13747;\n                    lit += (((_13683 * _923_fa_leaf_b.xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_13853 * _14047) * pow(clamp(dot(_13567, -_13839.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _923_fa_leaf_a.y)) * _923_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_923_fa_gi_px.z > 0.5f)\n        {\n            float3 param_68 = fa_world_pos;\n            float3 param_69 = _13683;\n            float3 param_70 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _14099 = fa_rt_many(param_68, param_69, param_70);\n            lit += _14099;\n        }\n        FaLayers param_71 = _13706;\n        float3 param_72 = _13627;\n        float3 param_73 = _13567;\n        float3 param_74 = f0;\n        float param_75 = _13654;\n        float param_76 = _14538;\n        float3 param_77 = _13627;\n        float param_78 = _13654;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_13674 > 0.0f)\n        {\n            float _14130;\n            if (_13706.on)\n            {\n                _14130 = _13706.f90;\n            }\n            else\n            {\n                _14130 = 1.0f;\n            }\n            float _14138;\n            if (_13706.on)\n            {\n                _14138 = _13706.base_scale;\n            }\n            else\n            {\n                _14138 = 1.0f;\n            }\n            Surface _14744 = { _14533, _14534, _14535, _14536, _14537, _14538, _14539, _14540, _14541, _14542, _14543, _14544, _14545, _14546, _14547, _14548, _14549, _14550, _14551, _14552, _14553, _14554, _14555, _14556, _14557, _14558 };\n            Surface param_79 = _14744;\n            float3 param_80 = _13627;\n            float3 param_81 = _13567;\n            float param_82 = _13654;\n            float3 param_83 = f0;\n            float param_84 = _14130;\n            float param_85 = _14138;\n            float param_86 = _13674;\n            float param_87 = fa_tr_blend;\n            float3 _14162 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _14162;\n        }\n        result = lit;\n    }\n    float3 _14169 = result;\n    float3 _14170 = _14169 + _14539;\n    result = _14170;\n    float3 param_88 = _14170;\n    float3 param_89 = fa_world_pos;\n    float3 _14176 = fa_shadow_debug(param_88, param_89);\n    result = _14176;\n    float3 param_90 = _14176;\n    result = fa_pv_debug(param_90);\n    bool _14182 = _923_fa_fog.w > 0.0f;\n    bool _14189;\n    if (!_14182)\n    {\n        _14189 = _923_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _14189 = _14182;\n    }\n    if (_14189)\n    {\n        bool _14205;\n        if (_13546)\n        {\n            _14205 = gl_FragCoord.x >= _923_fa_stereo_px.x;\n        }\n        else\n        {\n            _14205 = _13546;\n        }\n        float4 _14206;\n        if (_14205)\n        {\n            _14206 = _923_fa_camera_pos_r;\n        }\n        else\n        {\n            _14206 = _923_fa_camera_pos;\n        }\n        float3 _14216 = fa_world_pos - _14206.xyz;\n        float _14222 = dot(_14216, _923_fa_fog_c.xyz);\n        bool _14226 = _923_fa_fog_c.w > 0.5f;\n        float _14227;\n        if (_14226)\n        {\n            _14227 = _14222;\n        }\n        else\n        {\n            _14227 = length(_14216);\n        }\n        float _14239 = _14227 - _923_fa_fog_b.x;\n        if (_14239 > 0.0f)\n        {\n            float _14248 = _923_fa_fog.w * _14239;\n            float tau = _14248 * _14248;\n            if (_923_fa_fog_b.y > 0.0f)\n            {\n                float _14264;\n                if (_14226)\n                {\n                    _14264 = fa_world_pos.y - (_923_fa_fog_c.y * _14222);\n                }\n                else\n                {\n                    bool _14284;\n                    if (_13546)\n                    {\n                        _14284 = gl_FragCoord.x >= _923_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _14284 = _13546;\n                    }\n                    float4 _14285;\n                    if (_14284)\n                    {\n                        _14285 = _923_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _14285 = _923_fa_camera_pos;\n                    }\n                    _14264 = _14285.y;\n                }\n                float _14304 = lerp(_14264, fa_world_pos.y, clamp(_923_fa_fog_b.x / _14227, 0.0f, 1.0f));\n                float _14308 = fa_world_pos.y - _14304;\n                float _14313 = _14304 - _923_fa_fog_b.z;\n                float _14318 = fa_world_pos.y - _923_fa_fog_b.z;\n                bool _14321 = _14313 <= 0.0f;\n                bool _14322 = !_14321;\n                bool _14328;\n                if (_14322)\n                {\n                    _14328 = _923_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14328 = _14321;\n                }\n                float _14329;\n                if (_14328)\n                {\n                    _14329 = _923_fa_fog_b.y;\n                }\n                else\n                {\n                    _14329 = _923_fa_fog_b.y * exp(-min(_923_fa_fog_b.w * _14313, 80.0f));\n                }\n                bool _14356;\n                if (_14322)\n                {\n                    _14356 = _923_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14356 = _14321;\n                }\n                float _14357;\n                if (_14356)\n                {\n                    _14357 = _923_fa_fog_b.y * _14313;\n                }\n                else\n                {\n                    _14357 = (_923_fa_fog_b.y * (1.0f - exp(-min(_923_fa_fog_b.w * _14313, 80.0f)))) / _923_fa_fog_b.w;\n                }\n                bool _14382 = _14318 <= 0.0f;\n                bool _14389;\n                if (!_14382)\n                {\n                    _14389 = _923_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _14389 = _14382;\n                }\n                float _14390;\n                if (_14389)\n                {\n                    _14390 = _923_fa_fog_b.y * _14318;\n                }\n                else\n                {\n                    _14390 = (_923_fa_fog_b.y * (1.0f - exp(-min(_923_fa_fog_b.w * _14318, 80.0f)))) / _923_fa_fog_b.w;\n                }\n                float _14417;\n                if (abs(_14308) < 0.001000000047497451305389404296875f)\n                {\n                    _14417 = _14329;\n                }\n                else\n                {\n                    _14417 = (_14390 - _14357) / _14308;\n                }\n                tau += (_14239 * max(_14417, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_923_fa_retro.w > 0.5f)\n            {\n                f = clamp((_14227 - _923_fa_retro_b.x) / max(_923_fa_retro_b.y - _923_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _923_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _14470 = 1.0f - fa_tr_blend;\n        result /= _14470.xxx;\n        _14534 *= _14470;\n    }\n    if (_923_fa_retro.x > 0.0f)\n    {\n        float3 param_91 = result;\n        float3 _14487 = fa_retro_depth(param_91);\n        result = _14487;\n    }\n    fa_frag_color = float4(result, _14534);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_62",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_182",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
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
      }
    },
    "mesh_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _98_fa_view_proj : packoffset(c0);\n    row_major float4x4 _98_fa_light_vp : packoffset(c4);\n    float4 _98_fa_uv_scale : packoffset(c8);\n    float4 _98_fa_time : packoffset(c9);\n    float4 _98_fa_lm_so : packoffset(c10);\n    float4 _98_fa_retro : packoffset(c11);\n    float4 _98_fa_weather : packoffset(c12);\n    float4 _98_fa_weather2 : packoffset(c13);\n    float4 _98_fa_wind_a : packoffset(c14);\n    float4 _98_fa_wind_b : packoffset(c15);\n    row_major float4x4 _98_fa_view_proj_r : packoffset(c16);\n    float4 _98_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _243_lift : packoffset(c0);\n    float _243_fa_pad0 : packoffset(c0.y);\n    float _243_fa_pad1 : packoffset(c0.z);\n    float _243_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _387_fa_skin_info : packoffset(c0);\n    float4 _387_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _390 = int(_387_fa_skin_info.y);\n    return (_390 == (-2)) ? fa_anim_header : _390;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _400 = fa_morph_header();\n    if (_400 < 0)\n    {\n        return;\n    }\n    int param = _400;\n    float4 _409 = fa_pal_texel(param);\n    int _415 = min(int(_409.x), 64);\n    int _419 = int(_409.y);\n    int _424 = max(int(_409.z), 1);\n    int _428 = int(_409.w);\n    int _431 = _428 & 1;\n    int _432 = 1 + _431;\n    int _436 = _432 + ((_428 >> 1) & 1);\n    if (gl_VertexIndex >= _419)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _475;\n    for (int i = 0; i < _415; i++)\n    {\n        int param_1 = (_400 + 1) + (i >> 1);\n        float4 _470 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _475 = _470.xy;\n        }\n        else\n        {\n            _475 = _470.zw;\n        }\n        int _493 = ((int(_475.x) * _419) + gl_VertexIndex) * _436;\n        int param_2 = _493;\n        int param_3 = _424;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _475.y);\n        if (shading)\n        {\n            if (_431 != 0)\n            {\n                int param_4 = _493 + 1;\n                int param_5 = _424;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _475.y);\n            }\n            if ((_428 & 2) != 0)\n            {\n                int param_6 = _493 + _432;\n                int param_7 = _424;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _475.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _552 = tangent;\n    float3 _554 = _552.xyz + dt;\n    tangent.x = _554.x;\n    tangent.y = _554.y;\n    tangent.z = _554.z;\n    bool _568;\n    if (shading)\n    {\n        _568 = int(_387_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _568 = shading;\n    }\n    if (_568)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_428 & 2) != 0)\n        {\n            float4 _584 = tangent;\n            float4 _586 = tangent;\n            float4 _591 = tangent;\n            float3 _593 = _591.xyz * rsqrt(max(dot(_584.xyz, _586.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _593.x;\n            tangent.y = _593.y;\n            tangent.z = _593.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _278 = cross(model[1].xyz, model[2].xyz);\n    float _282 = (dot(model[0].xyz, _278) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _810 = { mul(float4(position, 1.0f), model).xyz, (((_278 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _282, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _282), texcoord0 * _98_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _810;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _243_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _106 = _98_fa_stereo.x > 0.5f;\n    bool _116;\n    if (_106)\n    {\n        _116 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98_fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98_fa_view_proj;\n    }\n    return _118;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _135 = _98_fa_retro.x > 0.0f;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0f;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98_fa_retro.x * _98_fa_retro.y, _98_fa_retro.x) * 0.5f;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / _159.xx) * _155) + 0.5f.xx) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _183;\n    if (_98_fa_retro.z > 0.5f)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _625 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _814 = _625.uv;\n    VertexData param_6 = _625;\n    vertex(param_6);\n    _814 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _654 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _654;\n    float4 param_7 = _654;\n    float4 _657 = fa_retro_snap(param_7);\n    clip = _657;\n    float2 param_8 = _814;\n    float4 param_9 = _657;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_98_fa_stereo.x > 0.5f)\n    {\n        float _676 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _844 = clip;\n        inside = _844.w + (_676 * _844.x);\n        _844.x = (0.5f * _844.x) + ((0.5f * _676) * _844.w);\n        clip = _844;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_94",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_212",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_358",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n    row_major float4x4 _89_fa_view_proj_r : packoffset(c16);\n    float4 _89_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _233_lift : packoffset(c0);\n    float _233_fa_pad0 : packoffset(c0.y);\n    float _233_fa_pad1 : packoffset(c0.z);\n    float _233_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _399_fa_skin_info : packoffset(c0);\n    float4 _399_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _365 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _365) & 65535u);\n    return float((weights[i >> 1] >> _365) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_399_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _412 = int(_399_fa_skin_layout.x);\n    if (_412 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _429 = asfloat(weights[i]);\n            int _442 = base + ((int(joints[i]) + ((_429 < 0.0f) ? 256 : 0)) * 3);\n            float _445 = abs(_429);\n            int param = _442;\n            r0 += (fa_pal_texel(param) * _445);\n            int param_1 = _442 + 1;\n            r1 += (fa_pal_texel(param_1) * _445);\n            int param_2 = _442 + 2;\n            r2 += (fa_pal_texel(param_2) * _445);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _412)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _496 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_496 == 0.0f)\n            {\n                break;\n            }\n            int _507 = base + (param_6 * 3);\n            total += _496;\n            int param_7 = _507;\n            r0 += (fa_pal_texel(param_7) * _496);\n            int param_8 = _507 + 1;\n            r1 += (fa_pal_texel(param_8) * _496);\n            int param_9 = _507 + 2;\n            r2 += (fa_pal_texel(param_9) * _496);\n        }\n        if ((_412 < 8) && (total > 0.0f))\n        {\n            float4 _545 = total.xxxx;\n            r0 /= _545;\n            r1 /= _545;\n            r2 /= _545;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _799 = { mul(float4(position, 1.0f), model).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _799;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _233_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _96 = _89_fa_stereo.x > 0.5f;\n    bool _106;\n    if (_96)\n    {\n        _106 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89_fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89_fa_view_proj;\n    }\n    return _108;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _125 = _89_fa_retro.x > 0.0f;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0f;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / _149.xx) * _145) + 0.5f.xx) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _173;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _619 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _803 = _619.uv;\n    VertexData param_6 = _619;\n    vertex(param_6);\n    _803 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _648 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _648;\n    float4 param_7 = _648;\n    float4 _651 = fa_retro_snap(param_7);\n    clip = _651;\n    float2 param_8 = _803;\n    float4 param_9 = _651;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_89_fa_stereo.x > 0.5f)\n    {\n        float _670 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _837 = clip;\n        inside = _837.w + (_670 * _837.x);\n        _837.x = (0.5f * _837.x) + ((0.5f * _670) * _837.w);\n        clip = _837;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _764 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_764, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_84",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_201",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_369",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 14,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _114_fa_view_proj : packoffset(c0);\n    row_major float4x4 _114_fa_light_vp : packoffset(c4);\n    float4 _114_fa_uv_scale : packoffset(c8);\n    float4 _114_fa_time : packoffset(c9);\n    float4 _114_fa_lm_so : packoffset(c10);\n    float4 _114_fa_retro : packoffset(c11);\n    float4 _114_fa_weather : packoffset(c12);\n    float4 _114_fa_weather2 : packoffset(c13);\n    float4 _114_fa_wind_a : packoffset(c14);\n    float4 _114_fa_wind_b : packoffset(c15);\n    row_major float4x4 _114_fa_view_proj_r : packoffset(c16);\n    float4 _114_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _258_lift : packoffset(c0);\n    float _258_fa_pad0 : packoffset(c0.y);\n    float _258_fa_pad1 : packoffset(c0.z);\n    float _258_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _424_fa_skin_info : packoffset(c0);\n    float4 _424_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _649 = int(_424_fa_skin_info.y);\n    return (_649 == (-2)) ? fa_anim_header : _649;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _659 = fa_morph_header();\n    if (_659 < 0)\n    {\n        return;\n    }\n    int param = _659;\n    float4 _668 = fa_pal_texel(param);\n    int _674 = min(int(_668.x), 64);\n    int _678 = int(_668.y);\n    int _683 = max(int(_668.z), 1);\n    int _687 = int(_668.w);\n    int _690 = _687 & 1;\n    int _691 = 1 + _690;\n    int _695 = _691 + ((_687 >> 1) & 1);\n    if (gl_VertexIndex >= _678)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _734;\n    for (int i = 0; i < _674; i++)\n    {\n        int param_1 = (_659 + 1) + (i >> 1);\n        float4 _729 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _734 = _729.xy;\n        }\n        else\n        {\n            _734 = _729.zw;\n        }\n        int _752 = ((int(_734.x) * _678) + gl_VertexIndex) * _695;\n        int param_2 = _752;\n        int param_3 = _683;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _734.y);\n        if (shading)\n        {\n            if (_690 != 0)\n            {\n                int param_4 = _752 + 1;\n                int param_5 = _683;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _734.y);\n            }\n            if ((_687 & 2) != 0)\n            {\n                int param_6 = _752 + _691;\n                int param_7 = _683;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _734.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _811 = tangent;\n    float3 _813 = _811.xyz + dt;\n    tangent.x = _813.x;\n    tangent.y = _813.y;\n    tangent.z = _813.z;\n    bool _827;\n    if (shading)\n    {\n        _827 = int(_424_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _827 = shading;\n    }\n    if (_827)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_687 & 2) != 0)\n        {\n            float4 _843 = tangent;\n            float4 _845 = tangent;\n            float4 _850 = tangent;\n            float3 _852 = _850.xyz * rsqrt(max(dot(_843.xyz, _845.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _852.x;\n            tangent.y = _852.y;\n            tangent.z = _852.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _390 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _390) & 65535u);\n    return float((weights[i >> 1] >> _390) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_424_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _437 = int(_424_fa_skin_layout.x);\n    if (_437 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _454 = asfloat(weights[i]);\n            int _467 = base + ((int(joints[i]) + ((_454 < 0.0f) ? 256 : 0)) * 3);\n            float _470 = abs(_454);\n            int param = _467;\n            r0 += (fa_pal_texel(param) * _470);\n            int param_1 = _467 + 1;\n            r1 += (fa_pal_texel(param_1) * _470);\n            int param_2 = _467 + 2;\n            r2 += (fa_pal_texel(param_2) * _470);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _437)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _521 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_521 == 0.0f)\n            {\n                break;\n            }\n            int _532 = base + (param_6 * 3);\n            total += _521;\n            int param_7 = _532;\n            r0 += (fa_pal_texel(param_7) * _521);\n            int param_8 = _532 + 1;\n            r1 += (fa_pal_texel(param_8) * _521);\n            int param_9 = _532 + 2;\n            r2 += (fa_pal_texel(param_9) * _521);\n        }\n        if ((_437 < 8) && (total > 0.0f))\n        {\n            float4 _570 = total.xxxx;\n            r0 /= _570;\n            r1 /= _570;\n            r2 /= _570;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _293 = cross(model[1].xyz, model[2].xyz);\n    float _297 = (dot(model[0].xyz, _293) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1079 = { mul(float4(position, 1.0f), model).xyz, (((_293 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _297, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _297), texcoord0 * _114_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1079;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _258_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _121 = _114_fa_stereo.x > 0.5f;\n    bool _131;\n    if (_121)\n    {\n        _131 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114_fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114_fa_view_proj;\n    }\n    return _133;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _150 = _114_fa_retro.x > 0.0f;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0f;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114_fa_retro.x * _114_fa_retro.y, _114_fa_retro.x) * 0.5f;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / _174.xx) * _170) + 0.5f.xx) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _198;\n    if (_114_fa_retro.z > 0.5f)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _884 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1083 = _884.uv;\n    VertexData param_6 = _884;\n    vertex(param_6);\n    _1083 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _913 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _913;\n    float4 param_7 = _913;\n    float4 _916 = fa_retro_snap(param_7);\n    clip = _916;\n    float2 param_8 = _1083;\n    float4 param_9 = _916;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_114_fa_stereo.x > 0.5f)\n    {\n        float _935 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1125 = clip;\n        inside = _1125.w + (_935 * _1125.x);\n        _1125.x = (0.5f * _1125.x) + ((0.5f * _935) * _1125.w);\n        clip = _1125;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1049 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1049, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_110",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_227",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_395",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_923",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2619",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 6
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 7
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
              "hlsl_register_t_n": 8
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
              "hlsl_register_t_n": 9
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
              "hlsl_register_t_n": 10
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
              "hlsl_register_t_n": 11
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
              "hlsl_register_t_n": 12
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1
          },
          {
            "slot": 15,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _83_fa_view_proj : packoffset(c0);\n    row_major float4x4 _83_fa_light_vp : packoffset(c4);\n    float4 _83_fa_uv_scale : packoffset(c8);\n    float4 _83_fa_time : packoffset(c9);\n    float4 _83_fa_lm_so : packoffset(c10);\n    float4 _83_fa_retro : packoffset(c11);\n    float4 _83_fa_weather : packoffset(c12);\n    float4 _83_fa_weather2 : packoffset(c13);\n    float4 _83_fa_wind_a : packoffset(c14);\n    float4 _83_fa_wind_b : packoffset(c15);\n    row_major float4x4 _83_fa_view_proj_r : packoffset(c16);\n    float4 _83_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _234_lift : packoffset(c0);\n    float _234_fa_pad0 : packoffset(c0.y);\n    float _234_fa_pad1 : packoffset(c0.z);\n    float _234_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _400_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _400_fa_vel_prev_vp : packoffset(c4);\n    float4 _400_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _83_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _269 = cross(model[1].xyz, model[2].xyz);\n    float _273 = (dot(model[0].xyz, _269) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _670 = { mul(float4(position, 1.0f), model).xyz, (((_269 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _273, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _273), texcoord0 * _83_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _670;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _234_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _92 = _83_fa_stereo.x > 0.5f;\n    bool _102;\n    if (_92)\n    {\n        _102 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83_fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83_fa_view_proj;\n    }\n    return _104;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _83_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83_fa_retro.x * _83_fa_retro.y, _83_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_83_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _404;\n    if (has_prev)\n    {\n        _404 = _400_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _404 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _419 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _671 = _419.world_pos;\n    float2 _674 = _419.uv;\n    VertexData param_6 = _419;\n    vertex(param_6);\n    _671 = param_6.world_pos;\n    _674 = param_6.uv;\n    float4 _433 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _451 = mul(_433, fa_view_proj_eye());\n    float4 clip = _451;\n    float4 param_7 = _451;\n    float4 _457 = fa_retro_snap(param_7);\n    clip = _457;\n    float2 param_8 = _674;\n    float4 param_9 = _457;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_671, 1.0f), _83_fa_light_vp).z;\n    fa_pre_r0 = float3(_83_fa_light_vp[0].x, _83_fa_light_vp[1].x, _83_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83_fa_light_vp[0].y, _83_fa_light_vp[1].y, _83_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83_fa_light_vp[0].z, _83_fa_light_vp[1].z, _83_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_404)\n    {\n        fa_vtime.x = _400_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_433, _400_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _400_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _225_fa_camera_pos : packoffset(c0);\n    float4 _225_fa_ambient : packoffset(c1);\n    float4 _225_fa_base_color : packoffset(c2);\n    float4 _225_fa_emissive : packoffset(c3);\n    float4 _225_fa_model_emissive : packoffset(c4);\n    float4 _225_fa_pbr : packoffset(c5);\n    float4 _225_fa_maps : packoffset(c6);\n    float4 _225_fa_fog : packoffset(c7);\n    float4 _225_fa_fog_b : packoffset(c8);\n    float4 _225_fa_fog_c : packoffset(c9);\n    float4 _225_fa_counts : packoffset(c10);\n    float4 _225_fa_env_sky : packoffset(c11);\n    float4 _225_fa_env_horizon : packoffset(c12);\n    float4 _225_fa_time : packoffset(c13);\n    float4 _225_fa_cl_vpx : packoffset(c14);\n    float4 _225_fa_cl_vpy : packoffset(c15);\n    float4 _225_fa_cl_vpw : packoffset(c16);\n    float4 _225_fa_cl_fwd : packoffset(c17);\n    float4 _225_fa_cl_grid : packoffset(c18);\n    float4 _225_fa_cl_info : packoffset(c19);\n    float4 _225_fa_layers_a : packoffset(c20);\n    float4 _225_fa_layers_b : packoffset(c21);\n    float4 _225_fa_layers_c : packoffset(c22);\n    float4 _225_fa_layers_d : packoffset(c23);\n    float4 _225_fa_ct_a : packoffset(c24);\n    float4 _225_fa_ct_b : packoffset(c25);\n    float4 _225_fa_ct_vpx : packoffset(c26);\n    float4 _225_fa_ct_vpy : packoffset(c27);\n    float4 _225_fa_ct_vpw : packoffset(c28);\n    float4 _225_fa_ct_fwd : packoffset(c29);\n    float4 _225_fa_tr_a : packoffset(c30);\n    float4 _225_fa_tr_b : packoffset(c31);\n    float4 _225_fa_probe_sh[9] : packoffset(c32);\n    float4 _225_fa_atlas : packoffset(c41);\n    float4 _225_fa_rpa_tile : packoffset(c42);\n    float4 _225_fa_rpa_pos : packoffset(c43);\n    float4 _225_fa_rpa_bx : packoffset(c44);\n    float4 _225_fa_rpa_by : packoffset(c45);\n    float4 _225_fa_rpa_bz : packoffset(c46);\n    float4 _225_fa_rpb_tile : packoffset(c47);\n    float4 _225_fa_rpb_pos : packoffset(c48);\n    float4 _225_fa_rpb_bx : packoffset(c49);\n    float4 _225_fa_rpb_by : packoffset(c50);\n    float4 _225_fa_rpb_bz : packoffset(c51);\n    float4 _225_fa_gi : packoffset(c52);\n    float4 _225_fa_gi_px : packoffset(c53);\n    float4 _225_fa_pv : packoffset(c54);\n    float4 _225_fa_retro : packoffset(c55);\n    float4 _225_fa_retro_b : packoffset(c56);\n    float4 _225_fa_layers_e : packoffset(c57);\n    float4 _225_fa_layers_f : packoffset(c58);\n    float4 _225_fa_leaf_a : packoffset(c59);\n    float4 _225_fa_leaf_b : packoffset(c60);\n    float4 _225_fa_weather : packoffset(c61);\n    float4 _225_fa_weather2 : packoffset(c62);\n    float4 _225_fa_weather3 : packoffset(c63);\n    float4 _225_fa_weather4 : packoffset(c64);\n    float4 _225_fa_camera_pos_r : packoffset(c65);\n    float4 _225_fa_stereo_px : packoffset(c66);\n};\n\nTexture2D<float4> height : register(t5);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _231;\n    if (_225_fa_retro_b.z > 0.5f)\n    {\n        _231 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _231 = uv;\n    }\n    return _231;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _209 = fa_linear_to_srgb(param);\n        c = _209;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _217 = fa_srgb_to_linear(param_1);\n            c = _217;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _225_fa_env_horizon.w);\n    float param = _225_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _277 = fa_tex_fix(param_2, param_3);\n    float4 _991 = base_t;\n    _991.x = _277.x;\n    _991.y = _277.y;\n    _991.z = _277.z;\n    base_t = _991;\n    float4 _293 = (_991 * _225_fa_base_color) * i.vertex_color;\n    float3 _934 = i.world_normal;\n    float2 _957 = 0.0f.xx;\n    if (_225_fa_maps.z > 0.5f)\n    {\n        float param_4 = _225_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _225_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _331 = fa_tex_fix(param_6, param_7);\n        float3 m = (_331 * 2.0f) - 1.0f.xxx;\n        bool _339 = _225_fa_layers_f.w > 0.5f;\n        bool _346;\n        if (_339)\n        {\n            _346 = _225_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _346 = _339;\n        }\n        if (_346)\n        {\n            _957 = m.xy;\n        }\n        else\n        {\n            float3 _355 = m;\n            float2 _357 = _355.xy * _225_fa_maps.x;\n            float3 _999 = _355;\n            _999.x = _357.x;\n            _999.y = _357.y;\n            m = _999;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _999;\n            _934 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _225_fa_env_horizon.w);\n    float param_10 = _225_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _388 = fa_tex_fix(param_12, param_13);\n    float4 _1002 = mrt;\n    _1002.x = _388.x;\n    _1002.y = _388.y;\n    _1002.z = _388.z;\n    mrt = _1002;\n    float4 _420 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _225_fa_env_horizon.w);\n    float param_14 = _225_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _420.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _432 = fa_tex_fix(param_16, param_17);\n    float param_18 = _225_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _225_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _464 = fa_tex_fix(param_20, param_21);\n    float _939 = _225_fa_layers_a.x;\n    float _940 = _225_fa_layers_a.y;\n    float _943 = _225_fa_layers_a.z;\n    float _942 = _225_fa_layers_b.w;\n    float _945 = _225_fa_layers_c.x;\n    if (_225_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_225_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _939 *= _432.y;\n            _940 *= _432.z;\n            _942 *= _420.w;\n        }\n        if (_225_fa_layers_c.z > 1.5f)\n        {\n            _943 *= mrt.x;\n            _945 *= mrt.w;\n        }\n    }\n    Surface _984 = { _293.xyz, _293.w, _934, clamp(_225_fa_pbr.x * _388.z, 0.0f, 1.0f), clamp(_225_fa_pbr.y * _388.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_225_fa_maps.y * (_432.x - 1.0f)), _225_fa_emissive.xyz + (_225_fa_model_emissive.xyz * _464), _939, _940, _225_fa_layers_b.xyz, _942, _943, _225_fa_layers_a.w, _945, _225_fa_layers_c.y, _225_fa_layers_d.xyz, _225_fa_tr_a.x, _225_fa_tr_a.y, _225_fa_tr_b.xyz, _225_fa_tr_a.z, _225_fa_layers_e.x, _225_fa_layers_e.y, _225_fa_layers_e.z, _225_fa_layers_f.xyz, _225_fa_layers_e.w, _957 };\n    return _984;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _805 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _805 = -_805;\n    }\n    float2 param = fa_uv;\n    float2 _634 = fa_retro_uv(param);\n    bool _642 = _225_fa_stereo_px.x > 0.0f;\n    bool _650;\n    if (_642)\n    {\n        _650 = gl_FragCoord.x >= _225_fa_stereo_px.x;\n    }\n    else\n    {\n        _650 = _642;\n    }\n    float4 _651;\n    if (_650)\n    {\n        _651 = _225_fa_camera_pos_r;\n    }\n    else\n    {\n        _651 = _225_fa_camera_pos;\n    }\n    float3 _664 = normalize(_651.xyz - fa_world_pos);\n    SurfaceInput _818 = { fa_world_pos, _805, fa_world_tangent, _634, fa_vertex_color, _664, gl_FrontFacing };\n    SurfaceInput param_1 = _818;\n    SurfaceInput _826 = { fa_world_pos, _805, fa_world_tangent, _634, fa_vertex_color, _664, gl_FrontFacing };\n    SurfaceInput param_2 = _826;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _679 = normalize(param_3.normal);\n    float3 _694 = normalize(float3(dot(fa_pre_r0, _679), dot(fa_pre_r1, _679), dot(fa_pre_r2, _679)));\n    float _706 = _694.z;\n    float2 e = _694.xy / ((abs(_694.x) + abs(_694.y)) + abs(_706)).xx;\n    if (_706 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _749 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _756;\n    if (_749)\n    {\n        _756 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _756 = _749;\n    }\n    if (_756)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_80",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_204",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_371",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _120_fa_view_proj : packoffset(c0);\n    row_major float4x4 _120_fa_light_vp : packoffset(c4);\n    float4 _120_fa_uv_scale : packoffset(c8);\n    float4 _120_fa_time : packoffset(c9);\n    float4 _120_fa_lm_so : packoffset(c10);\n    float4 _120_fa_retro : packoffset(c11);\n    float4 _120_fa_weather : packoffset(c12);\n    float4 _120_fa_weather2 : packoffset(c13);\n    float4 _120_fa_wind_a : packoffset(c14);\n    float4 _120_fa_wind_b : packoffset(c15);\n    row_major float4x4 _120_fa_view_proj_r : packoffset(c16);\n    float4 _120_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _269_lift : packoffset(c0);\n    float _269_fa_pad0 : packoffset(c0.y);\n    float _269_fa_pad1 : packoffset(c0.z);\n    float _269_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _412_fa_skin_info : packoffset(c0);\n    float4 _412_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _847_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _847_fa_vel_prev_vp : packoffset(c4);\n    float4 _847_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _415 = int(_412_fa_skin_info.y);\n    return (_415 == (-2)) ? fa_anim_header : _415;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _425 = fa_morph_header();\n    if (_425 < 0)\n    {\n        return;\n    }\n    int param = _425;\n    float4 _434 = fa_pal_texel(param);\n    int _440 = min(int(_434.x), 64);\n    int _444 = int(_434.y);\n    int _449 = max(int(_434.z), 1);\n    int _453 = int(_434.w);\n    int _456 = _453 & 1;\n    int _457 = 1 + _456;\n    int _461 = _457 + ((_453 >> 1) & 1);\n    if (gl_VertexIndex >= _444)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _500;\n    for (int i = 0; i < _440; i++)\n    {\n        int param_1 = (_425 + 1) + (i >> 1);\n        float4 _495 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _500 = _495.xy;\n        }\n        else\n        {\n            _500 = _495.zw;\n        }\n        int _518 = ((int(_500.x) * _444) + gl_VertexIndex) * _461;\n        int param_2 = _518;\n        int param_3 = _449;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _500.y);\n        if (shading)\n        {\n            if (_456 != 0)\n            {\n                int param_4 = _518 + 1;\n                int param_5 = _449;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _500.y);\n            }\n            if ((_453 & 2) != 0)\n            {\n                int param_6 = _518 + _457;\n                int param_7 = _449;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _500.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _577 = tangent;\n    float3 _579 = _577.xyz + dt;\n    tangent.x = _579.x;\n    tangent.y = _579.y;\n    tangent.z = _579.z;\n    bool _593;\n    if (shading)\n    {\n        _593 = int(_412_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _593 = shading;\n    }\n    if (_593)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_453 & 2) != 0)\n        {\n            float4 _609 = tangent;\n            float4 _611 = tangent;\n            float4 _616 = tangent;\n            float3 _618 = _616.xyz * rsqrt(max(dot(_609.xyz, _611.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _618.x;\n            tangent.y = _618.y;\n            tangent.z = _618.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _120_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _304 = cross(model[1].xyz, model[2].xyz);\n    float _308 = (dot(model[0].xyz, _304) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1139 = { mul(float4(position, 1.0f), model).xyz, (((_304 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _308, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _308), texcoord0 * _120_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1139;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _269_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _128 = _120_fa_stereo.x > 0.5f;\n    bool _138;\n    if (_128)\n    {\n        _138 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120_fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120_fa_view_proj;\n    }\n    return _140;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _156 = _120_fa_retro.x > 0.0f;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0f;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120_fa_retro.x * _120_fa_retro.y, _120_fa_retro.x) * 0.5f;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / _180.xx) * _176) + 0.5f.xx) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _204;\n    if (_120_fa_retro.z > 0.5f)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _645 = fa_pal_texel(param);\n    int _650 = min(int(_645.x), 64);\n    int _654 = int(_645.y);\n    int _659 = max(int(_645.z), 1);\n    int _663 = int(_645.w);\n    int _671 = (1 + (_663 & 1)) + ((_663 >> 1) & 1);\n    if (gl_VertexIndex >= _654)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _702;\n    for (int i = 0; i < _650; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _697 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _702 = _697.xy;\n        }\n        else\n        {\n            _702 = _697.zw;\n        }\n        int param_2 = ((int(_702.x) * _654) + gl_VertexIndex) * _671;\n        int param_3 = _659;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _702.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _738 = int(_412_fa_skin_info.z);\n    int hp = _738;\n    if (_738 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _851;\n    if (has_prev)\n    {\n        _851 = _847_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _851 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _866 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1140 = _866.world_pos;\n    float2 _1143 = _866.uv;\n    VertexData param_6 = _866;\n    vertex(param_6);\n    _1140 = param_6.world_pos;\n    _1143 = param_6.uv;\n    float4 _880 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _898 = mul(_880, fa_view_proj_eye());\n    float4 clip = _898;\n    float4 param_7 = _898;\n    float4 _904 = fa_retro_snap(param_7);\n    clip = _904;\n    float2 param_8 = _1143;\n    float4 param_9 = _904;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1140, 1.0f), _120_fa_light_vp).z;\n    fa_pre_r0 = float3(_120_fa_light_vp[0].x, _120_fa_light_vp[1].x, _120_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120_fa_light_vp[0].y, _120_fa_light_vp[1].y, _120_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120_fa_light_vp[0].z, _120_fa_light_vp[1].z, _120_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_851)\n    {\n        fa_vtime.x = _847_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_880, _847_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _847_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_117",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_239",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_384",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_820",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _261_lift : packoffset(c0);\n    float _261_fa_pad0 : packoffset(c0.y);\n    float _261_fa_pad1 : packoffset(c0.z);\n    float _261_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _426_fa_skin_info : packoffset(c0);\n    float4 _426_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _906_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _906_fa_vel_prev_vp : packoffset(c4);\n    float4 _906_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _392 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _392) & 65535u);\n    return float((weights[i >> 1] >> _392) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_426_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _438 = int(_426_fa_skin_layout.x);\n    if (_438 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _455 = asfloat(weights[i]);\n            int _468 = base + ((int(joints[i]) + ((_455 < 0.0f) ? 256 : 0)) * 3);\n            float _471 = abs(_455);\n            int param = _468;\n            r0 += (fa_pal_texel(param) * _471);\n            int param_1 = _468 + 1;\n            r1 += (fa_pal_texel(param_1) * _471);\n            int param_2 = _468 + 2;\n            r2 += (fa_pal_texel(param_2) * _471);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _438)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _522 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_522 == 0.0f)\n            {\n                break;\n            }\n            int _533 = base + (param_6 * 3);\n            total += _522;\n            int param_7 = _533;\n            r0 += (fa_pal_texel(param_7) * _522);\n            int param_8 = _533 + 1;\n            r1 += (fa_pal_texel(param_8) * _522);\n            int param_9 = _533 + 2;\n            r2 += (fa_pal_texel(param_9) * _522);\n        }\n        if ((_438 < 8) && (total > 0.0f))\n        {\n            float4 _571 = total.xxxx;\n            r0 /= _571;\n            r1 /= _571;\n            r2 /= _571;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _113_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _296 = cross(model[1].xyz, model[2].xyz);\n    float _300 = (dot(model[0].xyz, _296) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1202 = { mul(float4(position, 1.0f), model).xyz, (((_296 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _300, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _300), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1202;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _261_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _148 = _113_fa_retro.x > 0.0f;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0f;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / _172.xx) * _168) + 0.5f.xx) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _196;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_426_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _656 = int(_426_fa_skin_layout.x);\n    if (_656 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _673 = asfloat(weights[i]);\n            int _685 = base + ((int(joints[i]) + ((_673 < 0.0f) ? 256 : 0)) * 3);\n            float _688 = abs(_673);\n            int param = _685;\n            r0 += (fa_prev_pal_texel(param) * _688);\n            int param_1 = _685 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _688);\n            int param_2 = _685 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _688);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _656)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _739 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_739 == 0.0f)\n            {\n                break;\n            }\n            int _750 = base + (param_6 * 3);\n            total += _739;\n            int param_7 = _750;\n            r0 += (fa_prev_pal_texel(param_7) * _739);\n            int param_8 = _750 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _739);\n            int param_9 = _750 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _739);\n        }\n        if ((_656 < 8) && (total > 0.0f))\n        {\n            float4 _788 = total.xxxx;\n            r0 /= _788;\n            r1 /= _788;\n            r2 /= _788;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1104 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1104, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _910;\n    if (has_prev)\n    {\n        _910 = _906_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _910 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _925 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1203 = _925.world_pos;\n    float2 _1206 = _925.uv;\n    VertexData param_6 = _925;\n    vertex(param_6);\n    _1203 = param_6.world_pos;\n    _1206 = param_6.uv;\n    float4 _939 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _957 = mul(_939, fa_view_proj_eye());\n    float4 clip = _957;\n    float4 param_7 = _957;\n    float4 _963 = fa_retro_snap(param_7);\n    clip = _963;\n    float2 param_8 = _1206;\n    float4 param_9 = _963;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1203, 1.0f), _113_fa_light_vp).z;\n    fa_pre_r0 = float3(_113_fa_light_vp[0].x, _113_fa_light_vp[1].x, _113_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113_fa_light_vp[0].y, _113_fa_light_vp[1].y, _113_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113_fa_light_vp[0].z, _113_fa_light_vp[1].z, _113_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_910)\n    {\n        fa_vtime.x = _906_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_939, _906_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _906_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1164 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1164, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_110",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_231",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_398",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_878",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _144_fa_view_proj : packoffset(c0);\n    row_major float4x4 _144_fa_light_vp : packoffset(c4);\n    float4 _144_fa_uv_scale : packoffset(c8);\n    float4 _144_fa_time : packoffset(c9);\n    float4 _144_fa_lm_so : packoffset(c10);\n    float4 _144_fa_retro : packoffset(c11);\n    float4 _144_fa_weather : packoffset(c12);\n    float4 _144_fa_weather2 : packoffset(c13);\n    float4 _144_fa_wind_a : packoffset(c14);\n    float4 _144_fa_wind_b : packoffset(c15);\n    row_major float4x4 _144_fa_view_proj_r : packoffset(c16);\n    float4 _144_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _292_lift : packoffset(c0);\n    float _292_fa_pad0 : packoffset(c0.y);\n    float _292_fa_pad1 : packoffset(c0.z);\n    float _292_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _457_fa_skin_info : packoffset(c0);\n    float4 _457_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1325_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1325_fa_vel_prev_vp : packoffset(c4);\n    float4 _1325_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _898 = int(_457_fa_skin_info.y);\n    return (_898 == (-2)) ? fa_anim_header : _898;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _908 = fa_morph_header();\n    if (_908 < 0)\n    {\n        return;\n    }\n    int param = _908;\n    float4 _917 = fa_pal_texel(param);\n    int _923 = min(int(_917.x), 64);\n    int _927 = int(_917.y);\n    int _932 = max(int(_917.z), 1);\n    int _936 = int(_917.w);\n    int _939 = _936 & 1;\n    int _940 = 1 + _939;\n    int _944 = _940 + ((_936 >> 1) & 1);\n    if (gl_VertexIndex >= _927)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _983;\n    for (int i = 0; i < _923; i++)\n    {\n        int param_1 = (_908 + 1) + (i >> 1);\n        float4 _978 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _983 = _978.xy;\n        }\n        else\n        {\n            _983 = _978.zw;\n        }\n        int _1001 = ((int(_983.x) * _927) + gl_VertexIndex) * _944;\n        int param_2 = _1001;\n        int param_3 = _932;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _983.y);\n        if (shading)\n        {\n            if (_939 != 0)\n            {\n                int param_4 = _1001 + 1;\n                int param_5 = _932;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _983.y);\n            }\n            if ((_936 & 2) != 0)\n            {\n                int param_6 = _1001 + _940;\n                int param_7 = _932;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _983.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1060 = tangent;\n    float3 _1062 = _1060.xyz + dt;\n    tangent.x = _1062.x;\n    tangent.y = _1062.y;\n    tangent.z = _1062.z;\n    bool _1076;\n    if (shading)\n    {\n        _1076 = int(_457_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1076 = shading;\n    }\n    if (_1076)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_936 & 2) != 0)\n        {\n            float4 _1092 = tangent;\n            float4 _1094 = tangent;\n            float4 _1099 = tangent;\n            float3 _1101 = _1099.xyz * rsqrt(max(dot(_1092.xyz, _1094.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1101.x;\n            tangent.y = _1101.y;\n            tangent.z = _1101.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _423 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _423) & 65535u);\n    return float((weights[i >> 1] >> _423) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_457_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _469 = int(_457_fa_skin_layout.x);\n    if (_469 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _486 = asfloat(weights[i]);\n            int _499 = base + ((int(joints[i]) + ((_486 < 0.0f) ? 256 : 0)) * 3);\n            float _502 = abs(_486);\n            int param = _499;\n            r0 += (fa_pal_texel(param) * _502);\n            int param_1 = _499 + 1;\n            r1 += (fa_pal_texel(param_1) * _502);\n            int param_2 = _499 + 2;\n            r2 += (fa_pal_texel(param_2) * _502);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _469)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _553 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_553 == 0.0f)\n            {\n                break;\n            }\n            int _564 = base + (param_6 * 3);\n            total += _553;\n            int param_7 = _564;\n            r0 += (fa_pal_texel(param_7) * _553);\n            int param_8 = _564 + 1;\n            r1 += (fa_pal_texel(param_8) * _553);\n            int param_9 = _564 + 2;\n            r2 += (fa_pal_texel(param_9) * _553);\n        }\n        if ((_469 < 8) && (total > 0.0f))\n        {\n            float4 _602 = total.xxxx;\n            r0 /= _602;\n            r1 /= _602;\n            r2 /= _602;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _144_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _327 = cross(model[1].xyz, model[2].xyz);\n    float _331 = (dot(model[0].xyz, _327) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1638 = { mul(float4(position, 1.0f), model).xyz, (((_327 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _331, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _331), texcoord0 * _144_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1638;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _292_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _151 = _144_fa_stereo.x > 0.5f;\n    bool _161;\n    if (_151)\n    {\n        _161 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144_fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144_fa_view_proj;\n    }\n    return _163;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _179 = _144_fa_retro.x > 0.0f;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0f;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144_fa_retro.x * _144_fa_retro.y, _144_fa_retro.x) * 0.5f;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / _203.xx) * _199) + 0.5f.xx) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _227;\n    if (_144_fa_retro.z > 0.5f)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_457_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _687 = int(_457_fa_skin_layout.x);\n    if (_687 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _704 = asfloat(weights[i]);\n            int _716 = base + ((int(joints[i]) + ((_704 < 0.0f) ? 256 : 0)) * 3);\n            float _719 = abs(_704);\n            int param = _716;\n            r0 += (fa_prev_pal_texel(param) * _719);\n            int param_1 = _716 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _719);\n            int param_2 = _716 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _719);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _687)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _770 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_770 == 0.0f)\n            {\n                break;\n            }\n            int _781 = base + (param_6 * 3);\n            total += _770;\n            int param_7 = _781;\n            r0 += (fa_prev_pal_texel(param_7) * _770);\n            int param_8 = _781 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _770);\n            int param_9 = _781 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _770);\n        }\n        if ((_687 < 8) && (total > 0.0f))\n        {\n            float4 _819 = total.xxxx;\n            r0 /= _819;\n            r1 /= _819;\n            r2 /= _819;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1128 = fa_pal_texel(param);\n    int _1133 = min(int(_1128.x), 64);\n    int _1137 = int(_1128.y);\n    int _1142 = max(int(_1128.z), 1);\n    int _1146 = int(_1128.w);\n    int _1154 = (1 + (_1146 & 1)) + ((_1146 >> 1) & 1);\n    if (gl_VertexIndex >= _1137)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1185;\n    for (int i = 0; i < _1133; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1180 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1185 = _1180.xy;\n        }\n        else\n        {\n            _1185 = _1180.zw;\n        }\n        int param_2 = ((int(_1185.x) * _1137) + gl_VertexIndex) * _1154;\n        int param_3 = _1142;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1185.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1221 = int(_457_fa_skin_info.z);\n    int hp = _1221;\n    if (_1221 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1522 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1522, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1329;\n    if (has_prev)\n    {\n        _1329 = _1325_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1329 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1344 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1639 = _1344.world_pos;\n    float2 _1642 = _1344.uv;\n    VertexData param_6 = _1344;\n    vertex(param_6);\n    _1639 = param_6.world_pos;\n    _1642 = param_6.uv;\n    float4 _1358 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1376 = mul(_1358, fa_view_proj_eye());\n    float4 clip = _1376;\n    float4 param_7 = _1376;\n    float4 _1382 = fa_retro_snap(param_7);\n    clip = _1382;\n    float2 param_8 = _1642;\n    float4 param_9 = _1382;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1639, 1.0f), _144_fa_light_vp).z;\n    fa_pre_r0 = float3(_144_fa_light_vp[0].x, _144_fa_light_vp[1].x, _144_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144_fa_light_vp[0].y, _144_fa_light_vp[1].y, _144_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144_fa_light_vp[0].z, _144_fa_light_vp[1].z, _144_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1329)\n    {\n        fa_vtime.x = _1325_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1358, _1325_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1325_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1604 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1604, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_141",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_262",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1298",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1072,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_225",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 5
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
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
              "hlsl_register_t_n": 1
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
              "hlsl_register_t_n": 2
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
              "hlsl_register_t_n": 3
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 2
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _97_lift : packoffset(c0);\n    float _97_fa_pad0 : packoffset(c0.y);\n    float _97_fa_pad1 : packoffset(c0.z);\n    float _97_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _191_fa_view_proj : packoffset(c0);\n    row_major float4x4 _191_fa_light_vp : packoffset(c4);\n    float4 _191_fa_uv_scale : packoffset(c8);\n    float4 _191_fa_time : packoffset(c9);\n    float4 _191_fa_lm_so : packoffset(c10);\n    float4 _191_fa_retro : packoffset(c11);\n    float4 _191_fa_weather : packoffset(c12);\n    float4 _191_fa_weather2 : packoffset(c13);\n    float4 _191_fa_wind_a : packoffset(c14);\n    float4 _191_fa_wind_b : packoffset(c15);\n    row_major float4x4 _191_fa_view_proj_r : packoffset(c16);\n    float4 _191_fa_stereo : packoffset(c20);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _351 = { mul(float4(position, 1.0f), model).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * _191_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _351;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _97_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _191_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
      "fs": "static float4 gl_FragCoord;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float4 gl_FragCoord : SV_Position;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nvoid frag_main()\n{\n    fa_frag_color = float4(gl_FragCoord.z, 0.0f, 0.0f, 1.0f);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_97",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "hlsl_register_b_n": 0
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
              "hlsl_register_t_n": 0
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _127_lift : packoffset(c0);\n    float _127_fa_pad0 : packoffset(c0.y);\n    float _127_fa_pad1 : packoffset(c0.z);\n    float _127_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _221_fa_view_proj : packoffset(c0);\n    row_major float4x4 _221_fa_light_vp : packoffset(c4);\n    float4 _221_fa_uv_scale : packoffset(c8);\n    float4 _221_fa_time : packoffset(c9);\n    float4 _221_fa_lm_so : packoffset(c10);\n    float4 _221_fa_retro : packoffset(c11);\n    float4 _221_fa_weather : packoffset(c12);\n    float4 _221_fa_weather2 : packoffset(c13);\n    float4 _221_fa_wind_a : packoffset(c14);\n    float4 _221_fa_wind_b : packoffset(c15);\n    row_major float4x4 _221_fa_view_proj_r : packoffset(c16);\n    float4 _221_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _281_fa_skin_info : packoffset(c0);\n    float4 _281_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _284 = int(_281_fa_skin_info.y);\n    return (_284 == (-2)) ? fa_anim_header : _284;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _294 = fa_morph_header();\n    if (_294 < 0)\n    {\n        return;\n    }\n    int param = _294;\n    float4 _303 = fa_pal_texel(param);\n    int _309 = min(int(_303.x), 64);\n    int _313 = int(_303.y);\n    int _318 = max(int(_303.z), 1);\n    int _322 = int(_303.w);\n    int _325 = _322 & 1;\n    int _326 = 1 + _325;\n    int _330 = _326 + ((_322 >> 1) & 1);\n    if (gl_VertexIndex >= _313)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _370;\n    for (int i = 0; i < _309; i++)\n    {\n        int param_1 = (_294 + 1) + (i >> 1);\n        float4 _365 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _370 = _365.xy;\n        }\n        else\n        {\n            _370 = _365.zw;\n        }\n        int _388 = ((int(_370.x) * _313) + gl_VertexIndex) * _330;\n        int param_2 = _388;\n        int param_3 = _318;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _370.y);\n        if (shading)\n        {\n            if (_325 != 0)\n            {\n                int param_4 = _388 + 1;\n                int param_5 = _318;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _370.y);\n            }\n            if ((_322 & 2) != 0)\n            {\n                int param_6 = _388 + _326;\n                int param_7 = _318;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _370.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _447 = tangent;\n    float3 _449 = _447.xyz + dt;\n    tangent.x = _449.x;\n    tangent.y = _449.y;\n    tangent.z = _449.z;\n    bool _463;\n    if (shading)\n    {\n        _463 = int(_281_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _463 = shading;\n    }\n    if (_463)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_322 & 2) != 0)\n        {\n            float4 _479 = tangent;\n            float4 _481 = tangent;\n            float4 _486 = tangent;\n            float3 _488 = _486.xyz * rsqrt(max(dot(_479.xyz, _481.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _488.x;\n            tangent.y = _488.y;\n            tangent.z = _488.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _165 = cross(model[1].xyz, model[2].xyz);\n    float _169 = (dot(model[0].xyz, _165) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _661 = { mul(float4(position, 1.0f), model).xyz, (((_165 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _169, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _169), texcoord0 * _221_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _661;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _127_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _221_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "vec2",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_127",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_221",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_281",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _116_lift : packoffset(c0);\n    float _116_fa_pad0 : packoffset(c0.y);\n    float _116_fa_pad1 : packoffset(c0.z);\n    float _116_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _210_fa_view_proj : packoffset(c0);\n    row_major float4x4 _210_fa_light_vp : packoffset(c4);\n    float4 _210_fa_uv_scale : packoffset(c8);\n    float4 _210_fa_time : packoffset(c9);\n    float4 _210_fa_lm_so : packoffset(c10);\n    float4 _210_fa_retro : packoffset(c11);\n    float4 _210_fa_weather : packoffset(c12);\n    float4 _210_fa_weather2 : packoffset(c13);\n    float4 _210_fa_wind_a : packoffset(c14);\n    float4 _210_fa_wind_b : packoffset(c15);\n    row_major float4x4 _210_fa_view_proj_r : packoffset(c16);\n    float4 _210_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _292_fa_skin_info : packoffset(c0);\n    float4 _292_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _258 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _258) & 65535u);\n    return float((weights[i >> 1] >> _258) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_292_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _305 = int(_292_fa_skin_layout.x);\n    if (_305 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _322 = asfloat(weights[i]);\n            int _335 = base + ((int(joints[i]) + ((_322 < 0.0f) ? 256 : 0)) * 3);\n            float _338 = abs(_322);\n            int param = _335;\n            r0 += (fa_pal_texel(param) * _338);\n            int param_1 = _335 + 1;\n            r1 += (fa_pal_texel(param_1) * _338);\n            int param_2 = _335 + 2;\n            r2 += (fa_pal_texel(param_2) * _338);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _305)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _389 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_389 == 0.0f)\n            {\n                break;\n            }\n            int _400 = base + (param_6 * 3);\n            total += _389;\n            int param_7 = _400;\n            r0 += (fa_pal_texel(param_7) * _389);\n            int param_8 = _400 + 1;\n            r1 += (fa_pal_texel(param_8) * _389);\n            int param_9 = _400 + 2;\n            r2 += (fa_pal_texel(param_9) * _389);\n        }\n        if ((_305 < 8) && (total > 0.0f))\n        {\n            float4 _438 = total.xxxx;\n            r0 /= _438;\n            r1 /= _438;\n            r2 /= _438;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _647 = { mul(float4(position, 1.0f), model).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * _210_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _647;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _116_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _566 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_566, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _210_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_116",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_210",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_292",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _142_lift : packoffset(c0);\n    float _142_fa_pad0 : packoffset(c0.y);\n    float _142_fa_pad1 : packoffset(c0.z);\n    float _142_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _236_fa_view_proj : packoffset(c0);\n    row_major float4x4 _236_fa_light_vp : packoffset(c4);\n    float4 _236_fa_uv_scale : packoffset(c8);\n    float4 _236_fa_time : packoffset(c9);\n    float4 _236_fa_lm_so : packoffset(c10);\n    float4 _236_fa_retro : packoffset(c11);\n    float4 _236_fa_weather : packoffset(c12);\n    float4 _236_fa_weather2 : packoffset(c13);\n    float4 _236_fa_wind_a : packoffset(c14);\n    float4 _236_fa_wind_b : packoffset(c15);\n    row_major float4x4 _236_fa_view_proj_r : packoffset(c16);\n    float4 _236_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _318_fa_skin_info : packoffset(c0);\n    float4 _318_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _284 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _284) & 65535u);\n    return float((weights[i >> 1] >> _284) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_318_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _331 = int(_318_fa_skin_layout.x);\n    if (_331 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _348 = asfloat(weights[i]);\n            int _361 = base + ((int(joints[i]) + ((_348 < 0.0f) ? 256 : 0)) * 3);\n            float _364 = abs(_348);\n            int param = _361;\n            r0 += (fa_pal_texel(param) * _364);\n            int param_1 = _361 + 1;\n            r1 += (fa_pal_texel(param_1) * _364);\n            int param_2 = _361 + 2;\n            r2 += (fa_pal_texel(param_2) * _364);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _331)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _415 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_415 == 0.0f)\n            {\n                break;\n            }\n            int _426 = base + (param_6 * 3);\n            total += _415;\n            int param_7 = _426;\n            r0 += (fa_pal_texel(param_7) * _415);\n            int param_8 = _426 + 1;\n            r1 += (fa_pal_texel(param_8) * _415);\n            int param_9 = _426 + 2;\n            r2 += (fa_pal_texel(param_9) * _415);\n        }\n        if ((_331 < 8) && (total > 0.0f))\n        {\n            float4 _464 = total.xxxx;\n            r0 /= _464;\n            r1 /= _464;\n            r2 /= _464;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _543 = int(_318_fa_skin_info.y);\n    return (_543 == (-2)) ? fa_anim_header : _543;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _553 = fa_morph_header();\n    if (_553 < 0)\n    {\n        return;\n    }\n    int param = _553;\n    float4 _562 = fa_pal_texel(param);\n    int _568 = min(int(_562.x), 64);\n    int _572 = int(_562.y);\n    int _577 = max(int(_562.z), 1);\n    int _581 = int(_562.w);\n    int _584 = _581 & 1;\n    int _585 = 1 + _584;\n    int _589 = _585 + ((_581 >> 1) & 1);\n    if (gl_VertexIndex >= _572)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _629;\n    for (int i = 0; i < _568; i++)\n    {\n        int param_1 = (_553 + 1) + (i >> 1);\n        float4 _624 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _629 = _624.xy;\n        }\n        else\n        {\n            _629 = _624.zw;\n        }\n        int _647 = ((int(_629.x) * _572) + gl_VertexIndex) * _589;\n        int param_2 = _647;\n        int param_3 = _577;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _629.y);\n        if (shading)\n        {\n            if (_584 != 0)\n            {\n                int param_4 = _647 + 1;\n                int param_5 = _577;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _629.y);\n            }\n            if ((_581 & 2) != 0)\n            {\n                int param_6 = _647 + _585;\n                int param_7 = _577;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _629.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _706 = tangent;\n    float3 _708 = _706.xyz + dt;\n    tangent.x = _708.x;\n    tangent.y = _708.y;\n    tangent.z = _708.z;\n    bool _722;\n    if (shading)\n    {\n        _722 = int(_318_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _722 = shading;\n    }\n    if (_722)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_581 & 2) != 0)\n        {\n            float4 _738 = tangent;\n            float4 _740 = tangent;\n            float4 _745 = tangent;\n            float3 _747 = _745.xyz * rsqrt(max(dot(_738.xyz, _740.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _747.x;\n            tangent.y = _747.y;\n            tangent.z = _747.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _180 = cross(model[1].xyz, model[2].xyz);\n    float _184 = (dot(model[0].xyz, _180) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _930 = { mul(float4(position, 1.0f), model).xyz, (((_180 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _184, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _184), texcoord0 * _236_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _930;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _142_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _833 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_833, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _236_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 1
          },
          {
            "slot": 2,
            "type": "vec4",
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
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 5
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 6
          },
          {
            "slot": 7,
            "type": "vec3",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 7
          },
          {
            "slot": 8,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_142",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_236",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_318",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering",
            "hlsl_register_s_n": 6
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering",
            "hlsl_register_s_n": 11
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
