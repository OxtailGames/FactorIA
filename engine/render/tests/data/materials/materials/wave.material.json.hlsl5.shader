{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "25d57d17909e43ba030597c2dd2fe8fbe938a6d646e5b6356b4a837676b9a541",
  "slang": "hlsl5",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _202_speed : packoffset(c0);\n    float _202_fa_pad0 : packoffset(c0.y);\n    float _202_fa_pad1 : packoffset(c0.z);\n    float _202_fa_pad2 : packoffset(c0.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _492 = { mul(float4(position, 1.0f), model).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _492;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_67_fa_time.x * _202_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _76 = _67_fa_stereo.x > 0.5f;\n    bool _86;\n    if (_76)\n    {\n        _86 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67_fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67_fa_view_proj;\n    }\n    return _88;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _105 = _67_fa_retro.x > 0.0f;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0f;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / _129.xx) * _125) + 0.5f.xx) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _153;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _325 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _496 = _325.uv;\n    VertexData param_6 = _325;\n    vertex(param_6);\n    _496 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _354 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _354;\n    float4 param_7 = _354;\n    float4 _357 = fa_retro_snap(param_7);\n    clip = _357;\n    float2 param_8 = _496;\n    float4 param_9 = _357;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_67_fa_stereo.x > 0.5f)\n    {\n        float _376 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _518 = clip;\n        inside = _518.w + (_376 * _518.x);\n        _518.x = (0.5f * _518.x) + ((0.5f * _376) * _518.w);\n        clip = _518;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7064[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _970_fa_camera_pos : packoffset(c0);\n    float4 _970_fa_ambient : packoffset(c1);\n    float4 _970_fa_base_color : packoffset(c2);\n    float4 _970_fa_emissive : packoffset(c3);\n    float4 _970_fa_model_emissive : packoffset(c4);\n    float4 _970_fa_pbr : packoffset(c5);\n    float4 _970_fa_maps : packoffset(c6);\n    float4 _970_fa_fog : packoffset(c7);\n    float4 _970_fa_fog_b : packoffset(c8);\n    float4 _970_fa_fog_c : packoffset(c9);\n    float4 _970_fa_counts : packoffset(c10);\n    float4 _970_fa_env_sky : packoffset(c11);\n    float4 _970_fa_env_horizon : packoffset(c12);\n    float4 _970_fa_time : packoffset(c13);\n    float4 _970_fa_cl_vpx : packoffset(c14);\n    float4 _970_fa_cl_vpy : packoffset(c15);\n    float4 _970_fa_cl_vpw : packoffset(c16);\n    float4 _970_fa_cl_fwd : packoffset(c17);\n    float4 _970_fa_cl_grid : packoffset(c18);\n    float4 _970_fa_cl_info : packoffset(c19);\n    float4 _970_fa_layers_a : packoffset(c20);\n    float4 _970_fa_layers_b : packoffset(c21);\n    float4 _970_fa_layers_c : packoffset(c22);\n    float4 _970_fa_layers_d : packoffset(c23);\n    float4 _970_fa_ct_a : packoffset(c24);\n    float4 _970_fa_ct_b : packoffset(c25);\n    float4 _970_fa_ct_vpx : packoffset(c26);\n    float4 _970_fa_ct_vpy : packoffset(c27);\n    float4 _970_fa_ct_vpw : packoffset(c28);\n    float4 _970_fa_ct_fwd : packoffset(c29);\n    float4 _970_fa_tr_a : packoffset(c30);\n    float4 _970_fa_tr_b : packoffset(c31);\n    float4 _970_fa_probe_sh[9] : packoffset(c32);\n    float4 _970_fa_atlas : packoffset(c41);\n    float4 _970_fa_rpa_tile : packoffset(c42);\n    float4 _970_fa_rpa_pos : packoffset(c43);\n    float4 _970_fa_rpa_bx : packoffset(c44);\n    float4 _970_fa_rpa_by : packoffset(c45);\n    float4 _970_fa_rpa_bz : packoffset(c46);\n    float4 _970_fa_rpb_tile : packoffset(c47);\n    float4 _970_fa_rpb_pos : packoffset(c48);\n    float4 _970_fa_rpb_bx : packoffset(c49);\n    float4 _970_fa_rpb_by : packoffset(c50);\n    float4 _970_fa_rpb_bz : packoffset(c51);\n    float4 _970_fa_gi : packoffset(c52);\n    float4 _970_fa_gi_px : packoffset(c53);\n    float4 _970_fa_pv : packoffset(c54);\n    float4 _970_fa_retro : packoffset(c55);\n    float4 _970_fa_retro_b : packoffset(c56);\n    float4 _970_fa_layers_e : packoffset(c57);\n    float4 _970_fa_layers_f : packoffset(c58);\n    float4 _970_fa_leaf_a : packoffset(c59);\n    float4 _970_fa_leaf_b : packoffset(c60);\n    float4 _970_fa_weather : packoffset(c61);\n    float4 _970_fa_weather2 : packoffset(c62);\n    float4 _970_fa_vt[5] : packoffset(c63);\n    float4 _970_fa_weather3 : packoffset(c68);\n    float4 _970_fa_weather4 : packoffset(c69);\n    float4 _970_fa_camera_pos_r : packoffset(c70);\n    float4 _970_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2666_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2666_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2666_fa_shadow_info[4] : packoffset(c20);\n    float4 _2666_fa_shadow_split : packoffset(c24);\n    float4 _2666_fa_shadow_cfg : packoffset(c25);\n    float4 _2666_fa_shadow_bias : packoffset(c26);\n    float4 _2666_fa_shadow_eye : packoffset(c27);\n    float4 _2666_fa_shadow_fwd : packoffset(c28);\n    float4 _2666_fa_shadow_lcfg : packoffset(c29);\n    float4 _2666_fa_vsm_win[12] : packoffset(c30);\n    float4 _2666_fa_vsm_ax : packoffset(c42);\n    float4 _2666_fa_vsm_ay : packoffset(c43);\n    float4 _2666_fa_vsm_az : packoffset(c44);\n    float4 _2666_fa_vsm_sel : packoffset(c45);\n    float4 _2666_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10742;\n    if (_970_fa_retro_b.z > 0.5f)\n    {\n        _10742 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10742 = uv;\n    }\n    return _10742;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1928 = _970_fa_cl_info.x < 0.0f;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = _970_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    bool _1943;\n    if (!_1935)\n    {\n        _1943 = _970_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1943 = _1935;\n    }\n    bool _1950;\n    if (!_1943)\n    {\n        _1950 = _970_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1950 = _1943;\n    }\n    bool _1957;\n    if (!_1950)\n    {\n        _1957 = _970_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1957 = _1950;\n    }\n    if (_1957)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1967 = float4(world_pos, 1.0f);\n    float _1973 = dot(_970_fa_cl_vpw, _1967);\n    if (!(_1973 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1995 = float2(dot(_970_fa_cl_vpx, _1967), dot(_970_fa_cl_vpy, _1967)) / _1973.xx;\n    int _1999 = int(_970_fa_cl_grid.x);\n    int _2003 = int(_970_fa_cl_grid.y);\n    int param = (int(_970_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_970_fa_cl_fwd.xyz, world_pos) + _970_fa_cl_fwd.w, _970_fa_cl_grid.w) / _970_fa_cl_grid.w) * _970_fa_cl_grid.z)), 0, int(_970_fa_cl_info.y) - 1) * _2003) + clamp(int(floor(((_1995.y * 0.5f) + 0.5f) * _970_fa_cl_grid.y)), 0, _2003 - 1)) * _1999)) + clamp(int(floor(((_1995.x * 0.5f) + 0.5f) * _970_fa_cl_grid.x)), 0, _1999 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2079 = fa_cluster_texel(param);\n    return int2(int(_2079.x), int(_2079.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9068 = dot(_970_fa_ct_fwd.xyz, world_pos) + _970_fa_ct_fwd.w;\n    float _9071 = fwidth(_9068);\n    bool _9074 = _970_fa_ct_b.y > 0.5f;\n    bool _9081;\n    if (!_9074)\n    {\n        _9081 = _970_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9081 = _9074;\n    }\n    if (_9081)\n    {\n        fa_rt_slope = min(1.5f * _9071, 0.100000001490116119384765625f * _9068);\n    }\n    fa_cl_ndir = int(_970_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9096 = fa_cluster_lookup(param);\n    fa_cl_slot = _9096.x;\n    fa_cl_local = _9096.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10320;\n    if (info.x < 0.0f)\n    {\n        _10320 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10320 = info.x;\n    }\n    int _10331 = int(_10320);\n    int param = _10331 + (level >> 1);\n    float4 _10338 = fa_vt_texel(param);\n    float2 _10343;\n    if ((level & 1) == 0)\n    {\n        _10343 = _10338.xy;\n    }\n    else\n    {\n        _10343 = _10338.zw;\n    }\n    float2 _10361 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10364 = frac(uv);\n    float2 _10378 = min(floor((_10364 * _10361) * 0.0078125f.xx), ceil(_10361 * 0.0078125f.xx) - 1.0f.xx);\n    int _10394 = (int(_10343.x) + (int(_10378.y) * int(_10343.y))) + int(_10378.x);\n    int param_1 = (_10331 + 8) + (_10394 >> 2);\n    float4 _10402 = fa_vt_texel(param_1);\n    int _10405 = _10394 & 3;\n    float _10409;\n    if (_10405 == 0)\n    {\n        _10409 = _10402.x;\n    }\n    else\n    {\n        float _10417;\n        if (_10405 == 1)\n        {\n            _10417 = _10402.y;\n        }\n        else\n        {\n            float _10425;\n            if (_10405 == 2)\n            {\n                _10425 = _10402.z;\n            }\n            else\n            {\n                _10425 = _10402.w;\n            }\n            _10417 = _10425;\n        }\n        _10409 = _10417;\n    }\n    float _10439 = max(_10409 - 1.0f, 0.0f);\n    float _10444 = floor(_10439 * 0.000244140625f);\n    float _10449 = _10439 - (_10444 * 4096.0f);\n    float _10453 = floor(_10449 * 0.015625f);\n    float2 _10469 = max(floor(info.yz * exp2(-_10444)), 1.0f.xx);\n    return float4((((float2(_10449 - (_10453 * 64.0f), _10453) * 136.0f) + 4.0f.xx) + clamp((_10364 * _10469) - (min(floor(_10378 * exp2(float(level) - _10444)), ceil(_10469 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10469 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10522 = dx * info.yz;\n    float2 _10527 = dy * info.yz;\n    float _10531 = dot(_10522, _10522);\n    float _10535 = dot(_10527, _10527);\n    float _10556 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10565 = clamp((0.5f * log2(max(max(min(_10531, _10535), max(_10531, _10535) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10556);\n    float _10568 = floor(_10565);\n    weight = _10565 - _10568;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10568);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10568 + 1.0f, _10556));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10595 = dx * tap.zw;\n    float2 _10600 = dy * tap.zw;\n    float _10608 = max(length(_10595), length(_10600)) * side;\n    float _10612;\n    if (_10608 > 4.0f)\n    {\n        _10612 = 4.0f / _10608;\n    }\n    else\n    {\n        _10612 = 1.0f;\n    }\n    return float4(_10595 * _10612, _10600 * _10612);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10654 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10660 = min(_10654, 128.0f.xx - _10654);\n    float3 _10673 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10681 = (min(_10660.x, _10660.y) < 2.0f).xxx;\n    return float4(float3(_10681.x ? 0.0f.xxx.x : _10673.x, _10681.y ? 0.0f.xxx.y : _10673.y, _10681.z ? 0.0f.xxx.z : _10673.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10726 = fa_linear_to_srgb(param);\n        c = _10726;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10734 = fa_srgb_to_linear(param_1);\n            c = _10734;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _777;\n    if (i.front_facing)\n    {\n        _777 = i.world_normal;\n    }\n    else\n    {\n        _777 = -i.world_normal;\n    }\n    float3 _801 = normalize(i.world_tangent.xyz - (_777 * dot(_777, i.world_tangent.xyz)));\n    float3 _828 = normalize(((_801 * m.x) + ((cross(_777, _801) * i.world_tangent.w) * m.y)) + (_777 * m.z));\n    float3 _831;\n    if (i.front_facing)\n    {\n        _831 = _828;\n    }\n    else\n    {\n        _831 = -_828;\n    }\n    return _831;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10871 = ddx(i.uv);\n    float2 _10875 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_970_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _970_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10871;\n        float2 param_3 = _10875;\n        float param_4 = _970_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10871;\n        float2 param_9 = _10875;\n        float4 param_10 = param_5;\n        float param_11 = _970_fa_vt[0].w;\n        float4 _10915 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10871;\n        float2 param_13 = _10875;\n        float4 param_14 = param_6;\n        float param_15 = _970_fa_vt[0].w;\n        float4 _10926 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10915.xy, _10915.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10926.xy, _10926.zw), param_7.xxxx);\n        if (_970_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _970_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_19 = _970_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10985 = fa_tex_fix(param_21, param_22);\n    float4 _17007 = base_t;\n    _17007.x = _10985.x;\n    _17007.y = _10985.y;\n    _17007.z = _10985.z;\n    base_t = _17007;\n    float4 _10999 = (_17007 * _970_fa_base_color) * i.vertex_color;\n    float3 _16655 = i.world_normal;\n    float2 _16678 = 0.0f.xx;\n    if (_970_fa_maps.z > 0.5f)\n    {\n        float2 _11019 = ddx(i.uv);\n        float2 _11023 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_970_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _970_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11019;\n            float2 param_26 = _11023;\n            float param_27 = _970_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11019;\n            float2 param_32 = _11023;\n            float4 param_33 = param_28;\n            float param_34 = _970_fa_vt[1].w;\n            float4 _11062 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11019;\n            float2 param_36 = _11023;\n            float4 param_37 = param_29;\n            float param_38 = _970_fa_vt[1].w;\n            float4 _11073 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11062.xy, _11062.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11073.xy, _11073.zw), param_30.xxxx);\n            if (_970_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _970_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n        }\n        float param_42 = _970_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11132 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11132 * 2.0f) - 1.0f.xxx;\n        bool _11139 = _970_fa_layers_f.w > 0.5f;\n        bool _11146;\n        if (_11139)\n        {\n            _11146 = _970_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11146 = _11139;\n        }\n        if (_11146)\n        {\n            _16678 = m.xy;\n        }\n        else\n        {\n            float3 _11155 = m;\n            float2 _11157 = _11155.xy * _970_fa_maps.x;\n            float3 _17016 = _11155;\n            _17016.x = _11157.x;\n            _17016.y = _11157.y;\n            m = _17016;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17016;\n            _16655 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11171 = ddx(i.uv);\n    float2 _11175 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_970_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _970_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11171;\n        float2 param_51 = _11175;\n        float param_52 = _970_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11171;\n        float2 param_57 = _11175;\n        float4 param_58 = param_53;\n        float param_59 = _970_fa_vt[2].w;\n        float4 _11214 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11171;\n        float2 param_61 = _11175;\n        float4 param_62 = param_54;\n        float param_63 = _970_fa_vt[2].w;\n        float4 _11225 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11214.xy, _11214.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11225.xy, _11225.zw), param_55.xxxx);\n        if (_970_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _970_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_67 = _970_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11283 = fa_tex_fix(param_69, param_70);\n    float4 _17020 = mrt;\n    _17020.x = _11283.x;\n    _17020.y = _11283.y;\n    _17020.z = _11283.z;\n    mrt = _17020;\n    float2 _11307 = ddx(i.uv);\n    float2 _11311 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_970_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _970_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11307;\n        float2 param_74 = _11311;\n        float param_75 = _970_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11307;\n        float2 param_80 = _11311;\n        float4 param_81 = param_76;\n        float param_82 = _970_fa_vt[3].w;\n        float4 _11350 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11307;\n        float2 param_84 = _11311;\n        float4 param_85 = param_77;\n        float param_86 = _970_fa_vt[3].w;\n        float4 _11361 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11350.xy, _11350.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11361.xy, _11361.zw), param_78.xxxx);\n        if (_970_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _970_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_90 = _970_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11420 = fa_tex_fix(param_92, param_93);\n    float2 _11432 = ddx(i.uv);\n    float2 _11436 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_970_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _970_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11432;\n        float2 param_97 = _11436;\n        float param_98 = _970_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11432;\n        float2 param_103 = _11436;\n        float4 param_104 = param_99;\n        float param_105 = _970_fa_vt[4].w;\n        float4 _11475 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11432;\n        float2 param_107 = _11436;\n        float4 param_108 = param_100;\n        float param_109 = _970_fa_vt[4].w;\n        float4 _11486 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11475.xy, _11475.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11486.xy, _11486.zw), param_101.xxxx);\n        if (_970_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _970_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    if (_970_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _970_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11556 = fa_tex_fix(param_115, param_116);\n    float _16660 = _970_fa_layers_a.x;\n    float _16661 = _970_fa_layers_a.y;\n    float _16664 = _970_fa_layers_a.z;\n    float _16663 = _970_fa_layers_b.w;\n    float _16666 = _970_fa_layers_c.x;\n    if (_970_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_970_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _16660 *= _11420.y;\n            _16661 *= _11420.z;\n            _16663 *= occ_t.w;\n        }\n        if (_970_fa_layers_c.z > 1.5f)\n        {\n            _16664 *= mrt.x;\n            _16666 *= mrt.w;\n        }\n    }\n    Surface _16705 = { _10999.xyz, _10999.w, _16655, clamp(_970_fa_pbr.x * _11283.z, 0.0f, 1.0f), clamp(_970_fa_pbr.y * _11283.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_970_fa_maps.y * (_11420.x - 1.0f)), _970_fa_emissive.xyz + (_970_fa_model_emissive.xyz * _11556), _16660, _16661, _970_fa_layers_b.xyz, _16663, _16664, _970_fa_layers_a.w, _16666, _970_fa_layers_c.y, _970_fa_layers_d.xyz, _970_fa_tr_a.x, _970_fa_tr_a.y, _970_fa_tr_b.xyz, _970_fa_tr_a.z, _970_fa_layers_e.x, _970_fa_layers_e.y, _970_fa_layers_e.z, _970_fa_layers_f.xyz, _970_fa_layers_e.w, _16678 };\n    return _16705;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14450 = fa_light_texel(param);\n    float2 _14455;\n    if ((level & 1) == 0)\n    {\n        _14455 = _14450.xy;\n    }\n    else\n    {\n        _14455 = _14450.zw;\n    }\n    float2 _14473 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _14487 = min(floor((uv * _14473) * 0.0078125f.xx), ceil(_14473 * 0.0078125f.xx) - 1.0f.xx);\n    int _14503 = (int(_14455.x) + (int(_14487.y) * int(_14455.y))) + int(_14487.x);\n    int param_1 = (base_levels + 8) + (_14503 >> 2);\n    float4 _14511 = fa_light_texel(param_1);\n    int _14514 = _14503 & 3;\n    float _14518;\n    if (_14514 == 0)\n    {\n        _14518 = _14511.x;\n    }\n    else\n    {\n        float _14526;\n        if (_14514 == 1)\n        {\n            _14526 = _14511.y;\n        }\n        else\n        {\n            float _14534;\n            if (_14514 == 2)\n            {\n                _14534 = _14511.z;\n            }\n            else\n            {\n                _14534 = _14511.w;\n            }\n            _14526 = _14534;\n        }\n        _14518 = _14526;\n    }\n    float _14548 = max(_14518 - 1.0f, 0.0f);\n    float _14552 = floor(_14548 * 0.000244140625f);\n    float _14557 = _14548 - (_14552 * 4096.0f);\n    float _14561 = floor(_14557 * 0.015625f);\n    float2 _14577 = max(floor(g0.yz * exp2(-_14552)), 1.0f.xx);\n    return float4(((float2(_14557 - (_14561 * 64.0f), _14561) * 136.0f) + 4.0f.xx) + clamp((uv * _14577) - (min(floor(_14487 * exp2(float(level) - _14552)), ceil(_14577 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _14577);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _14624 = int(_970_fa_retro_b.w + 0.5f);\n    int param = _14624 - 1;\n    float4 _14629 = fa_light_texel(param);\n    int param_1 = _14624;\n    float4 _14634 = fa_light_texel(param_1);\n    int param_2 = _14624 + 1;\n    float4 _14639 = fa_light_texel(param_2);\n    int param_3 = _14624 + 2;\n    float4 _14644 = fa_light_texel(param_3);\n    int param_4 = _14624 + 3;\n    float4 _14649 = fa_light_texel(param_4);\n    int param_5 = _14624 + 4;\n    float4 _14654 = fa_light_texel(param_5);\n    float4 _14660 = float4(world, 1.0f);\n    float _14667 = dot(_14634, _14660);\n    float3 _14674 = ddx(world);\n    float3 _14677 = ddy(world);\n    float2 _14682 = _14649.xy;\n    float2 _14685 = (float3(dot(_14629, _14660), _14667, dot(_14639, _14660)).xz * _14682) + 0.5f.xx;\n    bool _14689 = any(bool2(_14685.x < 0.0f.xx.x, _14685.y < 0.0f.xx.y));\n    bool _14696;\n    if (!_14689)\n    {\n        _14696 = any(bool2(_14685.x > 1.0f.xx.x, _14685.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _14696 = _14689;\n    }\n    if (_14696)\n    {\n        return;\n    }\n    float3 _14702 = _14629.xyz;\n    float3 _14706 = _14639.xyz;\n    float2 _14714 = _14644.yz;\n    float2 _14715 = (float2(dot(_14702, _14674), dot(_14706, _14674)) * _14682) * _14714;\n    float2 _14731 = (float2(dot(_14702, _14677), dot(_14706, _14677)) * _14682) * _14714;\n    float _14735 = dot(_14715, _14715);\n    float _14739 = dot(_14731, _14731);\n    float4 param_6 = _14644;\n    int param_7 = int(_14644.x + 0.5f);\n    float2 param_8 = _14685;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_14735, _14739), max(_14735, _14739) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _14649.z - 1.0f));\n    float4 _14772 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _14777 = _14772.xy - 0.5f.xx;\n    float2 _14780 = floor(_14777);\n    int2 _14781 = int2(_14780);\n    float2 _14792 = _14777 - _14780;\n    float4 _14799 = fa_emissive_tex.Load(int3(_14781, 0));\n    float4 _14807 = fa_emissive_tex.Load(int3(_14781 + int2(1, 0), 0));\n    float4 _14815 = fa_emissive_tex.Load(int3(_14781 + int2(0, 1), 0));\n    float4 _14823 = fa_emissive_tex.Load(int3(_14781 + int2(1, 1), 0));\n    int2 _14830 = _14781 + int2(int(_14644.w + 0.5f), 0);\n    float4 _14832 = fa_emissive_tex.Load(int3(_14830, 0));\n    float4 _14842 = fa_emissive_tex.Load(int3(_14830 + int2(1, 0), 0));\n    float4 _14852 = fa_emissive_tex.Load(int3(_14830 + int2(0, 1), 0));\n    float4 _14862 = fa_emissive_tex.Load(int3(_14830 + int2(1, 1), 0));\n    float _14873 = ((_14799.w * 65280.0f) + (_14832.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14882 = ((_14807.w * 65280.0f) + (_14842.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14891 = ((_14815.w * 65280.0f) + (_14852.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14900 = ((_14823.w * 65280.0f) + (_14862.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14907 = _14792.x;\n    float _14915 = _14792.y;\n    float _14918 = _14654.y;\n    float _14933 = 1.0f - smoothstep(0.0f, _970_fa_leaf_b.w, (_14667 - (_14654.x + (lerp(lerp(_14873, _14882, _14907), lerp(_14891, _14900, _14907), _14915) * _14918))) * _14654.z);\n    if (_14933 <= 0.0f)\n    {\n        return;\n    }\n    float4 _14944 = _14907.xxxx;\n    float4 _14954 = _14915.xxxx;\n    float4 _14955 = lerp(lerp(_14799, _14807, _14944), lerp(_14815, _14823, _14944), _14954);\n    float4 _14972 = lerp(lerp(_14832, _14842, _14944), lerp(_14852, _14862, _14944), _14954);\n    float2 _14982 = 1.0f.xx / max(_14682 * _14772.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15020 = (_14972.xy * 2.0f) - 1.0f.xx;\n    float3 _15040 = (normalize(float3(-((lerp(_14882 - _14873, _14900 - _14891, _14915) * _14918) / _14982.x), 1.0f, -((lerp(_14891 - _14873, _14900 - _14882, _14907) * _14918) / _14982.y))) * sqrt(max(1.0f - dot(_15020, _15020), 0.0f))) + float3(_15020.x, 0.0f, _15020.y);\n    float3 _15065;\n    if (_14649.w > 0.5f)\n    {\n        float3 param_10 = _14955.xyz;\n        float param_11 = 1.0f;\n        float3 _15072 = fa_tex_fix(param_10, param_11);\n        _15065 = _15072;\n    }\n    else\n    {\n        _15065 = _14955.xyz;\n    }\n    float3 _15078 = _14933.xxx;\n    s.albedo = lerp(s.albedo, _15065, _15078);\n    s.normal = normalize(lerp(s.normal, normalize(((_14702 * _15040.x) + (_14634.xyz * _15040.y)) + (_14706 * _15040.z)), _15078));\n    s.roughness = lerp(s.roughness, _14972.z, _14933);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2159 = rect.zw - rect.xy;\n    float2 _2163 = _2159 * atlas;\n    float2 _2167 = ddx * _2163;\n    float2 _2171 = ddy * _2163;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2159), clamp(0.5f * log2(max(max(dot(_2167, _2167), dot(_2171, _2171)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2204 = _970_fa_counts.y < 0.5f;\n    bool _2211;\n    if (!_2204)\n    {\n        _2211 = _970_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2211 = _2204;\n    }\n    if (_2211)\n    {\n        return;\n    }\n    float3 _2217 = ddx(world_pos);\n    float3 _2220 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2224 = fa_cluster_texel(param);\n    int _2228 = int(_2224.w);\n    if (_2228 < 1)\n    {\n        return;\n    }\n    int _2238 = int(_970_fa_counts.y + 0.5f);\n    int param_1 = _2238;\n    float4 _2242 = fa_light_texel(param_1);\n    float2 _2245 = _2242.yz;\n    int _2249 = int(_2242.w);\n    int param_2 = _2238 + 1;\n    float4 _2254 = fa_light_texel(param_2);\n    float _2255 = _2254.x;\n    int _2261 = int(_970_fa_counts.w + 0.5f) - 1;\n    int _2265 = int(_2224.z);\n    float3 _2530;\n    for (int k = 0; k < _2228; k++)\n    {\n        int _2278 = _2265 + k;\n        int param_3 = _2249 + (_2278 >> 2);\n        int _2295 = (_2238 + 2) + (int(fa_light_texel(param_3)[_2278 & 3]) * 7);\n        int param_4 = _2295 + 6;\n        float4 _2300 = fa_light_texel(param_4);\n        if (((int(_2300.w + 0.5f) >> _2261) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2295;\n        float4 _2315 = fa_light_texel(param_5);\n        int param_6 = _2295 + 1;\n        float4 _2320 = fa_light_texel(param_6);\n        int param_7 = _2295 + 2;\n        float4 _2325 = fa_light_texel(param_7);\n        float3 _2328 = _2315.xyz;\n        float _2333 = dot(_2328, world_pos) + _2315.w;\n        float3 _2335 = _2320.xyz;\n        float _2340 = dot(_2335, world_pos) + _2320.w;\n        float3 _2342 = _2325.xyz;\n        float _2347 = dot(_2342, world_pos) + _2325.w;\n        bool _2352 = abs(_2333) > 0.5f;\n        bool _2360;\n        if (!_2352)\n        {\n            _2360 = abs(_2340) > 0.5f;\n        }\n        else\n        {\n            _2360 = _2352;\n        }\n        bool _2368;\n        if (!_2360)\n        {\n            _2368 = abs(_2347) > 0.5f;\n        }\n        else\n        {\n            _2368 = _2360;\n        }\n        if (_2368)\n        {\n            continue;\n        }\n        float _2383 = clamp(dot(geo_normal, normalize(_2342)) * _2300.z, 0.0f, 1.0f);\n        if (_2383 <= 0.0f)\n        {\n            continue;\n        }\n        float _2403 = (clamp((0.5f - abs(_2347)) * 10.0f, 0.0f, 1.0f) * _2383) * _2300.x;\n        float2 _2411 = float2(_2333 + 0.5f, 0.5f - _2340);\n        float2 _2421 = float2(dot(_2328, _2217), dot(_2335, _2217));\n        float2 _2431 = float2(dot(_2328, _2220), dot(_2335, _2220));\n        int param_8 = _2295 + 5;\n        float4 _2436 = fa_light_texel(param_8);\n        int param_9 = _2295 + 3;\n        float4 _2441 = fa_light_texel(param_9);\n        int param_10 = _2295 + 4;\n        float4 _2446 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2436.xyz;\n        bool _2456 = _2441.z > _2441.x;\n        if (_2456)\n        {\n            float4 param_11 = _2441;\n            float2 param_12 = _2411;\n            float2 param_13 = _2245;\n            float2 param_14 = _2421;\n            float2 param_15 = _2431;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2255 > 0.5f) && (_2255 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2482 = fa_dc_to_linear(param_16);\n                float4 _16756 = tx;\n                _16756.x = _2482.x;\n                _16756.y = _2482.y;\n                _16756.z = _2482.z;\n                tx = _16756;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2403 * tex_a) * _2436.w, 0.0f, 1.0f).xxx);\n        if (_2446.z > _2446.x)\n        {\n            float4 param_17 = _2446;\n            float2 param_18 = _2411;\n            float2 param_19 = _2245;\n            float2 param_20 = _2421;\n            float2 param_21 = _2431;\n            float4 _2526 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2255 > 1.5f)\n            {\n                float3 param_22 = _2526.xyz;\n                float3 _2536 = fa_dc_to_srgb(param_22);\n                _2530 = _2536;\n            }\n            else\n            {\n                _2530 = _2526.xyz;\n            }\n            float3 _2545 = (_2530 * 2.0f) - 1.0f.xxx;\n            float2 _2550 = _2545.xy * _2300.y;\n            float3 _2572 = (normalize(_2328) * _2550.x) + (normalize(_2335) * _2550.y);\n            float3 _2575 = normalize(normal);\n            normal = normalize(lerp(_2575, normalize((_2575 * max(_2545.z, 0.0500000007450580596923828125f)) + (_2572 - (_2575 * dot(_2575, _2572)))), clamp(_2403 * (_2456 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11885 = ix < org.x;\n    bool _11894;\n    if (!_11885)\n    {\n        _11894 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11894 = _11885;\n    }\n    bool _11902;\n    if (!_11894)\n    {\n        _11902 = iz < org.y;\n    }\n    else\n    {\n        _11902 = _11894;\n    }\n    bool _11911;\n    if (!_11902)\n    {\n        _11911 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11911 = _11902;\n    }\n    if (_11911)\n    {\n        return 0.0f;\n    }\n    int _11921 = ((ix & 31) * 32) + (iz & 31);\n    int _11926 = base + (_11921 >> 2);\n    float4 _11937 = fa_light_tex.Load(int3(int2(_11926 & 1023, _11926 >> 10), 0));\n    int _11940 = _11921 & 3;\n    float _11944;\n    if (_11940 == 0)\n    {\n        _11944 = _11937.x;\n    }\n    else\n    {\n        float _11952;\n        if (_11940 == 1)\n        {\n            _11952 = _11937.y;\n        }\n        else\n        {\n            float _11960;\n            if (_11940 == 2)\n            {\n                _11960 = _11937.z;\n            }\n            else\n            {\n                _11960 = _11937.w;\n            }\n            _11952 = _11960;\n        }\n        _11944 = _11952;\n    }\n    return float(y < (_11944 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_970_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11990 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11995 = _11990.xz - 0.5f.xx;\n    float2 _11998 = floor(_11995);\n    float2 _12002 = _11995 - _11998;\n    int _12006 = int(_11998.x);\n    int _12010 = int(_11998.y);\n    int _12014 = int(_970_fa_weather3.x);\n    int2 _12022 = int2(int(_970_fa_weather3.y), int(_970_fa_weather3.z));\n    int param = _12006;\n    int param_1 = _12010;\n    float _12030 = _11990.y;\n    float param_2 = _12030;\n    int param_3 = _12014;\n    int2 param_4 = _12022;\n    int _12038 = _12006 + 1;\n    int param_5 = _12038;\n    int param_6 = _12010;\n    float param_7 = _12030;\n    int param_8 = _12014;\n    int2 param_9 = _12022;\n    int _12052 = _12010 + 1;\n    int param_10 = _12006;\n    int param_11 = _12052;\n    float param_12 = _12030;\n    int param_13 = _12014;\n    int2 param_14 = _12022;\n    int param_15 = _12038;\n    int param_16 = _12052;\n    float param_17 = _12030;\n    int param_18 = _12014;\n    int2 param_19 = _12022;\n    float _12082 = _12002.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12082), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12082), _12002.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _970_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11672 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11682 = _11672 + dot(_11672, _11672.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11682.x + _11682.y) * _11682.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11696 = floor(p);\n    float2 _11699 = frac(p);\n    float2 _11707 = (_11699 * _11699) * (3.0f.xx - (_11699 * 2.0f));\n    float2 _11712 = mod(_11696, period.xx);\n    float2 _11719 = mod(_11696 + 1.0f.xx, period.xx);\n    float2 param = _11712;\n    float2 param_1 = float2(_11719.x, _11712.y);\n    float _11731 = _11707.x;\n    float2 param_2 = float2(_11712.x, _11719.y);\n    float2 param_3 = _11719;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11731), lerp(fa_hash21(param_2), fa_hash21(param_3), _11731), _11707.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11774 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11774 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11782 = xz * 3.0f;\n    float2 _11788 = mod(floor(_11782), 3840.0f.xx);\n    float2 param = _11788 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11806 = frac(_11782) - 0.5f.xx;\n    float2 param_1 = _11788 + 3.0f.xx;\n    float2 param_2 = _11788 + 29.0f.xx;\n    float2 _11824 = _11806 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11788 + 17.0f.xx;\n    float _11836 = frac((_970_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11839 = length(_11824);\n    float _11844 = _11839 - (_11836 * 0.3499999940395355224609375f);\n    return (_11824 / max(_11839, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11844 * 70.0f) * (((1.0f - _11836) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11844)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11806.x), abs(_11806.y))))) * _11774);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12098 = clamp(_970_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12098;\n    float _12102 = clamp(_970_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12102;\n    float _12106 = clamp(_970_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12106;\n    if (((_12098 <= 0.0f) && (_12102 <= 0.0f)) && (_12106 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12124 = 1.0f - fa_shelter(param);\n    float _12126 = wet;\n    float _12127 = _12126 * _12124;\n    wet = _12127;\n    float _12129 = snow;\n    float _12130 = _12129 * _12124;\n    snow = _12130;\n    float _12132 = pud;\n    float _12133 = _12132 * _12124;\n    pud = _12133;\n    if (((_12127 <= 0.0f) && (_12130 <= 0.0f)) && (_12133 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12148 = s.normal;\n    float _12152 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12148).y);\n    float _12155 = s.metallic;\n    float _12157 = 1.0f - clamp(_12155, 0.0f, 1.0f);\n    float _12161 = 1.0f - _12152;\n    float _12162 = wet * _12161;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12162) * _12157));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12162);\n    float _12185 = (0.300000011920928955078125f * _12162) * _12157;\n    if (_12185 > s.clearcoat)\n    {\n        s.clearcoat = _12185;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12198;\n    if (pud > 0.0f)\n    {\n        _12198 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12198 = 0.0f;\n    }\n    if (_12198 > 0.0f)\n    {\n        float2 _12216 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12216 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12216 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12249 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12198) * _12161;\n        if (_12249 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12249.xxx);\n            float _12264 = clamp(_970_fa_weather2.x, 0.0f, 1.0f);\n            if (_12264 > 0.0f)\n            {\n                float2 param_5 = _12216;\n                float param_6 = _12264;\n                float param_7 = fa_footprint;\n                float2 _12276 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12276.x, 0.0f, _12276.y) * _12249);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12249));\n            s.metallic *= (1.0f - _12249);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12249);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12249);\n            s.clearcoat = max(s.clearcoat, _12249);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_970_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12152 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12161;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12152);\n    s.clearcoat *= _12161;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12978 = float(3 << rootLevel);\n    float span = _12978;\n    float3 _12984 = floor(rel / _12978.xxx);\n    bool _12987 = any(bool3(_12984.x < 0.0f.xxx.x, _12984.y < 0.0f.xxx.y, _12984.z < 0.0f.xxx.z));\n    bool _12995;\n    if (!_12987)\n    {\n        _12995 = any(bool3(_12984.x >= dims.x, _12984.y >= dims.y, _12984.z >= dims.z));\n    }\n    else\n    {\n        _12995 = _12987;\n    }\n    if (_12995)\n    {\n        return 0;\n    }\n    int _13015 = int((_12984.x + (dims.x * (_12984.y + (dims.y * _12984.z)))) + 0.5f);\n    int param = base + (_13015 / 4);\n    int code = int(fa_light_texel(param)[_13015 & 3]);\n    float3 org = _12984 * span;\n    int _13033 = rootLevel + 2;\n    for (int k = 0; (k < _13033) && (code > 0); k++)\n    {\n        float _13046 = span;\n        float _13047 = _13046 * 0.5f;\n        span = _13047;\n        float3 _13049 = org;\n        float3 _13054 = step(_13049 + _13047.xxx, rel);\n        org = _13049 + (_13054 * _13047);\n        int _13072 = int(((_13054.x + (2.0f * _13054.y)) + (4.0f * _13054.z)) + 0.5f);\n        int param_1 = (base + code) + (_13072 / 4);\n        code = int(fa_light_texel(param_1)[_13072 & 3]);\n    }\n    int _13089;\n    if (code < 0)\n    {\n        _13089 = -code;\n    }\n    else\n    {\n        _13089 = 0;\n    }\n    return _13089;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6209_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6209_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6170 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6173 = _6170.x;\n    float _6175 = _6170.z;\n    float2 e = float2(_6173, _6175);\n    if (_6170.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6175)) * ((_6173 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6173)) * ((_6175 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13104 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13112 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13120 = fa_light_texel(param_2);\n    float _13124 = max(_13104.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13132 = (fa_world_pos - _13104.xyz) / _13124.xxx;\n    int _13139 = region + int(_13120.x + 0.5f);\n    int param_3 = _13139;\n    float3 param_4 = _13132;\n    float3 param_5 = _13112.xyz;\n    int param_6 = int(_13112.w + 0.5f);\n    int _13153 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13153 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13167 = _13132 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13171 = _13139 + _13153;\n    int param_7 = _13171;\n    float4 _13173 = fa_light_texel(param_7);\n    bool _13177 = _13173.x < 0.0f;\n    int _13180;\n    if (_13177)\n    {\n        _13180 = min(int(_13173.y + 0.5f), 8);\n    }\n    else\n    {\n        _13180 = 1;\n    }\n    float _13194 = 0.3257350027561187744140625f * n.y;\n    float _13198 = 0.3257350027561187744140625f * n.z;\n    float _13202 = 0.3257350027561187744140625f * n.x;\n    float _13209 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13216 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13225 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13232 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13245 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13255 = 8 + int(_13120.w);\n    int _13267;\n    float _13423;\n    float _13436;\n    float _13450;\n    for (int i = 0; i < _13180; i++)\n    {\n        if (_13177)\n        {\n            int param_8 = (_13171 + 1) + (i / 4);\n            _13267 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13267 = _13153;\n        }\n        float4 brick = _13173;\n        if (_13177)\n        {\n            int param_9 = _13139 + _13267;\n            brick = fa_light_texel(param_9);\n        }\n        int _13300 = int(brick.x + 0.5f);\n        int _13303 = _13300 & 15;\n        float _13307 = float(1 << _13303);\n        bool _13310 = !_13177;\n        bool _13316;\n        if (_13310)\n        {\n            _13316 = (_13300 & 16) != 0;\n        }\n        else\n        {\n            _13316 = _13310;\n        }\n        bool _13320 = (_13300 & 32) != 0;\n        float3 spot = _13132;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13177)\n        {\n            float3 _13329 = spot;\n            float3 _13338 = clamp(_13329, brick.yzw, brick.yzw + (3.0f * _13307).xxx);\n            float _13345 = 1.0f - (length(_13329 - _13338) / _13307);\n            within = _13345;\n            spot = _13338;\n            if (!(_13345 > 0.0f))\n            {\n                continue;\n            }\n            float _13355 = 1.0f - within;\n            pull = within / max(_13355 * _13355, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13124 * _13307;\n            info.x = float(_13303);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13382 = (spot - brick.yzw) / _13307.xxx;\n        float3 _13385 = floor(_13382);\n        float3 _13386 = clamp(_13385, 0.0f.xxx, 2.0f.xxx);\n        float3 _13391 = clamp(_13382 - _13386, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13255; k++)\n        {\n            float _13409 = float(k & 1);\n            float _13413 = float((k >> 1) & 1);\n            float _13417 = float((k >> 2) & 1);\n            if (_13409 > 0.5f)\n            {\n                _13423 = _13391.x;\n            }\n            else\n            {\n                _13423 = 1.0f - _13391.x;\n            }\n            if (_13413 > 0.5f)\n            {\n                _13436 = _13391.y;\n            }\n            else\n            {\n                _13436 = 1.0f - _13391.y;\n            }\n            if (_13417 > 0.5f)\n            {\n                _13450 = _13391.z;\n            }\n            else\n            {\n                _13450 = 1.0f - _13391.z;\n            }\n            float w = (_13423 * _13436) * _13450;\n            float3 _13464 = _13386 + float3(_13409, _13413, _13417);\n            int _13477 = int(((_13464.x + (4.0f * _13464.y)) + (16.0f * _13464.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13139 + _13267) + 1) + (_13477 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13497 = int(blocks[_13477 & 3]);\n            if (_13497 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13497 < 0))\n            {\n                continue;\n            }\n            float2 _13524 = float2(float(_13497 % 102) * 10.0f, 1024.0f + (float(_13497 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13320)\n            {\n                float2 param_11 = _13524 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13547 = ((_13167 - (brick.yzw + (_13464 * _13307))) * _13124) - moved;\n            float _13550 = length(_13547);\n            if (_13550 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13559 = _13547 / _13550.xxx;\n                float _13566 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13559, n)) * 0.5f);\n                w *= (_13566 * _13566);\n                if (!_13316)\n                {\n                    float3 param_12 = _13559;\n                    float2 param_13 = (_13524 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13587 = fa_gi_fetch(param_13);\n                    float _13594 = min(_13550 / _13120.y, 1.0f);\n                    float _13597 = _13587.x;\n                    if (_13594 > _13597)\n                    {\n                        float _13610 = max(_13587.y - (_13597 * _13597), 0.0f);\n                        float _13615 = _13594 - _13597;\n                        float _13624 = _13610 / max(_13610 + (_13615 * _13615), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13624 * _13624) * _13624);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13524 + float2(0.5f, 10.5f);\n            float4 _13644 = fa_gi_fetch(param_14);\n            float2 param_15 = _13524 + float2(1.5f, 10.5f);\n            float4 _13649 = fa_gi_fetch(param_15);\n            float2 param_16 = _13524 + float2(2.5f, 10.5f);\n            float4 _13654 = fa_gi_fetch(param_16);\n            float2 param_17 = _13524 + float2(3.5f, 10.5f);\n            float4 _13659 = fa_gi_fetch(param_17);\n            float2 param_18 = _13524 + float2(4.5f, 10.5f);\n            float4 _13664 = fa_gi_fetch(param_18);\n            float2 param_19 = _13524 + float2(5.5f, 10.5f);\n            float4 _13669 = fa_gi_fetch(param_19);\n            float2 param_20 = _13524 + float2(6.5f, 10.5f);\n            here += ((((((((((_13644.xyz * 0.2820948064327239990234375f) + (float3(_13644.w, _13649.xy) * _13194)) + (float3(_13649.zw, _13654.x) * _13198)) + (_13654.yzw * _13202)) + (_13659.xyz * _13209)) + (float3(_13659.w, _13664.xy) * _13216)) + (float3(_13664.zw, _13669.x) * _13225)) + (_13669.yzw * _13232)) + (fa_gi_fetch(param_20).xyz * _13245)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13760 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13760 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13760 / total));\n        weights += _13760;\n        if (_13310 || (_13760 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13385, 1.0f.xxx), 2.0f);\n        }\n        if (_13177 && (_13760 > strongest))\n        {\n            strongest = _13760;\n            spacing = _13124 * _13307;\n            info.x = float(_13303);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13120.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13834 = !moving;\n    bool _13841;\n    if (_13834)\n    {\n        _13841 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13841 = _13834;\n    }\n    if (_13841)\n    {\n        return;\n    }\n    float4 _13846 = slot;\n    float _13848 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13846;\n    spacing = _13848;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13857 = left * layer.w;\n    bool _13860 = !(left > 0.001000000047497451305389404296875f);\n    bool _13867;\n    if (!_13860)\n    {\n        _13867 = !(_13857 > 0.0f);\n    }\n    else\n    {\n        _13867 = _13860;\n    }\n    if (_13867)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13857);\n    left -= _13857;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13885 = int(_970_fa_pv.x + 0.5f);\n    int _13890 = int(_970_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13890) && (i < 8); i++)\n    {\n        int param = _13885;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13932 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13932;\n        if (!(_13932.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13890 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6990 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6998 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _7001 = int(_6990);\n    int _7004 = int(_6998);\n    float _7014 = _6998 - float(_7004);\n    int _7068 = (_7001 * 9) + _7004;\n    int _7088 = ((_7001 + 1) * 9) + _7004;\n    return lerp(lerp(_7064[_7068], _7064[_7068 + 1], _7014), lerp(_7064[_7088], _7064[_7088 + 1], _7014), _6990 - float(_7001));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _16564 = false;\n    float _16565 = 1.0f;\n    float _16566 = 1.0f;\n    float _16567 = 1.0f;\n    float _16568 = 0.0f;\n    float _16569 = 0.0f;\n    float _16570 = 0.0f;\n    float _16571 = 0.0f;\n    float _16573 = 1.0f;\n    bool _16574 = false;\n    float3 _16575 = 0.0f.xxx;\n    float _16576 = 1.0f;\n    float _16577 = 1.0f;\n    float _16578 = 1.0f;\n    float _16579 = 0.0f;\n    float _16580 = 0.0f;\n    float3 _16581 = float3(1.0f, 0.0f, 0.0f);\n    float3 _16582 = float3(0.0f, 0.0f, 1.0f);\n    float _16583 = 1.0f;\n    float _16584 = 1.0f;\n    bool _16585 = false;\n    float _16586 = 0.0f;\n    float3 _16587 = float3(1.0f, 0.0f, 0.0f);\n    float _16588 = 0.0f;\n    float _16589 = 0.0f;\n    float3 _16590 = 1.0f.xxx;\n    float _16591 = 0.0f;\n    float _7147 = clamp(s.specular, 0.0f, 1.0f);\n    float _7151 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7156 = (_7147 != 1.0f) || (_7151 != 1.5f);\n    bool _7164;\n    if (!_7156)\n    {\n        _7164 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7164 = _7156;\n    }\n    if (_7164)\n    {\n        float _7172 = (_7151 - 1.0f) / (_7151 + 1.0f);\n        f0 = lerp(min((_7172 * _7172).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7147, s.albedo, metallic.xxx);\n        _16565 = lerp(_7147, 1.0f, metallic);\n        _16564 = true;\n    }\n    float _7199 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7199 > 0.0f)\n    {\n        float _7207 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _16568 = _7199;\n        _16569 = _7207;\n        float _7214 = _7207 * _7207;\n        _16570 = _7214;\n        _16571 = _7214 * _7214;\n        float _7226 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _16573 = _7226;\n        _16566 = 1.0f - (_7199 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7226, 0.0f, 1.0f), 5.0f))));\n        _16564 = true;\n    }\n    float3 _7245 = max(s.sheen_color, 0.0f.xxx);\n    float _7254 = max(_7245.x, max(_7245.y, _7245.z));\n    if (_7254 > 0.0f)\n    {\n        float _7262 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _16574 = true;\n        _16575 = _7245;\n        _16576 = _7262;\n        _16577 = _7262 * _7262;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7262;\n        float _7279 = fa_sheen_albedo(param, param_1);\n        _16579 = _7279;\n        _16578 = 1.0f - min(_7254 * _7279, 1.0f);\n        _16564 = true;\n    }\n    _16567 = _16566 * _16578;\n    float _7298 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7298 != 0.0f)\n    {\n        float3 _7313 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7313;\n        if (dot(_7313, _7313) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7325 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7325.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7325.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7325.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7329 = t;\n        float3 _7330 = normalize(_7329);\n        t = _7330;\n        float3 _7355 = normalize((_7330 * cos(s.anisotropy_rotation)) + ((cross(n, _7330) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _16581 = _7355;\n        _16582 = cross(n, _7355);\n        float _7365 = roughness * roughness;\n        float _7371 = lerp(_7365, 1.0f, _7298 * _7298);\n        bool _7373 = _7298 > 0.0f;\n        _16583 = _7373 ? _7371 : _7365;\n        _16584 = _7373 ? _7365 : _7371;\n        _16580 = _7298;\n        _16564 = true;\n    }\n    float _7390 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7390 > 0.0f)\n    {\n        float3 _7405 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7405;\n        if (dot(_7405, _7405) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7416 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7416.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7416.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7416.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7420 = t_1;\n        float3 _7421 = normalize(_7420);\n        t_1 = _7421;\n        float3 _7430 = cross(n, _7421) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _16587 = normalize((t_1 * s.hair_flow.x) + (_7430 * s.hair_flow.y));\n        }\n        else\n        {\n            _16587 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7430 * sin(s.anisotropy_rotation)));\n        }\n        _16585 = true;\n        _16586 = _7390;\n        _16588 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _16589 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _16590 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _16591 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7390;\n        _16564 = true;\n    }\n    FaLayers _16620 = { _16564, _16565, _16566, _16567, _16568, _16569, _16570, _16571, i.world_normal, _16573, _16574, _16575, _16576, _16577, _16578, _16579, _16580, _16581, _16582, _16583, _16584, _16585, _16586, _16587, _16588, _16589, _16590, _16591 };\n    return _16620;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_970_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6150 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6150;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_970_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6802 = (1.0f - _970_fa_rpa_tile.w) - _970_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6807 = _970_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6802 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6807)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _970_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6802;\n            }\n        }\n        else\n        {\n            amb = _970_fa_ambient.xyz * _6802;\n        }\n    }\n    bool _6857 = _970_fa_rpa_tile.w > 0.0f;\n    if (_6857)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _970_fa_rpa_tile.xy;\n            float param_4 = _970_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _970_fa_rpa_tile.w);\n        }\n    }\n    bool _6888 = _970_fa_rpb_tile.w > 0.0f;\n    if (_6888)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _970_fa_rpb_tile.xy;\n            float param_7 = _970_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _970_fa_rpb_tile.w);\n        }\n    }\n    if ((_6807 || _6857) || _6888)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12364 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12369 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12374 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12379 = fa_light_texel(param_3);\n    bool _12382 = _12379.z < 0.5f;\n    bool _12390;\n    if (!_12382)\n    {\n        _12390 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12390 = _12382;\n    }\n    if (_12390)\n    {\n        return 0.0f.xxx;\n    }\n    float _12397 = max(_12364.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12400 = _12369.xyz;\n    float3 _12404 = _12364.xyz;\n    float3 _12408 = (fa_world_pos - _12404) / _12397.xxx;\n    float3 _12417 = min(_12408 + 0.5f.xxx, (_12400 - 0.5f.xxx) - _12408);\n    float _12426 = min(_12417.x, min(_12417.y, _12417.z));\n    if (!(_12426 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12441 = _12400 - 1.0f.xxx;\n    float3 _12442 = clamp(_12408, 0.0f.xxx, _12441);\n    float3 _12450 = min(floor(_12442), max(_12400 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12454 = _12442 - _12450;\n    float3 _12465 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12397));\n    int _12470 = int(_12374.y + 0.5f);\n    float _12475 = 0.3257350027561187744140625f * n.y;\n    float _12479 = 0.3257350027561187744140625f * n.z;\n    float _12483 = 0.3257350027561187744140625f * n.x;\n    float _12490 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12497 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12506 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12513 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12526 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12533 = 8 + int(_12379.w);\n    float _12560;\n    float _12573;\n    float _12587;\n    for (int k = 0; k < _12533; k++)\n    {\n        float _12546 = float(k & 1);\n        float _12550 = float((k >> 1) & 1);\n        float _12554 = float((k >> 2) & 1);\n        if (_12546 > 0.5f)\n        {\n            _12560 = _12454.x;\n        }\n        else\n        {\n            _12560 = 1.0f - _12454.x;\n        }\n        if (_12550 > 0.5f)\n        {\n            _12573 = _12454.y;\n        }\n        else\n        {\n            _12573 = 1.0f - _12454.y;\n        }\n        if (_12554 > 0.5f)\n        {\n            _12587 = _12454.z;\n        }\n        else\n        {\n            _12587 = 1.0f - _12454.z;\n        }\n        float _12597 = (_12560 * _12573) * _12587;\n        if (!(_12597 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12610 = min(_12450 + float3(_12546, _12550, _12554), _12441);\n        int _12630 = int(((_12374.x + _12610.x) + (_12369.x * (_12610.y + (_12369.y * _12610.z)))) + 0.5f);\n        float2 _12644 = float2(float(_12630 % _12470) * 10.0f, 1024.0f + (float(_12630 / _12470) * 11.0f));\n        float2 param_4 = _12644 + float2(9.5f, 10.5f);\n        float4 _12652 = fa_gi_fetch(param_4);\n        bool _12655 = _12652.y < 0.5f;\n        bool _12664;\n        if (!_12655)\n        {\n            _12664 = _12652.x > _12379.y;\n        }\n        else\n        {\n            _12664 = _12655;\n        }\n        if (_12664)\n        {\n            continue;\n        }\n        float3 _12676 = _12465 - (_12404 + (_12610 * _12397));\n        float _12679 = length(_12676);\n        float3 _12685 = _12676 / max(_12679, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12695 = max(9.9999997473787516355514526367188e-05f, (dot(-_12685, n) + 1.0f) * 0.5f);\n        float w = _12597 * (_12695 * _12695);\n        float3 param_5 = _12685;\n        float2 param_6 = (_12644 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12714 = fa_gi_fetch(param_6);\n        float _12721 = _12679 / max(_12374.z, 9.9999997473787516355514526367188e-05f);\n        float _12724 = _12714.x;\n        if (_12721 > _12724)\n        {\n            float _12737 = max(_12714.y - (_12724 * _12724), 0.0f);\n            float _12742 = _12721 - _12724;\n            float _12751 = _12737 / max(_12737 + (_12742 * _12742), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12751 * _12751) * _12751);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12644 + float2(0.5f, 10.5f);\n        float2 param_8 = _12644 + float2(1.5f, 10.5f);\n        float2 param_9 = _12644 + float2(2.5f, 10.5f);\n        float2 param_10 = _12644 + float2(3.5f, 10.5f);\n        float2 param_11 = _12644 + float2(4.5f, 10.5f);\n        float2 param_12 = _12644 + float2(5.5f, 10.5f);\n        float2 param_13 = _12644 + float2(6.5f, 10.5f);\n        float2 param_14 = _12644 + float2(7.5f, 10.5f);\n        float2 param_15 = _12644 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12475)) + (fa_gi_fetch(param_9).xyz * _12479)) + (fa_gi_fetch(param_10).xyz * _12483)) + (fa_gi_fetch(param_11).xyz * _12490)) + (fa_gi_fetch(param_12).xyz * _12497)) + (fa_gi_fetch(param_13).xyz * _12506)) + (fa_gi_fetch(param_14).xyz * _12513)) + (fa_gi_fetch(param_15).xyz * _12526)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12426 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12875;\n    if (_970_fa_gi.z > 0.5f)\n    {\n        _12875 = _12379.x;\n    }\n    else\n    {\n        _12875 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12374.w * _12875);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12895 = _970_fa_stereo_px.x > 0.0f;\n    bool _12903;\n    if (_12895)\n    {\n        _12903 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _12903 = _12895;\n    }\n    float4 _12904;\n    if (_12903)\n    {\n        _12904 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _12904 = _970_fa_camera_pos;\n    }\n    float3 _12916 = normalize(_12904.xyz - fa_world_pos);\n    int _12921 = int(_970_fa_gi.x + 0.5f);\n    int _12926 = int(_970_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12926) && (k < 8); k++)\n    {\n        int param = _12921 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12916;\n        float3 _12951 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12956 = param_3 * left;\n        acc += (_12951 * _12956);\n        left -= _12956;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14269 = 1.0f - fa_pv_cover;\n    float left = _14269;\n    if ((_970_fa_gi.y > 0.5f) && (_14269 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14284 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14284;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_970_fa_gi_px.x > 0.5f)\n    {\n        float4 _14325 = float4(fa_world_pos, 1.0f);\n        float2 _14344 = float2(dot(_970_fa_ct_vpx, _14325), dot(_970_fa_ct_vpy, _14325)) / max(dot(_970_fa_ct_vpw, _14325), 9.9999997473787516355514526367188e-05f).xx;\n        float _14353;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _14353 = (_14344.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14353 = 0.5f - (_14344.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14344.x * 0.5f) + 0.5f, _14353) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_970_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _970_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_970_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_970_fa_cl_info.x) + int(_970_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_970_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8998;\n    if (fa_lm.z > 0.5f)\n    {\n        _8998 = 0.0f;\n    }\n    else\n    {\n        _8998 = (1.0f - clamp(_970_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _9014 = _970_fa_gi_px.y > 0.5f;\n    if ((_8998 >= 1.0f) && (!_9014))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9029 = fa_light_texel(param_1);\n    bool _9044;\n    if (_9014)\n    {\n        _9044 = (int(_9029.y + 0.5f) & (int(_970_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9044 = _9014;\n    }\n    if (_9044)\n    {\n        return 0.0f;\n    }\n    bool _9049 = _8998 < 1.0f;\n    bool _9055;\n    if (_9049)\n    {\n        _9055 = _9029.w > 0.5f;\n    }\n    else\n    {\n        _9055 = _9049;\n    }\n    return _9055 ? _8998 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9317 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9323;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9323 = normalize(_9317);\n    }\n    else\n    {\n        _9323 = normalize(_9317 - world_pos);\n    }\n    float3 _9338;\n    if (dot(gn, _9323) < 0.0f)\n    {\n        _9338 = -gn;\n    }\n    else\n    {\n        _9338 = gn;\n    }\n    return _9338;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1038_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1038_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1157 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1170 = (c - (ru * hx)) - p;\n        float3 _1176 = ru * (2.0f * hx);\n        float _1182 = max(dot(_1176, _1176), 9.9999999392252902907785028219223e-09f);\n        float _1186 = dot(_1170, _1176);\n        float t = clamp((-_1186) / _1182, 0.0f, 1.0f);\n        if (_1157)\n        {\n            float _1201 = dot(r, _1176);\n            float _1207 = _1182 - (_1201 * _1201);\n            if (abs(_1207) > (9.9999997473787516355514526367188e-06f * _1182))\n            {\n                t = clamp(((dot(r, _1170) * _1201) - _1186) / _1207, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1170) + (_1176 * t);\n    }\n    float3 q = p;\n    float _1239 = dot(r, axis);\n    bool _1247;\n    if (_1157)\n    {\n        _1247 = abs(_1239) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1247 = _1157;\n    }\n    if (_1247)\n    {\n        float _1257 = dot(c - p, axis) / _1239;\n        if (_1257 > 0.0f)\n        {\n            q = p + (r * _1257);\n        }\n    }\n    float3 _1270 = q - c;\n    float2 xy = float2(dot(_1270, ru), dot(_1270, uu));\n    if (shape > 0.5f)\n    {\n        float _1285 = length(xy);\n        if (_1285 > hx)\n        {\n            xy *= (hx / _1285);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _843 = abs(d);\n    float _845 = _843.x;\n    float _847 = _843.y;\n    bool _848 = _845 >= _847;\n    bool _856;\n    if (_848)\n    {\n        _856 = _845 >= _843.z;\n    }\n    else\n    {\n        _856 = _848;\n    }\n    int _857;\n    if (_856)\n    {\n        _857 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _870;\n        if (_847 >= _843.z)\n        {\n            _870 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _870 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _857 = _870;\n    }\n    return _857;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1076 = dot(d, right);\n    float _1080 = dot(d, up);\n    float _1091;\n    if (((_1076 * _1076) + (_1080 * _1080)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1091 = atan2(_1080, _1076) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1091 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1091 - floor(_1091)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1323 = fa_light_base(param);\n    bool _1327 = _970_fa_ambient.w > 4.5f;\n    int param_1 = _1323;\n    float4 _1331 = fa_light_texel(param_1);\n    int param_2 = _1323 + 1;\n    float4 _1336 = fa_light_texel(param_2);\n    float _1339 = _1336.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1349 = _1327 && (_1339 > 2.5f);\n    fa_light_is_area = _1349;\n    bool _1351 = _1339 < 0.5f;\n    float3 l;\n    if (_1351)\n    {\n        l = normalize(_1331.xyz);\n        if (_1327)\n        {\n            int param_3 = _1323 + 6;\n            float4 _1365 = fa_light_texel(param_3);\n            if (_1365.z > 0.5f)\n            {\n                int param_4 = _1323 + 4;\n                float4 _1375 = fa_light_texel(param_4);\n                int param_5 = _1323 + 5;\n                float4 _1380 = fa_light_texel(param_5);\n                float2 param_6 = _1365.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1375.xyz) * _1375.w, (-dot(world_pos, _1380.xyz)) * _1380.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1410 = _1331.xyz;\n        float3 _1412 = _1410 - world_pos;\n        float3 to_light = _1412;\n        float _1415 = length(_1412);\n        float reach = _1415;\n        bool front = true;\n        if (_1349)\n        {\n            int param_8 = _1323 + 7;\n            reach = max(_1415 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1323 + 4;\n            float4 _1439 = fa_light_texel(param_9);\n            int param_10 = _1323 + 5;\n            float4 _1444 = fa_light_texel(param_10);\n            int param_11 = _1323 + 6;\n            float4 _1449 = fa_light_texel(param_11);\n            float _1450 = _1449.w;\n            int param_12 = _1323 + 2;\n            float3 _1457 = normalize(fa_light_texel(param_12).xyz);\n            bool _1459 = _1450 > 1.5f;\n            bool _1467;\n            if (!_1459)\n            {\n                _1467 = dot(_1457, to_light) < 0.0f;\n            }\n            else\n            {\n                _1467 = _1459;\n            }\n            front = _1467;\n            float3 r = 0.0f.xxx;\n            bool _1473 = _970_fa_stereo_px.x > 0.0f;\n            bool _1484;\n            if (_1473)\n            {\n                _1484 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n            }\n            else\n            {\n                _1484 = _1473;\n            }\n            float4 _1485;\n            if (_1484)\n            {\n                _1485 = _970_fa_camera_pos_r;\n            }\n            else\n            {\n                _1485 = _970_fa_camera_pos;\n            }\n            float3 _1498 = _1485.xyz - world_pos;\n            bool _1502 = dot(n, n) > 0.5f;\n            bool _1510;\n            if (_1502)\n            {\n                _1510 = dot(_1498, _1498) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1510 = _1502;\n            }\n            if (_1510)\n            {\n                r = reflect(-normalize(_1498), normalize(n));\n            }\n            float3 param_13 = _1410;\n            float3 param_14 = _1457;\n            float3 param_15 = _1439.xyz;\n            float3 param_16 = _1444.xyz;\n            float param_17 = _1439.w;\n            float param_18 = _1444.w;\n            float param_19 = _1450;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1546 = length(to_light);\n        dist = _1546;\n        l = to_light / max(_1546, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1560 = reach / max(_1331.w, 0.001000000047497451305389404296875f);\n        float _1566 = clamp(1.0f - (_1560 * _1560), 0.0f, 1.0f);\n        float _1568;\n        if (front)\n        {\n            _1568 = _1566 * _1566;\n        }\n        else\n        {\n            _1568 = 0.0f;\n        }\n        atten = _1568;\n        bool _1579 = _1339 < 2.5f;\n        if ((_1339 > 1.5f) && _1579)\n        {\n            int param_22 = _1323 + 2;\n            float4 _1587 = fa_light_texel(param_22);\n            float _1597 = _1587.w;\n            int param_23 = _1323 + 3;\n            float4 _1602 = fa_light_texel(param_23);\n            float _1603 = _1602.x;\n            float cos_inner = _1603;\n            if (_1603 > 1.5f)\n            {\n                cos_inner = lerp(_1597, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1597, cos_inner, dot(-l, normalize(_1587.xyz)));\n        }\n        if (_1327 && (_1339 < 1.5f))\n        {\n            int param_24 = _1323 + 6;\n            float4 _1627 = fa_light_texel(param_24);\n            if (_1627.z > 0.5f)\n            {\n                float3 _1635 = -to_light;\n                int param_25 = _1323 + 4;\n                int param_26 = _1323 + 5;\n                float3 _1649 = fa_light_texel(param_25).xyz;\n                float3 _1653 = fa_light_texel(param_26).xyz;\n                float3 _1662 = float3(dot(_1635, _1649), dot(_1635, _1653), dot(_1635, cross(_1649, _1653)));\n                float3 param_27 = _1662;\n                int _1666 = fa_cube_face(param_27);\n                int param_28 = _1666;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1693 = float2(dot(_1662, cross(param_29, param_30)), dot(_1662, param_30)) / max(dot(_1662, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1697 = _1666 / 3;\n                float2 param_31 = _1627.xy + (float2(float(_1666 - (_1697 * 3)), float(_1697)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1693.x), 0.5f - (0.5f * _1693.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1323 + 7;\n            float4 _1727 = fa_light_texel(param_33);\n            if (_1727.z > 0.5f)\n            {\n                int param_34 = _1323 + 2;\n                int param_35 = _1323 + 4;\n                int param_36 = _1323 + 5;\n                float2 param_37 = _1727.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1327 && _1579)\n            {\n                int param_42 = _1323 + 6;\n                float4 _1774 = fa_light_texel(param_42);\n                int param_43 = _1323 + 7;\n                float4 _1779 = fa_light_texel(param_43);\n                bool _1782 = _1774.z > 0.5f;\n                bool _1789;\n                if (!_1782)\n                {\n                    _1789 = _1779.z > 0.5f;\n                }\n                else\n                {\n                    _1789 = _1782;\n                }\n                if (_1789)\n                {\n                    int param_44 = _1323 + 2;\n                    float4 _1796 = fa_light_texel(param_44);\n                    float3 _1800 = normalize(_1796.xyz);\n                    int param_45 = _1323 + 4;\n                    float4 _1805 = fa_light_texel(param_45);\n                    int param_46 = _1323 + 5;\n                    float4 _1810 = fa_light_texel(param_46);\n                    if (_1782)\n                    {\n                        float3 _1818 = -to_light;\n                        float _1825 = _1796.w;\n                        float _1841 = 0.5f / max(dot(_1818, _1800) * (sqrt(max(1.0f - (_1825 * _1825), 0.0f)) / max(_1825, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1774.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1818, _1805.xyz) * _1841), 0.5f - (dot(_1818, _1810.xyz) * _1841));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1779.z > 0.5f)\n                    {\n                        float2 param_49 = _1779.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1800;\n                        float3 param_52 = _1805.xyz;\n                        float3 param_53 = _1810.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _16552 = _1336.xyz * atten;\n    if (_1327)\n    {\n        _16552 *= fa_light_tint;\n    }\n    int _1910;\n    if (_1351)\n    {\n        _1910 = 0;\n    }\n    else\n    {\n        _1910 = ((_1339 > 1.5f) && (_1339 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _16563 = { l, _16552, atten, 1.0f, dist, _1910 };\n    return _16563;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2654;\n    if (i == 0)\n    {\n        _2654 = _2666_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2672;\n        if (i == 1)\n        {\n            _2672 = _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2680;\n            if (i == 2)\n            {\n                _2680 = _2666_fa_shadow_split.z;\n            }\n            else\n            {\n                _2680 = _2666_fa_shadow_split.w;\n            }\n            _2672 = _2680;\n        }\n        _2654 = _2672;\n    }\n    return _2654;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2666_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3122 = fa_vsm_texel(param);\n    int _3125 = entry & 3;\n    float _3128;\n    if (_3125 == 0)\n    {\n        _3128 = _3122.x;\n    }\n    else\n    {\n        float _3136;\n        if (_3125 == 1)\n        {\n            _3136 = _3122.y;\n        }\n        else\n        {\n            float _3144;\n            if (_3125 == 2)\n            {\n                _3144 = _3122.z;\n            }\n            else\n            {\n                _3144 = _3122.w;\n            }\n            _3136 = _3144;\n        }\n        _3128 = _3136;\n    }\n    return _3128;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3171 = 0.125f * exp2(float(level));\n    float _3177 = exp2(float(got - level));\n    float _3200 = _3171 * _3177;\n    return float4(_2666_fa_vsm_win[got].xy + (floor((page + floor(((_2666_fa_vsm_win[level].xy - _2666_fa_vsm_win[got].xy) / _3171.xx) + 0.5f.xx)) / _3177.xx) * _3200), _3200, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3219 = 0.125f * exp2(float(level));\n    float2 _3228 = floor((at - _2666_fa_vsm_win[level].xy) / _3219.xx);\n    float _3230 = _3228.x;\n    bool _3231 = _3230 < 0.0f;\n    bool _3238;\n    if (!_3231)\n    {\n        _3238 = _3228.y < 0.0f;\n    }\n    else\n    {\n        _3238 = _3231;\n    }\n    bool _3245;\n    if (!_3238)\n    {\n        _3245 = _3230 >= 64.0f;\n    }\n    else\n    {\n        _3245 = _3238;\n    }\n    bool _3252;\n    if (!_3245)\n    {\n        _3252 = _3228.y >= 64.0f;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3268 = (int2(_2666_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3228)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3268.y * 64) + _3268.x;\n    float _3280 = fa_vsm_entry(param, param_1);\n    if (_3280 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3292 = (int(_3280 + 0.5f) >> 14) & 15;\n    if (_3292 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3292;\n        float2 param_4 = _3228;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3280);\n    }\n    return float4(_2666_fa_vsm_win[level].xy + (_3228 * _3219), _3219, _3280);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3329 = int(found.w + 0.5f);\n    int _3337 = (_3329 & 16383) - 1;\n    int _3343 = int(_2666_fa_vsm_az.w + 0.5f);\n    float _3347 = found.z * 0.0078125f;\n    float _3352;\n    if (_2666_fa_shadow_bias.y > 0.0f)\n    {\n        _3352 = _2666_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3352 = found.z * 0.01171875f;\n    }\n    float _3365 = _3352 * b.z;\n    int _3391 = _3337 / _3343;\n    float2 _3402 = float2(float(_3337 - (_3391 * _3343)), float(_3391)) * 136.0f;\n    uv = ((_3402 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3365)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2666_fa_vsm_atlas.xy;\n    rect = float4((_3402 + 0.5f.xx) / _2666_fa_vsm_atlas.xy, (_3402 + 135.5f.xx) / _2666_fa_vsm_atlas.xy);\n    float _3436 = max(_2666_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3441;\n    if (_2666_fa_shadow_bias.x > 0.0f)\n    {\n        _3441 = _2666_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3441 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3365)) - _2666_fa_vsm_ax.w) * _2666_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3441 * (1.0f + (0.5f * b.w))) / _3436), _3347, _3436, ((_3347 * min(b.w, 3.0f)) * 0.5f) / _3436);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return (_3329 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2969 = max(_2666_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2974 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2980 = sqrt(1.0f - (_2974 * _2974));\n    float _2988 = min(_2980 / max(_2974, 0.20000000298023223876953125f), 4.0f);\n    float _2993;\n    if (_2666_fa_shadow_bias.y > 0.0f)\n    {\n        _2993 = _2666_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2993 = 1.5f * _2666_fa_shadow_info[ci].x;\n    }\n    float4 _3018 = mul(float4(world + (n * (_2993 * _2980)), 1.0f), _2666_fa_shadow_mat[ci]);\n    rect = _2666_fa_shadow_rect[ci];\n    uv = _3018.xy;\n    z = 0.0f.xxxx;\n    float _3026 = _3018.x;\n    bool _3029 = _3026 < rect.x;\n    bool _3038;\n    if (!_3029)\n    {\n        _3038 = _3026 > rect.z;\n    }\n    else\n    {\n        _3038 = _3029;\n    }\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3018.y < rect.y;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3018.y > rect.w;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3063;\n    if (!_3056)\n    {\n        _3063 = _3018.z > 1.0f;\n    }\n    else\n    {\n        _3063 = _3056;\n    }\n    if (_3063)\n    {\n        return false;\n    }\n    float _3072;\n    if (_2666_fa_shadow_bias.x > 0.0f)\n    {\n        _3072 = _2666_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3072 = 1.5f * _2666_fa_shadow_info[ci].x;\n    }\n    z = float4(_3018.z - ((_3072 * (1.0f + (0.5f * _2988))) / _2969), _2666_fa_shadow_info[ci].x, _2969, ((_2666_fa_shadow_info[ci].x * min(_2988, 3.0f)) * 0.5f) / _2969);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2713 = fa_shadow_depth(param, param_1);\n    float _2717;\n    if (conv.x < 0.5f)\n    {\n        _2717 = _2713;\n    }\n    else\n    {\n        _2717 = (conv.y * conv.z) / (conv.z - (_2713 * (conv.z - conv.y)));\n    }\n    return _2717;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2615;\n    if (gl_FragCoord.x >= _970_fa_stereo_px.x)\n    {\n        _2615 = _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _2615 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2615, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2763 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2769 = float2(cos(_2763), sin(_2763));\n    float2 dir = _2769;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2778;\n        if (k < 0.0f)\n        {\n            _2778 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2778 = k;\n        }\n        float _2800 = clamp((_2778 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2818 = sqrt((float(i) + 0.5f) * 0.0625f) * _2800;\n            float2 param_3 = uv + (dir * (_2666_fa_shadow_bias.zw * _2818));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2832 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2832 < (zr - (_2818 * plane)))\n            {\n                sum += _2832;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2860 = sum / cnt;\n        float _2870;\n        if (k < 0.0f)\n        {\n            _2870 = (-k) / max(_2860, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2870 = k;\n        }\n        fa_shadow_want = ((max(zr - _2860, 0.0f) * unit) * _2870) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2769;\n    }\n    float lit = 0.0f;\n    int _2904 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2904; i_1++)\n    {\n        float _2923 = sqrt((float(i_1) + 0.5f) / float(_2904)) * radius;\n        float2 param_7 = uv + (dir * (_2666_fa_shadow_bias.zw * _2923));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2923 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2904);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_970_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4425 = int(_2666_fa_shadow_cfg.x + 0.5f);\n    if (_4425 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4434 = _2666_fa_shadow_lcfg.y > 0.5f;\n    float _4444 = dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz);\n    float _4447;\n    if (_4434)\n    {\n        _4447 = _2666_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4425 - 1;\n        _4447 = fa_shadow_split_at(param);\n    }\n    if (_4444 > _4447)\n    {\n        return 1.0f;\n    }\n    int _4469 = int(_2666_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4434)\n    {\n        int _4486 = int(_2666_fa_vsm_sel.w + 0.5f);\n        float _4501 = log2(max(((_2666_fa_vsm_sel.x * _4444) + _2666_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2666_fa_vsm_sel.z;\n        int _4506 = clamp(int(floor(_4501)), 0, _4486);\n        own = _4506;\n        if (((_2666_fa_shadow_cfg.y > 0.0f) && (_4501 > 0.0f)) && (_4506 < _4486))\n        {\n            t = clamp((frac(_4501) - (1.0f - _2666_fa_shadow_cfg.y)) / _2666_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4531 = (_4469 == 2) && (own < _4486);\n        wide = _4531;\n        int _4533;\n        if (_4531)\n        {\n            _4533 = min((own + 2), _4486);\n        }\n        else\n        {\n            _4533 = own;\n        }\n        m = _4533;\n        end = _4486 + 1;\n        tries = _4486 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4549 = _4425 > 1;\n        bool _4556;\n        if (_4549)\n        {\n            _4556 = _4444 > _2666_fa_shadow_split.x;\n        }\n        else\n        {\n            _4556 = _4549;\n        }\n        if (_4556)\n        {\n            m = 1;\n        }\n        bool _4560 = _4425 > 2;\n        bool _4567;\n        if (_4560)\n        {\n            _4567 = _4444 > _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            _4567 = _4560;\n        }\n        if (_4567)\n        {\n            m = 2;\n        }\n        bool _4571 = _4425 > 3;\n        bool _4578;\n        if (_4571)\n        {\n            _4578 = _4444 > _2666_fa_shadow_split.z;\n        }\n        else\n        {\n            _4578 = _4571;\n        }\n        if (_4578)\n        {\n            m = 3;\n        }\n        int _4582 = min(_4425, 4);\n        end = _4582;\n        tries = _4582;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4434)\n    {\n        pa = float4(dot(world, _2666_fa_vsm_ax.xyz), dot(world, _2666_fa_vsm_ay.xyz), dot(n, _2666_fa_vsm_ax.xyz), dot(n, _2666_fa_vsm_ay.xyz));\n        float _4618 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4624 = sqrt(1.0f - (_4618 * _4618));\n        pb = float4(dot(world, _2666_fa_vsm_az.xyz), dot(n, _2666_fa_vsm_az.xyz), _4624, min(_4624 / max(_4618, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4717;\n    int _4788;\n    float _4816;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4434)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4671 = fa_vsm_page_at(param_1, param_2);\n            float _4673 = _4671.w;\n            bool _4674 = _4673 >= 0.0f;\n            has = _4674;\n            none = (_4673 > (-1.5f)) && (!_4674);\n            if (_4674)\n            {\n                float4 param_3 = _4671;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4694 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4694;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4710 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4710;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4717 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4717 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4469;\n            float param_25 = _2666_fa_shadow_cfg.w;\n            float param_26 = _4717;\n            float _4759 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4759;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4788 = end;\n            }\n            else\n            {\n                _4788 = m + 1;\n            }\n            m = _4788;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4434)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2666_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4816 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4816 = _2666_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4835 = _2666_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4816, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4444 - (fa_shadow_split_at(param_29) - _4835)) / _4835, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4434)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4434)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4884 = max(_2666_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2666_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4444 - (_2666_fa_shadow_split.x - _4884)) / _4884, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4905;\n        if ((found + 1) < _4425)\n        {\n            _4905 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4905 = 1.0f;\n        }\n        s = lerp(s, _4905, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5095 = _970_fa_ct_b.y > 0.5f;\n    bool _5101;\n    if (_5095)\n    {\n        _5101 = _970_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5101 = _5095;\n    }\n    if (_5101)\n    {\n        float _5115 = dot(_970_fa_ct_fwd.xyz, fa_world_pos) + _970_fa_ct_fwd.w;\n        float4 _5123 = float4(fa_world_pos, 1.0f);\n        float _5129 = dot(_970_fa_ct_vpw, _5123);\n        if (_5129 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5148 = float2(dot(_970_fa_ct_vpx, _5123), dot(_970_fa_ct_vpy, _5123)) / _5129.xx;\n            float _5153 = (_5148.x * 0.5f) + 0.5f;\n            float _5157;\n            if (_970_fa_ct_a.y > 0.5f)\n            {\n                _5157 = (_5148.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5157 = 0.5f - (_5148.y * 0.5f);\n            }\n            bool _5173 = _5153 >= 0.0f;\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5153 < 1.0f;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5157 >= 0.0f;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5157 < 1.0f;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            if (_5191)\n            {\n                int2 _5207 = clamp(int2(float2(_5153, _5157) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1));\n                float4 _5215 = fa_screen_tex.Load(int3(_5207, 0));\n                bool _5218 = _5215.w > 0.5f;\n                bool _5234;\n                if (_5218)\n                {\n                    _5234 = abs(_5115 - _5215.x) <= (((0.00200000009499490261077880859375f * _5115) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5234 = _5218;\n                }\n                if (_5234)\n                {\n                    rt_hit = true;\n                    rt_vis = _5215.y;\n                    if (_970_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5254 = fa_screen_tex.Load(int3(_5207 + int2(int(_970_fa_ct_a.z), 0), 0));\n                        float _5255 = _5254.x;\n                        if (_5255 < 16777214.0f)\n                        {\n                            float param = _5255;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5268 = _970_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5268)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5281 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5281;\n    }\n    if (rt_hit)\n    {\n        float _5286;\n        if (_5268)\n        {\n            _5286 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5286 = rt_vis;\n        }\n        return _5286;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5304 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5311 = fa_screen_tex.Load(int3(_5304, 0));\n    bool _5314 = _5311.w > 0.5f;\n    bool _5324;\n    if (_5314)\n    {\n        _5324 = abs(d - _5311.x) <= tol;\n    }\n    else\n    {\n        _5324 = _5314;\n    }\n    if (_5324)\n    {\n        best = min(best, mod(floor(_5311.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5304;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3500 = int(face.y + 0.5f);\n    int _3511 = 32 >> _3500;\n    int _3514 = 32 >> ((want < _3500) ? _3500 : want);\n    int n = _3514;\n    float2 _3526 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3538 = int2(clamp(floor(_3526 * float(_3514)), 0.0f.xx, float(_3514 - 1).xx));\n    int2 page = _3538;\n    int _3556 = (((((_3511 * _3511) - (_3514 * _3514)) * 4) / 3) + (_3538.y * _3514)) + _3538.x;\n    int param = int(face.x + 0.5f) + (_3556 >> 2);\n    float4 _3566 = fa_light_texel(param);\n    int _3569 = _3556 & 3;\n    float _3573;\n    if (_3569 == 0)\n    {\n        _3573 = _3566.x;\n    }\n    else\n    {\n        float _3581;\n        if (_3569 == 1)\n        {\n            _3581 = _3566.y;\n        }\n        else\n        {\n            float _3589;\n            if (_3569 == 2)\n            {\n                _3589 = _3566.z;\n            }\n            else\n            {\n                _3589 = _3566.w;\n            }\n            _3581 = _3589;\n        }\n        _3573 = _3581;\n    }\n    if (_3573 < 0.5f)\n    {\n        return -1;\n    }\n    int _3608 = int(_3573 + 0.5f);\n    int _3612 = (_3608 >> 14) & 15;\n    int _3614 = 32 >> _3612;\n    n = _3614;\n    float _3617 = float(_3614);\n    page = int2(clamp(floor(_3526 * _3617), 0.0f.xx, float(_3614 - 1).xx));\n    int _3629 = (_3608 & 16383) - 1;\n    int _3634 = int(_2666_fa_vsm_az.w + 0.5f);\n    float _3645 = ((2.0f * face.z) * q.z) / (_3617 * 128.0f);\n    float _3650;\n    if (biases.y > 0.0f)\n    {\n        _3650 = biases.y;\n    }\n    else\n    {\n        _3650 = 1.5f * _3645;\n    }\n    float3 _3664 = q + (dq * _3650);\n    float _3672 = _3664.z;\n    int _3692 = _3629 / _3634;\n    float2 _3702 = float2(float(_3629 - (_3692 * _3634)), float(_3692)) * 136.0f;\n    uv = ((_3702 + 4.0f.xx) + clamp(((((_3664.xy / ((2.0f * face.z) * max(_3672, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2666_fa_vsm_atlas.xy;\n    rect = float4((_3702 + 0.5f.xx) / _2666_fa_vsm_atlas.xy, (_3702 + 135.5f.xx) / _2666_fa_vsm_atlas.xy);\n    float _3732;\n    if (biases.x > 0.0f)\n    {\n        _3732 = biases.x;\n    }\n    else\n    {\n        _3732 = 1.5f * _3645;\n    }\n    z = float4(_3672 - (_3732 * (1.0f + (0.5f * biases.z))), _3645, (_3645 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3608 >> 18);\n    return _3612;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3766 = _970_fa_pbr.z < 0.5f;\n    bool _3773;\n    if (!_3766)\n    {\n        _3773 = _2666_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3773 = _3766;\n    }\n    if (_3773)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3786 = fa_light_texel(param);\n    float _3787 = _3786.x;\n    if (_3787 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3796 = int(_3787 + 0.5f);\n    int param_1 = _3796;\n    float4 _3800 = fa_light_texel(param_1);\n    int param_2 = _3796 + 1;\n    float4 _3805 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3808 = _3800.y;\n    if (_3808 > 0.0f)\n    {\n        float _3825 = 1.0f - smoothstep(0.75f * _3808, _3808, length(world - _2666_fa_shadow_eye.xyz));\n        fade = _3825;\n        if (_3825 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3833 = _3800.x;\n    bool _3834 = _3833 > 2.5f;\n    int face = 0;\n    bool _3838 = _3833 > 3.5f;\n    bool _3850;\n    if (!_3838)\n    {\n        bool _3843 = !_3834;\n        bool _3849;\n        if (_3843)\n        {\n            _3849 = _3833 > 1.5f;\n        }\n        else\n        {\n            _3849 = _3843;\n        }\n        _3850 = _3849;\n    }\n    else\n    {\n        _3850 = _3838;\n    }\n    if (_3850)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3864 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3870 = sqrt(1.0f - (_3864 * _3864));\n    int _3875 = int(_3800.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3834)\n    {\n        int param_4 = _3796 + 2;\n        float4 _3894 = fa_light_texel(param_4);\n        int param_5 = (_3796 + 3) + face;\n        float4 _3901 = fa_light_texel(param_5);\n        if (_3901.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3912 = world - lpos;\n        float3 axis;\n        if (_3838)\n        {\n            int param_6 = face;\n            float3 param_7 = _3912;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3870;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3796 + 4;\n            float3 _3942 = fa_light_texel(param_12).xyz;\n            int param_13 = _3796 + 5;\n            float3 _3948 = fa_light_texel(param_13).xyz;\n            int param_14 = _3796 + 6;\n            float3 _3954 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3912, _3942), dot(_3912, _3948), dot(_3912, _3954));\n            float3 _3974 = float3(dot(n, _3942), dot(n, _3948), dot(n, _3954));\n            axis = _3974;\n            dq = _3974 * _3870;\n        }\n        planes = _3894.xy;\n        bool _3984 = q.z < _3894.x;\n        bool _3993;\n        if (!_3984)\n        {\n            _3993 = q.z > planes.y;\n        }\n        else\n        {\n            _3993 = _3984;\n        }\n        bool _4006;\n        if (!_3993)\n        {\n            _4006 = abs(q.x) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4006 = _3993;\n        }\n        bool _4019;\n        if (!_4006)\n        {\n            _4019 = abs(q.y) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4019 = _4006;\n        }\n        if (_4019)\n        {\n            return 1.0f;\n        }\n        float _4026 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3805.xy, min(sqrt(1.0f - (_4026 * _4026)) / max(abs(dot(n, _3912)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3901.xy, _3894.w, 0.0f);\n        int _4099 = clamp(int(floor(log2(max(max((_2666_fa_vsm_sel.x * dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz)) + _2666_fa_vsm_sel.y, 0.0f) / max(_3894.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3805.z)), int(_3901.z + 0.5f), 5);\n        own = _4099;\n        bool _4104 = (_3875 == 2) && (_4099 < 5);\n        wide = _4104;\n        tries = _4104 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4113 = (_3796 + 2) + (face * 6);\n        int param_15 = _4113;\n        int param_16 = _4113 + 1;\n        int param_17 = _4113 + 3;\n        float4 _4127 = fa_light_texel(param_17);\n        int param_18 = _4113 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4113 + 5;\n        float4 _4136 = fa_light_texel(param_19);\n        float _4148 = _4136.x * max(dot(_4127, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4165 = clamp(dot(n, _4127.xyz), -1.0f, 1.0f);\n        float _4184 = min(sqrt(1.0f - (_4165 * _4165)) / max(abs(dot(n, world - lpos)) / max(dot(_4127, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4187 = _3805.y;\n        float _4189;\n        if (_4187 > 0.0f)\n        {\n            _4189 = _4187;\n        }\n        else\n        {\n            _4189 = 1.5f * _4148;\n        }\n        float4 _4209 = float4(world + (n * (_4189 * _3870)), 1.0f);\n        float _4213 = dot(_4127, _4209);\n        if (_4213 < _4136.y)\n        {\n            return 1.0f;\n        }\n        float2 _4230 = float2(dot(fa_light_texel(param_15), _4209), dot(fa_light_texel(param_16), _4209)) / _4213.xx;\n        uv = _4230;\n        bool _4235 = _4230.x < rect.x;\n        bool _4244;\n        if (!_4235)\n        {\n            _4244 = uv.x > rect.z;\n        }\n        else\n        {\n            _4244 = _4235;\n        }\n        bool _4253;\n        if (!_4244)\n        {\n            _4253 = uv.y < rect.y;\n        }\n        else\n        {\n            _4253 = _4244;\n        }\n        bool _4262;\n        if (!_4253)\n        {\n            _4262 = uv.y > rect.w;\n        }\n        else\n        {\n            _4262 = _4253;\n        }\n        if (_4262)\n        {\n            return 1.0f;\n        }\n        float _4268 = _3805.x;\n        float _4270;\n        if (_4268 > 0.0f)\n        {\n            _4270 = _4268;\n        }\n        else\n        {\n            _4270 = 1.5f * _4148;\n        }\n        z = float4(_4213 - (_4270 * (1.0f + (0.5f * _4184))), _4148, (_4148 * min(_4184, 3.0f)) * 0.5f, 0.0f);\n        planes = _4136.yz;\n    }\n    float s = -1.0f;\n    int _4310;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4342;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3834)\n        {\n            if (wide)\n            {\n                _4310 = min((own + 2), 5);\n            }\n            else\n            {\n                _4310 = own;\n            }\n            int param_20 = _4310;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4331 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4331;\n            if (_4331 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4342 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4342 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3875;\n        float param_37 = _3800.w;\n        float param_38 = _4342;\n        float _4385 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4385 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4385;\n        if (_3834)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4405;\n    if (s < 0.0f)\n    {\n        _4405 = 1.0f;\n    }\n    else\n    {\n        _4405 = lerp(1.0f, s, fade);\n    }\n    return _4405;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5687 = _970_fa_ct_b.w > 0.5f;\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = _970_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = _2666_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    if (_5699)\n    {\n        int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5711 = fa_light_texel(param);\n        float _5712 = _5711.z;\n        if (_5712 > 0.5f)\n        {\n            traced = true;\n            float _5725 = dot(_970_fa_ct_fwd.xyz, world) + _970_fa_ct_fwd.w;\n            float _5730 = fa_rt_slope;\n            float _5731 = ((0.00200000009499490261077880859375f * _5725) + 0.00999999977648258209228515625f) + _5730;\n            float4 _5737 = float4(world, 1.0f);\n            float _5742 = dot(_970_fa_ct_vpw, _5737);\n            if (_5742 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5759 = float2(dot(_970_fa_ct_vpx, _5737), dot(_970_fa_ct_vpy, _5737)) / _5742.xx;\n                float _5764 = (_5759.x * 0.5f) + 0.5f;\n                float _5768;\n                if (_970_fa_ct_a.y > 0.5f)\n                {\n                    _5768 = (_5759.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5768 = 0.5f - (_5759.y * 0.5f);\n                }\n                bool _5784 = _5764 >= 0.0f;\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5764 < 1.0f;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5768 >= 0.0f;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5768 < 1.0f;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                if (_5802)\n                {\n                    int2 _5809 = int2(_970_fa_ct_a.zw);\n                    int2 _5820 = clamp(int2(float2(_5764, _5768) * _970_fa_ct_a.zw), int2(0, 0), _5809 - int2(1, 1));\n                    bool _5823 = _5712 < 1.5f;\n                    float _5824;\n                    if (_5823)\n                    {\n                        _5824 = 1.0f;\n                    }\n                    else\n                    {\n                        _5824 = (_5712 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5838 = fa_screen_tex.Load(int3(_5820, 0));\n                    bool _5841 = _5838.w > 0.5f;\n                    bool _5851;\n                    if (_5841)\n                    {\n                        _5851 = abs(_5725 - _5838.x) <= _5731;\n                    }\n                    else\n                    {\n                        _5851 = _5841;\n                    }\n                    if (_5851)\n                    {\n                        best = mod(floor(_5838.z / _5824), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5820;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5820 + int2(-1, -1);\n                        int2 param_2 = _5809;\n                        float param_3 = _5725;\n                        float param_4 = _5731;\n                        float param_5 = _5824;\n                        float param_6 = best;\n                        float _5876 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5876;\n                        int2 param_7 = _5820 + int2(0, -1);\n                        int2 param_8 = _5809;\n                        float param_9 = _5725;\n                        float param_10 = _5731;\n                        float param_11 = _5824;\n                        float param_12 = _5876;\n                        float _5890 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5890;\n                        int2 param_13 = _5820 + int2(1, -1);\n                        int2 param_14 = _5809;\n                        float param_15 = _5725;\n                        float param_16 = _5731;\n                        float param_17 = _5824;\n                        float param_18 = _5890;\n                        float _5904 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5904;\n                        int2 param_19 = _5820 + int2(-1, 0);\n                        int2 param_20 = _5809;\n                        float param_21 = _5725;\n                        float param_22 = _5731;\n                        float param_23 = _5824;\n                        float param_24 = _5904;\n                        float _5918 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5918;\n                        int2 param_25 = _5820 + int2(1, 0);\n                        int2 param_26 = _5809;\n                        float param_27 = _5725;\n                        float param_28 = _5731;\n                        float param_29 = _5824;\n                        float param_30 = _5918;\n                        float _5932 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5932;\n                        int2 param_31 = _5820 + int2(-1, 1);\n                        int2 param_32 = _5809;\n                        float param_33 = _5725;\n                        float param_34 = _5731;\n                        float param_35 = _5824;\n                        float param_36 = _5932;\n                        float _5946 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5946;\n                        int2 param_37 = _5820 + int2(0, 1);\n                        int2 param_38 = _5809;\n                        float param_39 = _5725;\n                        float param_40 = _5731;\n                        float param_41 = _5824;\n                        float param_42 = _5946;\n                        float _5960 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5960;\n                        int2 param_43 = _5820 + int2(1, 1);\n                        int2 param_44 = _5809;\n                        float param_45 = _5725;\n                        float param_46 = _5731;\n                        float param_47 = _5824;\n                        float param_48 = _5960;\n                        float _5974 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5974;\n                    }\n                    if ((_970_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5993 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5809.x, 0), 0));\n                        float _5997;\n                        if (_5823)\n                        {\n                            _5997 = _5993.y;\n                        }\n                        else\n                        {\n                            float _6005;\n                            if (_5712 < 2.5f)\n                            {\n                                _6005 = _5993.z;\n                            }\n                            else\n                            {\n                                _6005 = _5993.w;\n                            }\n                            _5997 = _6005;\n                        }\n                        if (_5997 < 16777214.0f)\n                        {\n                            float param_49 = _5997;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6024 = !traced;\n    bool _6031;\n    if (!_6024)\n    {\n        _6031 = _970_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6031 = _6024;\n    }\n    if (_6031)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6044 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6044;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8175 = _970_fa_ct_a.x < 0.5f;\n    bool _8182;\n    if (!_8175)\n    {\n        _8182 = _2666_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8182 = _8175;\n    }\n    if (_8182)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8195 = fa_light_texel(param);\n    float _8196 = _8195.y;\n    float len = _8196;\n    if (_8196 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8206 = _970_fa_stereo_px.x > 0.0f;\n    bool _8214;\n    if (_8206)\n    {\n        _8214 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _8214 = _8206;\n    }\n    float4 _8215;\n    if (_8214)\n    {\n        _8215 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _8215 = _970_fa_camera_pos;\n    }\n    float _8226 = length(world - _8215.xyz);\n    float _8235 = 1.0f - smoothstep(0.5f * _970_fa_ct_b.x, _970_fa_ct_b.x, _8226);\n    if (_8235 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8241 = len;\n    float _8244 = min(_8241, 0.89999997615814208984375f * dist);\n    len = _8244;\n    float _8249 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8226);\n    float _8254 = _8249 + (0.5f * _8244);\n    float3 _8260 = world + (gn * _8249);\n    float _8262 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8323;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8277 = (float(k) + _8262) * 0.083333335816860198974609375f;\n        float3 _8285 = _8260 + (l * (_8277 * len));\n        float4 _8291 = float4(_8285, 1.0f);\n        float _8296 = dot(_970_fa_ct_vpw, _8291);\n        if (_8296 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8314 = float2(dot(_970_fa_ct_vpx, _8291), dot(_970_fa_ct_vpy, _8291)) / _8296.xx;\n        float _8318 = _8314.x * 0.5f;\n        float _8319 = _8318 + 0.5f;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _8323 = (_8314.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8323 = 0.5f - (_8314.y * 0.5f);\n        }\n        bool _8339 = _8319 < 0.0f;\n        bool _8346;\n        if (!_8339)\n        {\n            _8346 = _8319 >= 1.0f;\n        }\n        else\n        {\n            _8346 = _8339;\n        }\n        bool _8353;\n        if (!_8346)\n        {\n            _8353 = _8323 < 0.0f;\n        }\n        else\n        {\n            _8353 = _8346;\n        }\n        bool _8360;\n        if (!_8353)\n        {\n            _8360 = _8323 >= 1.0f;\n        }\n        else\n        {\n            _8360 = _8353;\n        }\n        if (_8360)\n        {\n            break;\n        }\n        float4 _8384 = fa_screen_tex.Load(int3(clamp(int2(float2(_8319, _8323) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8384.w < 0.5f)\n        {\n            continue;\n        }\n        float _8402 = (dot(_970_fa_ct_fwd.xyz, _8285) + _970_fa_ct_fwd.w) - _8384.x;\n        if ((_8402 > _8249) && (_8402 < _8254))\n        {\n            occ = max(occ, (1.0f - (_8277 * _8277)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8319, 0.5f - _8318), min(_8323, 1.0f - _8323))));\n        }\n    }\n    return 1.0f - (occ * _8235);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9122 = fa_baked_keep(param);\n    if (_9122 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _16633 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _16633;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9148 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _16635 = _9148.color;\n    float _16636 = _9148.attenuation;\n    float _16637 = _9148.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9152 = shadow_always || fa_light_is_area;\n    bool _9159;\n    if (!_9152)\n    {\n        _9159 = _2666_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9159 = _9152;\n    }\n    bool _9168;\n    if (!_9159)\n    {\n        _9168 = dot(seen, _9148.direction) > 0.0f;\n    }\n    else\n    {\n        _9168 = _9159;\n    }\n    bool _9177;\n    if (!_9168)\n    {\n        _9177 = dot(coat, _9148.direction) > 0.0f;\n    }\n    else\n    {\n        _9177 = _9168;\n    }\n    bool _9184;\n    if (_9177)\n    {\n        _9184 = _9148.type == 0;\n    }\n    else\n    {\n        _9184 = _9177;\n    }\n    if (_9184 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9148.direction;\n        float _9195 = fa_shadow_factor(param_5, param_6);\n        _16637 = _9195;\n        _16635 = (_16635 * _9195) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9212;\n        if (_9177)\n        {\n            _9212 = _9148.type != 0;\n        }\n        else\n        {\n            _9212 = _9177;\n        }\n        bool _9218;\n        if (_9212)\n        {\n            _9218 = _16636 > 0.0f;\n        }\n        else\n        {\n            _9218 = _9212;\n        }\n        if (_9218)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9148.direction;\n            float _9237 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16637 = _9237;\n            _16635 = (_16635 * _9237) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9256;\n    if (_9177)\n    {\n        _9256 = _970_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9256 = _9177;\n    }\n    bool _9262;\n    if (_9256)\n    {\n        _9262 = _16636 > 0.0f;\n    }\n    else\n    {\n        _9262 = _9256;\n    }\n    if (_9262)\n    {\n        float _9269;\n        if (_9148.type == 0)\n        {\n            _9269 = 1000000000.0f;\n        }\n        else\n        {\n            _9269 = _9148._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9148.direction;\n        float param_18 = _9269;\n        float _9287 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16637 *= _9287;\n        _16635 *= _9287;\n    }\n    float _9300 = _16636;\n    float _9301 = _9300 * _9122;\n    _16636 = _9301;\n    float3 _9305 = _16635;\n    float3 _9306 = _9305 * _9122;\n    _16635 = _9306;\n    LightSample _16652 = { _9148.direction, _9306, _9301, _16637, _9148._distance, _9148.type };\n    return _16652;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9377 = v - (n * dot(v, n));\n    float3 t = _9377;\n    float _9381 = dot(_9377, _9377);\n    float l2 = _9381;\n    if (_9381 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9391;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9391 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9391 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9391;\n        l2 = dot(_9391, _9391);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9778;\n    if ((j == 0) || (j == 7))\n    {\n        _9778 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9788;\n        if ((j == 3) || (j == 4))\n        {\n            _9788 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9788 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9778 = _9788;\n    }\n    float _9809;\n    if ((j == 1) || (j == 2))\n    {\n        _9809 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9818;\n        if ((j == 5) || (j == 6))\n        {\n            _9818 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9818 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9809 = _9818;\n    }\n    return (pc + (ex * _9778)) + (ey * _9809);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9426 = dot(a, a);\n    float _9430 = dot(b, b);\n    if ((_9426 < 1.0000000195414813782625560981111e-24f) || (_9430 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9444 = a * rsqrt(_9426);\n    float3 _9449 = b * rsqrt(_9430);\n    float _9453 = dot(_9444, _9449);\n    float _9456 = abs(_9453);\n    float g = (((((((((((0.0416471660137176513671875f * _9456) - 0.1924748718738555908203125f) * _9456) + 0.4179156124591827392578125f) * _9456) - 0.616057217121124267578125f) * _9456) + 0.777722418308258056640625f) * _9456) - 0.999542415142059326171875f) * _9456) + 1.570791721343994140625f;\n    if (_9453 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9453 * _9453), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9444, _9449) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9513 = a.z > 0.0f;\n    bool _9517 = b.z > 0.0f;\n    if (_9513 && _9517)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9513 != _9517)\n        {\n            float3 _9552 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9552.z = 0.0f;\n            if (_9513)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9552;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9552;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9552;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9552;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9601 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9627 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9653 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9679 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9601;\n    float3 param_1 = _9627;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9627;\n    float3 param_7 = _9653;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9653;\n    float3 param_13 = _9679;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9679;\n    float3 param_19 = _9601;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9847 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9865;\n    for (int k = 0; k < (2 * _9847); k++)\n    {\n        bool _9862 = k >= _9847;\n        if (_9862)\n        {\n            _9865 = k - _9847;\n        }\n        else\n        {\n            _9865 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9847 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9911 = 2 * _9865;\n            int param_4 = _9911 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9911 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9911 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9948 = _9862.xxxx;\n        float4 param_16 = float4(_9948.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9948.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9948.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9948.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9959 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9862)\n        {\n            float2 _16973 = sum;\n            _16973.y = _16973.y + _9959;\n            sum = _16973;\n        }\n        else\n        {\n            float2 _16976 = sum;\n            _16976.x = _16976.x + _9959;\n            sum = _16976;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9983 = fa_light_base(param);\n    int param_1 = _9983;\n    int param_2 = _9983 + 1;\n    int param_3 = _9983 + 2;\n    int param_4 = _9983 + 4;\n    float4 _10005 = fa_light_texel(param_4);\n    int param_5 = _9983 + 5;\n    float4 _10010 = fa_light_texel(param_5);\n    int param_6 = _9983 + 6;\n    float4 _10015 = fa_light_texel(param_6);\n    float _10016 = _10015.w;\n    float3 _10021 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10023 = _10016 < 1.5f;\n    bool _10030;\n    if (_10023)\n    {\n        _10030 = dot(normalize(fa_light_texel(param_3).xyz), _10021) >= 0.0f;\n    }\n    else\n    {\n        _10030 = _10023;\n    }\n    if (_10030)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10039 = (_10016 > 0.5f) && _10023;\n    float _10043 = _10039 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10046 = _10005.xyz;\n    float _10048 = _10005.w;\n    float3 _10054 = _10010.xyz;\n    float _10056 = _10010.w;\n    float3 up = _10054 * (_10056 * _10043);\n    float _10062;\n    if (_10039)\n    {\n        _10062 = (3.1415927410125732421875f * _10048) * _10048;\n    }\n    else\n    {\n        _10062 = (4.0f * _10048) * _10056;\n    }\n    if (_10016 > 1.5f)\n    {\n        float3 _10088 = cross(_10046, -_10021);\n        float3 perp = _10088;\n        float _10092 = dot(_10088, _10088);\n        float3 _10095;\n        if (_10092 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10095 = perp * rsqrt(_10092);\n        }\n        else\n        {\n            _10095 = _10054;\n        }\n        perp = _10095;\n        up = _10095 * _10056;\n    }\n    float _10116 = max(_10062, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10126 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10126;\n    float3 param_10 = n;\n    float3 param_11 = _10021;\n    float3 param_12 = _10126;\n    float3 param_13 = n;\n    float3 param_14 = _10046 * (_10048 * _10043);\n    float3 param_15 = _10126;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10157 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10157;\n    float2 param_21 = _10157 + float2(64.0f, 0.0f);\n    float4 _10167 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10016;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10179 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10179.x) + (((f0 * _10167.x) + ((f90.xxx - f0) * _10167.y)) * _10179.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_10021, _10021)) + _10116) / _10116) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7786 = 1.0f / alpha;\n    return ((2.0f + _7786) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7786)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7821 = max(dot(L.nc, l), 0.0f);\n    float _7827 = max(dot(L.nc, h), 0.0f);\n    float _7836 = ((_7827 * _7827) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7836) * _7836)) * (0.5f / max(lerp((2.0f * _7821) * L.coat_ndv, _7821 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7821)) * _7821;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10216;\n    if (L.sheen_on)\n    {\n        _10216 = L.sheen_scale;\n    }\n    else\n    {\n        _10216 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10216);\n    float3 _10229 = normalize(l + v);\n    int param = li;\n    float3 _10240 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10249 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10229), 0.0f);\n        float param_3 = _10249;\n        float param_4 = ndv;\n        result += ((L.sheen * _10240) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10249)) * _10249) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10229;\n        float param_8 = max(dot(v, _10229), 0.0f);\n        result += (_10240 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7689 = tdh / at;\n    float _7693 = bdh / ab;\n    float _7705 = ((_7689 * _7689) + (_7693 * _7693)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7705) * _7705);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7889 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7893 = max(_7889 * 0.25f, 1.0f);\n    float _7915 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7919 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7915) * pow(sqrt(max(1.0f - (_7915 * _7915), 0.0f)), _7889)) * (_7889 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7919) * pow(sqrt(max(1.0f - (_7919 * _7919), 0.0f)), _7893)) * (_7893 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7966 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7979 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8045 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8045) * _8045);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7979 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7966);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7979;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7979 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7966, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7966));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5345 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5352 = fa_screen_tex.Load(int3(_5345, 0));\n    float _5358 = abs(d - _5352.x);\n    if ((_5352.w > 0.5f) && (_5358 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5358;\n        fa_rt_many_px = _5345;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5375 = float4(world, 1.0f);\n    float2 _5394 = float2(dot(_970_fa_ct_vpx, _5375), dot(_970_fa_ct_vpy, _5375)) / max(dot(_970_fa_ct_vpw, _5375), 9.9999997473787516355514526367188e-05f).xx;\n    float _5403;\n    if (_970_fa_ct_a.y > 0.5f)\n    {\n        _5403 = (_5394.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5403 = 0.5f - (_5394.y * 0.5f);\n    }\n    int2 _5421 = int2(_970_fa_ct_a.zw);\n    int2 _5432 = clamp(int2(float2((_5394.x * 0.5f) + 0.5f, _5403) * _970_fa_ct_a.zw), int2(0, 0), _5421 - int2(1, 1));\n    float _5441 = dot(_970_fa_ct_fwd.xyz, world) + _970_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5432;\n    int2 param_1 = _5421;\n    float param_2 = _5441;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5441)))\n    {\n        int2 param_3 = _5432 + int2(-1, 0);\n        int2 param_4 = _5421;\n        float param_5 = _5441;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5432 + int2(1, 0);\n        int2 param_7 = _5421;\n        float param_8 = _5441;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5432 + int2(0, -1);\n        int2 param_10 = _5421;\n        float param_11 = _5441;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5432 + int2(0, 1);\n        int2 param_13 = _5421;\n        float param_14 = _5441;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5432 + int2(-1, -1);\n        int2 param_16 = _5421;\n        float param_17 = _5441;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5432 + int2(1, -1);\n        int2 param_19 = _5421;\n        float param_20 = _5441;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5432 + int2(-1, 1);\n        int2 param_22 = _5421;\n        float param_23 = _5441;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5432 + int2(1, 1);\n        int2 param_25 = _5421;\n        float param_26 = _5441;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5432 + int2(-2, 0);\n        int2 param_28 = _5421;\n        float param_29 = _5441;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5432 + int2(2, 0);\n        int2 param_31 = _5421;\n        float param_32 = _5441;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5432 + int2(0, -2);\n        int2 param_34 = _5421;\n        float param_35 = _5441;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5432 + int2(0, 2);\n        int2 param_37 = _5421;\n        float param_38 = _5441;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5432 + int2(-2, -2);\n        int2 param_40 = _5421;\n        float param_41 = _5441;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5432 + int2(2, -2);\n        int2 param_43 = _5421;\n        float param_44 = _5441;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5432 + int2(-2, 2);\n        int2 param_46 = _5421;\n        float param_47 = _5441;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5432 + int2(2, 2);\n        int2 param_49 = _5421;\n        float param_50 = _5441;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5432 + int2(-3, 0);\n        int2 param_52 = _5421;\n        float param_53 = _5441;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5432 + int2(3, 0);\n        int2 param_55 = _5421;\n        float param_56 = _5441;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5432 + int2(0, -3);\n        int2 param_58 = _5421;\n        float param_59 = _5441;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5432 + int2(0, 3);\n        int2 param_61 = _5421;\n        float param_62 = _5441;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5655 = _5421.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5655, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5655, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6954 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6957 = _6954.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6957 * _6957, exp2((-9.27999973297119140625f) * ndv)) * _6957) + _6954.y)) + _6954.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6389 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6396 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6403 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6409 = dot(bx.xyz, d);\n    float _6413 = dot(by.xyz, d);\n    float _6417 = dot(bz.xyz, d);\n    float _6423;\n    if (_6409 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6423 = (1.0f - _6389) / _6409;\n    }\n    else\n    {\n        float _6437;\n        if (_6409 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6437 = ((-1.0f) - _6389) / _6409;\n        }\n        else\n        {\n            _6437 = 1000000015047466219876688855040.0f;\n        }\n        _6423 = _6437;\n    }\n    float tx = _6423;\n    float _6454;\n    if (_6413 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6454 = (1.0f - _6396) / _6413;\n    }\n    else\n    {\n        float _6467;\n        if (_6413 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6467 = ((-1.0f) - _6396) / _6413;\n        }\n        else\n        {\n            _6467 = 1000000015047466219876688855040.0f;\n        }\n        _6454 = _6467;\n    }\n    float ty = _6454;\n    float _6483;\n    if (_6417 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6483 = (1.0f - _6403) / _6417;\n    }\n    else\n    {\n        float _6496;\n        if (_6417 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6496 = ((-1.0f) - _6403) / _6417;\n        }\n        else\n        {\n            _6496 = 1000000015047466219876688855040.0f;\n        }\n        _6483 = _6496;\n    }\n    float _6508 = tx;\n    float _6511 = (_6508 > 0.0f) ? _6508 : 1000000015047466219876688855040.0f;\n    tx = _6511;\n    float _6512 = ty;\n    float _6515 = (_6512 > 0.0f) ? _6512 : 1000000015047466219876688855040.0f;\n    ty = _6515;\n    float _6525 = min(_6511, min(_6515, (_6483 > 0.0f) ? _6483 : 1000000015047466219876688855040.0f));\n    if (_6525 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6541 = (fa_world_pos + (d * _6525)) - posw.xyz;\n    float3 _6546;\n    if (dot(_6541, _6541) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6546 = normalize(_6541);\n    }\n    else\n    {\n        _6546 = d;\n    }\n    return _6546;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6222;\n    if (lv == 0)\n    {\n        _6222 = 0.0f;\n    }\n    else\n    {\n        _6222 = res + 2.0f;\n    }\n    float _6232;\n    if (lv == 0)\n    {\n        _6232 = 0.0f;\n    }\n    else\n    {\n        _6232 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6222, _6232)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6278;\n    if (res > 64.5f)\n    {\n        _6278 = 5.0f;\n    }\n    else\n    {\n        _6278 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6293 = clamp(rough, 0.0f, 1.0f) * (_6278 - 1.0f);\n    int _6300 = int(min(floor(_6293), _6278 - 2.0f));\n    float _6305 = _6293 - float(_6300);\n    float3 param = d;\n    float2 _6309 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6300;\n    float2 param_4 = _6309;\n    float3 _6319 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6305 < 0.00200000009499490261077880859375f)\n    {\n        return _6319;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6300 + 1;\n    float2 param_8 = _6309;\n    return lerp(_6319, fa_probe_level(param_5, param_6, param_7, param_8), _6305.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6572 = (1.0f - _970_fa_rpa_tile.w) - _970_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6576 = _6572 > 0.0005000000237487256526947021484375f;\n    bool _6582;\n    if (_6576)\n    {\n        _6582 = _970_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6582 = _6576;\n    }\n    if (_6582)\n    {\n        float _6588 = rough * rough;\n        float _6617 = 0.60000002384185791015625f * _6588;\n        outc = lerp(lerp(_970_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_970_fa_env_horizon.xyz, _970_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6588)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6617, 0.0500000007450580596923828125f + _6617, d.y).xxx), ((_970_fa_env_sky.xyz + _970_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6588 * 0.60000002384185791015625f).xxx) * _6572;\n    }\n    float4 _6681;\n    float4 _6702;\n    float4 _6716;\n    float4 _6730;\n    float4 _6744;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _970_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6572;\n        bool _6671;\n        if (_6576)\n        {\n            _6671 = _970_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6671 = _6576;\n        }\n        bool run = _6671;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6681 = _970_fa_rpa_tile;\n            }\n            else\n            {\n                _6681 = _970_fa_rpb_tile;\n            }\n            origin = _6681.xy;\n            res = _6681.z;\n            wgt = _6681.w;\n            run = _6681.w > 0.0f;\n            if (t == 1)\n            {\n                _6702 = _970_fa_rpa_pos;\n            }\n            else\n            {\n                _6702 = _970_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6716 = _970_fa_rpa_bx;\n            }\n            else\n            {\n                _6716 = _970_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6730 = _970_fa_rpa_by;\n            }\n            else\n            {\n                _6730 = _970_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6744 = _970_fa_rpa_bz;\n            }\n            else\n            {\n                _6744 = _970_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6702;\n                float4 param_2 = _6716;\n                float4 param_3 = _6730;\n                float4 param_4 = _6744;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7509 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7509, _7509) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7509), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7537;\n            if (L.aniso >= 0.0f)\n            {\n                _7537 = L.b;\n            }\n            else\n            {\n                _7537 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7537, v), _7537), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7568 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7568.x) + (L.f90.xxx * _7568.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7638 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7638.x) + _7638.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14166 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14166 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14166);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_970_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_970_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8504 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8508 = fa_xm_origin(param_1);\n    float2 _8514 = (uv * _8504) - 0.5f.xx;\n    float2 _8517 = frac(_8514);\n    float2 _8520 = floor(_8514);\n    float2 param_2 = _8504;\n    float2 param_3 = _8508;\n    float2 param_4 = _8520;\n    float2 param_5 = _8504;\n    float2 param_6 = _8508;\n    float2 param_7 = _8520 + float2(1.0f, 0.0f);\n    float2 param_8 = _8504;\n    float2 param_9 = _8508;\n    float2 param_10 = _8520 + float2(0.0f, 1.0f);\n    float2 param_11 = _8504;\n    float2 param_12 = _8508;\n    float2 param_13 = _8520 + 1.0f.xx;\n    float4 _8562 = _8517.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8562), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8562), _8517.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _8581 = max(_970_fa_tr_b.w - 1.0f, 0.0f);\n    float _8585 = clamp(lod, 0.0f, _8581);\n    int _8589 = int(floor(_8585));\n    int param = _8589;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _8599 = float(_8589);\n    float _8600 = _8585 - _8599;\n    bool _8602 = _8600 > 0.001000000047497451305389404296875f;\n    bool _8609;\n    if (_8602)\n    {\n        _8609 = _8599 < _8581;\n    }\n    else\n    {\n        _8609 = _8602;\n    }\n    if (_8609)\n    {\n        int param_2 = _8589 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8600.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8635 = fa_env_brdf(param, param_1);\n    float3 _8659 = ((1.0f.xxx - clamp((f0 * _8635.x) + (f90.xxx * _8635.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8659;\n    float _8665 = max(s.thickness, 0.0f);\n    bool _8670 = _8665 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8670)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8665);\n    }\n    bool _8695 = _970_fa_tr_a.w > 1.5f;\n    bool _8701;\n    if (_8695)\n    {\n        _8701 = _970_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8701 = _8695;\n    }\n    bool _8708;\n    if (!_8701)\n    {\n        _8708 = _970_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8708 = _8701;\n    }\n    if (_8708)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8723 = float4(fa_world_pos, 1.0f);\n    float _8728 = dot(_970_fa_ct_vpw, _8723);\n    float2 uv0 = 0.5f.xx;\n    if (_8728 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8746 = float2(dot(_970_fa_ct_vpx, _8723), dot(_970_fa_ct_vpy, _8723)) / _8728.xx;\n        float _8754;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _8754 = (_8746.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8754 = 0.5f - (_8746.y * 0.5f);\n        }\n        uv0 = float2((_8746.x * 0.5f) + 0.5f, _8754);\n    }\n    if (_970_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8775 = fa_xm_size(param_2);\n        float2 _8783 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8775);\n        if (fa_screen_tex.Load(int3(int2(_8783), 0)).w > 0.5f)\n        {\n            int _8803 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8825 = abs(dx) > _8803;\n                    bool _8833;\n                    if (!_8825)\n                    {\n                        _8833 = abs(dy) > _8803;\n                    }\n                    else\n                    {\n                        _8833 = _8825;\n                    }\n                    if (_8833)\n                    {\n                        continue;\n                    }\n                    float4 _8854 = fa_screen_tex.Load(int3(int2(clamp(_8783 + float2(float(dx), float(dy)), 0.0f.xx, _8775 - 1.0f.xx)), 0));\n                    if (_8854.w > 0.5f)\n                    {\n                        acc += _8854.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8659 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8670)\n    {\n        float4 _8902 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8665), 1.0f);\n        float _8907 = dot(_970_fa_ct_vpw, _8902);\n        uv = 0.5f.xx;\n        if (_8907 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8924 = float2(dot(_970_fa_ct_vpx, _8902), dot(_970_fa_ct_vpy, _8902)) / _8907.xx;\n            float _8932;\n            if (_970_fa_ct_a.y > 0.5f)\n            {\n                _8932 = (_8924.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8932 = 0.5f - (_8924.y * 0.5f);\n            }\n            uv = float2((_8924.x * 0.5f) + 0.5f, _8932);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_970_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _8966 = fa_xm_sample(param_3, param_4);\n    bool _8970 = _970_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _8976;\n    if (_8970)\n    {\n        _8976 = _970_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _8976 = _8970;\n    }\n    if (_8976)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_8966.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _8966.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2666_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2666_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4949 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4952;\n            if (_4949 == 0)\n            {\n                _4952 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4960;\n                if (_4949 == 1)\n                {\n                    _4960 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4968;\n                    if (_4949 == 2)\n                    {\n                        _4968 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4976;\n                        if (_4949 == 3)\n                        {\n                            _4976 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4986 = (_4949 == 4).xxx;\n                            _4976 = float3(_4986.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4986.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4986.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4968 = _4976;\n                    }\n                    _4960 = _4968;\n                }\n                _4952 = _4960;\n            }\n            paint = lerp(_4952, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5008 = int(_2666_fa_shadow_cfg.x + 0.5f);\n    float _5018 = dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5021 = _5008 > 0;\n    bool _5030;\n    if (_5021)\n    {\n        int param = _5008 - 1;\n        _5030 = _5018 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5030 = _5021;\n    }\n    if (_5030)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5034 = _5008 > 1;\n        bool _5041;\n        if (_5034)\n        {\n            _5041 = _5018 > _2666_fa_shadow_split.x;\n        }\n        else\n        {\n            _5041 = _5034;\n        }\n        if (_5041)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5045 = _5008 > 2;\n        bool _5052;\n        if (_5045)\n        {\n            _5052 = _5018 > _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            _5052 = _5045;\n        }\n        if (_5052)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5056 = _5008 > 3;\n        bool _5063;\n        if (_5056)\n        {\n            _5063 = _5018 > _2666_fa_shadow_split.z;\n        }\n        else\n        {\n            _5063 = _5056;\n        }\n        if (_5063)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_970_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14218 = int(fa_pv_info.x + 0.5f);\n    float3 _14222;\n    if (_14218 == 0)\n    {\n        _14222 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14229;\n        if (_14218 == 1)\n        {\n            _14229 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14239 = (_14218 == 2).xxx;\n            _14229 = float3(_14239.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14239.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14239.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14222 = _14229;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14222 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10758 = int2(frag) & int2(3, 3);\n    int _10761 = _10758.x;\n    int _10764 = _10758.y;\n    int _10765 = _10764 & 1;\n    int _10778 = _10764 >> 1;\n    return (float((4 * ((2 * ((_10761 & 1) ^ _10765)) + _10765)) + ((2 * ((_10761 >> 1) ^ _10778)) + _10778)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10801 = _970_fa_retro.z > 0.5f;\n    if (_10801)\n    {\n        float3 param = c;\n        float3 _10806 = fa_linear_to_srgb(param);\n        c = _10806;\n    }\n    float _10811 = exp2(_970_fa_retro.x) - 1.0f;\n    float _10816;\n    if (_970_fa_retro.y > 0.5f)\n    {\n        float _10826;\n        if (gl_FragCoord.x >= _970_fa_stereo_px.x)\n        {\n            _10826 = _970_fa_stereo_px.x;\n        }\n        else\n        {\n            _10826 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10826, 0.0f);\n        _10816 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10816 = 0.5f;\n    }\n    c = floor((c * _10811) + _10816.xxx) / _10811.xxx;\n    if (_10801)\n    {\n        float3 param_2 = c;\n        float3 _10856 = fa_srgb_to_linear(param_2);\n        c = _10856;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16103 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16103 = -_16103;\n    }\n    float2 param = fa_uv;\n    float2 _15125 = fa_retro_uv(param);\n    bool _15132 = _970_fa_stereo_px.x > 0.0f;\n    bool _15140;\n    if (_15132)\n    {\n        _15140 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _15140 = _15132;\n    }\n    float4 _15141;\n    if (_15140)\n    {\n        _15141 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _15141 = _970_fa_camera_pos;\n    }\n    float3 _15153 = normalize(_15141.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16116 = { fa_world_pos, _16103, fa_world_tangent, _15125, fa_vertex_color, _15153, gl_FrontFacing };\n    SurfaceInput param_2 = _16116;\n    Surface _15161 = fa_standard_surface(param_2);\n    float3 _16134 = _15161.albedo;\n    float _16135 = _15161.alpha;\n    float3 _16136 = _15161.normal;\n    float _16137 = _15161.metallic;\n    float _16138 = _15161.roughness;\n    float _16139 = _15161.occlusion;\n    float3 _16140 = _15161.emission;\n    float _16141 = _15161.clearcoat;\n    float _16142 = _15161.clearcoat_roughness;\n    float3 _16143 = _15161.sheen_color;\n    float _16144 = _15161.sheen_roughness;\n    float _16145 = _15161.anisotropy;\n    float _16146 = _15161.anisotropy_rotation;\n    float _16147 = _15161.specular;\n    float _16148 = _15161.ior;\n    float3 _16149 = _15161.specular_color;\n    float _16150 = _15161.transmission;\n    float _16151 = _15161.thickness;\n    float3 _16152 = _15161.attenuation_color;\n    float _16153 = _15161.attenuation_distance;\n    float _16154 = _15161.hair;\n    float _16155 = _15161.hair_shift;\n    float _16156 = _15161.hair_secondary_shift;\n    float3 _16157 = _15161.hair_secondary_color;\n    float _16158 = _15161.hair_wrap;\n    float2 _16159 = _15161.hair_flow;\n    SurfaceInput _16124 = { fa_world_pos, _16103, fa_world_tangent, _15125, fa_vertex_color, _15153, gl_FrontFacing };\n    SurfaceInput param_3 = _16124;\n    Surface param_4 = _15161;\n    surface(param_3, param_4);\n    _16134 = param_4.albedo;\n    _16135 = param_4.alpha;\n    _16136 = param_4.normal;\n    _16137 = param_4.metallic;\n    _16138 = param_4.roughness;\n    _16139 = param_4.occlusion;\n    _16140 = param_4.emission;\n    _16141 = param_4.clearcoat;\n    _16142 = param_4.clearcoat_roughness;\n    _16143 = param_4.sheen_color;\n    _16144 = param_4.sheen_roughness;\n    _16145 = param_4.anisotropy;\n    _16146 = param_4.anisotropy_rotation;\n    _16147 = param_4.specular;\n    _16148 = param_4.ior;\n    _16149 = param_4.specular_color;\n    _16150 = param_4.transmission;\n    _16151 = param_4.thickness;\n    _16152 = param_4.attenuation_color;\n    _16153 = param_4.attenuation_distance;\n    _16154 = param_4.hair;\n    _16155 = param_4.hair_shift;\n    _16156 = param_4.hair_secondary_shift;\n    _16157 = param_4.hair_secondary_color;\n    _16158 = param_4.hair_wrap;\n    _16159 = param_4.hair_flow;\n    if (_970_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16265 = { _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159 };\n        Surface param_6 = _16265;\n        fa_ground_blend(param_5, param_6);\n        _16134 = param_6.albedo;\n        _16135 = param_6.alpha;\n        _16136 = param_6.normal;\n        _16137 = param_6.metallic;\n        _16138 = param_6.roughness;\n        _16139 = param_6.occlusion;\n        _16140 = param_6.emission;\n        _16141 = param_6.clearcoat;\n        _16142 = param_6.clearcoat_roughness;\n        _16143 = param_6.sheen_color;\n        _16144 = param_6.sheen_roughness;\n        _16145 = param_6.anisotropy;\n        _16146 = param_6.anisotropy_rotation;\n        _16147 = param_6.specular;\n        _16148 = param_6.ior;\n        _16149 = param_6.specular_color;\n        _16150 = param_6.transmission;\n        _16151 = param_6.thickness;\n        _16152 = param_6.attenuation_color;\n        _16153 = param_6.attenuation_distance;\n        _16154 = param_6.hair;\n        _16155 = param_6.hair_shift;\n        _16156 = param_6.hair_secondary_shift;\n        _16157 = param_6.hair_secondary_color;\n        _16158 = param_6.hair_wrap;\n        _16159 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16103;\n    float3 param_9 = _16134;\n    float3 param_10 = _16136;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16134 = param_9;\n    _16136 = param_10;\n    if (_970_fa_emissive.w < 0.5f)\n    {\n        Surface _16318 = { _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159 };\n        Surface param_11 = _16318;\n        float3 param_12 = _16103;\n        fa_apply_weather(param_11, param_12);\n        _16134 = param_11.albedo;\n        _16135 = param_11.alpha;\n        _16136 = param_11.normal;\n        _16137 = param_11.metallic;\n        _16138 = param_11.roughness;\n        _16139 = param_11.occlusion;\n        _16140 = param_11.emission;\n        _16141 = param_11.clearcoat;\n        _16142 = param_11.clearcoat_roughness;\n        _16143 = param_11.sheen_color;\n        _16144 = param_11.sheen_roughness;\n        _16145 = param_11.anisotropy;\n        _16146 = param_11.anisotropy_rotation;\n        _16147 = param_11.specular;\n        _16148 = param_11.ior;\n        _16149 = param_11.specular_color;\n        _16150 = param_11.transmission;\n        _16151 = param_11.thickness;\n        _16152 = param_11.attenuation_color;\n        _16153 = param_11.attenuation_distance;\n        _16154 = param_11.hair;\n        _16155 = param_11.hair_shift;\n        _16156 = param_11.hair_secondary_shift;\n        _16157 = param_11.hair_secondary_color;\n        _16158 = param_11.hair_wrap;\n        _16159 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_970_fa_emissive.w > 0.5f)\n    {\n        result = _16134;\n    }\n    else\n    {\n        float3 _15225 = normalize(_16136);\n        bool _15231 = _970_fa_pv.y > 0.5f;\n        bool _15237;\n        if (_15231)\n        {\n            _15237 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15237 = _15231;\n        }\n        if (_15237)\n        {\n            float3 param_13 = _15225;\n            float3 param_14 = _15153;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15248 = clamp(_16137, 0.0f, 1.0f);\n        float _15252 = clamp(_16138, 0.0500000007450580596923828125f, 1.0f);\n        float _15256 = _15252 * _15252;\n        float _15260 = _15256 * _15256;\n        float _15265 = max(dot(_15225, _15153), 9.9999997473787516355514526367188e-05f);\n        float _15271 = 1.0f - _15248;\n        float _15272 = clamp(_16150, 0.0f, 1.0f) * _15271;\n        float3 _15281 = (_16134 * _15271) * (1.0f - _15272);\n        float3 _15288 = lerp(0.039999999105930328369140625f.xxx, _16134, _15248.xxx);\n        float3 f0 = _15288;\n        SurfaceInput _16132 = { fa_world_pos, _16103, fa_world_tangent, _15125, fa_vertex_color, _15153, gl_FrontFacing };\n        SurfaceInput param_15 = _16132;\n        Surface _16371 = { _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159 };\n        Surface param_16 = _16371;\n        float3 param_17 = _15225;\n        float3 param_18 = _15153;\n        float param_19 = _15248;\n        float param_20 = _15252;\n        float3 param_21 = _15288;\n        FaLayers _15304 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15225;\n        float3 lit = (fa_indirect_diffuse(param_22) * _15281) * _16139;\n        if (_15304.on)\n        {\n            lit *= _15304.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_970_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15402;\n        float _15473;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15345 = fa_cl_light(param_23);\n            int param_24 = _15345;\n            if (fa_baked_keep(param_24) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15359 = (_970_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15366;\n            if (_15359)\n            {\n                int param_25 = _15345;\n                _15366 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15366 = _15359;\n            }\n            if (_15366)\n            {\n                continue;\n            }\n            float3 sgn = _16103;\n            bool _15375 = _970_fa_leaf_a.x > 0.0f;\n            bool _15382;\n            if (_15375)\n            {\n                int param_26 = _15345;\n                _15382 = fa_light_type(param_26) < 2.5f;\n            }\n            else\n            {\n                _15382 = _15375;\n            }\n            if (_15382)\n            {\n                int param_27 = _15345;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = _16103;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15401;\n            if (_15304.on)\n            {\n                _15401 = _15304.coat > 0.0f;\n            }\n            else\n            {\n                _15401 = _15304.on;\n            }\n            if (_15401)\n            {\n                _15402 = _15304.nc;\n            }\n            else\n            {\n                _15402 = _15225;\n            }\n            bool _15422;\n            if (!_15375)\n            {\n                _15422 = _15304.on && _15304.hair_on;\n            }\n            else\n            {\n                _15422 = _15375;\n            }\n            int param_30 = _15345;\n            float3 param_31 = fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15225;\n            float3 param_34 = _15402;\n            bool param_35 = _15422;\n            LightSample _15437 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15444 = dot(_15225, _15437.direction);\n            float _15445 = max(_15444, 0.0f);\n            float _15451 = _15437.attenuation * _15437.shadow;\n            float3 _15456 = normalize(_15437.direction + _15153);\n            float _15461 = max(dot(_15225, _15456), 0.0f);\n            float _15466 = max(dot(_15153, _15456), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15304.on)\n                {\n                    _15473 = _15304.f90;\n                }\n                else\n                {\n                    _15473 = 1.0f;\n                }\n                int param_36 = _15345;\n                float3 param_37 = fa_world_pos;\n                float3 param_38 = _15225;\n                float3 param_39 = _15153;\n                float3 param_40 = _15281;\n                float3 param_41 = f0;\n                float param_42 = _15473;\n                float param_43 = _15252;\n                float param_44 = _15265;\n                float param_45 = _15451;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15304.on)\n                {\n                    FaLayers param_46 = _15304;\n                    float3 param_47 = area;\n                    int param_48 = _15345;\n                    float3 param_49 = _15225;\n                    float3 param_50 = _15153;\n                    float3 param_51 = _15437.direction;\n                    float param_52 = _15265;\n                    float param_53 = _15451;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15304.on)\n                {\n                    FaLayers param_54 = _15304;\n                    float3 param_55 = _15281;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15225;\n                    float3 param_58 = _15153;\n                    float3 param_59 = _15437.direction;\n                    float3 param_60 = _15456;\n                    float param_61 = _15445;\n                    float param_62 = _15265;\n                    float param_63 = _15461;\n                    float param_64 = _15466;\n                    float param_65 = _15256;\n                    float param_66 = _15260;\n                    int param_67 = _15345;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15451));\n                }\n                else\n                {\n                    float _15577 = ((_15461 * _15461) * (_15260 - 1.0f)) + 1.0f;\n                    int param_68 = _15345;\n                    lit += (((_15281 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15466, 5.0f))) * (((_15260 / ((3.1415927410125732421875f * _15577) * _15577)) * (0.5f / max(lerp((2.0f * _15445) * _15265, _15445 + _15265, _15256), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15445))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15445 * _15451));\n                }\n            }\n            if (_15375 && (!fa_light_is_area))\n            {\n                float _15645 = clamp(-_15444, 0.0f, 1.0f);\n                if (_15645 > 0.0f)\n                {\n                    int param_69 = _15345;\n                    lit += (((_15281 * _970_fa_leaf_b.xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15451 * _15645) * pow(clamp(dot(_15153, -_15437.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _970_fa_leaf_a.y)) * _970_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_970_fa_gi_px.z > 0.5f)\n        {\n            float3 param_70 = fa_world_pos;\n            float3 param_71 = _15281;\n            float3 param_72 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _15696 = fa_rt_many(param_70, param_71, param_72);\n            lit += _15696;\n        }\n        FaLayers param_73 = _15304;\n        float3 param_74 = _15225;\n        float3 param_75 = _15153;\n        float3 param_76 = f0;\n        float param_77 = _15252;\n        float param_78 = _16139;\n        float3 param_79 = _15225;\n        float param_80 = _15252;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15272 > 0.0f)\n        {\n            float _15727;\n            if (_15304.on)\n            {\n                _15727 = _15304.f90;\n            }\n            else\n            {\n                _15727 = 1.0f;\n            }\n            float _15735;\n            if (_15304.on)\n            {\n                _15735 = _15304.base_scale;\n            }\n            else\n            {\n                _15735 = 1.0f;\n            }\n            Surface _16398 = { _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159 };\n            Surface param_81 = _16398;\n            float3 param_82 = _15225;\n            float3 param_83 = _15153;\n            float param_84 = _15252;\n            float3 param_85 = f0;\n            float param_86 = _15727;\n            float param_87 = _15735;\n            float param_88 = _15272;\n            float param_89 = fa_tr_blend;\n            float3 _15759 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _15759;\n        }\n        result = lit;\n    }\n    float3 _15766 = result;\n    float3 _15767 = _15766 + _16140;\n    result = _15767;\n    float3 param_90 = _15767;\n    float3 param_91 = fa_world_pos;\n    float3 _15773 = fa_shadow_debug(param_90, param_91);\n    result = _15773;\n    float3 param_92 = _15773;\n    result = fa_pv_debug(param_92);\n    bool _15779 = _970_fa_fog.w > 0.0f;\n    bool _15786;\n    if (!_15779)\n    {\n        _15786 = _970_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15786 = _15779;\n    }\n    if (_15786)\n    {\n        bool _15802;\n        if (_15132)\n        {\n            _15802 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n        }\n        else\n        {\n            _15802 = _15132;\n        }\n        float4 _15803;\n        if (_15802)\n        {\n            _15803 = _970_fa_camera_pos_r;\n        }\n        else\n        {\n            _15803 = _970_fa_camera_pos;\n        }\n        float3 _15813 = fa_world_pos - _15803.xyz;\n        float _15819 = dot(_15813, _970_fa_fog_c.xyz);\n        bool _15823 = _970_fa_fog_c.w > 0.5f;\n        float _15824;\n        if (_15823)\n        {\n            _15824 = _15819;\n        }\n        else\n        {\n            _15824 = length(_15813);\n        }\n        float _15836 = _15824 - _970_fa_fog_b.x;\n        if (_15836 > 0.0f)\n        {\n            float _15845 = _970_fa_fog.w * _15836;\n            float tau = _15845 * _15845;\n            if (_970_fa_fog_b.y > 0.0f)\n            {\n                float _15861;\n                if (_15823)\n                {\n                    _15861 = fa_world_pos.y - (_970_fa_fog_c.y * _15819);\n                }\n                else\n                {\n                    bool _15881;\n                    if (_15132)\n                    {\n                        _15881 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15881 = _15132;\n                    }\n                    float4 _15882;\n                    if (_15881)\n                    {\n                        _15882 = _970_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15882 = _970_fa_camera_pos;\n                    }\n                    _15861 = _15882.y;\n                }\n                float _15901 = lerp(_15861, fa_world_pos.y, clamp(_970_fa_fog_b.x / _15824, 0.0f, 1.0f));\n                float _15905 = fa_world_pos.y - _15901;\n                float _15910 = _15901 - _970_fa_fog_b.z;\n                float _15915 = fa_world_pos.y - _970_fa_fog_b.z;\n                bool _15918 = _15910 <= 0.0f;\n                bool _15919 = !_15918;\n                bool _15925;\n                if (_15919)\n                {\n                    _15925 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15925 = _15918;\n                }\n                float _15926;\n                if (_15925)\n                {\n                    _15926 = _970_fa_fog_b.y;\n                }\n                else\n                {\n                    _15926 = _970_fa_fog_b.y * exp(-min(_970_fa_fog_b.w * _15910, 80.0f));\n                }\n                bool _15953;\n                if (_15919)\n                {\n                    _15953 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15953 = _15918;\n                }\n                float _15954;\n                if (_15953)\n                {\n                    _15954 = _970_fa_fog_b.y * _15910;\n                }\n                else\n                {\n                    _15954 = (_970_fa_fog_b.y * (1.0f - exp(-min(_970_fa_fog_b.w * _15910, 80.0f)))) / _970_fa_fog_b.w;\n                }\n                bool _15979 = _15915 <= 0.0f;\n                bool _15986;\n                if (!_15979)\n                {\n                    _15986 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15986 = _15979;\n                }\n                float _15987;\n                if (_15986)\n                {\n                    _15987 = _970_fa_fog_b.y * _15915;\n                }\n                else\n                {\n                    _15987 = (_970_fa_fog_b.y * (1.0f - exp(-min(_970_fa_fog_b.w * _15915, 80.0f)))) / _970_fa_fog_b.w;\n                }\n                float _16014;\n                if (abs(_15905) < 0.001000000047497451305389404296875f)\n                {\n                    _16014 = _15926;\n                }\n                else\n                {\n                    _16014 = (_15987 - _15954) / _15905;\n                }\n                tau += (_15836 * max(_16014, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_970_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15824 - _970_fa_retro_b.x) / max(_970_fa_retro_b.y - _970_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _970_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _16062 = fa_tr_blend;\n    float _16065 = max(_16062, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _16065;\n    if (_16065 > 0.0f)\n    {\n        float _16071 = 1.0f - fa_tr_blend;\n        result /= _16071.xxx;\n        _16135 *= _16071;\n    }\n    if (_970_fa_retro.x > 0.0f)\n    {\n        float3 param_93 = result;\n        float3 _16088 = fa_retro_depth(param_93);\n        result = _16088;\n    }\n    fa_frag_color = float4(result, _16135);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_170",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _102_fa_view_proj : packoffset(c0);\n    row_major float4x4 _102_fa_light_vp : packoffset(c4);\n    float4 _102_fa_uv_scale : packoffset(c8);\n    float4 _102_fa_time : packoffset(c9);\n    float4 _102_fa_lm_so : packoffset(c10);\n    float4 _102_fa_retro : packoffset(c11);\n    float4 _102_fa_weather : packoffset(c12);\n    float4 _102_fa_weather2 : packoffset(c13);\n    float4 _102_fa_wind_a : packoffset(c14);\n    float4 _102_fa_wind_b : packoffset(c15);\n    row_major float4x4 _102_fa_view_proj_r : packoffset(c16);\n    float4 _102_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _235_speed : packoffset(c0);\n    float _235_fa_pad0 : packoffset(c0.y);\n    float _235_fa_pad1 : packoffset(c0.z);\n    float _235_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _405_fa_skin_info : packoffset(c0);\n    float4 _405_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _209 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_209 >> 16) & 255), float((_209 >> 8) & 255), float(_209 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _391;\n    if (h <= (-3))\n    {\n        _391 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _391 = h;\n    }\n    return _391;\n}\n\nint fa_morph_header()\n{\n    int param = int(_405_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _414 = fa_morph_header();\n    if (_414 < 0)\n    {\n        return;\n    }\n    int param = _414;\n    float4 _423 = fa_pal_texel(param);\n    int _429 = min(int(_423.x), 64);\n    int _433 = int(_423.y);\n    int _438 = max(int(_423.z), 1);\n    int _442 = int(_423.w);\n    int _445 = _442 & 1;\n    int _446 = 1 + _445;\n    int _450 = _446 + ((_442 >> 1) & 1);\n    if (gl_VertexIndex >= _433)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _489;\n    for (int i = 0; i < _429; i++)\n    {\n        int param_1 = (_414 + 1) + (i >> 1);\n        float4 _484 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _489 = _484.xy;\n        }\n        else\n        {\n            _489 = _484.zw;\n        }\n        int _507 = ((int(_489.x) * _433) + gl_VertexIndex) * _450;\n        int param_2 = _507;\n        int param_3 = _438;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _489.y);\n        if (shading)\n        {\n            if (_445 != 0)\n            {\n                int param_4 = _507 + 1;\n                int param_5 = _438;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _489.y);\n            }\n            if ((_442 & 2) != 0)\n            {\n                int param_6 = _507 + _446;\n                int param_7 = _438;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _489.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _566 = tangent;\n    float3 _568 = _566.xyz + dt;\n    tangent.x = _568.x;\n    tangent.y = _568.y;\n    tangent.z = _568.z;\n    bool _582;\n    if (shading)\n    {\n        _582 = int(_405_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _582 = shading;\n    }\n    if (_582)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_442 & 2) != 0)\n        {\n            float4 _598 = tangent;\n            float4 _600 = tangent;\n            float4 _605 = tangent;\n            float3 _607 = _605.xyz * rsqrt(max(dot(_598.xyz, _600.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _607.x;\n            tangent.y = _607.y;\n            tangent.z = _607.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _824 = { mul(float4(position, 1.0f), model).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * _102_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _824;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_102_fa_time.x * _235_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _110 = _102_fa_stereo.x > 0.5f;\n    bool _120;\n    if (_110)\n    {\n        _120 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _120 = _110;\n    }\n    float4x4 _122;\n    if (_120)\n    {\n        _122 = _102_fa_view_proj_r;\n    }\n    else\n    {\n        _122 = _102_fa_view_proj;\n    }\n    return _122;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _139 = _102_fa_retro.x > 0.0f;\n    bool _146;\n    if (_139)\n    {\n        _146 = p.w > 0.0f;\n    }\n    else\n    {\n        _146 = _139;\n    }\n    if (_146)\n    {\n        float2 _159 = float2(_102_fa_retro.x * _102_fa_retro.y, _102_fa_retro.x) * 0.5f;\n        float4 _160 = p;\n        float _163 = p.w;\n        float _174 = p.w;\n        float2 _175 = (floor(((_160.xy / _163.xx) * _159) + 0.5f.xx) / _159) * _174;\n        p.x = _175.x;\n        p.y = _175.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _187;\n    if (_102_fa_retro.z > 0.5f)\n    {\n        _187 = uv * p.w;\n    }\n    else\n    {\n        _187 = uv;\n    }\n    return _187;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _639 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _828 = _639.uv;\n    VertexData param_6 = _639;\n    vertex(param_6);\n    _828 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _668 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _668;\n    float4 param_7 = _668;\n    float4 _671 = fa_retro_snap(param_7);\n    clip = _671;\n    float2 param_8 = _828;\n    float4 param_9 = _671;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_102_fa_stereo.x > 0.5f)\n    {\n        float _690 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _858 = clip;\n        inside = _858.w + (_690 * _858.x);\n        _858.x = (0.5f * _858.x) + ((0.5f * _690) * _858.w);\n        clip = _858;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_98",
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
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n    row_major float4x4 _89_fa_view_proj_r : packoffset(c16);\n    float4 _89_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _221_speed : packoffset(c0);\n    float _221_fa_pad0 : packoffset(c0.y);\n    float _221_fa_pad1 : packoffset(c0.z);\n    float _221_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _392_fa_skin_info : packoffset(c0);\n    float4 _392_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _358 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _358) & 65535u);\n    return float((weights[i >> 1] >> _358) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_392_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _405 = int(_392_fa_skin_layout.x);\n    if (_405 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _422 = asfloat(weights[i]);\n            int _435 = base + ((int(joints[i]) + ((_422 < 0.0f) ? 256 : 0)) * 3);\n            float _438 = abs(_422);\n            int param = _435;\n            r0 += (fa_pal_texel(param) * _438);\n            int param_1 = _435 + 1;\n            r1 += (fa_pal_texel(param_1) * _438);\n            int param_2 = _435 + 2;\n            r2 += (fa_pal_texel(param_2) * _438);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _405)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _489 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_489 == 0.0f)\n            {\n                break;\n            }\n            int _500 = base + (param_6 * 3);\n            total += _489;\n            int param_7 = _500;\n            r0 += (fa_pal_texel(param_7) * _489);\n            int param_8 = _500 + 1;\n            r1 += (fa_pal_texel(param_8) * _489);\n            int param_9 = _500 + 2;\n            r2 += (fa_pal_texel(param_9) * _489);\n        }\n        if ((_405 < 8) && (total > 0.0f))\n        {\n            float4 _538 = total.xxxx;\n            r0 /= _538;\n            r1 /= _538;\n            r2 /= _538;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _792 = { mul(float4(position, 1.0f), model).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _792;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_89_fa_time.x * _221_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _96 = _89_fa_stereo.x > 0.5f;\n    bool _106;\n    if (_96)\n    {\n        _106 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89_fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89_fa_view_proj;\n    }\n    return _108;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _125 = _89_fa_retro.x > 0.0f;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0f;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / _149.xx) * _145) + 0.5f.xx) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _173;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _612 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _796 = _612.uv;\n    VertexData param_6 = _612;\n    vertex(param_6);\n    _796 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _641 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _641;\n    float4 param_7 = _641;\n    float4 _644 = fa_retro_snap(param_7);\n    clip = _644;\n    float2 param_8 = _796;\n    float4 param_9 = _644;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_89_fa_stereo.x > 0.5f)\n    {\n        float _663 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _830 = clip;\n        inside = _830.w + (_663 * _830.x);\n        _830.x = (0.5f * _830.x) + ((0.5f * _663) * _830.w);\n        clip = _830;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _757 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_757, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_189",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_362",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _118_fa_view_proj : packoffset(c0);\n    row_major float4x4 _118_fa_light_vp : packoffset(c4);\n    float4 _118_fa_uv_scale : packoffset(c8);\n    float4 _118_fa_time : packoffset(c9);\n    float4 _118_fa_lm_so : packoffset(c10);\n    float4 _118_fa_retro : packoffset(c11);\n    float4 _118_fa_weather : packoffset(c12);\n    float4 _118_fa_weather2 : packoffset(c13);\n    float4 _118_fa_wind_a : packoffset(c14);\n    float4 _118_fa_wind_b : packoffset(c15);\n    row_major float4x4 _118_fa_view_proj_r : packoffset(c16);\n    float4 _118_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _250_speed : packoffset(c0);\n    float _250_fa_pad0 : packoffset(c0.y);\n    float _250_fa_pad1 : packoffset(c0.z);\n    float _250_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _421_fa_skin_info : packoffset(c0);\n    float4 _421_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _653;\n    if (h <= (-3))\n    {\n        _653 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _653 = h;\n    }\n    return _653;\n}\n\nint fa_morph_header()\n{\n    int param = int(_421_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _673 = fa_morph_header();\n    if (_673 < 0)\n    {\n        return;\n    }\n    int param = _673;\n    float4 _682 = fa_pal_texel(param);\n    int _688 = min(int(_682.x), 64);\n    int _692 = int(_682.y);\n    int _697 = max(int(_682.z), 1);\n    int _701 = int(_682.w);\n    int _704 = _701 & 1;\n    int _705 = 1 + _704;\n    int _709 = _705 + ((_701 >> 1) & 1);\n    if (gl_VertexIndex >= _692)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _748;\n    for (int i = 0; i < _688; i++)\n    {\n        int param_1 = (_673 + 1) + (i >> 1);\n        float4 _743 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _748 = _743.xy;\n        }\n        else\n        {\n            _748 = _743.zw;\n        }\n        int _766 = ((int(_748.x) * _692) + gl_VertexIndex) * _709;\n        int param_2 = _766;\n        int param_3 = _697;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _748.y);\n        if (shading)\n        {\n            if (_704 != 0)\n            {\n                int param_4 = _766 + 1;\n                int param_5 = _697;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _748.y);\n            }\n            if ((_701 & 2) != 0)\n            {\n                int param_6 = _766 + _705;\n                int param_7 = _697;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _748.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _825 = tangent;\n    float3 _827 = _825.xyz + dt;\n    tangent.x = _827.x;\n    tangent.y = _827.y;\n    tangent.z = _827.z;\n    bool _841;\n    if (shading)\n    {\n        _841 = int(_421_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _841 = shading;\n    }\n    if (_841)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_701 & 2) != 0)\n        {\n            float4 _857 = tangent;\n            float4 _859 = tangent;\n            float4 _864 = tangent;\n            float3 _866 = _864.xyz * rsqrt(max(dot(_857.xyz, _859.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _866.x;\n            tangent.y = _866.y;\n            tangent.z = _866.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _387 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _387) & 65535u);\n    return float((weights[i >> 1] >> _387) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_421_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _434 = int(_421_fa_skin_layout.x);\n    if (_434 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _451 = asfloat(weights[i]);\n            int _464 = base + ((int(joints[i]) + ((_451 < 0.0f) ? 256 : 0)) * 3);\n            float _467 = abs(_451);\n            int param = _464;\n            r0 += (fa_pal_texel(param) * _467);\n            int param_1 = _464 + 1;\n            r1 += (fa_pal_texel(param_1) * _467);\n            int param_2 = _464 + 2;\n            r2 += (fa_pal_texel(param_2) * _467);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _434)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _518 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_518 == 0.0f)\n            {\n                break;\n            }\n            int _529 = base + (param_6 * 3);\n            total += _518;\n            int param_7 = _529;\n            r0 += (fa_pal_texel(param_7) * _518);\n            int param_8 = _529 + 1;\n            r1 += (fa_pal_texel(param_8) * _518);\n            int param_9 = _529 + 2;\n            r2 += (fa_pal_texel(param_9) * _518);\n        }\n        if ((_434 < 8) && (total > 0.0f))\n        {\n            float4 _567 = total.xxxx;\n            r0 /= _567;\n            r1 /= _567;\n            r2 /= _567;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _285 = cross(model[1].xyz, model[2].xyz);\n    float _289 = (dot(model[0].xyz, _285) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1096 = { mul(float4(position, 1.0f), model).xyz, (((_285 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _289, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _289), texcoord0 * _118_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1096;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_118_fa_time.x * _250_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _125 = _118_fa_stereo.x > 0.5f;\n    bool _135;\n    if (_125)\n    {\n        _135 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _135 = _125;\n    }\n    float4x4 _137;\n    if (_135)\n    {\n        _137 = _118_fa_view_proj_r;\n    }\n    else\n    {\n        _137 = _118_fa_view_proj;\n    }\n    return _137;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _154 = _118_fa_retro.x > 0.0f;\n    bool _161;\n    if (_154)\n    {\n        _161 = p.w > 0.0f;\n    }\n    else\n    {\n        _161 = _154;\n    }\n    if (_161)\n    {\n        float2 _174 = float2(_118_fa_retro.x * _118_fa_retro.y, _118_fa_retro.x) * 0.5f;\n        float4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        float2 _190 = (floor(((_175.xy / _178.xx) * _174) + 0.5f.xx) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _202;\n    if (_118_fa_retro.z > 0.5f)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _898 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1100 = _898.uv;\n    VertexData param_6 = _898;\n    vertex(param_6);\n    _1100 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _927 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _927;\n    float4 param_7 = _927;\n    float4 _930 = fa_retro_snap(param_7);\n    clip = _930;\n    float2 param_8 = _1100;\n    float4 param_9 = _930;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_118_fa_stereo.x > 0.5f)\n    {\n        float _949 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1142 = clip;\n        inside = _1142.w + (_949 * _1142.x);\n        _1142.x = (0.5f * _1142.x) + ((0.5f * _949) * _1142.w);\n        clip = _1142;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _986 = int(fa_inst_m0.w);\n    fa_anim_header = _986;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _986;\n    float4x4 _1066 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1066, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_114",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_219",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_392",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2666",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _83_fa_view_proj : packoffset(c0);\n    row_major float4x4 _83_fa_light_vp : packoffset(c4);\n    float4 _83_fa_uv_scale : packoffset(c8);\n    float4 _83_fa_time : packoffset(c9);\n    float4 _83_fa_lm_so : packoffset(c10);\n    float4 _83_fa_retro : packoffset(c11);\n    float4 _83_fa_weather : packoffset(c12);\n    float4 _83_fa_weather2 : packoffset(c13);\n    float4 _83_fa_wind_a : packoffset(c14);\n    float4 _83_fa_wind_b : packoffset(c15);\n    row_major float4x4 _83_fa_view_proj_r : packoffset(c16);\n    float4 _83_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _223_speed : packoffset(c0);\n    float _223_fa_pad0 : packoffset(c0.y);\n    float _223_fa_pad1 : packoffset(c0.z);\n    float _223_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _389_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _389_fa_vel_prev_vp : packoffset(c4);\n    float4 _389_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _83_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _658 = { mul(float4(position, 1.0f), model).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _83_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _658;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _223_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _92 = _83_fa_stereo.x > 0.5f;\n    bool _102;\n    if (_92)\n    {\n        _102 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83_fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83_fa_view_proj;\n    }\n    return _104;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _83_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83_fa_retro.x * _83_fa_retro.y, _83_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_83_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _393;\n    if (has_prev)\n    {\n        _393 = _389_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _393 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _408 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _659 = _408.world_pos;\n    float2 _662 = _408.uv;\n    VertexData param_6 = _408;\n    vertex(param_6);\n    _659 = param_6.world_pos;\n    _662 = param_6.uv;\n    float4 _422 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _440 = mul(_422, fa_view_proj_eye());\n    float4 clip = _440;\n    float4 param_7 = _440;\n    float4 _446 = fa_retro_snap(param_7);\n    clip = _446;\n    float2 param_8 = _662;\n    float4 param_9 = _446;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_659, 1.0f), _83_fa_light_vp).z;\n    fa_pre_r0 = float3(_83_fa_light_vp[0].x, _83_fa_light_vp[1].x, _83_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83_fa_light_vp[0].y, _83_fa_light_vp[1].y, _83_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83_fa_light_vp[0].z, _83_fa_light_vp[1].z, _83_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_393)\n    {\n        fa_vtime.x = _389_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_422, _389_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _389_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _654_fa_camera_pos : packoffset(c0);\n    float4 _654_fa_ambient : packoffset(c1);\n    float4 _654_fa_base_color : packoffset(c2);\n    float4 _654_fa_emissive : packoffset(c3);\n    float4 _654_fa_model_emissive : packoffset(c4);\n    float4 _654_fa_pbr : packoffset(c5);\n    float4 _654_fa_maps : packoffset(c6);\n    float4 _654_fa_fog : packoffset(c7);\n    float4 _654_fa_fog_b : packoffset(c8);\n    float4 _654_fa_fog_c : packoffset(c9);\n    float4 _654_fa_counts : packoffset(c10);\n    float4 _654_fa_env_sky : packoffset(c11);\n    float4 _654_fa_env_horizon : packoffset(c12);\n    float4 _654_fa_time : packoffset(c13);\n    float4 _654_fa_cl_vpx : packoffset(c14);\n    float4 _654_fa_cl_vpy : packoffset(c15);\n    float4 _654_fa_cl_vpw : packoffset(c16);\n    float4 _654_fa_cl_fwd : packoffset(c17);\n    float4 _654_fa_cl_grid : packoffset(c18);\n    float4 _654_fa_cl_info : packoffset(c19);\n    float4 _654_fa_layers_a : packoffset(c20);\n    float4 _654_fa_layers_b : packoffset(c21);\n    float4 _654_fa_layers_c : packoffset(c22);\n    float4 _654_fa_layers_d : packoffset(c23);\n    float4 _654_fa_ct_a : packoffset(c24);\n    float4 _654_fa_ct_b : packoffset(c25);\n    float4 _654_fa_ct_vpx : packoffset(c26);\n    float4 _654_fa_ct_vpy : packoffset(c27);\n    float4 _654_fa_ct_vpw : packoffset(c28);\n    float4 _654_fa_ct_fwd : packoffset(c29);\n    float4 _654_fa_tr_a : packoffset(c30);\n    float4 _654_fa_tr_b : packoffset(c31);\n    float4 _654_fa_probe_sh[9] : packoffset(c32);\n    float4 _654_fa_atlas : packoffset(c41);\n    float4 _654_fa_rpa_tile : packoffset(c42);\n    float4 _654_fa_rpa_pos : packoffset(c43);\n    float4 _654_fa_rpa_bx : packoffset(c44);\n    float4 _654_fa_rpa_by : packoffset(c45);\n    float4 _654_fa_rpa_bz : packoffset(c46);\n    float4 _654_fa_rpb_tile : packoffset(c47);\n    float4 _654_fa_rpb_pos : packoffset(c48);\n    float4 _654_fa_rpb_bx : packoffset(c49);\n    float4 _654_fa_rpb_by : packoffset(c50);\n    float4 _654_fa_rpb_bz : packoffset(c51);\n    float4 _654_fa_gi : packoffset(c52);\n    float4 _654_fa_gi_px : packoffset(c53);\n    float4 _654_fa_pv : packoffset(c54);\n    float4 _654_fa_retro : packoffset(c55);\n    float4 _654_fa_retro_b : packoffset(c56);\n    float4 _654_fa_layers_e : packoffset(c57);\n    float4 _654_fa_layers_f : packoffset(c58);\n    float4 _654_fa_leaf_a : packoffset(c59);\n    float4 _654_fa_leaf_b : packoffset(c60);\n    float4 _654_fa_weather : packoffset(c61);\n    float4 _654_fa_weather2 : packoffset(c62);\n    float4 _654_fa_vt[5] : packoffset(c63);\n    float4 _654_fa_weather3 : packoffset(c68);\n    float4 _654_fa_weather4 : packoffset(c69);\n    float4 _654_fa_camera_pos_r : packoffset(c70);\n    float4 _654_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _660;\n    if (_654_fa_retro_b.z > 0.5f)\n    {\n        _660 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _660 = uv;\n    }\n    return _660;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0f)\n    {\n        _201 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    float4 _220 = fa_vt_texel(param);\n    float2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    float2 _244 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _247 = frac(uv);\n    float2 _262 = min(floor((_247 * _244) * 0.0078125f.xx), ceil(_244 * 0.0078125f.xx) - 1.0f.xx);\n    int _278 = (int(_225.x) + (int(_262.y) * int(_225.y))) + int(_262.x);\n    int param_1 = (_213 + 8) + (_278 >> 2);\n    float4 _287 = fa_vt_texel(param_1);\n    int _291 = _278 & 3;\n    float _295;\n    if (_291 == 0)\n    {\n        _295 = _287.x;\n    }\n    else\n    {\n        float _303;\n        if (_291 == 1)\n        {\n            _303 = _287.y;\n        }\n        else\n        {\n            float _311;\n            if (_291 == 2)\n            {\n                _311 = _287.z;\n            }\n            else\n            {\n                _311 = _287.w;\n            }\n            _303 = _311;\n        }\n        _295 = _303;\n    }\n    float _325 = max(_295 - 1.0f, 0.0f);\n    float _330 = floor(_325 * 0.000244140625f);\n    float _335 = _325 - (_330 * 4096.0f);\n    float _340 = floor(_335 * 0.015625f);\n    float2 _356 = max(floor(info.yz * exp2(-_330)), 1.0f.xx);\n    return float4((((float2(_335 - (_340 * 64.0f), _340) * 136.0f) + 4.0f.xx) + clamp((_247 * _356) - (min(floor(_262 * exp2(float(level) - _330)), ceil(_356 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _356 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _413 = dx * info.yz;\n    float2 _418 = dy * info.yz;\n    float _422 = dot(_413, _413);\n    float _426 = dot(_418, _418);\n    float _448 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _459 = clamp((0.5f * log2(max(max(min(_422, _426), max(_422, _426) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _448);\n    float _462 = floor(_459);\n    weight = _459 - _462;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_462);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_462 + 1.0f, _448));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _489 = dx * tap.zw;\n    float2 _494 = dy * tap.zw;\n    float _502 = max(length(_489), length(_494)) * side;\n    float _506;\n    if (_502 > 4.0f)\n    {\n        _506 = 4.0f / _502;\n    }\n    else\n    {\n        _506 = 1.0f;\n    }\n    return float4(_489 * _506, _494 * _506);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _548 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _554 = min(_548, 128.0f.xx - _548);\n    float3 _569 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _579 = (min(_554.x, _554.y) < 2.0f).xxx;\n    return float4(float3(_579.x ? 0.0f.xxx.x : _569.x, _579.y ? 0.0f.xxx.y : _569.y, _579.z ? 0.0f.xxx.z : _569.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _636 = fa_linear_to_srgb(param);\n        c = _636;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _644 = fa_srgb_to_linear(param_1);\n            c = _644;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _687 = ddx(i.uv);\n    float2 _691 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_654_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _654_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _687;\n        float2 param_3 = _691;\n        float param_4 = _654_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _687;\n        float2 param_9 = _691;\n        float4 param_10 = param_5;\n        float param_11 = _654_fa_vt[0].w;\n        float4 _733 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _687;\n        float2 param_13 = _691;\n        float4 param_14 = param_6;\n        float param_15 = _654_fa_vt[0].w;\n        float4 _744 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _733.xy, _733.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _744.xy, _744.zw), param_7.xxxx);\n        if (_654_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _654_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_19 = _654_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _803 = fa_tex_fix(param_21, param_22);\n    float4 _1914 = base_t;\n    _1914.x = _803.x;\n    _1914.y = _803.y;\n    _1914.z = _803.z;\n    base_t = _1914;\n    float4 _818 = (_1914 * _654_fa_base_color) * i.vertex_color;\n    float3 _1846 = i.world_normal;\n    float2 _1869 = 0.0f.xx;\n    if (_654_fa_maps.z > 0.5f)\n    {\n        float2 _840 = ddx(i.uv);\n        float2 _844 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_654_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _654_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _840;\n            float2 param_26 = _844;\n            float param_27 = _654_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _840;\n            float2 param_32 = _844;\n            float4 param_33 = param_28;\n            float param_34 = _654_fa_vt[1].w;\n            float4 _883 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _840;\n            float2 param_36 = _844;\n            float4 param_37 = param_29;\n            float param_38 = _654_fa_vt[1].w;\n            float4 _894 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _883.xy, _883.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _894.xy, _894.zw), param_30.xxxx);\n            if (_654_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _654_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n        }\n        float param_42 = _654_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _953 = fa_tex_fix(param_44, param_45);\n        float3 m = (_953 * 2.0f) - 1.0f.xxx;\n        bool _960 = _654_fa_layers_f.w > 0.5f;\n        bool _967;\n        if (_960)\n        {\n            _967 = _654_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _967 = _960;\n        }\n        if (_967)\n        {\n            _1869 = m.xy;\n        }\n        else\n        {\n            float3 _976 = m;\n            float2 _978 = _976.xy * _654_fa_maps.x;\n            float3 _1923 = _976;\n            _1923.x = _978.x;\n            _1923.y = _978.y;\n            m = _1923;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1923;\n            _1846 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _992 = ddx(i.uv);\n    float2 _996 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_654_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _654_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _992;\n        float2 param_51 = _996;\n        float param_52 = _654_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _992;\n        float2 param_57 = _996;\n        float4 param_58 = param_53;\n        float param_59 = _654_fa_vt[2].w;\n        float4 _1035 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _992;\n        float2 param_61 = _996;\n        float4 param_62 = param_54;\n        float param_63 = _654_fa_vt[2].w;\n        float4 _1046 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1035.xy, _1035.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1046.xy, _1046.zw), param_55.xxxx);\n        if (_654_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _654_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_67 = _654_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1104 = fa_tex_fix(param_69, param_70);\n    float4 _1927 = mrt;\n    _1927.x = _1104.x;\n    _1927.y = _1104.y;\n    _1927.z = _1104.z;\n    mrt = _1927;\n    float2 _1130 = ddx(i.uv);\n    float2 _1134 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_654_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _654_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1130;\n        float2 param_74 = _1134;\n        float param_75 = _654_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1130;\n        float2 param_80 = _1134;\n        float4 param_81 = param_76;\n        float param_82 = _654_fa_vt[3].w;\n        float4 _1173 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1130;\n        float2 param_84 = _1134;\n        float4 param_85 = param_77;\n        float param_86 = _654_fa_vt[3].w;\n        float4 _1184 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1173.xy, _1173.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1184.xy, _1184.zw), param_78.xxxx);\n        if (_654_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _654_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    float param_90 = _654_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1244 = fa_tex_fix(param_92, param_93);\n    float2 _1256 = ddx(i.uv);\n    float2 _1260 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_654_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _654_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1256;\n        float2 param_97 = _1260;\n        float param_98 = _654_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1256;\n        float2 param_103 = _1260;\n        float4 param_104 = param_99;\n        float param_105 = _654_fa_vt[4].w;\n        float4 _1299 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1256;\n        float2 param_107 = _1260;\n        float4 param_108 = param_100;\n        float param_109 = _654_fa_vt[4].w;\n        float4 _1310 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1299.xy, _1299.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1310.xy, _1310.zw), param_101.xxxx);\n        if (_654_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _654_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _654_fa_env_horizon.w);\n    }\n    if (_654_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _654_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1380 = fa_tex_fix(param_115, param_116);\n    float _1851 = _654_fa_layers_a.x;\n    float _1852 = _654_fa_layers_a.y;\n    float _1855 = _654_fa_layers_a.z;\n    float _1854 = _654_fa_layers_b.w;\n    float _1857 = _654_fa_layers_c.x;\n    if (_654_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_654_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1851 *= _1244.y;\n            _1852 *= _1244.z;\n            _1854 *= occ_t.w;\n        }\n        if (_654_fa_layers_c.z > 1.5f)\n        {\n            _1855 *= mrt.x;\n            _1857 *= mrt.w;\n        }\n    }\n    Surface _1896 = { _818.xyz, _818.w, _1846, clamp(_654_fa_pbr.x * _1104.z, 0.0f, 1.0f), clamp(_654_fa_pbr.y * _1104.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_654_fa_maps.y * (_1244.x - 1.0f)), _654_fa_emissive.xyz + (_654_fa_model_emissive.xyz * _1380), _1851, _1852, _654_fa_layers_b.xyz, _1854, _1855, _654_fa_layers_a.w, _1857, _654_fa_layers_c.y, _654_fa_layers_d.xyz, _654_fa_tr_a.x, _654_fa_tr_a.y, _654_fa_tr_b.xyz, _654_fa_tr_a.z, _654_fa_layers_e.x, _654_fa_layers_e.y, _654_fa_layers_e.z, _654_fa_layers_f.xyz, _654_fa_layers_e.w, _1869 };\n    return _1896;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1717 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1717 = -_1717;\n    }\n    float2 param = fa_uv;\n    float2 _1548 = fa_retro_uv(param);\n    bool _1556 = _654_fa_stereo_px.x > 0.0f;\n    bool _1564;\n    if (_1556)\n    {\n        _1564 = gl_FragCoord.x >= _654_fa_stereo_px.x;\n    }\n    else\n    {\n        _1564 = _1556;\n    }\n    float4 _1565;\n    if (_1564)\n    {\n        _1565 = _654_fa_camera_pos_r;\n    }\n    else\n    {\n        _1565 = _654_fa_camera_pos;\n    }\n    float3 _1578 = normalize(_1565.xyz - fa_world_pos);\n    SurfaceInput _1730 = { fa_world_pos, _1717, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing };\n    SurfaceInput param_1 = _1730;\n    SurfaceInput _1738 = { fa_world_pos, _1717, fa_world_tangent, _1548, fa_vertex_color, _1578, gl_FrontFacing };\n    SurfaceInput param_2 = _1738;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1593 = normalize(param_3.normal);\n    float3 _1608 = normalize(float3(dot(fa_pre_r0, _1593), dot(fa_pre_r1, _1593), dot(fa_pre_r2, _1593)));\n    float _1620 = _1608.z;\n    float2 e = _1608.xy / ((abs(_1608.x) + abs(_1608.y)) + abs(_1620)).xx;\n    if (_1620 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1663 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1670;\n    if (_1663)\n    {\n        _1670 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1670 = _1663;\n    }\n    if (_1670)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_193",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_360",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _124_fa_view_proj : packoffset(c0);\n    row_major float4x4 _124_fa_light_vp : packoffset(c4);\n    float4 _124_fa_uv_scale : packoffset(c8);\n    float4 _124_fa_time : packoffset(c9);\n    float4 _124_fa_lm_so : packoffset(c10);\n    float4 _124_fa_retro : packoffset(c11);\n    float4 _124_fa_weather : packoffset(c12);\n    float4 _124_fa_weather2 : packoffset(c13);\n    float4 _124_fa_wind_a : packoffset(c14);\n    float4 _124_fa_wind_b : packoffset(c15);\n    row_major float4x4 _124_fa_view_proj_r : packoffset(c16);\n    float4 _124_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _262_speed : packoffset(c0);\n    float _262_fa_pad0 : packoffset(c0.y);\n    float _262_fa_pad1 : packoffset(c0.z);\n    float _262_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _431_fa_skin_info : packoffset(c0);\n    float4 _431_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _868_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _868_fa_vel_prev_vp : packoffset(c4);\n    float4 _868_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _230 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_230 >> 16) & 255), float((_230 >> 8) & 255), float(_230 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _417;\n    if (h <= (-3))\n    {\n        _417 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _417 = h;\n    }\n    return _417;\n}\n\nint fa_morph_header()\n{\n    int param = int(_431_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _440 = fa_morph_header();\n    if (_440 < 0)\n    {\n        return;\n    }\n    int param = _440;\n    float4 _449 = fa_pal_texel(param);\n    int _455 = min(int(_449.x), 64);\n    int _459 = int(_449.y);\n    int _464 = max(int(_449.z), 1);\n    int _468 = int(_449.w);\n    int _471 = _468 & 1;\n    int _472 = 1 + _471;\n    int _476 = _472 + ((_468 >> 1) & 1);\n    if (gl_VertexIndex >= _459)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _515;\n    for (int i = 0; i < _455; i++)\n    {\n        int param_1 = (_440 + 1) + (i >> 1);\n        float4 _510 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _515 = _510.xy;\n        }\n        else\n        {\n            _515 = _510.zw;\n        }\n        int _533 = ((int(_515.x) * _459) + gl_VertexIndex) * _476;\n        int param_2 = _533;\n        int param_3 = _464;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _515.y);\n        if (shading)\n        {\n            if (_471 != 0)\n            {\n                int param_4 = _533 + 1;\n                int param_5 = _464;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _515.y);\n            }\n            if ((_468 & 2) != 0)\n            {\n                int param_6 = _533 + _472;\n                int param_7 = _464;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _515.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _592 = tangent;\n    float3 _594 = _592.xyz + dt;\n    tangent.x = _594.x;\n    tangent.y = _594.y;\n    tangent.z = _594.z;\n    bool _608;\n    if (shading)\n    {\n        _608 = int(_431_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _608 = shading;\n    }\n    if (_608)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_468 & 2) != 0)\n        {\n            float4 _624 = tangent;\n            float4 _626 = tangent;\n            float4 _631 = tangent;\n            float3 _633 = _631.xyz * rsqrt(max(dot(_624.xyz, _626.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _633.x;\n            tangent.y = _633.y;\n            tangent.z = _633.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _124_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1159 = { mul(float4(position, 1.0f), model).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _124_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1159;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _262_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _132 = _124_fa_stereo.x > 0.5f;\n    bool _142;\n    if (_132)\n    {\n        _142 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _142 = _132;\n    }\n    float4x4 _144;\n    if (_142)\n    {\n        _144 = _124_fa_view_proj_r;\n    }\n    else\n    {\n        _144 = _124_fa_view_proj;\n    }\n    return _144;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _160 = _124_fa_retro.x > 0.0f;\n    bool _167;\n    if (_160)\n    {\n        _167 = p.w > 0.0f;\n    }\n    else\n    {\n        _167 = _160;\n    }\n    if (_167)\n    {\n        float2 _180 = float2(_124_fa_retro.x * _124_fa_retro.y, _124_fa_retro.x) * 0.5f;\n        float4 _181 = p;\n        float _184 = p.w;\n        float _195 = p.w;\n        float2 _196 = (floor(((_181.xy / _184.xx) * _180) + 0.5f.xx) / _180) * _195;\n        p.x = _196.x;\n        p.y = _196.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _208;\n    if (_124_fa_retro.z > 0.5f)\n    {\n        _208 = uv * p.w;\n    }\n    else\n    {\n        _208 = uv;\n    }\n    return _208;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _660 = fa_pal_texel(param);\n    int _665 = min(int(_660.x), 64);\n    int _669 = int(_660.y);\n    int _674 = max(int(_660.z), 1);\n    int _678 = int(_660.w);\n    int _686 = (1 + (_678 & 1)) + ((_678 >> 1) & 1);\n    if (gl_VertexIndex >= _669)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _717;\n    for (int i = 0; i < _665; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _712 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _717 = _712.xy;\n        }\n        else\n        {\n            _717 = _712.zw;\n        }\n        int param_2 = ((int(_717.x) * _669) + gl_VertexIndex) * _686;\n        int param_3 = _674;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _717.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _753 = int(_431_fa_skin_info.z);\n    int hp = _753;\n    int _756;\n    if (_753 == (-2))\n    {\n        _756 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _756 = fa_morph_at(param);\n    }\n    hp = _756;\n    if (_756 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _872;\n    if (has_prev)\n    {\n        _872 = _868_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _872 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _887 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1160 = _887.world_pos;\n    float2 _1163 = _887.uv;\n    VertexData param_6 = _887;\n    vertex(param_6);\n    _1160 = param_6.world_pos;\n    _1163 = param_6.uv;\n    float4 _901 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _919 = mul(_901, fa_view_proj_eye());\n    float4 clip = _919;\n    float4 param_7 = _919;\n    float4 _925 = fa_retro_snap(param_7);\n    clip = _925;\n    float2 param_8 = _1163;\n    float4 param_9 = _925;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1160, 1.0f), _124_fa_light_vp).z;\n    fa_pre_r0 = float3(_124_fa_light_vp[0].x, _124_fa_light_vp[1].x, _124_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124_fa_light_vp[0].y, _124_fa_light_vp[1].y, _124_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124_fa_light_vp[0].z, _124_fa_light_vp[1].z, _124_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_872)\n    {\n        fa_vtime.x = _868_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_901, _868_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _868_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_121",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_232",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_403",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_841",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _250_speed : packoffset(c0);\n    float _250_fa_pad0 : packoffset(c0.y);\n    float _250_fa_pad1 : packoffset(c0.z);\n    float _250_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _420_fa_skin_info : packoffset(c0);\n    float4 _420_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _900_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _900_fa_vel_prev_vp : packoffset(c4);\n    float4 _900_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _386 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _386) & 65535u);\n    return float((weights[i >> 1] >> _386) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_420_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _432 = int(_420_fa_skin_layout.x);\n    if (_432 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _449 = asfloat(weights[i]);\n            int _462 = base + ((int(joints[i]) + ((_449 < 0.0f) ? 256 : 0)) * 3);\n            float _465 = abs(_449);\n            int param = _462;\n            r0 += (fa_pal_texel(param) * _465);\n            int param_1 = _462 + 1;\n            r1 += (fa_pal_texel(param_1) * _465);\n            int param_2 = _462 + 2;\n            r2 += (fa_pal_texel(param_2) * _465);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _432)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _516 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_516 == 0.0f)\n            {\n                break;\n            }\n            int _527 = base + (param_6 * 3);\n            total += _516;\n            int param_7 = _527;\n            r0 += (fa_pal_texel(param_7) * _516);\n            int param_8 = _527 + 1;\n            r1 += (fa_pal_texel(param_8) * _516);\n            int param_9 = _527 + 2;\n            r2 += (fa_pal_texel(param_9) * _516);\n        }\n        if ((_432 < 8) && (total > 0.0f))\n        {\n            float4 _565 = total.xxxx;\n            r0 /= _565;\n            r1 /= _565;\n            r2 /= _565;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _113_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _285 = cross(model[1].xyz, model[2].xyz);\n    float _289 = (dot(model[0].xyz, _285) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1195 = { mul(float4(position, 1.0f), model).xyz, (((_285 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _289, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _289), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1195;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _250_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _148 = _113_fa_retro.x > 0.0f;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0f;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / _172.xx) * _168) + 0.5f.xx) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _196;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_420_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _650 = int(_420_fa_skin_layout.x);\n    if (_650 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _667 = asfloat(weights[i]);\n            int _679 = base + ((int(joints[i]) + ((_667 < 0.0f) ? 256 : 0)) * 3);\n            float _682 = abs(_667);\n            int param = _679;\n            r0 += (fa_prev_pal_texel(param) * _682);\n            int param_1 = _679 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _682);\n            int param_2 = _679 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _682);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _650)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _733 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_733 == 0.0f)\n            {\n                break;\n            }\n            int _744 = base + (param_6 * 3);\n            total += _733;\n            int param_7 = _744;\n            r0 += (fa_prev_pal_texel(param_7) * _733);\n            int param_8 = _744 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _733);\n            int param_9 = _744 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _733);\n        }\n        if ((_650 < 8) && (total > 0.0f))\n        {\n            float4 _782 = total.xxxx;\n            r0 /= _782;\n            r1 /= _782;\n            r2 /= _782;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1097 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1097, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _904;\n    if (has_prev)\n    {\n        _904 = _900_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _904 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _919 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1196 = _919.world_pos;\n    float2 _1199 = _919.uv;\n    VertexData param_6 = _919;\n    vertex(param_6);\n    _1196 = param_6.world_pos;\n    _1199 = param_6.uv;\n    float4 _933 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _951 = mul(_933, fa_view_proj_eye());\n    float4 clip = _951;\n    float4 param_7 = _951;\n    float4 _957 = fa_retro_snap(param_7);\n    clip = _957;\n    float2 param_8 = _1199;\n    float4 param_9 = _957;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1196, 1.0f), _113_fa_light_vp).z;\n    fa_pre_r0 = float3(_113_fa_light_vp[0].x, _113_fa_light_vp[1].x, _113_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113_fa_light_vp[0].y, _113_fa_light_vp[1].y, _113_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113_fa_light_vp[0].z, _113_fa_light_vp[1].z, _113_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_904)\n    {\n        fa_vtime.x = _900_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_933, _900_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _900_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1157 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1157, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_220",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_392",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_872",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _148_fa_view_proj : packoffset(c0);\n    row_major float4x4 _148_fa_light_vp : packoffset(c4);\n    float4 _148_fa_uv_scale : packoffset(c8);\n    float4 _148_fa_time : packoffset(c9);\n    float4 _148_fa_lm_so : packoffset(c10);\n    float4 _148_fa_retro : packoffset(c11);\n    float4 _148_fa_weather : packoffset(c12);\n    float4 _148_fa_weather2 : packoffset(c13);\n    float4 _148_fa_wind_a : packoffset(c14);\n    float4 _148_fa_wind_b : packoffset(c15);\n    row_major float4x4 _148_fa_view_proj_r : packoffset(c16);\n    float4 _148_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _285_speed : packoffset(c0);\n    float _285_fa_pad0 : packoffset(c0.y);\n    float _285_fa_pad1 : packoffset(c0.z);\n    float _285_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _455_fa_skin_info : packoffset(c0);\n    float4 _455_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1346_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1346_fa_vel_prev_vp : packoffset(c4);\n    float4 _1346_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _253 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_253 >> 16) & 255), float((_253 >> 8) & 255), float(_253 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _903;\n    if (h <= (-3))\n    {\n        _903 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _903 = h;\n    }\n    return _903;\n}\n\nint fa_morph_header()\n{\n    int param = int(_455_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _923 = fa_morph_header();\n    if (_923 < 0)\n    {\n        return;\n    }\n    int param = _923;\n    float4 _932 = fa_pal_texel(param);\n    int _938 = min(int(_932.x), 64);\n    int _942 = int(_932.y);\n    int _947 = max(int(_932.z), 1);\n    int _951 = int(_932.w);\n    int _954 = _951 & 1;\n    int _955 = 1 + _954;\n    int _959 = _955 + ((_951 >> 1) & 1);\n    if (gl_VertexIndex >= _942)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _998;\n    for (int i = 0; i < _938; i++)\n    {\n        int param_1 = (_923 + 1) + (i >> 1);\n        float4 _993 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _998 = _993.xy;\n        }\n        else\n        {\n            _998 = _993.zw;\n        }\n        int _1016 = ((int(_998.x) * _942) + gl_VertexIndex) * _959;\n        int param_2 = _1016;\n        int param_3 = _947;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _998.y);\n        if (shading)\n        {\n            if (_954 != 0)\n            {\n                int param_4 = _1016 + 1;\n                int param_5 = _947;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _998.y);\n            }\n            if ((_951 & 2) != 0)\n            {\n                int param_6 = _1016 + _955;\n                int param_7 = _947;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _998.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1075 = tangent;\n    float3 _1077 = _1075.xyz + dt;\n    tangent.x = _1077.x;\n    tangent.y = _1077.y;\n    tangent.z = _1077.z;\n    bool _1091;\n    if (shading)\n    {\n        _1091 = int(_455_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1091 = shading;\n    }\n    if (_1091)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_951 & 2) != 0)\n        {\n            float4 _1107 = tangent;\n            float4 _1109 = tangent;\n            float4 _1114 = tangent;\n            float3 _1116 = _1114.xyz * rsqrt(max(dot(_1107.xyz, _1109.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1116.x;\n            tangent.y = _1116.y;\n            tangent.z = _1116.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _421 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _421) & 65535u);\n    return float((weights[i >> 1] >> _421) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_455_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _467 = int(_455_fa_skin_layout.x);\n    if (_467 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _484 = asfloat(weights[i]);\n            int _497 = base + ((int(joints[i]) + ((_484 < 0.0f) ? 256 : 0)) * 3);\n            float _500 = abs(_484);\n            int param = _497;\n            r0 += (fa_pal_texel(param) * _500);\n            int param_1 = _497 + 1;\n            r1 += (fa_pal_texel(param_1) * _500);\n            int param_2 = _497 + 2;\n            r2 += (fa_pal_texel(param_2) * _500);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _467)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _551 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_551 == 0.0f)\n            {\n                break;\n            }\n            int _562 = base + (param_6 * 3);\n            total += _551;\n            int param_7 = _562;\n            r0 += (fa_pal_texel(param_7) * _551);\n            int param_8 = _562 + 1;\n            r1 += (fa_pal_texel(param_8) * _551);\n            int param_9 = _562 + 2;\n            r2 += (fa_pal_texel(param_9) * _551);\n        }\n        if ((_467 < 8) && (total > 0.0f))\n        {\n            float4 _600 = total.xxxx;\n            r0 /= _600;\n            r1 /= _600;\n            r2 /= _600;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _148_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _320 = cross(model[1].xyz, model[2].xyz);\n    float _324 = (dot(model[0].xyz, _320) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1661 = { mul(float4(position, 1.0f), model).xyz, (((_320 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _324, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _324), texcoord0 * _148_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1661;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _285_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _155 = _148_fa_stereo.x > 0.5f;\n    bool _165;\n    if (_155)\n    {\n        _165 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _165 = _155;\n    }\n    float4x4 _167;\n    if (_165)\n    {\n        _167 = _148_fa_view_proj_r;\n    }\n    else\n    {\n        _167 = _148_fa_view_proj;\n    }\n    return _167;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _183 = _148_fa_retro.x > 0.0f;\n    bool _190;\n    if (_183)\n    {\n        _190 = p.w > 0.0f;\n    }\n    else\n    {\n        _190 = _183;\n    }\n    if (_190)\n    {\n        float2 _203 = float2(_148_fa_retro.x * _148_fa_retro.y, _148_fa_retro.x) * 0.5f;\n        float4 _204 = p;\n        float _207 = p.w;\n        float _218 = p.w;\n        float2 _219 = (floor(((_204.xy / _207.xx) * _203) + 0.5f.xx) / _203) * _218;\n        p.x = _219.x;\n        p.y = _219.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _231;\n    if (_148_fa_retro.z > 0.5f)\n    {\n        _231 = uv * p.w;\n    }\n    else\n    {\n        _231 = uv;\n    }\n    return _231;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_455_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _685 = int(_455_fa_skin_layout.x);\n    if (_685 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _702 = asfloat(weights[i]);\n            int _714 = base + ((int(joints[i]) + ((_702 < 0.0f) ? 256 : 0)) * 3);\n            float _717 = abs(_702);\n            int param = _714;\n            r0 += (fa_prev_pal_texel(param) * _717);\n            int param_1 = _714 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _717);\n            int param_2 = _714 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _717);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _685)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _768 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_768 == 0.0f)\n            {\n                break;\n            }\n            int _779 = base + (param_6 * 3);\n            total += _768;\n            int param_7 = _779;\n            r0 += (fa_prev_pal_texel(param_7) * _768);\n            int param_8 = _779 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _768);\n            int param_9 = _779 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _768);\n        }\n        if ((_685 < 8) && (total > 0.0f))\n        {\n            float4 _817 = total.xxxx;\n            r0 /= _817;\n            r1 /= _817;\n            r2 /= _817;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1143 = fa_pal_texel(param);\n    int _1148 = min(int(_1143.x), 64);\n    int _1152 = int(_1143.y);\n    int _1157 = max(int(_1143.z), 1);\n    int _1161 = int(_1143.w);\n    int _1169 = (1 + (_1161 & 1)) + ((_1161 >> 1) & 1);\n    if (gl_VertexIndex >= _1152)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1200;\n    for (int i = 0; i < _1148; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1195 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1200 = _1195.xy;\n        }\n        else\n        {\n            _1200 = _1195.zw;\n        }\n        int param_2 = ((int(_1200.x) * _1152) + gl_VertexIndex) * _1169;\n        int param_3 = _1157;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1200.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1236 = int(_455_fa_skin_info.z);\n    int hp = _1236;\n    int _1239;\n    if (_1236 == (-2))\n    {\n        _1239 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1239 = fa_morph_at(param);\n    }\n    hp = _1239;\n    if (_1239 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1542 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1542, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1350;\n    if (has_prev)\n    {\n        _1350 = _1346_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1350 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1365 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1662 = _1365.world_pos;\n    float2 _1665 = _1365.uv;\n    VertexData param_6 = _1365;\n    vertex(param_6);\n    _1662 = param_6.world_pos;\n    _1665 = param_6.uv;\n    float4 _1379 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1397 = mul(_1379, fa_view_proj_eye());\n    float4 clip = _1397;\n    float4 param_7 = _1397;\n    float4 _1403 = fa_retro_snap(param_7);\n    clip = _1403;\n    float2 param_8 = _1665;\n    float4 param_9 = _1403;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1662, 1.0f), _148_fa_light_vp).z;\n    fa_pre_r0 = float3(_148_fa_light_vp[0].x, _148_fa_light_vp[1].x, _148_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_148_fa_light_vp[0].y, _148_fa_light_vp[1].y, _148_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_148_fa_light_vp[0].z, _148_fa_light_vp[1].z, _148_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1350)\n    {\n        fa_vtime.x = _1346_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1379, _1346_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1346_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1551 = int(fa_inst_m0.w);\n    fa_anim_header = _1551;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1551;\n    float4x4 _1627 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1627, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_145",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_255",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_427",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1319",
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
    },
    "shadow": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _79_fa_view_proj : packoffset(c0);\n    row_major float4x4 _79_fa_light_vp : packoffset(c4);\n    float4 _79_fa_uv_scale : packoffset(c8);\n    float4 _79_fa_time : packoffset(c9);\n    float4 _79_fa_lm_so : packoffset(c10);\n    float4 _79_fa_retro : packoffset(c11);\n    float4 _79_fa_weather : packoffset(c12);\n    float4 _79_fa_weather2 : packoffset(c13);\n    float4 _79_fa_wind_a : packoffset(c14);\n    float4 _79_fa_wind_b : packoffset(c15);\n    row_major float4x4 _79_fa_view_proj_r : packoffset(c16);\n    float4 _79_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _88_speed : packoffset(c0);\n    float _88_fa_pad0 : packoffset(c0.y);\n    float _88_fa_pad1 : packoffset(c0.z);\n    float _88_fa_pad2 : packoffset(c0.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _339 = { mul(float4(position, 1.0f), model).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * _79_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _339;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_79_fa_time.x * _88_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _79_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_88",
            "hlsl_register_b_n": 4
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _122_speed : packoffset(c0);\n    float _122_fa_pad0 : packoffset(c0.y);\n    float _122_fa_pad1 : packoffset(c0.z);\n    float _122_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _299_fa_skin_info : packoffset(c0);\n    float4 _299_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _90 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_90 >> 16) & 255), float((_90 >> 8) & 255), float(_90 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _285;\n    if (h <= (-3))\n    {\n        _285 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _285 = h;\n    }\n    return _285;\n}\n\nint fa_morph_header()\n{\n    int param = int(_299_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _308 = fa_morph_header();\n    if (_308 < 0)\n    {\n        return;\n    }\n    int param = _308;\n    float4 _317 = fa_pal_texel(param);\n    int _323 = min(int(_317.x), 64);\n    int _327 = int(_317.y);\n    int _332 = max(int(_317.z), 1);\n    int _336 = int(_317.w);\n    int _339 = _336 & 1;\n    int _340 = 1 + _339;\n    int _344 = _340 + ((_336 >> 1) & 1);\n    if (gl_VertexIndex >= _327)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _384;\n    for (int i = 0; i < _323; i++)\n    {\n        int param_1 = (_308 + 1) + (i >> 1);\n        float4 _379 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _384 = _379.xy;\n        }\n        else\n        {\n            _384 = _379.zw;\n        }\n        int _402 = ((int(_384.x) * _327) + gl_VertexIndex) * _344;\n        int param_2 = _402;\n        int param_3 = _332;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _384.y);\n        if (shading)\n        {\n            if (_339 != 0)\n            {\n                int param_4 = _402 + 1;\n                int param_5 = _332;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _384.y);\n            }\n            if ((_336 & 2) != 0)\n            {\n                int param_6 = _402 + _340;\n                int param_7 = _332;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _384.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _461 = tangent;\n    float3 _463 = _461.xyz + dt;\n    tangent.x = _463.x;\n    tangent.y = _463.y;\n    tangent.z = _463.z;\n    bool _477;\n    if (shading)\n    {\n        _477 = int(_299_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _477 = shading;\n    }\n    if (_477)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_336 & 2) != 0)\n        {\n            float4 _493 = tangent;\n            float4 _495 = tangent;\n            float4 _500 = tangent;\n            float3 _502 = _500.xyz * rsqrt(max(dot(_493.xyz, _495.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _502.x;\n            tangent.y = _502.y;\n            tangent.z = _502.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _158 = cross(model[1].xyz, model[2].xyz);\n    float _163 = (dot(model[0].xyz, _158) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _675 = { mul(float4(position, 1.0f), model).xyz, (((_158 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _163, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _163), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _675;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_113_fa_time.x * _122_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _113_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_113",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_122",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_299",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _99_fa_view_proj : packoffset(c0);\n    row_major float4x4 _99_fa_light_vp : packoffset(c4);\n    float4 _99_fa_uv_scale : packoffset(c8);\n    float4 _99_fa_time : packoffset(c9);\n    float4 _99_fa_lm_so : packoffset(c10);\n    float4 _99_fa_retro : packoffset(c11);\n    float4 _99_fa_weather : packoffset(c12);\n    float4 _99_fa_weather2 : packoffset(c13);\n    float4 _99_fa_wind_a : packoffset(c14);\n    float4 _99_fa_wind_b : packoffset(c15);\n    row_major float4x4 _99_fa_view_proj_r : packoffset(c16);\n    float4 _99_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _107_speed : packoffset(c0);\n    float _107_fa_pad0 : packoffset(c0.y);\n    float _107_fa_pad1 : packoffset(c0.z);\n    float _107_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _285_fa_skin_info : packoffset(c0);\n    float4 _285_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _251 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _251) & 65535u);\n    return float((weights[i >> 1] >> _251) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_285_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _298 = int(_285_fa_skin_layout.x);\n    if (_298 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _315 = asfloat(weights[i]);\n            int _328 = base + ((int(joints[i]) + ((_315 < 0.0f) ? 256 : 0)) * 3);\n            float _331 = abs(_315);\n            int param = _328;\n            r0 += (fa_pal_texel(param) * _331);\n            int param_1 = _328 + 1;\n            r1 += (fa_pal_texel(param_1) * _331);\n            int param_2 = _328 + 2;\n            r2 += (fa_pal_texel(param_2) * _331);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _298)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _382 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_382 == 0.0f)\n            {\n                break;\n            }\n            int _393 = base + (param_6 * 3);\n            total += _382;\n            int param_7 = _393;\n            r0 += (fa_pal_texel(param_7) * _382);\n            int param_8 = _393 + 1;\n            r1 += (fa_pal_texel(param_8) * _382);\n            int param_9 = _393 + 2;\n            r2 += (fa_pal_texel(param_9) * _382);\n        }\n        if ((_298 < 8) && (total > 0.0f))\n        {\n            float4 _431 = total.xxxx;\n            r0 /= _431;\n            r1 /= _431;\n            r2 /= _431;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _143 = cross(model[1].xyz, model[2].xyz);\n    float _148 = (dot(model[0].xyz, _143) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _640 = { mul(float4(position, 1.0f), model).xyz, (((_143 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _148, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _148), texcoord0 * _99_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _640;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_99_fa_time.x * _107_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _559 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_559, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _99_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_99",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_107",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_285",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _129_fa_view_proj : packoffset(c0);\n    row_major float4x4 _129_fa_light_vp : packoffset(c4);\n    float4 _129_fa_uv_scale : packoffset(c8);\n    float4 _129_fa_time : packoffset(c9);\n    float4 _129_fa_lm_so : packoffset(c10);\n    float4 _129_fa_retro : packoffset(c11);\n    float4 _129_fa_weather : packoffset(c12);\n    float4 _129_fa_weather2 : packoffset(c13);\n    float4 _129_fa_wind_a : packoffset(c14);\n    float4 _129_fa_wind_b : packoffset(c15);\n    row_major float4x4 _129_fa_view_proj_r : packoffset(c16);\n    float4 _129_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _137_speed : packoffset(c0);\n    float _137_fa_pad0 : packoffset(c0.y);\n    float _137_fa_pad1 : packoffset(c0.z);\n    float _137_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _315_fa_skin_info : packoffset(c0);\n    float4 _315_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _281 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _281) & 65535u);\n    return float((weights[i >> 1] >> _281) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_315_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _328 = int(_315_fa_skin_layout.x);\n    if (_328 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _345 = asfloat(weights[i]);\n            int _358 = base + ((int(joints[i]) + ((_345 < 0.0f) ? 256 : 0)) * 3);\n            float _361 = abs(_345);\n            int param = _358;\n            r0 += (fa_pal_texel(param) * _361);\n            int param_1 = _358 + 1;\n            r1 += (fa_pal_texel(param_1) * _361);\n            int param_2 = _358 + 2;\n            r2 += (fa_pal_texel(param_2) * _361);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _328)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _412 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_412 == 0.0f)\n            {\n                break;\n            }\n            int _423 = base + (param_6 * 3);\n            total += _412;\n            int param_7 = _423;\n            r0 += (fa_pal_texel(param_7) * _412);\n            int param_8 = _423 + 1;\n            r1 += (fa_pal_texel(param_8) * _412);\n            int param_9 = _423 + 2;\n            r2 += (fa_pal_texel(param_9) * _412);\n        }\n        if ((_328 < 8) && (total > 0.0f))\n        {\n            float4 _461 = total.xxxx;\n            r0 /= _461;\n            r1 /= _461;\n            r2 /= _461;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _106 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_106 >> 16) & 255), float((_106 >> 8) & 255), float(_106 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _547;\n    if (h <= (-3))\n    {\n        _547 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _547 = h;\n    }\n    return _547;\n}\n\nint fa_morph_header()\n{\n    int param = int(_315_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _567 = fa_morph_header();\n    if (_567 < 0)\n    {\n        return;\n    }\n    int param = _567;\n    float4 _576 = fa_pal_texel(param);\n    int _582 = min(int(_576.x), 64);\n    int _586 = int(_576.y);\n    int _591 = max(int(_576.z), 1);\n    int _595 = int(_576.w);\n    int _598 = _595 & 1;\n    int _599 = 1 + _598;\n    int _603 = _599 + ((_595 >> 1) & 1);\n    if (gl_VertexIndex >= _586)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _643;\n    for (int i = 0; i < _582; i++)\n    {\n        int param_1 = (_567 + 1) + (i >> 1);\n        float4 _638 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _643 = _638.xy;\n        }\n        else\n        {\n            _643 = _638.zw;\n        }\n        int _661 = ((int(_643.x) * _586) + gl_VertexIndex) * _603;\n        int param_2 = _661;\n        int param_3 = _591;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _643.y);\n        if (shading)\n        {\n            if (_598 != 0)\n            {\n                int param_4 = _661 + 1;\n                int param_5 = _591;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _643.y);\n            }\n            if ((_595 & 2) != 0)\n            {\n                int param_6 = _661 + _599;\n                int param_7 = _591;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _643.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _720 = tangent;\n    float3 _722 = _720.xyz + dt;\n    tangent.x = _722.x;\n    tangent.y = _722.y;\n    tangent.z = _722.z;\n    bool _736;\n    if (shading)\n    {\n        _736 = int(_315_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _736 = shading;\n    }\n    if (_736)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_595 & 2) != 0)\n        {\n            float4 _752 = tangent;\n            float4 _754 = tangent;\n            float4 _759 = tangent;\n            float3 _761 = _759.xyz * rsqrt(max(dot(_752.xyz, _754.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _761.x;\n            tangent.y = _761.y;\n            tangent.z = _761.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _178 = (dot(model[0].xyz, _173) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _947 = { mul(float4(position, 1.0f), model).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _178, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _178), texcoord0 * _129_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _947;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_129_fa_time.x * _137_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _790 = int(fa_inst_m0.w);\n    fa_anim_header = _790;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = _790;\n    float4x4 _850 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_850, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _129_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_129",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_137",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_315",
            "hlsl_register_b_n": 3
          }
        ],
        "views": [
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
