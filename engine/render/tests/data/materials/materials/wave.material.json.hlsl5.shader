{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
  "slang": "hlsl5",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _202_speed : packoffset(c0);\n    float _202_fa_pad0 : packoffset(c0.y);\n    float _202_fa_pad1 : packoffset(c0.z);\n    float _202_fa_pad2 : packoffset(c0.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _492 = { mul(float4(position, 1.0f), model).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _492;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_67_fa_time.x * _202_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _76 = _67_fa_stereo.x > 0.5f;\n    bool _86;\n    if (_76)\n    {\n        _86 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67_fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67_fa_view_proj;\n    }\n    return _88;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _105 = _67_fa_retro.x > 0.0f;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0f;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / _129.xx) * _125) + 0.5f.xx) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _153;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _325 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _496 = _325.uv;\n    VertexData param_6 = _325;\n    vertex(param_6);\n    _496 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _354 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _354;\n    float4 param_7 = _354;\n    float4 _357 = fa_retro_snap(param_7);\n    clip = _357;\n    float2 param_8 = _496;\n    float4 param_9 = _357;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_67_fa_stereo.x > 0.5f)\n    {\n        float _376 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _518 = clip;\n        inside = _518.w + (_376 * _518.x);\n        _518.x = (0.5f * _518.x) + ((0.5f * _376) * _518.w);\n        clip = _518;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6558[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _884_fa_camera_pos : packoffset(c0);\n    float4 _884_fa_ambient : packoffset(c1);\n    float4 _884_fa_base_color : packoffset(c2);\n    float4 _884_fa_emissive : packoffset(c3);\n    float4 _884_fa_model_emissive : packoffset(c4);\n    float4 _884_fa_pbr : packoffset(c5);\n    float4 _884_fa_maps : packoffset(c6);\n    float4 _884_fa_fog : packoffset(c7);\n    float4 _884_fa_fog_b : packoffset(c8);\n    float4 _884_fa_fog_c : packoffset(c9);\n    float4 _884_fa_counts : packoffset(c10);\n    float4 _884_fa_env_sky : packoffset(c11);\n    float4 _884_fa_env_horizon : packoffset(c12);\n    float4 _884_fa_time : packoffset(c13);\n    float4 _884_fa_cl_vpx : packoffset(c14);\n    float4 _884_fa_cl_vpy : packoffset(c15);\n    float4 _884_fa_cl_vpw : packoffset(c16);\n    float4 _884_fa_cl_fwd : packoffset(c17);\n    float4 _884_fa_cl_grid : packoffset(c18);\n    float4 _884_fa_cl_info : packoffset(c19);\n    float4 _884_fa_layers_a : packoffset(c20);\n    float4 _884_fa_layers_b : packoffset(c21);\n    float4 _884_fa_layers_c : packoffset(c22);\n    float4 _884_fa_layers_d : packoffset(c23);\n    float4 _884_fa_ct_a : packoffset(c24);\n    float4 _884_fa_ct_b : packoffset(c25);\n    float4 _884_fa_ct_vpx : packoffset(c26);\n    float4 _884_fa_ct_vpy : packoffset(c27);\n    float4 _884_fa_ct_vpw : packoffset(c28);\n    float4 _884_fa_ct_fwd : packoffset(c29);\n    float4 _884_fa_tr_a : packoffset(c30);\n    float4 _884_fa_tr_b : packoffset(c31);\n    float4 _884_fa_probe_sh[9] : packoffset(c32);\n    float4 _884_fa_atlas : packoffset(c41);\n    float4 _884_fa_rpa_tile : packoffset(c42);\n    float4 _884_fa_rpa_pos : packoffset(c43);\n    float4 _884_fa_rpa_bx : packoffset(c44);\n    float4 _884_fa_rpa_by : packoffset(c45);\n    float4 _884_fa_rpa_bz : packoffset(c46);\n    float4 _884_fa_rpb_tile : packoffset(c47);\n    float4 _884_fa_rpb_pos : packoffset(c48);\n    float4 _884_fa_rpb_bx : packoffset(c49);\n    float4 _884_fa_rpb_by : packoffset(c50);\n    float4 _884_fa_rpb_bz : packoffset(c51);\n    float4 _884_fa_gi : packoffset(c52);\n    float4 _884_fa_gi_px : packoffset(c53);\n    float4 _884_fa_retro : packoffset(c54);\n    float4 _884_fa_retro_b : packoffset(c55);\n    float4 _884_fa_layers_e : packoffset(c56);\n    float4 _884_fa_layers_f : packoffset(c57);\n    float4 _884_fa_leaf_a : packoffset(c58);\n    float4 _884_fa_leaf_b : packoffset(c59);\n    float4 _884_fa_weather : packoffset(c60);\n    float4 _884_fa_weather2 : packoffset(c61);\n    float4 _884_fa_weather3 : packoffset(c62);\n    float4 _884_fa_weather4 : packoffset(c63);\n    float4 _884_fa_camera_pos_r : packoffset(c64);\n    float4 _884_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2581_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2581_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2581_fa_shadow_info[4] : packoffset(c20);\n    float4 _2581_fa_shadow_split : packoffset(c24);\n    float4 _2581_fa_shadow_cfg : packoffset(c25);\n    float4 _2581_fa_shadow_bias : packoffset(c26);\n    float4 _2581_fa_shadow_eye : packoffset(c27);\n    float4 _2581_fa_shadow_fwd : packoffset(c28);\n    float4 _2581_fa_shadow_lcfg : packoffset(c29);\n    float4 _2581_fa_vsm_win[12] : packoffset(c30);\n    float4 _2581_fa_vsm_ax : packoffset(c42);\n    float4 _2581_fa_vsm_ay : packoffset(c43);\n    float4 _2581_fa_vsm_az : packoffset(c44);\n    float4 _2581_fa_vsm_sel : packoffset(c45);\n    float4 _2581_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _9784;\n    if (_884_fa_retro_b.z > 0.5f)\n    {\n        _9784 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9784 = uv;\n    }\n    return _9784;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1843 = _884_fa_cl_info.x < 0.0f;\n    bool _1850;\n    if (!_1843)\n    {\n        _1850 = _884_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1850 = _1843;\n    }\n    bool _1858;\n    if (!_1850)\n    {\n        _1858 = _884_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1858 = _1850;\n    }\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = _884_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    bool _1872;\n    if (!_1865)\n    {\n        _1872 = _884_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1872 = _1865;\n    }\n    if (_1872)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1882 = float4(world_pos, 1.0f);\n    float _1888 = dot(_884_fa_cl_vpw, _1882);\n    if (!(_1888 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1910 = float2(dot(_884_fa_cl_vpx, _1882), dot(_884_fa_cl_vpy, _1882)) / _1888.xx;\n    int _1914 = int(_884_fa_cl_grid.x);\n    int _1918 = int(_884_fa_cl_grid.y);\n    int param = (int(_884_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_884_fa_cl_fwd.xyz, world_pos) + _884_fa_cl_fwd.w, _884_fa_cl_grid.w) / _884_fa_cl_grid.w) * _884_fa_cl_grid.z)), 0, int(_884_fa_cl_info.y) - 1) * _1918) + clamp(int(floor(((_1910.y * 0.5f) + 0.5f) * _884_fa_cl_grid.y)), 0, _1918 - 1)) * _1914)) + clamp(int(floor(((_1910.x * 0.5f) + 0.5f) * _884_fa_cl_grid.x)), 0, _1914 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1994 = fa_cluster_texel(param);\n    return int2(int(_1994.x), int(_1994.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8503 = dot(_884_fa_ct_fwd.xyz, world_pos) + _884_fa_ct_fwd.w;\n    float _8506 = fwidth(_8503);\n    bool _8509 = _884_fa_ct_b.y > 0.5f;\n    bool _8516;\n    if (!_8509)\n    {\n        _8516 = _884_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8516 = _8509;\n    }\n    if (_8516)\n    {\n        fa_rt_slope = min(1.5f * _8506, 0.100000001490116119384765625f * _8503);\n    }\n    fa_cl_ndir = int(_884_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8531 = fa_cluster_lookup(param);\n    fa_cl_slot = _8531.x;\n    fa_cl_local = _8531.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _9768 = fa_linear_to_srgb(param);\n        c = _9768;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _9776 = fa_srgb_to_linear(param_1);\n            c = _9776;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _692;\n    if (i.front_facing)\n    {\n        _692 = i.world_normal;\n    }\n    else\n    {\n        _692 = -i.world_normal;\n    }\n    float3 _716 = normalize(i.world_tangent.xyz - (_692 * dot(_692, i.world_tangent.xyz)));\n    float3 _743 = normalize(((_716 * m.x) + ((cross(_692, _716) * i.world_tangent.w) * m.y)) + (_692 * m.z));\n    float3 _746;\n    if (i.front_facing)\n    {\n        _746 = _743;\n    }\n    else\n    {\n        _746 = -_743;\n    }\n    return _746;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param = _884_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _9930 = fa_tex_fix(param_2, param_3);\n    float4 _14529 = base_t;\n    _14529.x = _9930.x;\n    _14529.y = _9930.y;\n    _14529.z = _9930.z;\n    base_t = _14529;\n    float4 _9944 = (_14529 * _884_fa_base_color) * i.vertex_color;\n    float3 _14202 = i.world_normal;\n    float2 _14225 = 0.0f.xx;\n    if (_884_fa_maps.z > 0.5f)\n    {\n        float param_4 = _884_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _9979 = fa_tex_fix(param_6, param_7);\n        float3 m = (_9979 * 2.0f) - 1.0f.xxx;\n        bool _9986 = _884_fa_layers_f.w > 0.5f;\n        bool _9993;\n        if (_9986)\n        {\n            _9993 = _884_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _9993 = _9986;\n        }\n        if (_9993)\n        {\n            _14225 = m.xy;\n        }\n        else\n        {\n            float3 _10002 = m;\n            float2 _10004 = _10002.xy * _884_fa_maps.x;\n            float3 _14537 = _10002;\n            _14537.x = _10004.x;\n            _14537.y = _10004.y;\n            m = _14537;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _14537;\n            _14202 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param_10 = _884_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10034 = fa_tex_fix(param_12, param_13);\n    float4 _14540 = mrt;\n    _14540.x = _10034.x;\n    _14540.y = _10034.y;\n    _14540.z = _10034.z;\n    mrt = _14540;\n    float4 _10064 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w);\n    float param_14 = _884_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10064.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10075 = fa_tex_fix(param_16, param_17);\n    float param_18 = _884_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _884_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10107 = fa_tex_fix(param_20, param_21);\n    float _14207 = _884_fa_layers_a.x;\n    float _14208 = _884_fa_layers_a.y;\n    float _14211 = _884_fa_layers_a.z;\n    float _14210 = _884_fa_layers_b.w;\n    float _14213 = _884_fa_layers_c.x;\n    if (_884_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_884_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _14207 *= _10075.y;\n            _14208 *= _10075.z;\n            _14210 *= _10064.w;\n        }\n        if (_884_fa_layers_c.z > 1.5f)\n        {\n            _14211 *= mrt.x;\n            _14213 *= mrt.w;\n        }\n    }\n    Surface _14252 = { _9944.xyz, _9944.w, _14202, clamp(_884_fa_pbr.x * _10034.z, 0.0f, 1.0f), clamp(_884_fa_pbr.y * _10034.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_884_fa_maps.y * (_10075.x - 1.0f)), _884_fa_emissive.xyz + (_884_fa_model_emissive.xyz * _10107), _14207, _14208, _884_fa_layers_b.xyz, _14210, _14211, _884_fa_layers_a.w, _14213, _884_fa_layers_c.y, _884_fa_layers_d.xyz, _884_fa_tr_a.x, _884_fa_tr_a.y, _884_fa_tr_b.xyz, _884_fa_tr_a.z, _884_fa_layers_e.x, _884_fa_layers_e.y, _884_fa_layers_e.z, _884_fa_layers_f.xyz, _884_fa_layers_e.w, _14225 };\n    return _14252;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2074 = rect.zw - rect.xy;\n    float2 _2078 = _2074 * atlas;\n    float2 _2082 = ddx * _2078;\n    float2 _2086 = ddy * _2078;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2074), clamp(0.5f * log2(max(max(dot(_2082, _2082), dot(_2086, _2086)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2119 = _884_fa_counts.y < 0.5f;\n    bool _2126;\n    if (!_2119)\n    {\n        _2126 = _884_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2126 = _2119;\n    }\n    if (_2126)\n    {\n        return;\n    }\n    float3 _2132 = ddx(world_pos);\n    float3 _2135 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2139 = fa_cluster_texel(param);\n    int _2143 = int(_2139.w);\n    if (_2143 < 1)\n    {\n        return;\n    }\n    int _2153 = int(_884_fa_counts.y + 0.5f);\n    int param_1 = _2153;\n    float4 _2157 = fa_light_texel(param_1);\n    float2 _2160 = _2157.yz;\n    int _2164 = int(_2157.w);\n    int param_2 = _2153 + 1;\n    float4 _2169 = fa_light_texel(param_2);\n    float _2170 = _2169.x;\n    int _2176 = int(_884_fa_counts.w + 0.5f) - 1;\n    int _2180 = int(_2139.z);\n    float3 _2445;\n    for (int k = 0; k < _2143; k++)\n    {\n        int _2193 = _2180 + k;\n        int param_3 = _2164 + (_2193 >> 2);\n        int _2210 = (_2153 + 2) + (int(fa_light_texel(param_3)[_2193 & 3]) * 7);\n        int param_4 = _2210 + 6;\n        float4 _2215 = fa_light_texel(param_4);\n        if (((int(_2215.w + 0.5f) >> _2176) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2210;\n        float4 _2230 = fa_light_texel(param_5);\n        int param_6 = _2210 + 1;\n        float4 _2235 = fa_light_texel(param_6);\n        int param_7 = _2210 + 2;\n        float4 _2240 = fa_light_texel(param_7);\n        float3 _2243 = _2230.xyz;\n        float _2248 = dot(_2243, world_pos) + _2230.w;\n        float3 _2250 = _2235.xyz;\n        float _2255 = dot(_2250, world_pos) + _2235.w;\n        float3 _2257 = _2240.xyz;\n        float _2262 = dot(_2257, world_pos) + _2240.w;\n        bool _2267 = abs(_2248) > 0.5f;\n        bool _2275;\n        if (!_2267)\n        {\n            _2275 = abs(_2255) > 0.5f;\n        }\n        else\n        {\n            _2275 = _2267;\n        }\n        bool _2283;\n        if (!_2275)\n        {\n            _2283 = abs(_2262) > 0.5f;\n        }\n        else\n        {\n            _2283 = _2275;\n        }\n        if (_2283)\n        {\n            continue;\n        }\n        float _2298 = clamp(dot(geo_normal, normalize(_2257)) * _2215.z, 0.0f, 1.0f);\n        if (_2298 <= 0.0f)\n        {\n            continue;\n        }\n        float _2318 = (clamp((0.5f - abs(_2262)) * 10.0f, 0.0f, 1.0f) * _2298) * _2215.x;\n        float2 _2326 = float2(_2248 + 0.5f, 0.5f - _2255);\n        float2 _2336 = float2(dot(_2243, _2132), dot(_2250, _2132));\n        float2 _2346 = float2(dot(_2243, _2135), dot(_2250, _2135));\n        int param_8 = _2210 + 5;\n        float4 _2351 = fa_light_texel(param_8);\n        int param_9 = _2210 + 3;\n        float4 _2356 = fa_light_texel(param_9);\n        int param_10 = _2210 + 4;\n        float4 _2361 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2351.xyz;\n        bool _2371 = _2356.z > _2356.x;\n        if (_2371)\n        {\n            float4 param_11 = _2356;\n            float2 param_12 = _2326;\n            float2 param_13 = _2160;\n            float2 param_14 = _2336;\n            float2 param_15 = _2346;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2170 > 0.5f) && (_2170 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2397 = fa_dc_to_linear(param_16);\n                float4 _14303 = tx;\n                _14303.x = _2397.x;\n                _14303.y = _2397.y;\n                _14303.z = _2397.z;\n                tx = _14303;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2318 * tex_a) * _2351.w, 0.0f, 1.0f).xxx);\n        if (_2361.z > _2361.x)\n        {\n            float4 param_17 = _2361;\n            float2 param_18 = _2326;\n            float2 param_19 = _2160;\n            float2 param_20 = _2336;\n            float2 param_21 = _2346;\n            float4 _2441 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2170 > 1.5f)\n            {\n                float3 param_22 = _2441.xyz;\n                float3 _2451 = fa_dc_to_srgb(param_22);\n                _2445 = _2451;\n            }\n            else\n            {\n                _2445 = _2441.xyz;\n            }\n            float3 _2460 = (_2445 * 2.0f) - 1.0f.xxx;\n            float2 _2465 = _2460.xy * _2215.y;\n            float3 _2487 = (normalize(_2243) * _2465.x) + (normalize(_2250) * _2465.y);\n            float3 _2490 = normalize(normal);\n            normal = normalize(lerp(_2490, normalize((_2490 * max(_2460.z, 0.0500000007450580596923828125f)) + (_2487 - (_2490 * dot(_2490, _2487)))), clamp(_2318 * (_2371 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10436 = ix < org.x;\n    bool _10445;\n    if (!_10436)\n    {\n        _10445 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10445 = _10436;\n    }\n    bool _10453;\n    if (!_10445)\n    {\n        _10453 = iz < org.y;\n    }\n    else\n    {\n        _10453 = _10445;\n    }\n    bool _10462;\n    if (!_10453)\n    {\n        _10462 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10462 = _10453;\n    }\n    if (_10462)\n    {\n        return 0.0f;\n    }\n    int _10472 = ((ix & 31) * 32) + (iz & 31);\n    int _10477 = base + (_10472 >> 2);\n    float4 _10488 = fa_light_tex.Load(int3(int2(_10477 & 1023, _10477 >> 10), 0));\n    int _10491 = _10472 & 3;\n    float _10495;\n    if (_10491 == 0)\n    {\n        _10495 = _10488.x;\n    }\n    else\n    {\n        float _10503;\n        if (_10491 == 1)\n        {\n            _10503 = _10488.y;\n        }\n        else\n        {\n            float _10511;\n            if (_10491 == 2)\n            {\n                _10511 = _10488.z;\n            }\n            else\n            {\n                _10511 = _10488.w;\n            }\n            _10503 = _10511;\n        }\n        _10495 = _10503;\n    }\n    return float(y < (_10495 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_884_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _10541 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _10546 = _10541.xz - 0.5f.xx;\n    float2 _10549 = floor(_10546);\n    float2 _10553 = _10546 - _10549;\n    int _10557 = int(_10549.x);\n    int _10561 = int(_10549.y);\n    int _10565 = int(_884_fa_weather3.x);\n    int2 _10573 = int2(int(_884_fa_weather3.y), int(_884_fa_weather3.z));\n    int param = _10557;\n    int param_1 = _10561;\n    float _10581 = _10541.y;\n    float param_2 = _10581;\n    int param_3 = _10565;\n    int2 param_4 = _10573;\n    int _10589 = _10557 + 1;\n    int param_5 = _10589;\n    int param_6 = _10561;\n    float param_7 = _10581;\n    int param_8 = _10565;\n    int2 param_9 = _10573;\n    int _10603 = _10561 + 1;\n    int param_10 = _10557;\n    int param_11 = _10603;\n    float param_12 = _10581;\n    int param_13 = _10565;\n    int2 param_14 = _10573;\n    int param_15 = _10589;\n    int param_16 = _10603;\n    float param_17 = _10581;\n    int param_18 = _10565;\n    int2 param_19 = _10573;\n    float _10633 = _10553.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10633), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10633), _10553.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _884_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10223 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10233 = _10223 + dot(_10223, _10223.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10233.x + _10233.y) * _10233.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10247 = floor(p);\n    float2 _10250 = frac(p);\n    float2 _10258 = (_10250 * _10250) * (3.0f.xx - (_10250 * 2.0f));\n    float2 _10263 = mod(_10247, period.xx);\n    float2 _10270 = mod(_10247 + 1.0f.xx, period.xx);\n    float2 param = _10263;\n    float2 param_1 = float2(_10270.x, _10263.y);\n    float _10282 = _10258.x;\n    float2 param_2 = float2(_10263.x, _10270.y);\n    float2 param_3 = _10270;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10282), lerp(fa_hash21(param_2), fa_hash21(param_3), _10282), _10258.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10325 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10325 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10333 = xz * 3.0f;\n    float2 _10339 = mod(floor(_10333), 3840.0f.xx);\n    float2 param = _10339 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10357 = frac(_10333) - 0.5f.xx;\n    float2 param_1 = _10339 + 3.0f.xx;\n    float2 param_2 = _10339 + 29.0f.xx;\n    float2 _10375 = _10357 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10339 + 17.0f.xx;\n    float _10387 = frac((_884_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10390 = length(_10375);\n    float _10395 = _10390 - (_10387 * 0.3499999940395355224609375f);\n    return (_10375 / max(_10390, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10395 * 70.0f) * (((1.0f - _10387) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10395)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10357.x), abs(_10357.y))))) * _10325);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _10649 = clamp(_884_fa_weather.x, 0.0f, 1.0f);\n    float wet = _10649;\n    float _10653 = clamp(_884_fa_weather.y, 0.0f, 1.0f);\n    float snow = _10653;\n    float _10657 = clamp(_884_fa_weather.w, 0.0f, 1.0f);\n    float pud = _10657;\n    if (((_10649 <= 0.0f) && (_10653 <= 0.0f)) && (_10657 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _10675 = 1.0f - fa_shelter(param);\n    float _10677 = wet;\n    float _10678 = _10677 * _10675;\n    wet = _10678;\n    float _10680 = snow;\n    float _10681 = _10680 * _10675;\n    snow = _10681;\n    float _10683 = pud;\n    float _10684 = _10683 * _10675;\n    pud = _10684;\n    if (((_10678 <= 0.0f) && (_10681 <= 0.0f)) && (_10684 <= 0.0f))\n    {\n        return;\n    }\n    float3 _10699 = s.normal;\n    float _10703 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_10699).y);\n    float _10706 = s.metallic;\n    float _10708 = 1.0f - clamp(_10706, 0.0f, 1.0f);\n    float _10712 = 1.0f - _10703;\n    float _10713 = wet * _10712;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _10713) * _10708));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _10713);\n    float _10736 = (0.300000011920928955078125f * _10713) * _10708;\n    if (_10736 > s.clearcoat)\n    {\n        s.clearcoat = _10736;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _10749;\n    if (pud > 0.0f)\n    {\n        _10749 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _10749 = 0.0f;\n    }\n    if (_10749 > 0.0f)\n    {\n        float2 _10767 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _10767 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_10767 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _10800 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _10749) * _10712;\n        if (_10800 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _10800.xxx);\n            float _10815 = clamp(_884_fa_weather2.x, 0.0f, 1.0f);\n            if (_10815 > 0.0f)\n            {\n                float2 param_5 = _10767;\n                float param_6 = _10815;\n                float param_7 = fa_footprint;\n                float2 _10827 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_10827.x, 0.0f, _10827.y) * _10800);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _10800));\n            s.metallic *= (1.0f - _10800);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _10800);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _10800);\n            s.clearcoat = max(s.clearcoat, _10800);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_884_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_10703 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _10712;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _10703);\n    s.clearcoat *= _10712;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _11529 = float(3 << rootLevel);\n    float span = _11529;\n    float3 _11535 = floor(rel / _11529.xxx);\n    bool _11538 = any(bool3(_11535.x < 0.0f.xxx.x, _11535.y < 0.0f.xxx.y, _11535.z < 0.0f.xxx.z));\n    bool _11546;\n    if (!_11538)\n    {\n        _11546 = any(bool3(_11535.x >= dims.x, _11535.y >= dims.y, _11535.z >= dims.z));\n    }\n    else\n    {\n        _11546 = _11538;\n    }\n    if (_11546)\n    {\n        return 0;\n    }\n    int _11566 = int((_11535.x + (dims.x * (_11535.y + (dims.y * _11535.z)))) + 0.5f);\n    int param = base + (_11566 / 4);\n    int code = int(fa_light_texel(param)[_11566 & 3]);\n    float3 org = _11535 * span;\n    int _11584 = rootLevel + 2;\n    for (int k = 0; (k < _11584) && (code > 0); k++)\n    {\n        float _11597 = span;\n        float _11598 = _11597 * 0.5f;\n        span = _11598;\n        float3 _11600 = org;\n        float3 _11605 = step(_11600 + _11598.xxx, rel);\n        org = _11600 + (_11605 * _11598);\n        int _11623 = int(((_11605.x + (2.0f * _11605.y)) + (4.0f * _11605.z)) + 0.5f);\n        int param_1 = (base + code) + (_11623 / 4);\n        code = int(fa_light_texel(param_1)[_11623 & 3]);\n    }\n    int _11640;\n    if (code < 0)\n    {\n        _11640 = -code;\n    }\n    else\n    {\n        _11640 = 0;\n    }\n    return _11640;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _5702_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _5702_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _5663 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _5666 = _5663.x;\n    float _5668 = _5663.z;\n    float2 e = float2(_5666, _5668);\n    if (_5663.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_5668)) * ((_5666 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_5666)) * ((_5668 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _11655 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _11663 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _11671 = fa_light_texel(param_2);\n    float _11675 = max(_11655.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11683 = (fa_world_pos - _11655.xyz) / _11675.xxx;\n    int _11690 = region + int(_11671.x + 0.5f);\n    int param_3 = _11690;\n    float3 param_4 = _11683;\n    float3 param_5 = _11663.xyz;\n    int param_6 = int(_11663.w + 0.5f);\n    int _11704 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11704 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _11718 = _11683 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _11722 = _11690 + _11704;\n    int param_7 = _11722;\n    float4 _11724 = fa_light_texel(param_7);\n    bool _11728 = _11724.x < 0.0f;\n    int _11731;\n    if (_11728)\n    {\n        _11731 = min(int(_11724.y + 0.5f), 8);\n    }\n    else\n    {\n        _11731 = 1;\n    }\n    float _11745 = 0.3257350027561187744140625f * n.y;\n    float _11749 = 0.3257350027561187744140625f * n.z;\n    float _11753 = 0.3257350027561187744140625f * n.x;\n    float _11760 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11767 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11776 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11783 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11796 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _11806 = 8 + int(_11671.w);\n    int _11818;\n    float _11952;\n    float _11965;\n    float _11979;\n    for (int i = 0; i < _11731; i++)\n    {\n        if (_11728)\n        {\n            int param_8 = (_11722 + 1) + (i / 4);\n            _11818 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11818 = _11704;\n        }\n        int _11840 = _11690 + _11818;\n        int param_9 = _11840;\n        float4 _11842 = fa_light_texel(param_9);\n        int _11847 = int(_11842.x + 0.5f);\n        float _11851 = float(1 << _11847);\n        float3 spot = _11683;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_11728)\n        {\n            float3 _11860 = spot;\n            float3 _11862 = _11842.yzw;\n            float3 _11869 = clamp(_11860, _11862, _11862 + (3.0f * _11851).xxx);\n            float _11876 = 1.0f - (length(_11860 - _11869) / _11851);\n            within = _11876;\n            spot = _11869;\n            if (!(_11876 > 0.0f))\n            {\n                continue;\n            }\n            float _11886 = 1.0f - within;\n            pull = within / max(_11886 * _11886, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _11675 * _11851;\n            info.x = float(_11847);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _11909 = _11842.yzw;\n        float3 _11913 = (spot - _11909) / _11851.xxx;\n        float3 _11916 = floor(_11913);\n        float3 _11917 = clamp(_11916, 0.0f.xxx, 2.0f.xxx);\n        float3 _11922 = clamp(_11913 - _11917, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        for (int k = 0; k < _11806; k++)\n        {\n            float _11938 = float(k & 1);\n            float _11942 = float((k >> 1) & 1);\n            float _11946 = float((k >> 2) & 1);\n            if (_11938 > 0.5f)\n            {\n                _11952 = _11922.x;\n            }\n            else\n            {\n                _11952 = 1.0f - _11922.x;\n            }\n            if (_11942 > 0.5f)\n            {\n                _11965 = _11922.y;\n            }\n            else\n            {\n                _11965 = 1.0f - _11922.y;\n            }\n            if (_11946 > 0.5f)\n            {\n                _11979 = _11922.z;\n            }\n            else\n            {\n                _11979 = 1.0f - _11922.z;\n            }\n            float w = (_11952 * _11965) * _11979;\n            float3 _11993 = _11917 + float3(_11938, _11942, _11946);\n            int _12006 = int(((_11993.x + (4.0f * _11993.y)) + (16.0f * _11993.z)) + 0.5f);\n            int param_10 = (_11840 + 1) + (_12006 / 4);\n            int _12020 = int(fa_light_texel(param_10)[_12006 & 3]);\n            if (_12020 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_12020 < 0))\n            {\n                continue;\n            }\n            float2 _12047 = float2(float(_12020 % 102) * 10.0f, 1024.0f + (float(_12020 / 102) * 11.0f));\n            float2 param_11 = _12047 + float2(9.5f, 10.5f);\n            float3 _12066 = ((_11718 - (_11909 + (_11993 * _11851))) * _11675) - fa_gi_fetch(param_11).xyz;\n            float _12069 = length(_12066);\n            if (_12069 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _12078 = _12066 / _12069.xxx;\n                float _12085 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_12078, n)) * 0.5f);\n                w *= (_12085 * _12085);\n                float3 param_12 = _12078;\n                float2 param_13 = (_12047 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                float4 _12102 = fa_gi_fetch(param_13);\n                float _12109 = min(_12069 / _11671.y, 1.0f);\n                float _12112 = _12102.x;\n                if (_12109 > _12112)\n                {\n                    float _12125 = max(_12102.y - (_12112 * _12112), 0.0f);\n                    float _12130 = _12109 - _12112;\n                    float _12139 = _12125 / max(_12125 + (_12130 * _12130), 9.9999999600419720025001879548654e-13f);\n                    w *= ((_12139 * _12139) * _12139);\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _12047 + float2(0.5f, 10.5f);\n            float2 param_15 = _12047 + float2(1.5f, 10.5f);\n            float2 param_16 = _12047 + float2(2.5f, 10.5f);\n            float2 param_17 = _12047 + float2(3.5f, 10.5f);\n            float2 param_18 = _12047 + float2(4.5f, 10.5f);\n            float2 param_19 = _12047 + float2(5.5f, 10.5f);\n            float2 param_20 = _12047 + float2(6.5f, 10.5f);\n            float2 param_21 = _12047 + float2(7.5f, 10.5f);\n            float2 param_22 = _12047 + float2(8.5f, 10.5f);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_15).xyz * _11745)) + (fa_gi_fetch(param_16).xyz * _11749)) + (fa_gi_fetch(param_17).xyz * _11753)) + (fa_gi_fetch(param_18).xyz * _11760)) + (fa_gi_fetch(param_19).xyz * _11767)) + (fa_gi_fetch(param_20).xyz * _11776)) + (fa_gi_fetch(param_21).xyz * _11783)) + (fa_gi_fetch(param_22).xyz * _11796)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _12247 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_12247 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_12247 / total));\n        weights += _12247;\n        if ((!_11728) || (_12247 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11916, 1.0f.xxx), 2.0f);\n        }\n        if (_11728 && (_12247 > strongest))\n        {\n            strongest = _12247;\n            spacing = _11675 * _11851;\n            info.x = float(_11847);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _11671.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _12325 = int(_884_fa_gi_px.y + 0.5f);\n    int _12330 = int(_884_fa_gi_px.z + 0.5f);\n    int used = 0;\n    float param_4;\n    float3 param_5;\n    float spacings[8];\n    float4 found[8];\n    for (int i = 0; (i < _12330) && (i < 8); i++)\n    {\n        int param = _12325;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _12357 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_12357.w > 0.0f))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _12397 = j - 1;\n            found[j] = found[_12397];\n            spacings[j] = spacings[_12397];\n            at = _12397;\n        }\n        found[at] = _12357;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    for (int k = 0; k < used; k++)\n    {\n        float _12442 = left * found[k].w;\n        bool _12445 = !(left > 0.001000000047497451305389404296875f);\n        bool _12452;\n        if (!_12445)\n        {\n            _12452 = !(_12442 > 0.0f);\n        }\n        else\n        {\n            _12452 = _12445;\n        }\n        if (_12452)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _12442);\n        left -= _12442;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0f - left;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6483 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6491 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6494 = int(_6483);\n    int _6497 = int(_6491);\n    float _6507 = _6491 - float(_6497);\n    int _6562 = (_6494 * 9) + _6497;\n    int _6582 = ((_6494 + 1) * 9) + _6497;\n    return lerp(lerp(_6558[_6562], _6558[_6562 + 1], _6507), lerp(_6558[_6582], _6558[_6582 + 1], _6507), _6483 - float(_6494));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _14111 = false;\n    float _14112 = 1.0f;\n    float _14113 = 1.0f;\n    float _14114 = 1.0f;\n    float _14115 = 0.0f;\n    float _14116 = 0.0f;\n    float _14117 = 0.0f;\n    float _14118 = 0.0f;\n    float _14120 = 1.0f;\n    bool _14121 = false;\n    float3 _14122 = 0.0f.xxx;\n    float _14123 = 1.0f;\n    float _14124 = 1.0f;\n    float _14125 = 1.0f;\n    float _14126 = 0.0f;\n    float _14127 = 0.0f;\n    float3 _14128 = float3(1.0f, 0.0f, 0.0f);\n    float3 _14129 = float3(0.0f, 0.0f, 1.0f);\n    float _14130 = 1.0f;\n    float _14131 = 1.0f;\n    bool _14132 = false;\n    float _14133 = 0.0f;\n    float3 _14134 = float3(1.0f, 0.0f, 0.0f);\n    float _14135 = 0.0f;\n    float _14136 = 0.0f;\n    float3 _14137 = 1.0f.xxx;\n    float _14138 = 0.0f;\n    float _6641 = clamp(s.specular, 0.0f, 1.0f);\n    float _6645 = clamp(s.ior, 1.0f, 3.0f);\n    bool _6650 = (_6641 != 1.0f) || (_6645 != 1.5f);\n    bool _6658;\n    if (!_6650)\n    {\n        _6658 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _6658 = _6650;\n    }\n    if (_6658)\n    {\n        float _6666 = (_6645 - 1.0f) / (_6645 + 1.0f);\n        f0 = lerp(min((_6666 * _6666).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _6641, s.albedo, metallic.xxx);\n        _14112 = lerp(_6641, 1.0f, metallic);\n        _14111 = true;\n    }\n    float _6693 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_6693 > 0.0f)\n    {\n        float _6701 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _14115 = _6693;\n        _14116 = _6701;\n        float _6708 = _6701 * _6701;\n        _14117 = _6708;\n        _14118 = _6708 * _6708;\n        float _6720 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _14120 = _6720;\n        _14113 = 1.0f - (_6693 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _6720, 0.0f, 1.0f), 5.0f))));\n        _14111 = true;\n    }\n    float3 _6739 = max(s.sheen_color, 0.0f.xxx);\n    float _6748 = max(_6739.x, max(_6739.y, _6739.z));\n    if (_6748 > 0.0f)\n    {\n        float _6756 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _14121 = true;\n        _14122 = _6739;\n        _14123 = _6756;\n        _14124 = _6756 * _6756;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _6756;\n        float _6773 = fa_sheen_albedo(param, param_1);\n        _14126 = _6773;\n        _14125 = 1.0f - min(_6748 * _6773, 1.0f);\n        _14111 = true;\n    }\n    _14114 = _14113 * _14125;\n    float _6792 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_6792 != 0.0f)\n    {\n        float3 _6807 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _6807;\n        if (dot(_6807, _6807) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6819 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_6819.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6819.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6819.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6823 = t;\n        float3 _6824 = normalize(_6823);\n        t = _6824;\n        float3 _6849 = normalize((_6824 * cos(s.anisotropy_rotation)) + ((cross(n, _6824) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _14128 = _6849;\n        _14129 = cross(n, _6849);\n        float _6859 = roughness * roughness;\n        float _6865 = lerp(_6859, 1.0f, _6792 * _6792);\n        bool _6867 = _6792 > 0.0f;\n        _14130 = _6867 ? _6865 : _6859;\n        _14131 = _6867 ? _6859 : _6865;\n        _14127 = _6792;\n        _14111 = true;\n    }\n    float _6884 = clamp(s.hair, 0.0f, 1.0f);\n    if (_6884 > 0.0f)\n    {\n        float3 _6899 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _6899;\n        if (dot(_6899, _6899) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _6910 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_6910.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _6910.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _6910.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _6914 = t_1;\n        float3 _6915 = normalize(_6914);\n        t_1 = _6915;\n        float3 _6924 = cross(n, _6915) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _14134 = normalize((t_1 * s.hair_flow.x) + (_6924 * s.hair_flow.y));\n        }\n        else\n        {\n            _14134 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6924 * sin(s.anisotropy_rotation)));\n        }\n        _14132 = true;\n        _14133 = _6884;\n        _14135 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _14136 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _14137 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _14138 = clamp(s.hair_wrap, 0.0f, 1.0f) * _6884;\n        _14111 = true;\n    }\n    FaLayers _14167 = { _14111, _14112, _14113, _14114, _14115, _14116, _14117, _14118, i.world_normal, _14120, _14121, _14122, _14123, _14124, _14125, _14126, _14127, _14128, _14129, _14130, _14131, _14132, _14133, _14134, _14135, _14136, _14137, _14138 };\n    return _14167;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_884_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _5643 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _5643;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_884_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6295 = (1.0f - _884_fa_rpa_tile.w) - _884_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6300 = _884_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6295 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6300)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _884_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6295;\n            }\n        }\n        else\n        {\n            amb = _884_fa_ambient.xyz * _6295;\n        }\n    }\n    bool _6350 = _884_fa_rpa_tile.w > 0.0f;\n    if (_6350)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _884_fa_rpa_tile.xy;\n            float param_4 = _884_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _884_fa_rpa_tile.w);\n        }\n    }\n    bool _6381 = _884_fa_rpb_tile.w > 0.0f;\n    if (_6381)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _884_fa_rpb_tile.xy;\n            float param_7 = _884_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _884_fa_rpb_tile.w);\n        }\n    }\n    if ((_6300 || _6350) || _6381)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _10915 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _10920 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _10925 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _10930 = fa_light_texel(param_3);\n    bool _10933 = _10930.z < 0.5f;\n    bool _10941;\n    if (!_10933)\n    {\n        _10941 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _10941 = _10933;\n    }\n    if (_10941)\n    {\n        return 0.0f.xxx;\n    }\n    float _10948 = max(_10915.w, 9.9999997473787516355514526367188e-05f);\n    float3 _10951 = _10920.xyz;\n    float3 _10955 = _10915.xyz;\n    float3 _10959 = (fa_world_pos - _10955) / _10948.xxx;\n    float3 _10968 = min(_10959 + 0.5f.xxx, (_10951 - 0.5f.xxx) - _10959);\n    float _10977 = min(_10968.x, min(_10968.y, _10968.z));\n    if (!(_10977 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _10992 = _10951 - 1.0f.xxx;\n    float3 _10993 = clamp(_10959, 0.0f.xxx, _10992);\n    float3 _11001 = min(floor(_10993), max(_10951 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11005 = _10993 - _11001;\n    float3 _11016 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _10948));\n    int _11021 = int(_10925.y + 0.5f);\n    float _11026 = 0.3257350027561187744140625f * n.y;\n    float _11030 = 0.3257350027561187744140625f * n.z;\n    float _11034 = 0.3257350027561187744140625f * n.x;\n    float _11041 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11048 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11057 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11064 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11077 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11084 = 8 + int(_10930.w);\n    float _11111;\n    float _11124;\n    float _11138;\n    for (int k = 0; k < _11084; k++)\n    {\n        float _11097 = float(k & 1);\n        float _11101 = float((k >> 1) & 1);\n        float _11105 = float((k >> 2) & 1);\n        if (_11097 > 0.5f)\n        {\n            _11111 = _11005.x;\n        }\n        else\n        {\n            _11111 = 1.0f - _11005.x;\n        }\n        if (_11101 > 0.5f)\n        {\n            _11124 = _11005.y;\n        }\n        else\n        {\n            _11124 = 1.0f - _11005.y;\n        }\n        if (_11105 > 0.5f)\n        {\n            _11138 = _11005.z;\n        }\n        else\n        {\n            _11138 = 1.0f - _11005.z;\n        }\n        float _11148 = (_11111 * _11124) * _11138;\n        if (!(_11148 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11161 = min(_11001 + float3(_11097, _11101, _11105), _10992);\n        int _11181 = int(((_10925.x + _11161.x) + (_10920.x * (_11161.y + (_10920.y * _11161.z)))) + 0.5f);\n        float2 _11195 = float2(float(_11181 % _11021) * 10.0f, 1024.0f + (float(_11181 / _11021) * 11.0f));\n        float2 param_4 = _11195 + float2(9.5f, 10.5f);\n        float4 _11203 = fa_gi_fetch(param_4);\n        bool _11206 = _11203.y < 0.5f;\n        bool _11215;\n        if (!_11206)\n        {\n            _11215 = _11203.x > _10930.y;\n        }\n        else\n        {\n            _11215 = _11206;\n        }\n        if (_11215)\n        {\n            continue;\n        }\n        float3 _11227 = _11016 - (_10955 + (_11161 * _10948));\n        float _11230 = length(_11227);\n        float3 _11236 = _11227 / max(_11230, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11246 = max(9.9999997473787516355514526367188e-05f, (dot(-_11236, n) + 1.0f) * 0.5f);\n        float w = _11148 * (_11246 * _11246);\n        float3 param_5 = _11236;\n        float2 param_6 = (_11195 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11265 = fa_gi_fetch(param_6);\n        float _11272 = _11230 / max(_10925.z, 9.9999997473787516355514526367188e-05f);\n        float _11275 = _11265.x;\n        if (_11272 > _11275)\n        {\n            float _11288 = max(_11265.y - (_11275 * _11275), 0.0f);\n            float _11293 = _11272 - _11275;\n            float _11302 = _11288 / max(_11288 + (_11293 * _11293), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11302 * _11302) * _11302);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11195 + float2(0.5f, 10.5f);\n        float2 param_8 = _11195 + float2(1.5f, 10.5f);\n        float2 param_9 = _11195 + float2(2.5f, 10.5f);\n        float2 param_10 = _11195 + float2(3.5f, 10.5f);\n        float2 param_11 = _11195 + float2(4.5f, 10.5f);\n        float2 param_12 = _11195 + float2(5.5f, 10.5f);\n        float2 param_13 = _11195 + float2(6.5f, 10.5f);\n        float2 param_14 = _11195 + float2(7.5f, 10.5f);\n        float2 param_15 = _11195 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11026)) + (fa_gi_fetch(param_9).xyz * _11030)) + (fa_gi_fetch(param_10).xyz * _11034)) + (fa_gi_fetch(param_11).xyz * _11041)) + (fa_gi_fetch(param_12).xyz * _11048)) + (fa_gi_fetch(param_13).xyz * _11057)) + (fa_gi_fetch(param_14).xyz * _11064)) + (fa_gi_fetch(param_15).xyz * _11077)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_10977 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11426;\n    if (_884_fa_gi.z > 0.5f)\n    {\n        _11426 = _10930.x;\n    }\n    else\n    {\n        _11426 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_10925.w * _11426);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _11446 = _884_fa_stereo_px.x > 0.0f;\n    bool _11454;\n    if (_11446)\n    {\n        _11454 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _11454 = _11446;\n    }\n    float4 _11455;\n    if (_11454)\n    {\n        _11455 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _11455 = _884_fa_camera_pos;\n    }\n    float3 _11467 = normalize(_11455.xyz - fa_world_pos);\n    int _11472 = int(_884_fa_gi.x + 0.5f);\n    int _11477 = int(_884_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11477) && (k < 8); k++)\n    {\n        int param = _11472 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11467;\n        float3 _11502 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11507 = param_3 * left;\n        acc += (_11502 * _11507);\n        left -= _11507;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _12579 = 1.0f - fa_pv_cover;\n    float left = _12579;\n    if ((_884_fa_gi.y > 0.5f) && (_12579 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _12594 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12594;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_884_fa_gi_px.x > 0.5f)\n    {\n        float4 _12635 = float4(fa_world_pos, 1.0f);\n        float2 _12654 = float2(dot(_884_fa_ct_vpx, _12635), dot(_884_fa_ct_vpy, _12635)) / max(dot(_884_fa_ct_vpw, _12635), 9.9999997473787516355514526367188e-05f).xx;\n        float _12663;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _12663 = (_12654.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12663 = 0.5f - (_12654.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_12654.x * 0.5f) + 0.5f, _12663) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_884_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _884_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_884_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_884_fa_cl_info.x) + int(_884_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_884_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8471;\n    if (fa_lm.z > 0.5f)\n    {\n        _8471 = 0.0f;\n    }\n    else\n    {\n        _8471 = (1.0f - clamp(_884_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8484 = _8471 < 1.0f;\n    bool _8490;\n    if (_8484)\n    {\n        int param = li;\n        _8490 = fa_light_baked(param);\n    }\n    else\n    {\n        _8490 = _8484;\n    }\n    return _8490 ? _8471 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _8745 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _8751;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _8751 = normalize(_8745);\n    }\n    else\n    {\n        _8751 = normalize(_8745 - world_pos);\n    }\n    float3 _8766;\n    if (dot(gn, _8751) < 0.0f)\n    {\n        _8766 = -gn;\n    }\n    else\n    {\n        _8766 = gn;\n    }\n    return _8766;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _952_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _952_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1071 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1084 = (c - (ru * hx)) - p;\n        float3 _1090 = ru * (2.0f * hx);\n        float _1096 = max(dot(_1090, _1090), 9.9999999392252902907785028219223e-09f);\n        float _1100 = dot(_1084, _1090);\n        float t = clamp((-_1100) / _1096, 0.0f, 1.0f);\n        if (_1071)\n        {\n            float _1115 = dot(r, _1090);\n            float _1121 = _1096 - (_1115 * _1115);\n            if (abs(_1121) > (9.9999997473787516355514526367188e-06f * _1096))\n            {\n                t = clamp(((dot(r, _1084) * _1115) - _1100) / _1121, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1084) + (_1090 * t);\n    }\n    float3 q = p;\n    float _1153 = dot(r, axis);\n    bool _1161;\n    if (_1071)\n    {\n        _1161 = abs(_1153) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1161 = _1071;\n    }\n    if (_1161)\n    {\n        float _1171 = dot(c - p, axis) / _1153;\n        if (_1171 > 0.0f)\n        {\n            q = p + (r * _1171);\n        }\n    }\n    float3 _1184 = q - c;\n    float2 xy = float2(dot(_1184, ru), dot(_1184, uu));\n    if (shape > 0.5f)\n    {\n        float _1199 = length(xy);\n        if (_1199 > hx)\n        {\n            xy *= (hx / _1199);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _758 = abs(d);\n    float _760 = _758.x;\n    float _762 = _758.y;\n    bool _763 = _760 >= _762;\n    bool _771;\n    if (_763)\n    {\n        _771 = _760 >= _758.z;\n    }\n    else\n    {\n        _771 = _763;\n    }\n    int _772;\n    if (_771)\n    {\n        _772 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _786;\n        if (_762 >= _758.z)\n        {\n            _786 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _786 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _772 = _786;\n    }\n    return _772;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _991 = dot(d, right);\n    float _995 = dot(d, up);\n    float _1006;\n    if (((_991 * _991) + (_995 * _995)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1006 = atan2(_995, _991) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1006 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1006 - floor(_1006)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1237 = fa_light_base(param);\n    bool _1241 = _884_fa_ambient.w > 4.5f;\n    int param_1 = _1237;\n    float4 _1245 = fa_light_texel(param_1);\n    int param_2 = _1237 + 1;\n    float4 _1250 = fa_light_texel(param_2);\n    float _1253 = _1250.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1264 = _1241 && (_1253 > 2.5f);\n    fa_light_is_area = _1264;\n    bool _1266 = _1253 < 0.5f;\n    float3 l;\n    if (_1266)\n    {\n        l = normalize(_1245.xyz);\n        if (_1241)\n        {\n            int param_3 = _1237 + 6;\n            float4 _1280 = fa_light_texel(param_3);\n            if (_1280.z > 0.5f)\n            {\n                int param_4 = _1237 + 4;\n                float4 _1290 = fa_light_texel(param_4);\n                int param_5 = _1237 + 5;\n                float4 _1295 = fa_light_texel(param_5);\n                float2 param_6 = _1280.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1290.xyz) * _1290.w, (-dot(world_pos, _1295.xyz)) * _1295.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1325 = _1245.xyz;\n        float3 _1327 = _1325 - world_pos;\n        float3 to_light = _1327;\n        float _1330 = length(_1327);\n        float reach = _1330;\n        bool front = true;\n        if (_1264)\n        {\n            int param_8 = _1237 + 7;\n            reach = max(_1330 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1237 + 4;\n            float4 _1354 = fa_light_texel(param_9);\n            int param_10 = _1237 + 5;\n            float4 _1359 = fa_light_texel(param_10);\n            int param_11 = _1237 + 6;\n            float4 _1364 = fa_light_texel(param_11);\n            float _1365 = _1364.w;\n            int param_12 = _1237 + 2;\n            float3 _1372 = normalize(fa_light_texel(param_12).xyz);\n            bool _1374 = _1365 > 1.5f;\n            bool _1382;\n            if (!_1374)\n            {\n                _1382 = dot(_1372, to_light) < 0.0f;\n            }\n            else\n            {\n                _1382 = _1374;\n            }\n            front = _1382;\n            float3 r = 0.0f.xxx;\n            bool _1388 = _884_fa_stereo_px.x > 0.0f;\n            bool _1399;\n            if (_1388)\n            {\n                _1399 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n            }\n            else\n            {\n                _1399 = _1388;\n            }\n            float4 _1400;\n            if (_1399)\n            {\n                _1400 = _884_fa_camera_pos_r;\n            }\n            else\n            {\n                _1400 = _884_fa_camera_pos;\n            }\n            float3 _1413 = _1400.xyz - world_pos;\n            bool _1417 = dot(n, n) > 0.5f;\n            bool _1425;\n            if (_1417)\n            {\n                _1425 = dot(_1413, _1413) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1425 = _1417;\n            }\n            if (_1425)\n            {\n                r = reflect(-normalize(_1413), normalize(n));\n            }\n            float3 param_13 = _1325;\n            float3 param_14 = _1372;\n            float3 param_15 = _1354.xyz;\n            float3 param_16 = _1359.xyz;\n            float param_17 = _1354.w;\n            float param_18 = _1359.w;\n            float param_19 = _1365;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1461 = length(to_light);\n        dist = _1461;\n        l = to_light / max(_1461, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1475 = reach / max(_1245.w, 0.001000000047497451305389404296875f);\n        float _1481 = clamp(1.0f - (_1475 * _1475), 0.0f, 1.0f);\n        float _1483;\n        if (front)\n        {\n            _1483 = _1481 * _1481;\n        }\n        else\n        {\n            _1483 = 0.0f;\n        }\n        atten = _1483;\n        bool _1494 = _1253 < 2.5f;\n        if ((_1253 > 1.5f) && _1494)\n        {\n            int param_22 = _1237 + 2;\n            float4 _1502 = fa_light_texel(param_22);\n            float _1512 = _1502.w;\n            int param_23 = _1237 + 3;\n            float4 _1517 = fa_light_texel(param_23);\n            float _1518 = _1517.x;\n            float cos_inner = _1518;\n            if (_1518 > 1.5f)\n            {\n                cos_inner = lerp(_1512, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1512, cos_inner, dot(-l, normalize(_1502.xyz)));\n        }\n        if (_1241 && (_1253 < 1.5f))\n        {\n            int param_24 = _1237 + 6;\n            float4 _1542 = fa_light_texel(param_24);\n            if (_1542.z > 0.5f)\n            {\n                float3 _1550 = -to_light;\n                int param_25 = _1237 + 4;\n                int param_26 = _1237 + 5;\n                float3 _1564 = fa_light_texel(param_25).xyz;\n                float3 _1568 = fa_light_texel(param_26).xyz;\n                float3 _1577 = float3(dot(_1550, _1564), dot(_1550, _1568), dot(_1550, cross(_1564, _1568)));\n                float3 param_27 = _1577;\n                int _1581 = fa_cube_face(param_27);\n                int param_28 = _1581;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1608 = float2(dot(_1577, cross(param_29, param_30)), dot(_1577, param_30)) / max(dot(_1577, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1612 = _1581 / 3;\n                float2 param_31 = _1542.xy + (float2(float(_1581 - (_1612 * 3)), float(_1612)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1608.x), 0.5f - (0.5f * _1608.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1237 + 7;\n            float4 _1642 = fa_light_texel(param_33);\n            if (_1642.z > 0.5f)\n            {\n                int param_34 = _1237 + 2;\n                int param_35 = _1237 + 4;\n                int param_36 = _1237 + 5;\n                float2 param_37 = _1642.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1241 && _1494)\n            {\n                int param_42 = _1237 + 6;\n                float4 _1689 = fa_light_texel(param_42);\n                int param_43 = _1237 + 7;\n                float4 _1694 = fa_light_texel(param_43);\n                bool _1697 = _1689.z > 0.5f;\n                bool _1704;\n                if (!_1697)\n                {\n                    _1704 = _1694.z > 0.5f;\n                }\n                else\n                {\n                    _1704 = _1697;\n                }\n                if (_1704)\n                {\n                    int param_44 = _1237 + 2;\n                    float4 _1711 = fa_light_texel(param_44);\n                    float3 _1715 = normalize(_1711.xyz);\n                    int param_45 = _1237 + 4;\n                    float4 _1720 = fa_light_texel(param_45);\n                    int param_46 = _1237 + 5;\n                    float4 _1725 = fa_light_texel(param_46);\n                    if (_1697)\n                    {\n                        float3 _1733 = -to_light;\n                        float _1740 = _1711.w;\n                        float _1756 = 0.5f / max(dot(_1733, _1715) * (sqrt(max(1.0f - (_1740 * _1740), 0.0f)) / max(_1740, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1689.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1733, _1720.xyz) * _1756), 0.5f - (dot(_1733, _1725.xyz) * _1756));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1694.z > 0.5f)\n                    {\n                        float2 param_49 = _1694.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1715;\n                        float3 param_52 = _1720.xyz;\n                        float3 param_53 = _1725.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _14099 = _1250.xyz * atten;\n    if (_1241)\n    {\n        _14099 *= fa_light_tint;\n    }\n    int _1825;\n    if (_1266)\n    {\n        _1825 = 0;\n    }\n    else\n    {\n        _1825 = ((_1253 > 1.5f) && (_1253 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _14110 = { l, _14099, atten, 1.0f, dist, _1825 };\n    return _14110;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2569;\n    if (i == 0)\n    {\n        _2569 = _2581_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2587;\n        if (i == 1)\n        {\n            _2587 = _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2595;\n            if (i == 2)\n            {\n                _2595 = _2581_fa_shadow_split.z;\n            }\n            else\n            {\n                _2595 = _2581_fa_shadow_split.w;\n            }\n            _2587 = _2595;\n        }\n        _2569 = _2587;\n    }\n    return _2569;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2581_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3038 = fa_vsm_texel(param);\n    int _3041 = entry & 3;\n    float _3044;\n    if (_3041 == 0)\n    {\n        _3044 = _3038.x;\n    }\n    else\n    {\n        float _3052;\n        if (_3041 == 1)\n        {\n            _3052 = _3038.y;\n        }\n        else\n        {\n            float _3060;\n            if (_3041 == 2)\n            {\n                _3060 = _3038.z;\n            }\n            else\n            {\n                _3060 = _3038.w;\n            }\n            _3052 = _3060;\n        }\n        _3044 = _3052;\n    }\n    return _3044;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3087 = 0.125f * exp2(float(level));\n    float _3093 = exp2(float(got - level));\n    float _3116 = _3087 * _3093;\n    return float4(_2581_fa_vsm_win[got].xy + (floor((page + floor(((_2581_fa_vsm_win[level].xy - _2581_fa_vsm_win[got].xy) / _3087.xx) + 0.5f.xx)) / _3093.xx) * _3116), _3116, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3135 = 0.125f * exp2(float(level));\n    float2 _3144 = floor((at - _2581_fa_vsm_win[level].xy) / _3135.xx);\n    float _3146 = _3144.x;\n    bool _3147 = _3146 < 0.0f;\n    bool _3154;\n    if (!_3147)\n    {\n        _3154 = _3144.y < 0.0f;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    bool _3161;\n    if (!_3154)\n    {\n        _3161 = _3146 >= 64.0f;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    bool _3168;\n    if (!_3161)\n    {\n        _3168 = _3144.y >= 64.0f;\n    }\n    else\n    {\n        _3168 = _3161;\n    }\n    if (_3168)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3184 = (int2(_2581_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3144)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3184.y * 64) + _3184.x;\n    float _3196 = fa_vsm_entry(param, param_1);\n    if (_3196 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3208 = (int(_3196 + 0.5f) >> 14) & 15;\n    if (_3208 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3208;\n        float2 param_4 = _3144;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3196);\n    }\n    return float4(_2581_fa_vsm_win[level].xy + (_3144 * _3135), _3135, _3196);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3245 = int(found.w + 0.5f);\n    int _3253 = (_3245 & 16383) - 1;\n    int _3259 = int(_2581_fa_vsm_az.w + 0.5f);\n    float _3263 = found.z * 0.0078125f;\n    float _3268;\n    if (_2581_fa_shadow_bias.y > 0.0f)\n    {\n        _3268 = _2581_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3268 = found.z * 0.01171875f;\n    }\n    float _3281 = _3268 * b.z;\n    int _3307 = _3253 / _3259;\n    float2 _3318 = float2(float(_3253 - (_3307 * _3259)), float(_3307)) * 136.0f;\n    uv = ((_3318 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3281)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2581_fa_vsm_atlas.xy;\n    rect = float4((_3318 + 0.5f.xx) / _2581_fa_vsm_atlas.xy, (_3318 + 135.5f.xx) / _2581_fa_vsm_atlas.xy);\n    float _3352 = max(_2581_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3357;\n    if (_2581_fa_shadow_bias.x > 0.0f)\n    {\n        _3357 = _2581_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3357 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3281)) - _2581_fa_vsm_ax.w) * _2581_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3357 * (1.0f + (0.5f * b.w))) / _3352), _3263, _3352, ((_3263 * min(b.w, 3.0f)) * 0.5f) / _3352);\n    fa_vsm_fresh = float(_3245 >> 18);\n    return (_3245 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2885 = max(_2581_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2890 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2896 = sqrt(1.0f - (_2890 * _2890));\n    float _2904 = min(_2896 / max(_2890, 0.20000000298023223876953125f), 4.0f);\n    float _2909;\n    if (_2581_fa_shadow_bias.y > 0.0f)\n    {\n        _2909 = _2581_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2909 = 1.5f * _2581_fa_shadow_info[ci].x;\n    }\n    float4 _2934 = mul(float4(world + (n * (_2909 * _2896)), 1.0f), _2581_fa_shadow_mat[ci]);\n    rect = _2581_fa_shadow_rect[ci];\n    uv = _2934.xy;\n    z = 0.0f.xxxx;\n    float _2942 = _2934.x;\n    bool _2945 = _2942 < rect.x;\n    bool _2954;\n    if (!_2945)\n    {\n        _2954 = _2942 > rect.z;\n    }\n    else\n    {\n        _2954 = _2945;\n    }\n    bool _2963;\n    if (!_2954)\n    {\n        _2963 = _2934.y < rect.y;\n    }\n    else\n    {\n        _2963 = _2954;\n    }\n    bool _2972;\n    if (!_2963)\n    {\n        _2972 = _2934.y > rect.w;\n    }\n    else\n    {\n        _2972 = _2963;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2934.z > 1.0f;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    if (_2979)\n    {\n        return false;\n    }\n    float _2988;\n    if (_2581_fa_shadow_bias.x > 0.0f)\n    {\n        _2988 = _2581_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2988 = 1.5f * _2581_fa_shadow_info[ci].x;\n    }\n    z = float4(_2934.z - ((_2988 * (1.0f + (0.5f * _2904))) / _2885), _2581_fa_shadow_info[ci].x, _2885, ((_2581_fa_shadow_info[ci].x * min(_2904, 3.0f)) * 0.5f) / _2885);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2628 = fa_shadow_depth(param, param_1);\n    float _2632;\n    if (conv.x < 0.5f)\n    {\n        _2632 = _2628;\n    }\n    else\n    {\n        _2632 = (conv.y * conv.z) / (conv.z - (_2628 * (conv.z - conv.y)));\n    }\n    return _2632;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2530;\n    if (gl_FragCoord.x >= _884_fa_stereo_px.x)\n    {\n        _2530 = _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _2530 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2530, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2678 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2684 = float2(cos(_2678), sin(_2678));\n    float2 dir = _2684;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2693;\n        if (k < 0.0f)\n        {\n            _2693 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2693 = k;\n        }\n        float _2716 = clamp((_2693 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2734 = sqrt((float(i) + 0.5f) * 0.0625f) * _2716;\n            float2 param_3 = uv + (dir * (_2581_fa_shadow_bias.zw * _2734));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2748 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2748 < (zr - (_2734 * plane)))\n            {\n                sum += _2748;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2776 = sum / cnt;\n        float _2786;\n        if (k < 0.0f)\n        {\n            _2786 = (-k) / max(_2776, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2786 = k;\n        }\n        fa_shadow_want = ((max(zr - _2776, 0.0f) * unit) * _2786) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2684;\n    }\n    float lit = 0.0f;\n    int _2820 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2820; i_1++)\n    {\n        float _2839 = sqrt((float(i_1) + 0.5f) / float(_2820)) * radius;\n        float2 param_7 = uv + (dir * (_2581_fa_shadow_bias.zw * _2839));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2839 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2820);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_884_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4341 = int(_2581_fa_shadow_cfg.x + 0.5f);\n    if (_4341 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4350 = _2581_fa_shadow_lcfg.y > 0.5f;\n    float _4360 = dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz);\n    float _4363;\n    if (_4350)\n    {\n        _4363 = _2581_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4341 - 1;\n        _4363 = fa_shadow_split_at(param);\n    }\n    if (_4360 > _4363)\n    {\n        return 1.0f;\n    }\n    int _4385 = int(_2581_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4350)\n    {\n        int _4402 = int(_2581_fa_vsm_sel.w + 0.5f);\n        float _4417 = log2(max(((_2581_fa_vsm_sel.x * _4360) + _2581_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2581_fa_vsm_sel.z;\n        int _4422 = clamp(int(floor(_4417)), 0, _4402);\n        own = _4422;\n        if (((_2581_fa_shadow_cfg.y > 0.0f) && (_4417 > 0.0f)) && (_4422 < _4402))\n        {\n            t = clamp((frac(_4417) - (1.0f - _2581_fa_shadow_cfg.y)) / _2581_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4447 = (_4385 == 2) && (own < _4402);\n        wide = _4447;\n        int _4449;\n        if (_4447)\n        {\n            _4449 = min((own + 2), _4402);\n        }\n        else\n        {\n            _4449 = own;\n        }\n        m = _4449;\n        end = _4402 + 1;\n        tries = _4402 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4465 = _4341 > 1;\n        bool _4472;\n        if (_4465)\n        {\n            _4472 = _4360 > _2581_fa_shadow_split.x;\n        }\n        else\n        {\n            _4472 = _4465;\n        }\n        if (_4472)\n        {\n            m = 1;\n        }\n        bool _4476 = _4341 > 2;\n        bool _4483;\n        if (_4476)\n        {\n            _4483 = _4360 > _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            _4483 = _4476;\n        }\n        if (_4483)\n        {\n            m = 2;\n        }\n        bool _4487 = _4341 > 3;\n        bool _4494;\n        if (_4487)\n        {\n            _4494 = _4360 > _2581_fa_shadow_split.z;\n        }\n        else\n        {\n            _4494 = _4487;\n        }\n        if (_4494)\n        {\n            m = 3;\n        }\n        int _4498 = min(_4341, 4);\n        end = _4498;\n        tries = _4498;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4350)\n    {\n        pa = float4(dot(world, _2581_fa_vsm_ax.xyz), dot(world, _2581_fa_vsm_ay.xyz), dot(n, _2581_fa_vsm_ax.xyz), dot(n, _2581_fa_vsm_ay.xyz));\n        float _4534 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4540 = sqrt(1.0f - (_4534 * _4534));\n        pb = float4(dot(world, _2581_fa_vsm_az.xyz), dot(n, _2581_fa_vsm_az.xyz), _4540, min(_4540 / max(_4534, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4633;\n    int _4704;\n    float _4732;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4350)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4587 = fa_vsm_page_at(param_1, param_2);\n            float _4589 = _4587.w;\n            bool _4590 = _4589 >= 0.0f;\n            has = _4590;\n            none = (_4589 > (-1.5f)) && (!_4590);\n            if (_4590)\n            {\n                float4 param_3 = _4587;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4610 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4610;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4626 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4626;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4633 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4633 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4385;\n            float param_25 = _2581_fa_shadow_cfg.w;\n            float param_26 = _4633;\n            float _4675 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4675;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4704 = end;\n            }\n            else\n            {\n                _4704 = m + 1;\n            }\n            m = _4704;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4350)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2581_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4732 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4732 = _2581_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4751 = _2581_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4732, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4360 - (fa_shadow_split_at(param_29) - _4751)) / _4751, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4350)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4350)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4800 = max(_2581_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2581_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4360 - (_2581_fa_shadow_split.x - _4800)) / _4800, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4821;\n        if ((found + 1) < _4341)\n        {\n            _4821 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4821 = 1.0f;\n        }\n        s = lerp(s, _4821, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    bool _4993 = _884_fa_ct_b.y > 0.5f;\n    bool _4999;\n    if (_4993)\n    {\n        _4999 = _884_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4999 = _4993;\n    }\n    if (_4999)\n    {\n        float _5013 = dot(_884_fa_ct_fwd.xyz, fa_world_pos) + _884_fa_ct_fwd.w;\n        float4 _5021 = float4(fa_world_pos, 1.0f);\n        float _5027 = dot(_884_fa_ct_vpw, _5021);\n        if (_5027 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5046 = float2(dot(_884_fa_ct_vpx, _5021), dot(_884_fa_ct_vpy, _5021)) / _5027.xx;\n            float _5051 = (_5046.x * 0.5f) + 0.5f;\n            float _5055;\n            if (_884_fa_ct_a.y > 0.5f)\n            {\n                _5055 = (_5046.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5055 = 0.5f - (_5046.y * 0.5f);\n            }\n            bool _5071 = _5051 >= 0.0f;\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5051 < 1.0f;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5055 >= 0.0f;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            bool _5089;\n            if (_5083)\n            {\n                _5089 = _5055 < 1.0f;\n            }\n            else\n            {\n                _5089 = _5083;\n            }\n            if (_5089)\n            {\n                float4 _5114 = fa_screen_tex.Load(int3(clamp(int2(float2(_5051, _5055) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0));\n                bool _5117 = _5114.w > 0.5f;\n                bool _5133;\n                if (_5117)\n                {\n                    _5133 = abs(_5013 - _5114.x) <= (((0.00200000009499490261077880859375f * _5013) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5133 = _5117;\n                }\n                if (_5133)\n                {\n                    rt_hit = true;\n                    rt_vis = _5114.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5140 = !rt_hit;\n    bool _5147;\n    if (!_5140)\n    {\n        _5147 = _884_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5147 = _5140;\n    }\n    if (_5147)\n    {\n        float3 param = fa_world_pos;\n        float3 param_1 = n;\n        float3 param_2 = l;\n        float _5156 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5156;\n    }\n    if (rt_hit)\n    {\n        float _5163;\n        if (_884_fa_ct_b.z > 0.5f)\n        {\n            _5163 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5163 = rt_vis;\n        }\n        return _5163;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    float4 _5186 = fa_screen_tex.Load(int3(clamp(p, int2(0, 0), size - int2(1, 1)), 0));\n    bool _5189 = _5186.w > 0.5f;\n    bool _5199;\n    if (_5189)\n    {\n        _5199 = abs(d - _5186.x) <= tol;\n    }\n    else\n    {\n        _5199 = _5189;\n    }\n    if (_5199)\n    {\n        best = min(best, mod(floor(_5186.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3416 = int(face.y + 0.5f);\n    int _3427 = 32 >> _3416;\n    int _3430 = 32 >> ((want < _3416) ? _3416 : want);\n    int n = _3430;\n    float2 _3442 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3454 = int2(clamp(floor(_3442 * float(_3430)), 0.0f.xx, float(_3430 - 1).xx));\n    int2 page = _3454;\n    int _3472 = (((((_3427 * _3427) - (_3430 * _3430)) * 4) / 3) + (_3454.y * _3430)) + _3454.x;\n    int param = int(face.x + 0.5f) + (_3472 >> 2);\n    float4 _3482 = fa_light_texel(param);\n    int _3485 = _3472 & 3;\n    float _3489;\n    if (_3485 == 0)\n    {\n        _3489 = _3482.x;\n    }\n    else\n    {\n        float _3497;\n        if (_3485 == 1)\n        {\n            _3497 = _3482.y;\n        }\n        else\n        {\n            float _3505;\n            if (_3485 == 2)\n            {\n                _3505 = _3482.z;\n            }\n            else\n            {\n                _3505 = _3482.w;\n            }\n            _3497 = _3505;\n        }\n        _3489 = _3497;\n    }\n    if (_3489 < 0.5f)\n    {\n        return -1;\n    }\n    int _3524 = int(_3489 + 0.5f);\n    int _3528 = (_3524 >> 14) & 15;\n    int _3530 = 32 >> _3528;\n    n = _3530;\n    float _3533 = float(_3530);\n    page = int2(clamp(floor(_3442 * _3533), 0.0f.xx, float(_3530 - 1).xx));\n    int _3545 = (_3524 & 16383) - 1;\n    int _3550 = int(_2581_fa_vsm_az.w + 0.5f);\n    float _3561 = ((2.0f * face.z) * q.z) / (_3533 * 128.0f);\n    float _3566;\n    if (biases.y > 0.0f)\n    {\n        _3566 = biases.y;\n    }\n    else\n    {\n        _3566 = 1.5f * _3561;\n    }\n    float3 _3580 = q + (dq * _3566);\n    float _3588 = _3580.z;\n    int _3608 = _3545 / _3550;\n    float2 _3618 = float2(float(_3545 - (_3608 * _3550)), float(_3608)) * 136.0f;\n    uv = ((_3618 + 4.0f.xx) + clamp(((((_3580.xy / ((2.0f * face.z) * max(_3588, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2581_fa_vsm_atlas.xy;\n    rect = float4((_3618 + 0.5f.xx) / _2581_fa_vsm_atlas.xy, (_3618 + 135.5f.xx) / _2581_fa_vsm_atlas.xy);\n    float _3648;\n    if (biases.x > 0.0f)\n    {\n        _3648 = biases.x;\n    }\n    else\n    {\n        _3648 = 1.5f * _3561;\n    }\n    z = float4(_3588 - (_3648 * (1.0f + (0.5f * biases.z))), _3561, (_3561 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3524 >> 18);\n    return _3528;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3682 = _884_fa_pbr.z < 0.5f;\n    bool _3689;\n    if (!_3682)\n    {\n        _3689 = _2581_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3689 = _3682;\n    }\n    if (_3689)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3702 = fa_light_texel(param);\n    float _3703 = _3702.x;\n    if (_3703 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3712 = int(_3703 + 0.5f);\n    int param_1 = _3712;\n    float4 _3716 = fa_light_texel(param_1);\n    int param_2 = _3712 + 1;\n    float4 _3721 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3724 = _3716.y;\n    if (_3724 > 0.0f)\n    {\n        float _3741 = 1.0f - smoothstep(0.75f * _3724, _3724, length(world - _2581_fa_shadow_eye.xyz));\n        fade = _3741;\n        if (_3741 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3749 = _3716.x;\n    bool _3750 = _3749 > 2.5f;\n    int face = 0;\n    bool _3754 = _3749 > 3.5f;\n    bool _3766;\n    if (!_3754)\n    {\n        bool _3759 = !_3750;\n        bool _3765;\n        if (_3759)\n        {\n            _3765 = _3749 > 1.5f;\n        }\n        else\n        {\n            _3765 = _3759;\n        }\n        _3766 = _3765;\n    }\n    else\n    {\n        _3766 = _3754;\n    }\n    if (_3766)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3780 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3786 = sqrt(1.0f - (_3780 * _3780));\n    int _3791 = int(_3716.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3750)\n    {\n        int param_4 = _3712 + 2;\n        float4 _3810 = fa_light_texel(param_4);\n        int param_5 = (_3712 + 3) + face;\n        float4 _3817 = fa_light_texel(param_5);\n        if (_3817.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3828 = world - lpos;\n        float3 axis;\n        if (_3754)\n        {\n            int param_6 = face;\n            float3 param_7 = _3828;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3786;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3712 + 4;\n            float3 _3858 = fa_light_texel(param_12).xyz;\n            int param_13 = _3712 + 5;\n            float3 _3864 = fa_light_texel(param_13).xyz;\n            int param_14 = _3712 + 6;\n            float3 _3870 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3828, _3858), dot(_3828, _3864), dot(_3828, _3870));\n            float3 _3890 = float3(dot(n, _3858), dot(n, _3864), dot(n, _3870));\n            axis = _3890;\n            dq = _3890 * _3786;\n        }\n        planes = _3810.xy;\n        bool _3900 = q.z < _3810.x;\n        bool _3909;\n        if (!_3900)\n        {\n            _3909 = q.z > planes.y;\n        }\n        else\n        {\n            _3909 = _3900;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.x) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        bool _3935;\n        if (!_3922)\n        {\n            _3935 = abs(q.y) > (_3810.w * q.z);\n        }\n        else\n        {\n            _3935 = _3922;\n        }\n        if (_3935)\n        {\n            return 1.0f;\n        }\n        float _3942 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3721.xy, min(sqrt(1.0f - (_3942 * _3942)) / max(abs(dot(n, _3828)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3817.xy, _3810.w, 0.0f);\n        int _4015 = clamp(int(floor(log2(max(max((_2581_fa_vsm_sel.x * dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz)) + _2581_fa_vsm_sel.y, 0.0f) / max(_3810.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3721.z)), int(_3817.z + 0.5f), 5);\n        own = _4015;\n        bool _4020 = (_3791 == 2) && (_4015 < 5);\n        wide = _4020;\n        tries = _4020 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4029 = (_3712 + 2) + (face * 6);\n        int param_15 = _4029;\n        int param_16 = _4029 + 1;\n        int param_17 = _4029 + 3;\n        float4 _4043 = fa_light_texel(param_17);\n        int param_18 = _4029 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4029 + 5;\n        float4 _4052 = fa_light_texel(param_19);\n        float _4064 = _4052.x * max(dot(_4043, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4081 = clamp(dot(n, _4043.xyz), -1.0f, 1.0f);\n        float _4100 = min(sqrt(1.0f - (_4081 * _4081)) / max(abs(dot(n, world - lpos)) / max(dot(_4043, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4103 = _3721.y;\n        float _4105;\n        if (_4103 > 0.0f)\n        {\n            _4105 = _4103;\n        }\n        else\n        {\n            _4105 = 1.5f * _4064;\n        }\n        float4 _4125 = float4(world + (n * (_4105 * _3786)), 1.0f);\n        float _4129 = dot(_4043, _4125);\n        if (_4129 < _4052.y)\n        {\n            return 1.0f;\n        }\n        float2 _4146 = float2(dot(fa_light_texel(param_15), _4125), dot(fa_light_texel(param_16), _4125)) / _4129.xx;\n        uv = _4146;\n        bool _4151 = _4146.x < rect.x;\n        bool _4160;\n        if (!_4151)\n        {\n            _4160 = uv.x > rect.z;\n        }\n        else\n        {\n            _4160 = _4151;\n        }\n        bool _4169;\n        if (!_4160)\n        {\n            _4169 = uv.y < rect.y;\n        }\n        else\n        {\n            _4169 = _4160;\n        }\n        bool _4178;\n        if (!_4169)\n        {\n            _4178 = uv.y > rect.w;\n        }\n        else\n        {\n            _4178 = _4169;\n        }\n        if (_4178)\n        {\n            return 1.0f;\n        }\n        float _4184 = _3721.x;\n        float _4186;\n        if (_4184 > 0.0f)\n        {\n            _4186 = _4184;\n        }\n        else\n        {\n            _4186 = 1.5f * _4064;\n        }\n        z = float4(_4129 - (_4186 * (1.0f + (0.5f * _4100))), _4064, (_4064 * min(_4100, 3.0f)) * 0.5f, 0.0f);\n        planes = _4052.yz;\n    }\n    float s = -1.0f;\n    int _4226;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4258;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3750)\n        {\n            if (wide)\n            {\n                _4226 = min((own + 2), 5);\n            }\n            else\n            {\n                _4226 = own;\n            }\n            int param_20 = _4226;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4247 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4247;\n            if (_4247 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4258 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4258 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3791;\n        float param_37 = _3716.w;\n        float param_38 = _4258;\n        float _4301 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4301 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4301;\n        if (_3750)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4321;\n    if (s < 0.0f)\n    {\n        _4321 = 1.0f;\n    }\n    else\n    {\n        _4321 = lerp(1.0f, s, fade);\n    }\n    return _4321;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    bool _5219 = _884_fa_ct_b.w > 0.5f;\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = _884_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    bool _5231;\n    if (_5225)\n    {\n        _5231 = _2581_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5231 = _5225;\n    }\n    if (_5231)\n    {\n        int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5243 = fa_light_texel(param);\n        float _5244 = _5243.z;\n        if (_5244 > 0.5f)\n        {\n            traced = true;\n            float _5257 = dot(_884_fa_ct_fwd.xyz, world) + _884_fa_ct_fwd.w;\n            float _5263 = ((0.00200000009499490261077880859375f * _5257) + 0.00999999977648258209228515625f) + fa_rt_slope;\n            float4 _5269 = float4(world, 1.0f);\n            float _5274 = dot(_884_fa_ct_vpw, _5269);\n            if (_5274 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5291 = float2(dot(_884_fa_ct_vpx, _5269), dot(_884_fa_ct_vpy, _5269)) / _5274.xx;\n                float _5296 = (_5291.x * 0.5f) + 0.5f;\n                float _5300;\n                if (_884_fa_ct_a.y > 0.5f)\n                {\n                    _5300 = (_5291.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5300 = 0.5f - (_5291.y * 0.5f);\n                }\n                bool _5316 = _5296 >= 0.0f;\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5296 < 1.0f;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5300 >= 0.0f;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                bool _5334;\n                if (_5328)\n                {\n                    _5334 = _5300 < 1.0f;\n                }\n                else\n                {\n                    _5334 = _5328;\n                }\n                if (_5334)\n                {\n                    int2 _5341 = int2(_884_fa_ct_a.zw);\n                    int2 _5352 = clamp(int2(float2(_5296, _5300) * _884_fa_ct_a.zw), int2(0, 0), _5341 - int2(1, 1));\n                    float _5356;\n                    if (_5244 < 1.5f)\n                    {\n                        _5356 = 1.0f;\n                    }\n                    else\n                    {\n                        _5356 = (_5244 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5371 = fa_screen_tex.Load(int3(_5352, 0));\n                    bool _5374 = _5371.w > 0.5f;\n                    bool _5384;\n                    if (_5374)\n                    {\n                        _5384 = abs(_5257 - _5371.x) <= _5263;\n                    }\n                    else\n                    {\n                        _5384 = _5374;\n                    }\n                    if (_5384)\n                    {\n                        best = mod(floor(_5371.z / _5356), 256.0f) * 0.0039215688593685626983642578125f;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5352 + int2(-1, -1);\n                        int2 param_2 = _5341;\n                        float param_3 = _5257;\n                        float param_4 = _5263;\n                        float param_5 = _5356;\n                        float param_6 = best;\n                        float _5409 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5409;\n                        int2 param_7 = _5352 + int2(0, -1);\n                        int2 param_8 = _5341;\n                        float param_9 = _5257;\n                        float param_10 = _5263;\n                        float param_11 = _5356;\n                        float param_12 = _5409;\n                        float _5424 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5424;\n                        int2 param_13 = _5352 + int2(1, -1);\n                        int2 param_14 = _5341;\n                        float param_15 = _5257;\n                        float param_16 = _5263;\n                        float param_17 = _5356;\n                        float param_18 = _5424;\n                        float _5439 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5439;\n                        int2 param_19 = _5352 + int2(-1, 0);\n                        int2 param_20 = _5341;\n                        float param_21 = _5257;\n                        float param_22 = _5263;\n                        float param_23 = _5356;\n                        float param_24 = _5439;\n                        float _5454 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5454;\n                        int2 param_25 = _5352 + int2(1, 0);\n                        int2 param_26 = _5341;\n                        float param_27 = _5257;\n                        float param_28 = _5263;\n                        float param_29 = _5356;\n                        float param_30 = _5454;\n                        float _5469 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5469;\n                        int2 param_31 = _5352 + int2(-1, 1);\n                        int2 param_32 = _5341;\n                        float param_33 = _5257;\n                        float param_34 = _5263;\n                        float param_35 = _5356;\n                        float param_36 = _5469;\n                        float _5484 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5484;\n                        int2 param_37 = _5352 + int2(0, 1);\n                        int2 param_38 = _5341;\n                        float param_39 = _5257;\n                        float param_40 = _5263;\n                        float param_41 = _5356;\n                        float param_42 = _5484;\n                        float _5499 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5499;\n                        int2 param_43 = _5352 + int2(1, 1);\n                        int2 param_44 = _5341;\n                        float param_45 = _5257;\n                        float param_46 = _5263;\n                        float param_47 = _5356;\n                        float param_48 = _5499;\n                        float _5514 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5514;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5517 = !traced;\n    bool _5524;\n    if (!_5517)\n    {\n        _5524 = _884_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5524 = _5517;\n    }\n    if (_5524)\n    {\n        int param_49 = li;\n        float3 param_50 = lpos;\n        float3 param_51 = world;\n        float3 param_52 = n;\n        float3 param_53 = l;\n        float _5537 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5537;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _7669 = _884_fa_ct_a.x < 0.5f;\n    bool _7676;\n    if (!_7669)\n    {\n        _7676 = _2581_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _7676 = _7669;\n    }\n    if (_7676)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2581_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _7689 = fa_light_texel(param);\n    float _7690 = _7689.y;\n    float len = _7690;\n    if (_7690 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _7700 = _884_fa_stereo_px.x > 0.0f;\n    bool _7708;\n    if (_7700)\n    {\n        _7708 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _7708 = _7700;\n    }\n    float4 _7709;\n    if (_7708)\n    {\n        _7709 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _7709 = _884_fa_camera_pos;\n    }\n    float _7720 = length(world - _7709.xyz);\n    float _7729 = 1.0f - smoothstep(0.5f * _884_fa_ct_b.x, _884_fa_ct_b.x, _7720);\n    if (_7729 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _7735 = len;\n    float _7738 = min(_7735, 0.89999997615814208984375f * dist);\n    len = _7738;\n    float _7743 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _7720);\n    float _7748 = _7743 + (0.5f * _7738);\n    float3 _7754 = world + (gn * _7743);\n    float _7756 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _7817;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7771 = (float(k) + _7756) * 0.083333335816860198974609375f;\n        float3 _7779 = _7754 + (l * (_7771 * len));\n        float4 _7785 = float4(_7779, 1.0f);\n        float _7790 = dot(_884_fa_ct_vpw, _7785);\n        if (_7790 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _7808 = float2(dot(_884_fa_ct_vpx, _7785), dot(_884_fa_ct_vpy, _7785)) / _7790.xx;\n        float _7812 = _7808.x * 0.5f;\n        float _7813 = _7812 + 0.5f;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _7817 = (_7808.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7817 = 0.5f - (_7808.y * 0.5f);\n        }\n        bool _7833 = _7813 < 0.0f;\n        bool _7840;\n        if (!_7833)\n        {\n            _7840 = _7813 >= 1.0f;\n        }\n        else\n        {\n            _7840 = _7833;\n        }\n        bool _7847;\n        if (!_7840)\n        {\n            _7847 = _7817 < 0.0f;\n        }\n        else\n        {\n            _7847 = _7840;\n        }\n        bool _7854;\n        if (!_7847)\n        {\n            _7854 = _7817 >= 1.0f;\n        }\n        else\n        {\n            _7854 = _7847;\n        }\n        if (_7854)\n        {\n            break;\n        }\n        float4 _7878 = fa_screen_tex.Load(int3(clamp(int2(float2(_7813, _7817) * _884_fa_ct_a.zw), int2(0, 0), int2(_884_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_7878.w < 0.5f)\n        {\n            continue;\n        }\n        float _7896 = (dot(_884_fa_ct_fwd.xyz, _7779) + _884_fa_ct_fwd.w) - _7878.x;\n        if ((_7896 > _7743) && (_7896 < _7748))\n        {\n            occ = max(occ, (1.0f - (_7771 * _7771)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_7813, 0.5f - _7812), min(_7817, 1.0f - _7817))));\n        }\n    }\n    return 1.0f - (occ * _7729);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8557 = fa_baked_keep(param);\n    if (_8557 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _14180 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _14180;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _8583 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _14182 = _8583.color;\n    float _14183 = _8583.attenuation;\n    float _14184 = _8583.shadow;\n    bool _8587 = shadow_always || fa_light_is_area;\n    bool _8594;\n    if (!_8587)\n    {\n        _8594 = _2581_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _8594 = _8587;\n    }\n    bool _8603;\n    if (!_8594)\n    {\n        _8603 = dot(seen, _8583.direction) > 0.0f;\n    }\n    else\n    {\n        _8603 = _8594;\n    }\n    bool _8612;\n    if (!_8603)\n    {\n        _8612 = dot(coat, _8583.direction) > 0.0f;\n    }\n    else\n    {\n        _8612 = _8603;\n    }\n    bool _8619;\n    if (_8612)\n    {\n        _8619 = _8583.type == 0;\n    }\n    else\n    {\n        _8619 = _8612;\n    }\n    if (_8619 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _8583.direction;\n        float _8630 = fa_shadow_factor(param_5, param_6);\n        _14184 = _8630;\n        _14182 *= _8630;\n    }\n    else\n    {\n        bool _8645;\n        if (_8612)\n        {\n            _8645 = _8583.type != 0;\n        }\n        else\n        {\n            _8645 = _8612;\n        }\n        bool _8651;\n        if (_8645)\n        {\n            _8651 = _14183 > 0.0f;\n        }\n        else\n        {\n            _8651 = _8645;\n        }\n        if (_8651)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _8583.direction;\n            float _8670 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14184 = _8670;\n            _14182 *= _8670;\n        }\n    }\n    bool _8684;\n    if (_8612)\n    {\n        _8684 = _884_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _8684 = _8612;\n    }\n    bool _8690;\n    if (_8684)\n    {\n        _8690 = _14183 > 0.0f;\n    }\n    else\n    {\n        _8690 = _8684;\n    }\n    if (_8690)\n    {\n        float _8697;\n        if (_8583.type == 0)\n        {\n            _8697 = 1000000000.0f;\n        }\n        else\n        {\n            _8697 = _8583._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _8583.direction;\n        float param_18 = _8697;\n        float _8715 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14184 *= _8715;\n        _14182 *= _8715;\n    }\n    float _8728 = _14183;\n    float _8729 = _8728 * _8557;\n    _14183 = _8729;\n    float3 _8733 = _14182;\n    float3 _8734 = _8733 * _8557;\n    _14182 = _8734;\n    LightSample _14199 = { _8583.direction, _8734, _8729, _14184, _8583._distance, _8583.type };\n    return _14199;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _8805 = v - (n * dot(v, n));\n    float3 t = _8805;\n    float _8809 = dot(_8805, _8805);\n    float l2 = _8809;\n    if (_8809 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _8819;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _8819 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _8819 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _8819;\n        l2 = dot(_8819, _8819);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9206;\n    if ((j == 0) || (j == 7))\n    {\n        _9206 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9216;\n        if ((j == 3) || (j == 4))\n        {\n            _9216 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9216 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9206 = _9216;\n    }\n    float _9237;\n    if ((j == 1) || (j == 2))\n    {\n        _9237 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9246;\n        if ((j == 5) || (j == 6))\n        {\n            _9246 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9246 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9237 = _9246;\n    }\n    return (pc + (ex * _9206)) + (ey * _9237);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _8854 = dot(a, a);\n    float _8858 = dot(b, b);\n    if ((_8854 < 1.0000000195414813782625560981111e-24f) || (_8858 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _8872 = a * rsqrt(_8854);\n    float3 _8877 = b * rsqrt(_8858);\n    float _8881 = dot(_8872, _8877);\n    float _8884 = abs(_8881);\n    float g = (((((((((((0.0416471660137176513671875f * _8884) - 0.1924748718738555908203125f) * _8884) + 0.4179156124591827392578125f) * _8884) - 0.616057217121124267578125f) * _8884) + 0.777722418308258056640625f) * _8884) - 0.999542415142059326171875f) * _8884) + 1.570791721343994140625f;\n    if (_8881 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_8881 * _8881), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_8872, _8877) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _8941 = a.z > 0.0f;\n    bool _8945 = b.z > 0.0f;\n    if (_8941 && _8945)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8941 != _8945)\n        {\n            float3 _8980 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8980.z = 0.0f;\n            if (_8941)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _8980;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8980;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _8980;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8980;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9029 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9055 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9081 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9107 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9029;\n    float3 param_1 = _9055;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9055;\n    float3 param_7 = _9081;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9081;\n    float3 param_13 = _9107;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9107;\n    float3 param_19 = _9029;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9275 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9293;\n    for (int k = 0; k < (2 * _9275); k++)\n    {\n        bool _9290 = k >= _9275;\n        if (_9290)\n        {\n            _9293 = k - _9275;\n        }\n        else\n        {\n            _9293 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9275 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9339 = 2 * _9293;\n            int param_4 = _9339 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9339 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9339 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9376 = _9290.xxxx;\n        float4 param_16 = float4(_9376.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9376.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9376.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9376.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9387 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9290)\n        {\n            float2 _14506 = sum;\n            _14506.y = _14506.y + _9387;\n            sum = _14506;\n        }\n        else\n        {\n            float2 _14509 = sum;\n            _14509.x = _14509.x + _9387;\n            sum = _14509;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9411 = fa_light_base(param);\n    int param_1 = _9411;\n    int param_2 = _9411 + 1;\n    int param_3 = _9411 + 2;\n    int param_4 = _9411 + 4;\n    float4 _9433 = fa_light_texel(param_4);\n    int param_5 = _9411 + 5;\n    float4 _9438 = fa_light_texel(param_5);\n    int param_6 = _9411 + 6;\n    float4 _9443 = fa_light_texel(param_6);\n    float _9444 = _9443.w;\n    float3 _9449 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9451 = _9444 < 1.5f;\n    bool _9458;\n    if (_9451)\n    {\n        _9458 = dot(normalize(fa_light_texel(param_3).xyz), _9449) >= 0.0f;\n    }\n    else\n    {\n        _9458 = _9451;\n    }\n    if (_9458)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9467 = (_9444 > 0.5f) && _9451;\n    float _9471 = _9467 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9474 = _9433.xyz;\n    float _9476 = _9433.w;\n    float3 _9482 = _9438.xyz;\n    float _9484 = _9438.w;\n    float3 up = _9482 * (_9484 * _9471);\n    float _9490;\n    if (_9467)\n    {\n        _9490 = (3.1415927410125732421875f * _9476) * _9476;\n    }\n    else\n    {\n        _9490 = (4.0f * _9476) * _9484;\n    }\n    if (_9444 > 1.5f)\n    {\n        float3 _9516 = cross(_9474, -_9449);\n        float3 perp = _9516;\n        float _9520 = dot(_9516, _9516);\n        float3 _9523;\n        if (_9520 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9523 = perp * rsqrt(_9520);\n        }\n        else\n        {\n            _9523 = _9482;\n        }\n        perp = _9523;\n        up = _9523 * _9484;\n    }\n    float _9544 = max(_9490, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _9554 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _9554;\n    float3 param_10 = n;\n    float3 param_11 = _9449;\n    float3 param_12 = _9554;\n    float3 param_13 = n;\n    float3 param_14 = _9474 * (_9476 * _9471);\n    float3 param_15 = _9554;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _9585 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _9585;\n    float2 param_21 = _9585 + float2(64.0f, 0.0f);\n    float4 _9595 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9444;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _9607 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9607.x) + (((f0 * _9595.x) + ((f90.xxx - f0) * _9595.y)) * _9607.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9449, _9449)) + _9544) / _9544) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7280 = 1.0f / alpha;\n    return ((2.0f + _7280) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7280)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7315 = max(dot(L.nc, l), 0.0f);\n    float _7321 = max(dot(L.nc, h), 0.0f);\n    float _7330 = ((_7321 * _7321) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7330) * _7330)) * (0.5f / max(lerp((2.0f * _7315) * L.coat_ndv, _7315 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7315)) * _7315;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _9644;\n    if (L.sheen_on)\n    {\n        _9644 = L.sheen_scale;\n    }\n    else\n    {\n        _9644 = 1.0f;\n    }\n    float3 result = base * (L.keep * _9644);\n    float3 _9657 = normalize(l + v);\n    int param = li;\n    float3 _9668 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9677 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9657), 0.0f);\n        float param_3 = _9677;\n        float param_4 = ndv;\n        result += ((L.sheen * _9668) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _9677)) * _9677) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _9657;\n        float param_8 = max(dot(v, _9657), 0.0f);\n        result += (_9668 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7183 = tdh / at;\n    float _7187 = bdh / ab;\n    float _7199 = ((_7183 * _7183) + (_7187 * _7187)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7199) * _7199);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7383 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7387 = max(_7383 * 0.25f, 1.0f);\n    float _7409 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7413 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7409) * pow(sqrt(max(1.0f - (_7409 * _7409), 0.0f)), _7383)) * (_7383 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7413) * pow(sqrt(max(1.0f - (_7413 * _7413), 0.0f)), _7387)) * (_7387 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7460 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7473 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7539 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7539) * _7539);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7473 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7460);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7473;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7473 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7460, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7460));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6447 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6450 = _6447.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6450 * _6450, exp2((-9.27999973297119140625f) * ndv)) * _6450) + _6447.y)) + _6447.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _5882 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5889 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5896 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5902 = dot(bx.xyz, d);\n    float _5906 = dot(by.xyz, d);\n    float _5910 = dot(bz.xyz, d);\n    float _5916;\n    if (_5902 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5916 = (1.0f - _5882) / _5902;\n    }\n    else\n    {\n        float _5930;\n        if (_5902 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5930 = ((-1.0f) - _5882) / _5902;\n        }\n        else\n        {\n            _5930 = 1000000015047466219876688855040.0f;\n        }\n        _5916 = _5930;\n    }\n    float tx = _5916;\n    float _5947;\n    if (_5906 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5947 = (1.0f - _5889) / _5906;\n    }\n    else\n    {\n        float _5960;\n        if (_5906 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5960 = ((-1.0f) - _5889) / _5906;\n        }\n        else\n        {\n            _5960 = 1000000015047466219876688855040.0f;\n        }\n        _5947 = _5960;\n    }\n    float ty = _5947;\n    float _5976;\n    if (_5910 > 9.9999999747524270787835121154785e-07f)\n    {\n        _5976 = (1.0f - _5896) / _5910;\n    }\n    else\n    {\n        float _5989;\n        if (_5910 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _5989 = ((-1.0f) - _5896) / _5910;\n        }\n        else\n        {\n            _5989 = 1000000015047466219876688855040.0f;\n        }\n        _5976 = _5989;\n    }\n    float _6001 = tx;\n    float _6004 = (_6001 > 0.0f) ? _6001 : 1000000015047466219876688855040.0f;\n    tx = _6004;\n    float _6005 = ty;\n    float _6008 = (_6005 > 0.0f) ? _6005 : 1000000015047466219876688855040.0f;\n    ty = _6008;\n    float _6018 = min(_6004, min(_6008, (_5976 > 0.0f) ? _5976 : 1000000015047466219876688855040.0f));\n    if (_6018 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6034 = (fa_world_pos + (d * _6018)) - posw.xyz;\n    float3 _6039;\n    if (dot(_6034, _6034) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6039 = normalize(_6034);\n    }\n    else\n    {\n        _6039 = d;\n    }\n    return _6039;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _5715;\n    if (lv == 0)\n    {\n        _5715 = 0.0f;\n    }\n    else\n    {\n        _5715 = res + 2.0f;\n    }\n    float _5725;\n    if (lv == 0)\n    {\n        _5725 = 0.0f;\n    }\n    else\n    {\n        _5725 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_5715, _5725)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _5771;\n    if (res > 64.5f)\n    {\n        _5771 = 5.0f;\n    }\n    else\n    {\n        _5771 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _5786 = clamp(rough, 0.0f, 1.0f) * (_5771 - 1.0f);\n    int _5793 = int(min(floor(_5786), _5771 - 2.0f));\n    float _5798 = _5786 - float(_5793);\n    float3 param = d;\n    float2 _5802 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5793;\n    float2 param_4 = _5802;\n    float3 _5812 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5798 < 0.00200000009499490261077880859375f)\n    {\n        return _5812;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5793 + 1;\n    float2 param_8 = _5802;\n    return lerp(_5812, fa_probe_level(param_5, param_6, param_7, param_8), _5798.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6065 = (1.0f - _884_fa_rpa_tile.w) - _884_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6069 = _6065 > 0.0005000000237487256526947021484375f;\n    bool _6075;\n    if (_6069)\n    {\n        _6075 = _884_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6075 = _6069;\n    }\n    if (_6075)\n    {\n        float _6081 = rough * rough;\n        float _6110 = 0.60000002384185791015625f * _6081;\n        outc = lerp(lerp(_884_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_884_fa_env_horizon.xyz, _884_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6081)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6110, 0.0500000007450580596923828125f + _6110, d.y).xxx), ((_884_fa_env_sky.xyz + _884_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6081 * 0.60000002384185791015625f).xxx) * _6065;\n    }\n    float4 _6174;\n    float4 _6195;\n    float4 _6209;\n    float4 _6223;\n    float4 _6237;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _884_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6065;\n        bool _6164;\n        if (_6069)\n        {\n            _6164 = _884_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6164 = _6069;\n        }\n        bool run = _6164;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6174 = _884_fa_rpa_tile;\n            }\n            else\n            {\n                _6174 = _884_fa_rpb_tile;\n            }\n            origin = _6174.xy;\n            res = _6174.z;\n            wgt = _6174.w;\n            run = _6174.w > 0.0f;\n            if (t == 1)\n            {\n                _6195 = _884_fa_rpa_pos;\n            }\n            else\n            {\n                _6195 = _884_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6209 = _884_fa_rpa_bx;\n            }\n            else\n            {\n                _6209 = _884_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6223 = _884_fa_rpa_by;\n            }\n            else\n            {\n                _6223 = _884_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6237 = _884_fa_rpa_bz;\n            }\n            else\n            {\n                _6237 = _884_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6195;\n                float4 param_2 = _6209;\n                float4 param_3 = _6223;\n                float4 param_4 = _6237;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7003 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7003, _7003) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7003), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7031;\n            if (L.aniso >= 0.0f)\n            {\n                _7031 = L.b;\n            }\n            else\n            {\n                _7031 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7031, v), _7031), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7062 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7062.x) + (L.f90.xxx * _7062.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7132 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7132.x) + _7132.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _12476 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_12476 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _12476);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_884_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_884_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _7999 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8003 = fa_xm_origin(param_1);\n    float2 _8009 = (uv * _7999) - 0.5f.xx;\n    float2 _8012 = frac(_8009);\n    float2 _8015 = floor(_8009);\n    float2 param_2 = _7999;\n    float2 param_3 = _8003;\n    float2 param_4 = _8015;\n    float2 param_5 = _7999;\n    float2 param_6 = _8003;\n    float2 param_7 = _8015 + float2(1.0f, 0.0f);\n    float2 param_8 = _7999;\n    float2 param_9 = _8003;\n    float2 param_10 = _8015 + float2(0.0f, 1.0f);\n    float2 param_11 = _7999;\n    float2 param_12 = _8003;\n    float2 param_13 = _8015 + 1.0f.xx;\n    float3 _8057 = _8012.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8057), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8057), _8012.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8076 = max(_884_fa_tr_b.w - 1.0f, 0.0f);\n    float _8080 = clamp(lod, 0.0f, _8076);\n    int _8084 = int(floor(_8080));\n    int param = _8084;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8094 = float(_8084);\n    float _8095 = _8080 - _8094;\n    bool _8097 = _8095 > 0.001000000047497451305389404296875f;\n    bool _8104;\n    if (_8097)\n    {\n        _8104 = _8094 < _8076;\n    }\n    else\n    {\n        _8104 = _8097;\n    }\n    if (_8104)\n    {\n        int param_2 = _8084 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8095.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8130 = fa_env_brdf(param, param_1);\n    float3 _8154 = ((1.0f.xxx - clamp((f0 * _8130.x) + (f90.xxx * _8130.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8154;\n    float _8160 = max(s.thickness, 0.0f);\n    bool _8165 = _8160 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8165)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8160);\n    }\n    bool _8190 = _884_fa_tr_a.w > 1.5f;\n    bool _8196;\n    if (_8190)\n    {\n        _8196 = _884_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8196 = _8190;\n    }\n    bool _8203;\n    if (!_8196)\n    {\n        _8203 = _884_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8203 = _8196;\n    }\n    if (_8203)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8218 = float4(fa_world_pos, 1.0f);\n    float _8223 = dot(_884_fa_ct_vpw, _8218);\n    float2 uv0 = 0.5f.xx;\n    if (_8223 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8241 = float2(dot(_884_fa_ct_vpx, _8218), dot(_884_fa_ct_vpy, _8218)) / _8223.xx;\n        float _8249;\n        if (_884_fa_ct_a.y > 0.5f)\n        {\n            _8249 = (_8241.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8249 = 0.5f - (_8241.y * 0.5f);\n        }\n        uv0 = float2((_8241.x * 0.5f) + 0.5f, _8249);\n    }\n    if (_884_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8270 = fa_xm_size(param_2);\n        float2 _8278 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8270);\n        if (fa_screen_tex.Load(int3(int2(_8278), 0)).w > 0.5f)\n        {\n            int _8298 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8321 = abs(dx) > _8298;\n                    bool _8329;\n                    if (!_8321)\n                    {\n                        _8329 = abs(dy) > _8298;\n                    }\n                    else\n                    {\n                        _8329 = _8321;\n                    }\n                    if (_8329)\n                    {\n                        continue;\n                    }\n                    float4 _8350 = fa_screen_tex.Load(int3(int2(clamp(_8278 + float2(float(dx), float(dy)), 0.0f.xx, _8270 - 1.0f.xx)), 0));\n                    if (_8350.w > 0.5f)\n                    {\n                        acc += _8350.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8154 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8165)\n    {\n        float4 _8398 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8160), 1.0f);\n        float _8403 = dot(_884_fa_ct_vpw, _8398);\n        uv = 0.5f.xx;\n        if (_8403 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8420 = float2(dot(_884_fa_ct_vpx, _8398), dot(_884_fa_ct_vpy, _8398)) / _8403.xx;\n            float _8428;\n            if (_884_fa_ct_a.y > 0.5f)\n            {\n                _8428 = (_8420.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8428 = 0.5f - (_8420.y * 0.5f);\n            }\n            uv = float2((_8420.x * 0.5f) + 0.5f, _8428);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_884_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2581_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2581_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4865 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4868;\n            if (_4865 == 0)\n            {\n                _4868 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4876;\n                if (_4865 == 1)\n                {\n                    _4876 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4884;\n                    if (_4865 == 2)\n                    {\n                        _4884 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4892;\n                        if (_4865 == 3)\n                        {\n                            _4892 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4902 = (_4865 == 4).xxx;\n                            _4892 = float3(_4902.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4902.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4902.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4884 = _4892;\n                    }\n                    _4876 = _4884;\n                }\n                _4868 = _4876;\n            }\n            paint = lerp(_4868, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4924 = int(_2581_fa_shadow_cfg.x + 0.5f);\n    float _4934 = dot(world - _2581_fa_shadow_eye.xyz, _2581_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4937 = _4924 > 0;\n    bool _4946;\n    if (_4937)\n    {\n        int param = _4924 - 1;\n        _4946 = _4934 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4946 = _4937;\n    }\n    if (_4946)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4950 = _4924 > 1;\n        bool _4957;\n        if (_4950)\n        {\n            _4957 = _4934 > _2581_fa_shadow_split.x;\n        }\n        else\n        {\n            _4957 = _4950;\n        }\n        if (_4957)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4961 = _4924 > 2;\n        bool _4968;\n        if (_4961)\n        {\n            _4968 = _4934 > _2581_fa_shadow_split.y;\n        }\n        else\n        {\n            _4968 = _4961;\n        }\n        if (_4968)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4972 = _4924 > 3;\n        bool _4979;\n        if (_4972)\n        {\n            _4979 = _4934 > _2581_fa_shadow_split.z;\n        }\n        else\n        {\n            _4979 = _4972;\n        }\n        if (_4979)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_884_fa_gi_px.w < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _12528 = int(fa_pv_info.x + 0.5f);\n    float3 _12532;\n    if (_12528 == 0)\n    {\n        _12532 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _12539;\n        if (_12528 == 1)\n        {\n            _12539 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _12549 = (_12528 == 2).xxx;\n            _12539 = float3(_12549.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _12549.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _12549.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _12532 = _12539;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _12532 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _9800 = int2(frag) & int2(3, 3);\n    int _9803 = _9800.x;\n    int _9806 = _9800.y;\n    int _9807 = _9806 & 1;\n    int _9820 = _9806 >> 1;\n    return (float((4 * ((2 * ((_9803 & 1) ^ _9807)) + _9807)) + ((2 * ((_9803 >> 1) ^ _9820)) + _9820)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _9843 = _884_fa_retro.z > 0.5f;\n    if (_9843)\n    {\n        float3 param = c;\n        float3 _9848 = fa_linear_to_srgb(param);\n        c = _9848;\n    }\n    float _9853 = exp2(_884_fa_retro.x) - 1.0f;\n    float _9858;\n    if (_884_fa_retro.y > 0.5f)\n    {\n        float _9868;\n        if (gl_FragCoord.x >= _884_fa_stereo_px.x)\n        {\n            _9868 = _884_fa_stereo_px.x;\n        }\n        else\n        {\n            _9868 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_9868, 0.0f);\n        _9858 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9858 = 0.5f;\n    }\n    c = floor((c * _9853) + _9858.xxx) / _9853.xxx;\n    if (_9843)\n    {\n        float3 param_2 = c;\n        float3 _9898 = fa_srgb_to_linear(param_2);\n        c = _9898;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13703 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13703 = -_13703;\n    }\n    float2 param = fa_uv;\n    float2 _12781 = fa_retro_uv(param);\n    bool _12788 = _884_fa_stereo_px.x > 0.0f;\n    bool _12796;\n    if (_12788)\n    {\n        _12796 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n    }\n    else\n    {\n        _12796 = _12788;\n    }\n    float4 _12797;\n    if (_12796)\n    {\n        _12797 = _884_fa_camera_pos_r;\n    }\n    else\n    {\n        _12797 = _884_fa_camera_pos;\n    }\n    float3 _12809 = normalize(_12797.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13716 = { fa_world_pos, _13703, fa_world_tangent, _12781, fa_vertex_color, _12809, gl_FrontFacing };\n    SurfaceInput param_2 = _13716;\n    Surface _12817 = fa_standard_surface(param_2);\n    float3 _13734 = _12817.albedo;\n    float _13735 = _12817.alpha;\n    float3 _13736 = _12817.normal;\n    float _13737 = _12817.metallic;\n    float _13738 = _12817.roughness;\n    float _13739 = _12817.occlusion;\n    float3 _13740 = _12817.emission;\n    float _13741 = _12817.clearcoat;\n    float _13742 = _12817.clearcoat_roughness;\n    float3 _13743 = _12817.sheen_color;\n    float _13744 = _12817.sheen_roughness;\n    float _13745 = _12817.anisotropy;\n    float _13746 = _12817.anisotropy_rotation;\n    float _13747 = _12817.specular;\n    float _13748 = _12817.ior;\n    float3 _13749 = _12817.specular_color;\n    float _13750 = _12817.transmission;\n    float _13751 = _12817.thickness;\n    float3 _13752 = _12817.attenuation_color;\n    float _13753 = _12817.attenuation_distance;\n    float _13754 = _12817.hair;\n    float _13755 = _12817.hair_shift;\n    float _13756 = _12817.hair_secondary_shift;\n    float3 _13757 = _12817.hair_secondary_color;\n    float _13758 = _12817.hair_wrap;\n    float2 _13759 = _12817.hair_flow;\n    SurfaceInput _13724 = { fa_world_pos, _13703, fa_world_tangent, _12781, fa_vertex_color, _12809, gl_FrontFacing };\n    SurfaceInput param_3 = _13724;\n    Surface param_4 = _12817;\n    surface(param_3, param_4);\n    _13734 = param_4.albedo;\n    _13735 = param_4.alpha;\n    _13736 = param_4.normal;\n    _13737 = param_4.metallic;\n    _13738 = param_4.roughness;\n    _13739 = param_4.occlusion;\n    _13740 = param_4.emission;\n    _13741 = param_4.clearcoat;\n    _13742 = param_4.clearcoat_roughness;\n    _13743 = param_4.sheen_color;\n    _13744 = param_4.sheen_roughness;\n    _13745 = param_4.anisotropy;\n    _13746 = param_4.anisotropy_rotation;\n    _13747 = param_4.specular;\n    _13748 = param_4.ior;\n    _13749 = param_4.specular_color;\n    _13750 = param_4.transmission;\n    _13751 = param_4.thickness;\n    _13752 = param_4.attenuation_color;\n    _13753 = param_4.attenuation_distance;\n    _13754 = param_4.hair;\n    _13755 = param_4.hair_shift;\n    _13756 = param_4.hair_secondary_shift;\n    _13757 = param_4.hair_secondary_color;\n    _13758 = param_4.hair_wrap;\n    _13759 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13703;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13734 = param_7;\n    _13736 = param_8;\n    if (_884_fa_emissive.w < 0.5f)\n    {\n        Surface _13865 = { _13734, _13735, _13736, _13737, _13738, _13739, _13740, _13741, _13742, _13743, _13744, _13745, _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759 };\n        Surface param_9 = _13865;\n        float3 param_10 = _13703;\n        fa_apply_weather(param_9, param_10);\n        _13734 = param_9.albedo;\n        _13735 = param_9.alpha;\n        _13736 = param_9.normal;\n        _13737 = param_9.metallic;\n        _13738 = param_9.roughness;\n        _13739 = param_9.occlusion;\n        _13740 = param_9.emission;\n        _13741 = param_9.clearcoat;\n        _13742 = param_9.clearcoat_roughness;\n        _13743 = param_9.sheen_color;\n        _13744 = param_9.sheen_roughness;\n        _13745 = param_9.anisotropy;\n        _13746 = param_9.anisotropy_rotation;\n        _13747 = param_9.specular;\n        _13748 = param_9.ior;\n        _13749 = param_9.specular_color;\n        _13750 = param_9.transmission;\n        _13751 = param_9.thickness;\n        _13752 = param_9.attenuation_color;\n        _13753 = param_9.attenuation_distance;\n        _13754 = param_9.hair;\n        _13755 = param_9.hair_shift;\n        _13756 = param_9.hair_secondary_shift;\n        _13757 = param_9.hair_secondary_color;\n        _13758 = param_9.hair_wrap;\n        _13759 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_884_fa_emissive.w > 0.5f)\n    {\n        result = _13734;\n    }\n    else\n    {\n        float3 _12869 = normalize(_13736);\n        bool _12875 = _884_fa_gi_px.z > 0.5f;\n        bool _12881;\n        if (_12875)\n        {\n            _12881 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _12881 = _12875;\n        }\n        if (_12881)\n        {\n            float3 param_11 = _12869;\n            float3 param_12 = _12809;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _12892 = clamp(_13737, 0.0f, 1.0f);\n        float _12896 = clamp(_13738, 0.0500000007450580596923828125f, 1.0f);\n        float _12900 = _12896 * _12896;\n        float _12904 = _12900 * _12900;\n        float _12909 = max(dot(_12869, _12809), 9.9999997473787516355514526367188e-05f);\n        float _12915 = 1.0f - _12892;\n        float _12916 = clamp(_13750, 0.0f, 1.0f) * _12915;\n        float3 _12925 = (_13734 * _12915) * (1.0f - _12916);\n        float3 _12932 = lerp(0.039999999105930328369140625f.xxx, _13734, _12892.xxx);\n        float3 f0 = _12932;\n        SurfaceInput _13732 = { fa_world_pos, _13703, fa_world_tangent, _12781, fa_vertex_color, _12809, gl_FrontFacing };\n        SurfaceInput param_13 = _13732;\n        Surface _13918 = { _13734, _13735, _13736, _13737, _13738, _13739, _13740, _13741, _13742, _13743, _13744, _13745, _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759 };\n        Surface param_14 = _13918;\n        float3 param_15 = _12869;\n        float3 param_16 = _12809;\n        float param_17 = _12892;\n        float param_18 = _12896;\n        float3 param_19 = _12932;\n        FaLayers _12948 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _12869;\n        float3 lit = (fa_indirect_diffuse(param_20) * _12925) * _13739;\n        if (_12948.on)\n        {\n            lit *= _12948.base_scale;\n        }\n        int _12970 = fa_cl_ndir + fa_cl_local;\n        float3 _13023;\n        float _13094;\n        for (int ln = 0; ln < _12970; ln++)\n        {\n            int param_21 = ln;\n            int _12983 = fa_cl_light(param_21);\n            int param_22 = _12983;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            float3 sgn = _13703;\n            bool _12996 = _884_fa_leaf_a.x > 0.0f;\n            bool _13003;\n            if (_12996)\n            {\n                int param_23 = _12983;\n                _13003 = fa_light_type(param_23) < 2.5f;\n            }\n            else\n            {\n                _13003 = _12996;\n            }\n            if (_13003)\n            {\n                int param_24 = _12983;\n                float3 param_25 = fa_world_pos;\n                float3 param_26 = _13703;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13022;\n            if (_12948.on)\n            {\n                _13022 = _12948.coat > 0.0f;\n            }\n            else\n            {\n                _13022 = _12948.on;\n            }\n            if (_13022)\n            {\n                _13023 = _12948.nc;\n            }\n            else\n            {\n                _13023 = _12869;\n            }\n            bool _13043;\n            if (!_12996)\n            {\n                _13043 = _12948.on && _12948.hair_on;\n            }\n            else\n            {\n                _13043 = _12996;\n            }\n            int param_27 = _12983;\n            float3 param_28 = fa_world_pos;\n            float3 param_29 = sgn;\n            float3 param_30 = _12869;\n            float3 param_31 = _13023;\n            bool param_32 = _13043;\n            LightSample _13058 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13065 = dot(_12869, _13058.direction);\n            float _13066 = max(_13065, 0.0f);\n            float _13072 = _13058.attenuation * _13058.shadow;\n            float3 _13077 = normalize(_13058.direction + _12809);\n            float _13082 = max(dot(_12869, _13077), 0.0f);\n            float _13087 = max(dot(_12809, _13077), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_12948.on)\n                {\n                    _13094 = _12948.f90;\n                }\n                else\n                {\n                    _13094 = 1.0f;\n                }\n                int param_33 = _12983;\n                float3 param_34 = fa_world_pos;\n                float3 param_35 = _12869;\n                float3 param_36 = _12809;\n                float3 param_37 = _12925;\n                float3 param_38 = f0;\n                float param_39 = _13094;\n                float param_40 = _12896;\n                float param_41 = _12909;\n                float param_42 = _13072;\n                float3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_12948.on)\n                {\n                    FaLayers param_43 = _12948;\n                    float3 param_44 = area;\n                    int param_45 = _12983;\n                    float3 param_46 = _12869;\n                    float3 param_47 = _12809;\n                    float3 param_48 = _13058.direction;\n                    float param_49 = _12909;\n                    float param_50 = _13072;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12948.on)\n                {\n                    FaLayers param_51 = _12948;\n                    float3 param_52 = _12925;\n                    float3 param_53 = f0;\n                    float3 param_54 = _12869;\n                    float3 param_55 = _12809;\n                    float3 param_56 = _13058.direction;\n                    float3 param_57 = _13077;\n                    float param_58 = _13066;\n                    float param_59 = _12909;\n                    float param_60 = _13082;\n                    float param_61 = _13087;\n                    float param_62 = _12900;\n                    float param_63 = _12904;\n                    int param_64 = _12983;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13072));\n                }\n                else\n                {\n                    float _13196 = ((_13082 * _13082) * (_12904 - 1.0f)) + 1.0f;\n                    int param_65 = _12983;\n                    lit += (((_12925 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _13087, 5.0f))) * (((_12904 / ((3.1415927410125732421875f * _13196) * _13196)) * (0.5f / max(lerp((2.0f * _13066) * _12909, _13066 + _12909, _12900), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _13066))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13066 * _13072));\n                }\n            }\n            if (_12996 && (!fa_light_is_area))\n            {\n                float _13264 = clamp(-_13065, 0.0f, 1.0f);\n                if (_13264 > 0.0f)\n                {\n                    int param_66 = _12983;\n                    lit += (((_12925 * _884_fa_leaf_b.xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13072 * _13264) * pow(clamp(dot(_12809, -_13058.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _884_fa_leaf_a.y)) * _884_fa_leaf_a.x));\n                }\n            }\n        }\n        FaLayers param_67 = _12948;\n        float3 param_68 = _12869;\n        float3 param_69 = _12809;\n        float3 param_70 = f0;\n        float param_71 = _12896;\n        float param_72 = _13739;\n        float3 param_73 = _12869;\n        float param_74 = _12896;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_12916 > 0.0f)\n        {\n            float _13331;\n            if (_12948.on)\n            {\n                _13331 = _12948.f90;\n            }\n            else\n            {\n                _13331 = 1.0f;\n            }\n            float _13339;\n            if (_12948.on)\n            {\n                _13339 = _12948.base_scale;\n            }\n            else\n            {\n                _13339 = 1.0f;\n            }\n            Surface _13945 = { _13734, _13735, _13736, _13737, _13738, _13739, _13740, _13741, _13742, _13743, _13744, _13745, _13746, _13747, _13748, _13749, _13750, _13751, _13752, _13753, _13754, _13755, _13756, _13757, _13758, _13759 };\n            Surface param_75 = _13945;\n            float3 param_76 = _12869;\n            float3 param_77 = _12809;\n            float param_78 = _12896;\n            float3 param_79 = f0;\n            float param_80 = _13331;\n            float param_81 = _13339;\n            float param_82 = _12916;\n            float param_83 = fa_tr_blend;\n            float3 _13363 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13363;\n        }\n        result = lit;\n    }\n    float3 _13370 = result;\n    float3 _13371 = _13370 + _13740;\n    result = _13371;\n    float3 param_84 = _13371;\n    float3 param_85 = fa_world_pos;\n    float3 _13377 = fa_shadow_debug(param_84, param_85);\n    result = _13377;\n    float3 param_86 = _13377;\n    result = fa_pv_debug(param_86);\n    bool _13383 = _884_fa_fog.w > 0.0f;\n    bool _13390;\n    if (!_13383)\n    {\n        _13390 = _884_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _13390 = _13383;\n    }\n    if (_13390)\n    {\n        bool _13406;\n        if (_12788)\n        {\n            _13406 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n        }\n        else\n        {\n            _13406 = _12788;\n        }\n        float4 _13407;\n        if (_13406)\n        {\n            _13407 = _884_fa_camera_pos_r;\n        }\n        else\n        {\n            _13407 = _884_fa_camera_pos;\n        }\n        float3 _13417 = fa_world_pos - _13407.xyz;\n        float _13423 = dot(_13417, _884_fa_fog_c.xyz);\n        bool _13427 = _884_fa_fog_c.w > 0.5f;\n        float _13428;\n        if (_13427)\n        {\n            _13428 = _13423;\n        }\n        else\n        {\n            _13428 = length(_13417);\n        }\n        float _13440 = _13428 - _884_fa_fog_b.x;\n        if (_13440 > 0.0f)\n        {\n            float _13449 = _884_fa_fog.w * _13440;\n            float tau = _13449 * _13449;\n            if (_884_fa_fog_b.y > 0.0f)\n            {\n                float _13465;\n                if (_13427)\n                {\n                    _13465 = fa_world_pos.y - (_884_fa_fog_c.y * _13423);\n                }\n                else\n                {\n                    bool _13485;\n                    if (_12788)\n                    {\n                        _13485 = gl_FragCoord.x >= _884_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _13485 = _12788;\n                    }\n                    float4 _13486;\n                    if (_13485)\n                    {\n                        _13486 = _884_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _13486 = _884_fa_camera_pos;\n                    }\n                    _13465 = _13486.y;\n                }\n                float _13505 = lerp(_13465, fa_world_pos.y, clamp(_884_fa_fog_b.x / _13428, 0.0f, 1.0f));\n                float _13509 = fa_world_pos.y - _13505;\n                float _13514 = _13505 - _884_fa_fog_b.z;\n                float _13519 = fa_world_pos.y - _884_fa_fog_b.z;\n                bool _13522 = _13514 <= 0.0f;\n                bool _13523 = !_13522;\n                bool _13529;\n                if (_13523)\n                {\n                    _13529 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13529 = _13522;\n                }\n                float _13530;\n                if (_13529)\n                {\n                    _13530 = _884_fa_fog_b.y;\n                }\n                else\n                {\n                    _13530 = _884_fa_fog_b.y * exp(-min(_884_fa_fog_b.w * _13514, 80.0f));\n                }\n                bool _13557;\n                if (_13523)\n                {\n                    _13557 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13557 = _13522;\n                }\n                float _13558;\n                if (_13557)\n                {\n                    _13558 = _884_fa_fog_b.y * _13514;\n                }\n                else\n                {\n                    _13558 = (_884_fa_fog_b.y * (1.0f - exp(-min(_884_fa_fog_b.w * _13514, 80.0f)))) / _884_fa_fog_b.w;\n                }\n                bool _13583 = _13519 <= 0.0f;\n                bool _13590;\n                if (!_13583)\n                {\n                    _13590 = _884_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13590 = _13583;\n                }\n                float _13591;\n                if (_13590)\n                {\n                    _13591 = _884_fa_fog_b.y * _13519;\n                }\n                else\n                {\n                    _13591 = (_884_fa_fog_b.y * (1.0f - exp(-min(_884_fa_fog_b.w * _13519, 80.0f)))) / _884_fa_fog_b.w;\n                }\n                float _13618;\n                if (abs(_13509) < 0.001000000047497451305389404296875f)\n                {\n                    _13618 = _13530;\n                }\n                else\n                {\n                    _13618 = (_13591 - _13558) / _13509;\n                }\n                tau += (_13440 * max(_13618, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_884_fa_retro.w > 0.5f)\n            {\n                f = clamp((_13428 - _884_fa_retro_b.x) / max(_884_fa_retro_b.y - _884_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _884_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13671 = 1.0f - fa_tr_blend;\n        result /= _13671.xxx;\n        _13735 *= _13671;\n    }\n    if (_884_fa_retro.x > 0.0f)\n    {\n        float3 param_87 = result;\n        float3 _13688 = fa_retro_depth(param_87);\n        result = _13688;\n    }\n    fa_frag_color = float4(result, _13735);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _98_fa_view_proj : packoffset(c0);\n    row_major float4x4 _98_fa_light_vp : packoffset(c4);\n    float4 _98_fa_uv_scale : packoffset(c8);\n    float4 _98_fa_time : packoffset(c9);\n    float4 _98_fa_lm_so : packoffset(c10);\n    float4 _98_fa_retro : packoffset(c11);\n    float4 _98_fa_weather : packoffset(c12);\n    float4 _98_fa_weather2 : packoffset(c13);\n    float4 _98_fa_wind_a : packoffset(c14);\n    float4 _98_fa_wind_b : packoffset(c15);\n    row_major float4x4 _98_fa_view_proj_r : packoffset(c16);\n    float4 _98_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _231_speed : packoffset(c0);\n    float _231_fa_pad0 : packoffset(c0.y);\n    float _231_fa_pad1 : packoffset(c0.z);\n    float _231_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _380_fa_skin_info : packoffset(c0);\n    float4 _380_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _383 = int(_380_fa_skin_info.y);\n    return (_383 == (-2)) ? fa_anim_header : _383;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _393 = fa_morph_header();\n    if (_393 < 0)\n    {\n        return;\n    }\n    int param = _393;\n    float4 _402 = fa_pal_texel(param);\n    int _408 = min(int(_402.x), 64);\n    int _412 = int(_402.y);\n    int _417 = max(int(_402.z), 1);\n    int _421 = int(_402.w);\n    int _424 = _421 & 1;\n    int _425 = 1 + _424;\n    int _429 = _425 + ((_421 >> 1) & 1);\n    if (gl_VertexIndex >= _412)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _468;\n    for (int i = 0; i < _408; i++)\n    {\n        int param_1 = (_393 + 1) + (i >> 1);\n        float4 _463 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _468 = _463.xy;\n        }\n        else\n        {\n            _468 = _463.zw;\n        }\n        int _486 = ((int(_468.x) * _412) + gl_VertexIndex) * _429;\n        int param_2 = _486;\n        int param_3 = _417;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _468.y);\n        if (shading)\n        {\n            if (_424 != 0)\n            {\n                int param_4 = _486 + 1;\n                int param_5 = _417;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _468.y);\n            }\n            if ((_421 & 2) != 0)\n            {\n                int param_6 = _486 + _425;\n                int param_7 = _417;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _468.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _545 = tangent;\n    float3 _547 = _545.xyz + dt;\n    tangent.x = _547.x;\n    tangent.y = _547.y;\n    tangent.z = _547.z;\n    bool _561;\n    if (shading)\n    {\n        _561 = int(_380_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _561 = shading;\n    }\n    if (_561)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_421 & 2) != 0)\n        {\n            float4 _577 = tangent;\n            float4 _579 = tangent;\n            float4 _584 = tangent;\n            float3 _586 = _584.xyz * rsqrt(max(dot(_577.xyz, _579.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _586.x;\n            tangent.y = _586.y;\n            tangent.z = _586.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _266 = cross(model[1].xyz, model[2].xyz);\n    float _270 = (dot(model[0].xyz, _266) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _803 = { mul(float4(position, 1.0f), model).xyz, (((_266 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _270, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _270), texcoord0 * _98_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _803;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_98_fa_time.x * _231_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _106 = _98_fa_stereo.x > 0.5f;\n    bool _116;\n    if (_106)\n    {\n        _116 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98_fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98_fa_view_proj;\n    }\n    return _118;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _135 = _98_fa_retro.x > 0.0f;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0f;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98_fa_retro.x * _98_fa_retro.y, _98_fa_retro.x) * 0.5f;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / _159.xx) * _155) + 0.5f.xx) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _183;\n    if (_98_fa_retro.z > 0.5f)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _618 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _807 = _618.uv;\n    VertexData param_6 = _618;\n    vertex(param_6);\n    _807 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _647 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _647;\n    float4 param_7 = _647;\n    float4 _650 = fa_retro_snap(param_7);\n    clip = _650;\n    float2 param_8 = _807;\n    float4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_98_fa_stereo.x > 0.5f)\n    {\n        float _669 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _837 = clip;\n        inside = _837.w + (_669 * _837.x);\n        _837.x = (0.5f * _837.x) + ((0.5f * _669) * _837.w);\n        clip = _837;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_200",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_351",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _114_fa_view_proj : packoffset(c0);\n    row_major float4x4 _114_fa_light_vp : packoffset(c4);\n    float4 _114_fa_uv_scale : packoffset(c8);\n    float4 _114_fa_time : packoffset(c9);\n    float4 _114_fa_lm_so : packoffset(c10);\n    float4 _114_fa_retro : packoffset(c11);\n    float4 _114_fa_weather : packoffset(c12);\n    float4 _114_fa_weather2 : packoffset(c13);\n    float4 _114_fa_wind_a : packoffset(c14);\n    float4 _114_fa_wind_b : packoffset(c15);\n    row_major float4x4 _114_fa_view_proj_r : packoffset(c16);\n    float4 _114_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _246_speed : packoffset(c0);\n    float _246_fa_pad0 : packoffset(c0.y);\n    float _246_fa_pad1 : packoffset(c0.z);\n    float _246_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _417_fa_skin_info : packoffset(c0);\n    float4 _417_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _642 = int(_417_fa_skin_info.y);\n    return (_642 == (-2)) ? fa_anim_header : _642;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _652 = fa_morph_header();\n    if (_652 < 0)\n    {\n        return;\n    }\n    int param = _652;\n    float4 _661 = fa_pal_texel(param);\n    int _667 = min(int(_661.x), 64);\n    int _671 = int(_661.y);\n    int _676 = max(int(_661.z), 1);\n    int _680 = int(_661.w);\n    int _683 = _680 & 1;\n    int _684 = 1 + _683;\n    int _688 = _684 + ((_680 >> 1) & 1);\n    if (gl_VertexIndex >= _671)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _727;\n    for (int i = 0; i < _667; i++)\n    {\n        int param_1 = (_652 + 1) + (i >> 1);\n        float4 _722 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _727 = _722.xy;\n        }\n        else\n        {\n            _727 = _722.zw;\n        }\n        int _745 = ((int(_727.x) * _671) + gl_VertexIndex) * _688;\n        int param_2 = _745;\n        int param_3 = _676;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _727.y);\n        if (shading)\n        {\n            if (_683 != 0)\n            {\n                int param_4 = _745 + 1;\n                int param_5 = _676;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _727.y);\n            }\n            if ((_680 & 2) != 0)\n            {\n                int param_6 = _745 + _684;\n                int param_7 = _676;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _727.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _804 = tangent;\n    float3 _806 = _804.xyz + dt;\n    tangent.x = _806.x;\n    tangent.y = _806.y;\n    tangent.z = _806.z;\n    bool _820;\n    if (shading)\n    {\n        _820 = int(_417_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _820 = shading;\n    }\n    if (_820)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_680 & 2) != 0)\n        {\n            float4 _836 = tangent;\n            float4 _838 = tangent;\n            float4 _843 = tangent;\n            float3 _845 = _843.xyz * rsqrt(max(dot(_836.xyz, _838.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _845.x;\n            tangent.y = _845.y;\n            tangent.z = _845.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _383 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _383) & 65535u);\n    return float((weights[i >> 1] >> _383) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_417_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _430 = int(_417_fa_skin_layout.x);\n    if (_430 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _447 = asfloat(weights[i]);\n            int _460 = base + ((int(joints[i]) + ((_447 < 0.0f) ? 256 : 0)) * 3);\n            float _463 = abs(_447);\n            int param = _460;\n            r0 += (fa_pal_texel(param) * _463);\n            int param_1 = _460 + 1;\n            r1 += (fa_pal_texel(param_1) * _463);\n            int param_2 = _460 + 2;\n            r2 += (fa_pal_texel(param_2) * _463);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _430)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _514 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_514 == 0.0f)\n            {\n                break;\n            }\n            int _525 = base + (param_6 * 3);\n            total += _514;\n            int param_7 = _525;\n            r0 += (fa_pal_texel(param_7) * _514);\n            int param_8 = _525 + 1;\n            r1 += (fa_pal_texel(param_8) * _514);\n            int param_9 = _525 + 2;\n            r2 += (fa_pal_texel(param_9) * _514);\n        }\n        if ((_430 < 8) && (total > 0.0f))\n        {\n            float4 _563 = total.xxxx;\n            r0 /= _563;\n            r1 /= _563;\n            r2 /= _563;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _281 = cross(model[1].xyz, model[2].xyz);\n    float _285 = (dot(model[0].xyz, _281) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1072 = { mul(float4(position, 1.0f), model).xyz, (((_281 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _285, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _285), texcoord0 * _114_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1072;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_114_fa_time.x * _246_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _121 = _114_fa_stereo.x > 0.5f;\n    bool _131;\n    if (_121)\n    {\n        _131 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114_fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114_fa_view_proj;\n    }\n    return _133;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _150 = _114_fa_retro.x > 0.0f;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0f;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114_fa_retro.x * _114_fa_retro.y, _114_fa_retro.x) * 0.5f;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / _174.xx) * _170) + 0.5f.xx) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _198;\n    if (_114_fa_retro.z > 0.5f)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _877 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1076 = _877.uv;\n    VertexData param_6 = _877;\n    vertex(param_6);\n    _1076 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _906 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _906;\n    float4 param_7 = _906;\n    float4 _909 = fa_retro_snap(param_7);\n    clip = _909;\n    float2 param_8 = _1076;\n    float4 param_9 = _909;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_114_fa_stereo.x > 0.5f)\n    {\n        float _928 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1118 = clip;\n        inside = _1118.w + (_928 * _1118.x);\n        _1118.x = (0.5f * _1118.x) + ((0.5f * _928) * _1118.w);\n        clip = _1118;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1042 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1042, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_215",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_388",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_884",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2581",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _203_fa_camera_pos : packoffset(c0);\n    float4 _203_fa_ambient : packoffset(c1);\n    float4 _203_fa_base_color : packoffset(c2);\n    float4 _203_fa_emissive : packoffset(c3);\n    float4 _203_fa_model_emissive : packoffset(c4);\n    float4 _203_fa_pbr : packoffset(c5);\n    float4 _203_fa_maps : packoffset(c6);\n    float4 _203_fa_fog : packoffset(c7);\n    float4 _203_fa_fog_b : packoffset(c8);\n    float4 _203_fa_fog_c : packoffset(c9);\n    float4 _203_fa_counts : packoffset(c10);\n    float4 _203_fa_env_sky : packoffset(c11);\n    float4 _203_fa_env_horizon : packoffset(c12);\n    float4 _203_fa_time : packoffset(c13);\n    float4 _203_fa_cl_vpx : packoffset(c14);\n    float4 _203_fa_cl_vpy : packoffset(c15);\n    float4 _203_fa_cl_vpw : packoffset(c16);\n    float4 _203_fa_cl_fwd : packoffset(c17);\n    float4 _203_fa_cl_grid : packoffset(c18);\n    float4 _203_fa_cl_info : packoffset(c19);\n    float4 _203_fa_layers_a : packoffset(c20);\n    float4 _203_fa_layers_b : packoffset(c21);\n    float4 _203_fa_layers_c : packoffset(c22);\n    float4 _203_fa_layers_d : packoffset(c23);\n    float4 _203_fa_ct_a : packoffset(c24);\n    float4 _203_fa_ct_b : packoffset(c25);\n    float4 _203_fa_ct_vpx : packoffset(c26);\n    float4 _203_fa_ct_vpy : packoffset(c27);\n    float4 _203_fa_ct_vpw : packoffset(c28);\n    float4 _203_fa_ct_fwd : packoffset(c29);\n    float4 _203_fa_tr_a : packoffset(c30);\n    float4 _203_fa_tr_b : packoffset(c31);\n    float4 _203_fa_probe_sh[9] : packoffset(c32);\n    float4 _203_fa_atlas : packoffset(c41);\n    float4 _203_fa_rpa_tile : packoffset(c42);\n    float4 _203_fa_rpa_pos : packoffset(c43);\n    float4 _203_fa_rpa_bx : packoffset(c44);\n    float4 _203_fa_rpa_by : packoffset(c45);\n    float4 _203_fa_rpa_bz : packoffset(c46);\n    float4 _203_fa_rpb_tile : packoffset(c47);\n    float4 _203_fa_rpb_pos : packoffset(c48);\n    float4 _203_fa_rpb_bx : packoffset(c49);\n    float4 _203_fa_rpb_by : packoffset(c50);\n    float4 _203_fa_rpb_bz : packoffset(c51);\n    float4 _203_fa_gi : packoffset(c52);\n    float4 _203_fa_gi_px : packoffset(c53);\n    float4 _203_fa_retro : packoffset(c54);\n    float4 _203_fa_retro_b : packoffset(c55);\n    float4 _203_fa_layers_e : packoffset(c56);\n    float4 _203_fa_layers_f : packoffset(c57);\n    float4 _203_fa_leaf_a : packoffset(c58);\n    float4 _203_fa_leaf_b : packoffset(c59);\n    float4 _203_fa_weather : packoffset(c60);\n    float4 _203_fa_weather2 : packoffset(c61);\n    float4 _203_fa_weather3 : packoffset(c62);\n    float4 _203_fa_weather4 : packoffset(c63);\n    float4 _203_fa_camera_pos_r : packoffset(c64);\n    float4 _203_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _209;\n    if (_203_fa_retro_b.z > 0.5f)\n    {\n        _209 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _209 = uv;\n    }\n    return _209;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _186 = fa_linear_to_srgb(param);\n        c = _186;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _195 = fa_srgb_to_linear(param_1);\n            c = _195;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _72;\n    if (i.front_facing)\n    {\n        _72 = i.world_normal;\n    }\n    else\n    {\n        _72 = -i.world_normal;\n    }\n    float3 _97 = normalize(i.world_tangent.xyz - (_72 * dot(_72, i.world_tangent.xyz)));\n    float3 _125 = normalize(((_97 * m.x) + ((cross(_72, _97) * i.world_tangent.w) * m.y)) + (_72 * m.z));\n    float3 _128;\n    if (i.front_facing)\n    {\n        _128 = _125;\n    }\n    else\n    {\n        _128 = -_125;\n    }\n    return _128;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param = _203_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _262 = fa_tex_fix(param_2, param_3);\n    float4 _977 = base_t;\n    _977.x = _262.x;\n    _977.y = _262.y;\n    _977.z = _262.z;\n    base_t = _977;\n    float4 _278 = (_977 * _203_fa_base_color) * i.vertex_color;\n    float3 _920 = i.world_normal;\n    float2 _943 = 0.0f.xx;\n    if (_203_fa_maps.z > 0.5f)\n    {\n        float param_4 = _203_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _317 = fa_tex_fix(param_6, param_7);\n        float3 m = (_317 * 2.0f) - 1.0f.xxx;\n        bool _325 = _203_fa_layers_f.w > 0.5f;\n        bool _332;\n        if (_325)\n        {\n            _332 = _203_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _332 = _325;\n        }\n        if (_332)\n        {\n            _943 = m.xy;\n        }\n        else\n        {\n            float3 _341 = m;\n            float2 _343 = _341.xy * _203_fa_maps.x;\n            float3 _985 = _341;\n            _985.x = _343.x;\n            _985.y = _343.y;\n            m = _985;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _985;\n            _920 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_10 = _203_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _374 = fa_tex_fix(param_12, param_13);\n    float4 _988 = mrt;\n    _988.x = _374.x;\n    _988.y = _374.y;\n    _988.z = _374.z;\n    mrt = _988;\n    float4 _406 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w);\n    float param_14 = _203_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _406.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _418 = fa_tex_fix(param_16, param_17);\n    float param_18 = _203_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _203_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _450 = fa_tex_fix(param_20, param_21);\n    float _925 = _203_fa_layers_a.x;\n    float _926 = _203_fa_layers_a.y;\n    float _929 = _203_fa_layers_a.z;\n    float _928 = _203_fa_layers_b.w;\n    float _931 = _203_fa_layers_c.x;\n    if (_203_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_203_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _925 *= _418.y;\n            _926 *= _418.z;\n            _928 *= _406.w;\n        }\n        if (_203_fa_layers_c.z > 1.5f)\n        {\n            _929 *= mrt.x;\n            _931 *= mrt.w;\n        }\n    }\n    Surface _970 = { _278.xyz, _278.w, _920, clamp(_203_fa_pbr.x * _374.z, 0.0f, 1.0f), clamp(_203_fa_pbr.y * _374.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_203_fa_maps.y * (_418.x - 1.0f)), _203_fa_emissive.xyz + (_203_fa_model_emissive.xyz * _450), _925, _926, _203_fa_layers_b.xyz, _928, _929, _203_fa_layers_a.w, _931, _203_fa_layers_c.y, _203_fa_layers_d.xyz, _203_fa_tr_a.x, _203_fa_tr_a.y, _203_fa_tr_b.xyz, _203_fa_tr_a.z, _203_fa_layers_e.x, _203_fa_layers_e.y, _203_fa_layers_e.z, _203_fa_layers_f.xyz, _203_fa_layers_e.w, _943 };\n    return _970;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _791 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _791 = -_791;\n    }\n    float2 param = fa_uv;\n    float2 _620 = fa_retro_uv(param);\n    bool _628 = _203_fa_stereo_px.x > 0.0f;\n    bool _636;\n    if (_628)\n    {\n        _636 = gl_FragCoord.x >= _203_fa_stereo_px.x;\n    }\n    else\n    {\n        _636 = _628;\n    }\n    float4 _637;\n    if (_636)\n    {\n        _637 = _203_fa_camera_pos_r;\n    }\n    else\n    {\n        _637 = _203_fa_camera_pos;\n    }\n    float3 _650 = normalize(_637.xyz - fa_world_pos);\n    SurfaceInput _804 = { fa_world_pos, _791, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_1 = _804;\n    SurfaceInput _812 = { fa_world_pos, _791, fa_world_tangent, _620, fa_vertex_color, _650, gl_FrontFacing };\n    SurfaceInput param_2 = _812;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _665 = normalize(param_3.normal);\n    float3 _680 = normalize(float3(dot(fa_pre_r0, _665), dot(fa_pre_r1, _665), dot(fa_pre_r2, _665)));\n    float _692 = _680.z;\n    float2 e = _680.xy / ((abs(_680.x) + abs(_680.y)) + abs(_692)).xx;\n    if (_692 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _735 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _742;\n    if (_735)\n    {\n        _742 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _742 = _735;\n    }\n    if (_742)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _120_fa_view_proj : packoffset(c0);\n    row_major float4x4 _120_fa_light_vp : packoffset(c4);\n    float4 _120_fa_uv_scale : packoffset(c8);\n    float4 _120_fa_time : packoffset(c9);\n    float4 _120_fa_lm_so : packoffset(c10);\n    float4 _120_fa_retro : packoffset(c11);\n    float4 _120_fa_weather : packoffset(c12);\n    float4 _120_fa_weather2 : packoffset(c13);\n    float4 _120_fa_wind_a : packoffset(c14);\n    float4 _120_fa_wind_b : packoffset(c15);\n    row_major float4x4 _120_fa_view_proj_r : packoffset(c16);\n    float4 _120_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _258_speed : packoffset(c0);\n    float _258_fa_pad0 : packoffset(c0.y);\n    float _258_fa_pad1 : packoffset(c0.z);\n    float _258_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _406_fa_skin_info : packoffset(c0);\n    float4 _406_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _841_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _841_fa_vel_prev_vp : packoffset(c4);\n    float4 _841_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _409 = int(_406_fa_skin_info.y);\n    return (_409 == (-2)) ? fa_anim_header : _409;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _419 = fa_morph_header();\n    if (_419 < 0)\n    {\n        return;\n    }\n    int param = _419;\n    float4 _428 = fa_pal_texel(param);\n    int _434 = min(int(_428.x), 64);\n    int _438 = int(_428.y);\n    int _443 = max(int(_428.z), 1);\n    int _447 = int(_428.w);\n    int _450 = _447 & 1;\n    int _451 = 1 + _450;\n    int _455 = _451 + ((_447 >> 1) & 1);\n    if (gl_VertexIndex >= _438)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _494;\n    for (int i = 0; i < _434; i++)\n    {\n        int param_1 = (_419 + 1) + (i >> 1);\n        float4 _489 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _494 = _489.xy;\n        }\n        else\n        {\n            _494 = _489.zw;\n        }\n        int _512 = ((int(_494.x) * _438) + gl_VertexIndex) * _455;\n        int param_2 = _512;\n        int param_3 = _443;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _494.y);\n        if (shading)\n        {\n            if (_450 != 0)\n            {\n                int param_4 = _512 + 1;\n                int param_5 = _443;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _494.y);\n            }\n            if ((_447 & 2) != 0)\n            {\n                int param_6 = _512 + _451;\n                int param_7 = _443;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _494.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _571 = tangent;\n    float3 _573 = _571.xyz + dt;\n    tangent.x = _573.x;\n    tangent.y = _573.y;\n    tangent.z = _573.z;\n    bool _587;\n    if (shading)\n    {\n        _587 = int(_406_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _587 = shading;\n    }\n    if (_587)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_447 & 2) != 0)\n        {\n            float4 _603 = tangent;\n            float4 _605 = tangent;\n            float4 _610 = tangent;\n            float3 _612 = _610.xyz * rsqrt(max(dot(_603.xyz, _605.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _612.x;\n            tangent.y = _612.y;\n            tangent.z = _612.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _120_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _293 = cross(model[1].xyz, model[2].xyz);\n    float _297 = (dot(model[0].xyz, _293) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1132 = { mul(float4(position, 1.0f), model).xyz, (((_293 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _297, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _297), texcoord0 * _120_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1132;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _258_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _128 = _120_fa_stereo.x > 0.5f;\n    bool _138;\n    if (_128)\n    {\n        _138 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120_fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120_fa_view_proj;\n    }\n    return _140;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _156 = _120_fa_retro.x > 0.0f;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0f;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120_fa_retro.x * _120_fa_retro.y, _120_fa_retro.x) * 0.5f;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / _180.xx) * _176) + 0.5f.xx) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _204;\n    if (_120_fa_retro.z > 0.5f)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _639 = fa_pal_texel(param);\n    int _644 = min(int(_639.x), 64);\n    int _648 = int(_639.y);\n    int _653 = max(int(_639.z), 1);\n    int _657 = int(_639.w);\n    int _665 = (1 + (_657 & 1)) + ((_657 >> 1) & 1);\n    if (gl_VertexIndex >= _648)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _696;\n    for (int i = 0; i < _644; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _691 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _696 = _691.xy;\n        }\n        else\n        {\n            _696 = _691.zw;\n        }\n        int param_2 = ((int(_696.x) * _648) + gl_VertexIndex) * _665;\n        int param_3 = _653;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _696.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _732 = int(_406_fa_skin_info.z);\n    int hp = _732;\n    if (_732 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _845;\n    if (has_prev)\n    {\n        _845 = _841_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _845 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _860 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1133 = _860.world_pos;\n    float2 _1136 = _860.uv;\n    VertexData param_6 = _860;\n    vertex(param_6);\n    _1133 = param_6.world_pos;\n    _1136 = param_6.uv;\n    float4 _874 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _892 = mul(_874, fa_view_proj_eye());\n    float4 clip = _892;\n    float4 param_7 = _892;\n    float4 _898 = fa_retro_snap(param_7);\n    clip = _898;\n    float2 param_8 = _1136;\n    float4 param_9 = _898;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1133, 1.0f), _120_fa_light_vp).z;\n    fa_pre_r0 = float3(_120_fa_light_vp[0].x, _120_fa_light_vp[1].x, _120_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120_fa_light_vp[0].y, _120_fa_light_vp[1].y, _120_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120_fa_light_vp[0].z, _120_fa_light_vp[1].z, _120_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_845)\n    {\n        fa_vtime.x = _841_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_874, _841_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _841_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_228",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_378",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_814",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _144_fa_view_proj : packoffset(c0);\n    row_major float4x4 _144_fa_light_vp : packoffset(c4);\n    float4 _144_fa_uv_scale : packoffset(c8);\n    float4 _144_fa_time : packoffset(c9);\n    float4 _144_fa_lm_so : packoffset(c10);\n    float4 _144_fa_retro : packoffset(c11);\n    float4 _144_fa_weather : packoffset(c12);\n    float4 _144_fa_weather2 : packoffset(c13);\n    float4 _144_fa_wind_a : packoffset(c14);\n    float4 _144_fa_wind_b : packoffset(c15);\n    row_major float4x4 _144_fa_view_proj_r : packoffset(c16);\n    float4 _144_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _281_speed : packoffset(c0);\n    float _281_fa_pad0 : packoffset(c0.y);\n    float _281_fa_pad1 : packoffset(c0.z);\n    float _281_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _451_fa_skin_info : packoffset(c0);\n    float4 _451_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1319_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1319_fa_vel_prev_vp : packoffset(c4);\n    float4 _1319_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _892 = int(_451_fa_skin_info.y);\n    return (_892 == (-2)) ? fa_anim_header : _892;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _902 = fa_morph_header();\n    if (_902 < 0)\n    {\n        return;\n    }\n    int param = _902;\n    float4 _911 = fa_pal_texel(param);\n    int _917 = min(int(_911.x), 64);\n    int _921 = int(_911.y);\n    int _926 = max(int(_911.z), 1);\n    int _930 = int(_911.w);\n    int _933 = _930 & 1;\n    int _934 = 1 + _933;\n    int _938 = _934 + ((_930 >> 1) & 1);\n    if (gl_VertexIndex >= _921)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _977;\n    for (int i = 0; i < _917; i++)\n    {\n        int param_1 = (_902 + 1) + (i >> 1);\n        float4 _972 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _977 = _972.xy;\n        }\n        else\n        {\n            _977 = _972.zw;\n        }\n        int _995 = ((int(_977.x) * _921) + gl_VertexIndex) * _938;\n        int param_2 = _995;\n        int param_3 = _926;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _977.y);\n        if (shading)\n        {\n            if (_933 != 0)\n            {\n                int param_4 = _995 + 1;\n                int param_5 = _926;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _977.y);\n            }\n            if ((_930 & 2) != 0)\n            {\n                int param_6 = _995 + _934;\n                int param_7 = _926;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _977.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1054 = tangent;\n    float3 _1056 = _1054.xyz + dt;\n    tangent.x = _1056.x;\n    tangent.y = _1056.y;\n    tangent.z = _1056.z;\n    bool _1070;\n    if (shading)\n    {\n        _1070 = int(_451_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1070 = shading;\n    }\n    if (_1070)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_930 & 2) != 0)\n        {\n            float4 _1086 = tangent;\n            float4 _1088 = tangent;\n            float4 _1093 = tangent;\n            float3 _1095 = _1093.xyz * rsqrt(max(dot(_1086.xyz, _1088.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1095.x;\n            tangent.y = _1095.y;\n            tangent.z = _1095.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _417 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _417) & 65535u);\n    return float((weights[i >> 1] >> _417) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_451_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _463 = int(_451_fa_skin_layout.x);\n    if (_463 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _480 = asfloat(weights[i]);\n            int _493 = base + ((int(joints[i]) + ((_480 < 0.0f) ? 256 : 0)) * 3);\n            float _496 = abs(_480);\n            int param = _493;\n            r0 += (fa_pal_texel(param) * _496);\n            int param_1 = _493 + 1;\n            r1 += (fa_pal_texel(param_1) * _496);\n            int param_2 = _493 + 2;\n            r2 += (fa_pal_texel(param_2) * _496);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _463)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _547 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_547 == 0.0f)\n            {\n                break;\n            }\n            int _558 = base + (param_6 * 3);\n            total += _547;\n            int param_7 = _558;\n            r0 += (fa_pal_texel(param_7) * _547);\n            int param_8 = _558 + 1;\n            r1 += (fa_pal_texel(param_8) * _547);\n            int param_9 = _558 + 2;\n            r2 += (fa_pal_texel(param_9) * _547);\n        }\n        if ((_463 < 8) && (total > 0.0f))\n        {\n            float4 _596 = total.xxxx;\n            r0 /= _596;\n            r1 /= _596;\n            r2 /= _596;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _144_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _316 = cross(model[1].xyz, model[2].xyz);\n    float _320 = (dot(model[0].xyz, _316) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1631 = { mul(float4(position, 1.0f), model).xyz, (((_316 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _320, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _320), texcoord0 * _144_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1631;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _281_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _151 = _144_fa_stereo.x > 0.5f;\n    bool _161;\n    if (_151)\n    {\n        _161 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144_fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144_fa_view_proj;\n    }\n    return _163;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _179 = _144_fa_retro.x > 0.0f;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0f;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144_fa_retro.x * _144_fa_retro.y, _144_fa_retro.x) * 0.5f;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / _203.xx) * _199) + 0.5f.xx) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _227;\n    if (_144_fa_retro.z > 0.5f)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_451_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _681 = int(_451_fa_skin_layout.x);\n    if (_681 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _698 = asfloat(weights[i]);\n            int _710 = base + ((int(joints[i]) + ((_698 < 0.0f) ? 256 : 0)) * 3);\n            float _713 = abs(_698);\n            int param = _710;\n            r0 += (fa_prev_pal_texel(param) * _713);\n            int param_1 = _710 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _713);\n            int param_2 = _710 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _713);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _681)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _764 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_764 == 0.0f)\n            {\n                break;\n            }\n            int _775 = base + (param_6 * 3);\n            total += _764;\n            int param_7 = _775;\n            r0 += (fa_prev_pal_texel(param_7) * _764);\n            int param_8 = _775 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _764);\n            int param_9 = _775 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _764);\n        }\n        if ((_681 < 8) && (total > 0.0f))\n        {\n            float4 _813 = total.xxxx;\n            r0 /= _813;\n            r1 /= _813;\n            r2 /= _813;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1122 = fa_pal_texel(param);\n    int _1127 = min(int(_1122.x), 64);\n    int _1131 = int(_1122.y);\n    int _1136 = max(int(_1122.z), 1);\n    int _1140 = int(_1122.w);\n    int _1148 = (1 + (_1140 & 1)) + ((_1140 >> 1) & 1);\n    if (gl_VertexIndex >= _1131)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1179;\n    for (int i = 0; i < _1127; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1174 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1179 = _1174.xy;\n        }\n        else\n        {\n            _1179 = _1174.zw;\n        }\n        int param_2 = ((int(_1179.x) * _1131) + gl_VertexIndex) * _1148;\n        int param_3 = _1136;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1179.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1215 = int(_451_fa_skin_info.z);\n    int hp = _1215;\n    if (_1215 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1515 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1515, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1323;\n    if (has_prev)\n    {\n        _1323 = _1319_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1323 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1338 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1632 = _1338.world_pos;\n    float2 _1635 = _1338.uv;\n    VertexData param_6 = _1338;\n    vertex(param_6);\n    _1632 = param_6.world_pos;\n    _1635 = param_6.uv;\n    float4 _1352 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1370 = mul(_1352, fa_view_proj_eye());\n    float4 clip = _1370;\n    float4 param_7 = _1370;\n    float4 _1376 = fa_retro_snap(param_7);\n    clip = _1376;\n    float2 param_8 = _1635;\n    float4 param_9 = _1376;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1632, 1.0f), _144_fa_light_vp).z;\n    fa_pre_r0 = float3(_144_fa_light_vp[0].x, _144_fa_light_vp[1].x, _144_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144_fa_light_vp[0].y, _144_fa_light_vp[1].y, _144_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144_fa_light_vp[0].z, _144_fa_light_vp[1].z, _144_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1323)\n    {\n        fa_vtime.x = _1319_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1352, _1319_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1319_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1597 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1597, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_251",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_423",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1292",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _109_fa_view_proj : packoffset(c0);\n    row_major float4x4 _109_fa_light_vp : packoffset(c4);\n    float4 _109_fa_uv_scale : packoffset(c8);\n    float4 _109_fa_time : packoffset(c9);\n    float4 _109_fa_lm_so : packoffset(c10);\n    float4 _109_fa_retro : packoffset(c11);\n    float4 _109_fa_weather : packoffset(c12);\n    float4 _109_fa_weather2 : packoffset(c13);\n    float4 _109_fa_wind_a : packoffset(c14);\n    float4 _109_fa_wind_b : packoffset(c15);\n    row_major float4x4 _109_fa_view_proj_r : packoffset(c16);\n    float4 _109_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _118_speed : packoffset(c0);\n    float _118_fa_pad0 : packoffset(c0.y);\n    float _118_fa_pad1 : packoffset(c0.z);\n    float _118_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _274_fa_skin_info : packoffset(c0);\n    float4 _274_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _277 = int(_274_fa_skin_info.y);\n    return (_277 == (-2)) ? fa_anim_header : _277;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _287 = fa_morph_header();\n    if (_287 < 0)\n    {\n        return;\n    }\n    int param = _287;\n    float4 _296 = fa_pal_texel(param);\n    int _302 = min(int(_296.x), 64);\n    int _306 = int(_296.y);\n    int _311 = max(int(_296.z), 1);\n    int _315 = int(_296.w);\n    int _318 = _315 & 1;\n    int _319 = 1 + _318;\n    int _323 = _319 + ((_315 >> 1) & 1);\n    if (gl_VertexIndex >= _306)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _363;\n    for (int i = 0; i < _302; i++)\n    {\n        int param_1 = (_287 + 1) + (i >> 1);\n        float4 _358 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _363 = _358.xy;\n        }\n        else\n        {\n            _363 = _358.zw;\n        }\n        int _381 = ((int(_363.x) * _306) + gl_VertexIndex) * _323;\n        int param_2 = _381;\n        int param_3 = _311;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _363.y);\n        if (shading)\n        {\n            if (_318 != 0)\n            {\n                int param_4 = _381 + 1;\n                int param_5 = _311;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _363.y);\n            }\n            if ((_315 & 2) != 0)\n            {\n                int param_6 = _381 + _319;\n                int param_7 = _311;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _363.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _440 = tangent;\n    float3 _442 = _440.xyz + dt;\n    tangent.x = _442.x;\n    tangent.y = _442.y;\n    tangent.z = _442.z;\n    bool _456;\n    if (shading)\n    {\n        _456 = int(_274_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _456 = shading;\n    }\n    if (_456)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_315 & 2) != 0)\n        {\n            float4 _472 = tangent;\n            float4 _474 = tangent;\n            float4 _479 = tangent;\n            float3 _481 = _479.xyz * rsqrt(max(dot(_472.xyz, _474.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _481.x;\n            tangent.y = _481.y;\n            tangent.z = _481.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _159 = (dot(model[0].xyz, _154) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _654 = { mul(float4(position, 1.0f), model).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _159, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _159), texcoord0 * _109_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _654;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_109_fa_time.x * _118_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _109_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_109",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_118",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_274",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _125_fa_view_proj : packoffset(c0);\n    row_major float4x4 _125_fa_light_vp : packoffset(c4);\n    float4 _125_fa_uv_scale : packoffset(c8);\n    float4 _125_fa_time : packoffset(c9);\n    float4 _125_fa_lm_so : packoffset(c10);\n    float4 _125_fa_retro : packoffset(c11);\n    float4 _125_fa_weather : packoffset(c12);\n    float4 _125_fa_weather2 : packoffset(c13);\n    float4 _125_fa_wind_a : packoffset(c14);\n    float4 _125_fa_wind_b : packoffset(c15);\n    row_major float4x4 _125_fa_view_proj_r : packoffset(c16);\n    float4 _125_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _133_speed : packoffset(c0);\n    float _133_fa_pad0 : packoffset(c0.y);\n    float _133_fa_pad1 : packoffset(c0.z);\n    float _133_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _311_fa_skin_info : packoffset(c0);\n    float4 _311_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _277 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _277) & 65535u);\n    return float((weights[i >> 1] >> _277) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_311_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _324 = int(_311_fa_skin_layout.x);\n    if (_324 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _341 = asfloat(weights[i]);\n            int _354 = base + ((int(joints[i]) + ((_341 < 0.0f) ? 256 : 0)) * 3);\n            float _357 = abs(_341);\n            int param = _354;\n            r0 += (fa_pal_texel(param) * _357);\n            int param_1 = _354 + 1;\n            r1 += (fa_pal_texel(param_1) * _357);\n            int param_2 = _354 + 2;\n            r2 += (fa_pal_texel(param_2) * _357);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _324)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _408 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_408 == 0.0f)\n            {\n                break;\n            }\n            int _419 = base + (param_6 * 3);\n            total += _408;\n            int param_7 = _419;\n            r0 += (fa_pal_texel(param_7) * _408);\n            int param_8 = _419 + 1;\n            r1 += (fa_pal_texel(param_8) * _408);\n            int param_9 = _419 + 2;\n            r2 += (fa_pal_texel(param_9) * _408);\n        }\n        if ((_324 < 8) && (total > 0.0f))\n        {\n            float4 _457 = total.xxxx;\n            r0 /= _457;\n            r1 /= _457;\n            r2 /= _457;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _536 = int(_311_fa_skin_info.y);\n    return (_536 == (-2)) ? fa_anim_header : _536;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _546 = fa_morph_header();\n    if (_546 < 0)\n    {\n        return;\n    }\n    int param = _546;\n    float4 _555 = fa_pal_texel(param);\n    int _561 = min(int(_555.x), 64);\n    int _565 = int(_555.y);\n    int _570 = max(int(_555.z), 1);\n    int _574 = int(_555.w);\n    int _577 = _574 & 1;\n    int _578 = 1 + _577;\n    int _582 = _578 + ((_574 >> 1) & 1);\n    if (gl_VertexIndex >= _565)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _622;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (_546 + 1) + (i >> 1);\n        float4 _617 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _622 = _617.xy;\n        }\n        else\n        {\n            _622 = _617.zw;\n        }\n        int _640 = ((int(_622.x) * _565) + gl_VertexIndex) * _582;\n        int param_2 = _640;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _622.y);\n        if (shading)\n        {\n            if (_577 != 0)\n            {\n                int param_4 = _640 + 1;\n                int param_5 = _570;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _622.y);\n            }\n            if ((_574 & 2) != 0)\n            {\n                int param_6 = _640 + _578;\n                int param_7 = _570;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _622.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _699 = tangent;\n    float3 _701 = _699.xyz + dt;\n    tangent.x = _701.x;\n    tangent.y = _701.y;\n    tangent.z = _701.z;\n    bool _715;\n    if (shading)\n    {\n        _715 = int(_311_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _715 = shading;\n    }\n    if (_715)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_574 & 2) != 0)\n        {\n            float4 _731 = tangent;\n            float4 _733 = tangent;\n            float4 _738 = tangent;\n            float3 _740 = _738.xyz * rsqrt(max(dot(_731.xyz, _733.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _740.x;\n            tangent.y = _740.y;\n            tangent.z = _740.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _174 = (dot(model[0].xyz, _169) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _923 = { mul(float4(position, 1.0f), model).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _174, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _174), texcoord0 * _125_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _923;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_125_fa_time.x * _133_speed);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _826 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_826, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _125_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_125",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_133",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_311",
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
