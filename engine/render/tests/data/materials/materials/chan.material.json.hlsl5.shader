{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "a4bf7ef5a00915593762c45dd167b095002d8f1589140a8600b8ddf72f45d5e3",
  "slang": "hlsl5",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _507 = { mul(float4(position, 1.0f), model).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _507;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _76 = _67_fa_stereo.x > 0.5f;\n    bool _86;\n    if (_76)\n    {\n        _86 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67_fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67_fa_view_proj;\n    }\n    return _88;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _105 = _67_fa_retro.x > 0.0f;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0f;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / _129.xx) * _125) + 0.5f.xx) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _153;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _511 = _321.uv;\n    VertexData param_6 = _321;\n    vertex(param_6);\n    _511 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _350 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _350;\n    float4 param_7 = _350;\n    float4 _353 = fa_retro_snap(param_7);\n    clip = _353;\n    float2 param_8 = _511;\n    float4 param_9 = _353;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_67_fa_stereo.x > 0.5f)\n    {\n        float _372 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _533 = clip;\n        inside = _533.w + (_372 * _533.x);\n        _533.x = (0.5f * _533.x) + ((0.5f * _372) * _533.w);\n        clip = _533;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = float3((fa_attr_uv1 * _67_fa_lm_so.xy) + _67_fa_lm_so.zw, float(_67_fa_lm_so.x > 0.0f));\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7052[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _958_fa_camera_pos : packoffset(c0);\n    float4 _958_fa_ambient : packoffset(c1);\n    float4 _958_fa_base_color : packoffset(c2);\n    float4 _958_fa_emissive : packoffset(c3);\n    float4 _958_fa_model_emissive : packoffset(c4);\n    float4 _958_fa_pbr : packoffset(c5);\n    float4 _958_fa_maps : packoffset(c6);\n    float4 _958_fa_fog : packoffset(c7);\n    float4 _958_fa_fog_b : packoffset(c8);\n    float4 _958_fa_fog_c : packoffset(c9);\n    float4 _958_fa_counts : packoffset(c10);\n    float4 _958_fa_env_sky : packoffset(c11);\n    float4 _958_fa_env_horizon : packoffset(c12);\n    float4 _958_fa_time : packoffset(c13);\n    float4 _958_fa_cl_vpx : packoffset(c14);\n    float4 _958_fa_cl_vpy : packoffset(c15);\n    float4 _958_fa_cl_vpw : packoffset(c16);\n    float4 _958_fa_cl_fwd : packoffset(c17);\n    float4 _958_fa_cl_grid : packoffset(c18);\n    float4 _958_fa_cl_info : packoffset(c19);\n    float4 _958_fa_layers_a : packoffset(c20);\n    float4 _958_fa_layers_b : packoffset(c21);\n    float4 _958_fa_layers_c : packoffset(c22);\n    float4 _958_fa_layers_d : packoffset(c23);\n    float4 _958_fa_ct_a : packoffset(c24);\n    float4 _958_fa_ct_b : packoffset(c25);\n    float4 _958_fa_ct_vpx : packoffset(c26);\n    float4 _958_fa_ct_vpy : packoffset(c27);\n    float4 _958_fa_ct_vpw : packoffset(c28);\n    float4 _958_fa_ct_fwd : packoffset(c29);\n    float4 _958_fa_tr_a : packoffset(c30);\n    float4 _958_fa_tr_b : packoffset(c31);\n    float4 _958_fa_probe_sh[9] : packoffset(c32);\n    float4 _958_fa_atlas : packoffset(c41);\n    float4 _958_fa_rpa_tile : packoffset(c42);\n    float4 _958_fa_rpa_pos : packoffset(c43);\n    float4 _958_fa_rpa_bx : packoffset(c44);\n    float4 _958_fa_rpa_by : packoffset(c45);\n    float4 _958_fa_rpa_bz : packoffset(c46);\n    float4 _958_fa_rpb_tile : packoffset(c47);\n    float4 _958_fa_rpb_pos : packoffset(c48);\n    float4 _958_fa_rpb_bx : packoffset(c49);\n    float4 _958_fa_rpb_by : packoffset(c50);\n    float4 _958_fa_rpb_bz : packoffset(c51);\n    float4 _958_fa_gi : packoffset(c52);\n    float4 _958_fa_gi_px : packoffset(c53);\n    float4 _958_fa_pv : packoffset(c54);\n    float4 _958_fa_retro : packoffset(c55);\n    float4 _958_fa_retro_b : packoffset(c56);\n    float4 _958_fa_layers_e : packoffset(c57);\n    float4 _958_fa_layers_f : packoffset(c58);\n    float4 _958_fa_leaf_a : packoffset(c59);\n    float4 _958_fa_leaf_b : packoffset(c60);\n    float4 _958_fa_weather : packoffset(c61);\n    float4 _958_fa_weather2 : packoffset(c62);\n    float4 _958_fa_vt[5] : packoffset(c63);\n    float4 _958_fa_weather3 : packoffset(c68);\n    float4 _958_fa_weather4 : packoffset(c69);\n    float4 _958_fa_camera_pos_r : packoffset(c70);\n    float4 _958_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2654_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2654_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2654_fa_shadow_info[4] : packoffset(c20);\n    float4 _2654_fa_shadow_split : packoffset(c24);\n    float4 _2654_fa_shadow_cfg : packoffset(c25);\n    float4 _2654_fa_shadow_bias : packoffset(c26);\n    float4 _2654_fa_shadow_eye : packoffset(c27);\n    float4 _2654_fa_shadow_fwd : packoffset(c28);\n    float4 _2654_fa_shadow_lcfg : packoffset(c29);\n    float4 _2654_fa_vsm_win[12] : packoffset(c30);\n    float4 _2654_fa_vsm_ax : packoffset(c42);\n    float4 _2654_fa_vsm_ay : packoffset(c43);\n    float4 _2654_fa_vsm_az : packoffset(c44);\n    float4 _2654_fa_vsm_sel : packoffset(c45);\n    float4 _2654_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10719;\n    if (_958_fa_retro_b.z > 0.5f)\n    {\n        _10719 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10719 = uv;\n    }\n    return _10719;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1916 = _958_fa_cl_info.x < 0.0f;\n    bool _1923;\n    if (!_1916)\n    {\n        _1923 = _958_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1923 = _1916;\n    }\n    bool _1931;\n    if (!_1923)\n    {\n        _1931 = _958_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1931 = _1923;\n    }\n    bool _1938;\n    if (!_1931)\n    {\n        _1938 = _958_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1938 = _1931;\n    }\n    bool _1945;\n    if (!_1938)\n    {\n        _1945 = _958_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1945 = _1938;\n    }\n    if (_1945)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1955 = float4(world_pos, 1.0f);\n    float _1961 = dot(_958_fa_cl_vpw, _1955);\n    if (!(_1961 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1983 = float2(dot(_958_fa_cl_vpx, _1955), dot(_958_fa_cl_vpy, _1955)) / _1961.xx;\n    int _1987 = int(_958_fa_cl_grid.x);\n    int _1991 = int(_958_fa_cl_grid.y);\n    int param = (int(_958_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_958_fa_cl_fwd.xyz, world_pos) + _958_fa_cl_fwd.w, _958_fa_cl_grid.w) / _958_fa_cl_grid.w) * _958_fa_cl_grid.z)), 0, int(_958_fa_cl_info.y) - 1) * _1991) + clamp(int(floor(((_1983.y * 0.5f) + 0.5f) * _958_fa_cl_grid.y)), 0, _1991 - 1)) * _1987)) + clamp(int(floor(((_1983.x * 0.5f) + 0.5f) * _958_fa_cl_grid.x)), 0, _1987 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2067 = fa_cluster_texel(param);\n    return int2(int(_2067.x), int(_2067.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9034 = dot(_958_fa_ct_fwd.xyz, world_pos) + _958_fa_ct_fwd.w;\n    float _9037 = fwidth(_9034);\n    bool _9040 = _958_fa_ct_b.y > 0.5f;\n    bool _9047;\n    if (!_9040)\n    {\n        _9047 = _958_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9047 = _9040;\n    }\n    if (_9047)\n    {\n        fa_rt_slope = min(1.5f * _9037, 0.100000001490116119384765625f * _9034);\n    }\n    fa_cl_ndir = int(_958_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9062 = fa_cluster_lookup(param);\n    fa_cl_slot = _9062.x;\n    fa_cl_local = _9062.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10297;\n    if (info.x < 0.0f)\n    {\n        _10297 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10297 = info.x;\n    }\n    int _10308 = int(_10297);\n    int param = _10308 + (level >> 1);\n    float4 _10315 = fa_vt_texel(param);\n    float2 _10320;\n    if ((level & 1) == 0)\n    {\n        _10320 = _10315.xy;\n    }\n    else\n    {\n        _10320 = _10315.zw;\n    }\n    float2 _10338 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10341 = frac(uv);\n    float2 _10355 = min(floor((_10341 * _10338) * 0.0078125f.xx), ceil(_10338 * 0.0078125f.xx) - 1.0f.xx);\n    int _10371 = (int(_10320.x) + (int(_10355.y) * int(_10320.y))) + int(_10355.x);\n    int param_1 = (_10308 + 8) + (_10371 >> 2);\n    float4 _10379 = fa_vt_texel(param_1);\n    int _10382 = _10371 & 3;\n    float _10386;\n    if (_10382 == 0)\n    {\n        _10386 = _10379.x;\n    }\n    else\n    {\n        float _10394;\n        if (_10382 == 1)\n        {\n            _10394 = _10379.y;\n        }\n        else\n        {\n            float _10402;\n            if (_10382 == 2)\n            {\n                _10402 = _10379.z;\n            }\n            else\n            {\n                _10402 = _10379.w;\n            }\n            _10394 = _10402;\n        }\n        _10386 = _10394;\n    }\n    float _10416 = max(_10386 - 1.0f, 0.0f);\n    float _10421 = floor(_10416 * 0.000244140625f);\n    float _10426 = _10416 - (_10421 * 4096.0f);\n    float _10430 = floor(_10426 * 0.015625f);\n    float2 _10446 = max(floor(info.yz * exp2(-_10421)), 1.0f.xx);\n    return float4((((float2(_10426 - (_10430 * 64.0f), _10430) * 136.0f) + 4.0f.xx) + clamp((_10341 * _10446) - (min(floor(_10355 * exp2(float(level) - _10421)), ceil(_10446 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10446 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10499 = dx * info.yz;\n    float2 _10504 = dy * info.yz;\n    float _10508 = dot(_10499, _10499);\n    float _10512 = dot(_10504, _10504);\n    float _10533 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10542 = clamp((0.5f * log2(max(max(min(_10508, _10512), max(_10508, _10512) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10533);\n    float _10545 = floor(_10542);\n    weight = _10542 - _10545;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10545);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10545 + 1.0f, _10533));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10572 = dx * tap.zw;\n    float2 _10577 = dy * tap.zw;\n    float _10585 = max(length(_10572), length(_10577)) * side;\n    float _10589;\n    if (_10585 > 4.0f)\n    {\n        _10589 = 4.0f / _10585;\n    }\n    else\n    {\n        _10589 = 1.0f;\n    }\n    return float4(_10572 * _10589, _10577 * _10589);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10631 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10637 = min(_10631, 128.0f.xx - _10631);\n    float3 _10650 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10658 = (min(_10637.x, _10637.y) < 2.0f).xxx;\n    return float4(float3(_10658.x ? 0.0f.xxx.x : _10650.x, _10658.y ? 0.0f.xxx.y : _10650.y, _10658.z ? 0.0f.xxx.z : _10650.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10703 = fa_linear_to_srgb(param);\n        c = _10703;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10711 = fa_srgb_to_linear(param_1);\n            c = _10711;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _765;\n    if (i.front_facing)\n    {\n        _765 = i.world_normal;\n    }\n    else\n    {\n        _765 = -i.world_normal;\n    }\n    float3 _789 = normalize(i.world_tangent.xyz - (_765 * dot(_765, i.world_tangent.xyz)));\n    float3 _816 = normalize(((_789 * m.x) + ((cross(_765, _789) * i.world_tangent.w) * m.y)) + (_765 * m.z));\n    float3 _819;\n    if (i.front_facing)\n    {\n        _819 = _816;\n    }\n    else\n    {\n        _819 = -_816;\n    }\n    return _819;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10848 = ddx(i.uv);\n    float2 _10852 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_958_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _958_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10848;\n        float2 param_3 = _10852;\n        float param_4 = _958_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10848;\n        float2 param_9 = _10852;\n        float4 param_10 = param_5;\n        float param_11 = _958_fa_vt[0].w;\n        float4 _10892 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10848;\n        float2 param_13 = _10852;\n        float4 param_14 = param_6;\n        float param_15 = _958_fa_vt[0].w;\n        float4 _10903 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10892.xy, _10892.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10903.xy, _10903.zw), param_7.xxxx);\n        if (_958_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _958_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _958_fa_env_horizon.w);\n    }\n    float param_19 = _958_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _10962 = fa_tex_fix(param_21, param_22);\n    float4 _16252 = base_t;\n    _16252.x = _10962.x;\n    _16252.y = _10962.y;\n    _16252.z = _10962.z;\n    base_t = _16252;\n    float4 _10976 = (_16252 * _958_fa_base_color) * i.vertex_color;\n    float3 _15901 = i.world_normal;\n    float2 _15924 = 0.0f.xx;\n    if (_958_fa_maps.z > 0.5f)\n    {\n        float2 _10996 = ddx(i.uv);\n        float2 _11000 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_958_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _958_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _10996;\n            float2 param_26 = _11000;\n            float param_27 = _958_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _10996;\n            float2 param_32 = _11000;\n            float4 param_33 = param_28;\n            float param_34 = _958_fa_vt[1].w;\n            float4 _11039 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _10996;\n            float2 param_36 = _11000;\n            float4 param_37 = param_29;\n            float param_38 = _958_fa_vt[1].w;\n            float4 _11050 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11039.xy, _11039.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11050.xy, _11050.zw), param_30.xxxx);\n            if (_958_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _958_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _958_fa_env_horizon.w);\n        }\n        float param_42 = _958_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11109 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11109 * 2.0f) - 1.0f.xxx;\n        bool _11116 = _958_fa_layers_f.w > 0.5f;\n        bool _11123;\n        if (_11116)\n        {\n            _11123 = _958_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11123 = _11116;\n        }\n        if (_11123)\n        {\n            _15924 = m.xy;\n        }\n        else\n        {\n            float3 _11132 = m;\n            float2 _11134 = _11132.xy * _958_fa_maps.x;\n            float3 _16261 = _11132;\n            _16261.x = _11134.x;\n            _16261.y = _11134.y;\n            m = _16261;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _16261;\n            _15901 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11148 = ddx(i.uv);\n    float2 _11152 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_958_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _958_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11148;\n        float2 param_51 = _11152;\n        float param_52 = _958_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11148;\n        float2 param_57 = _11152;\n        float4 param_58 = param_53;\n        float param_59 = _958_fa_vt[2].w;\n        float4 _11191 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11148;\n        float2 param_61 = _11152;\n        float4 param_62 = param_54;\n        float param_63 = _958_fa_vt[2].w;\n        float4 _11202 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11191.xy, _11191.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11202.xy, _11202.zw), param_55.xxxx);\n        if (_958_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _958_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _958_fa_env_horizon.w);\n    }\n    float param_67 = _958_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11260 = fa_tex_fix(param_69, param_70);\n    float4 _16265 = mrt;\n    _16265.x = _11260.x;\n    _16265.y = _11260.y;\n    _16265.z = _11260.z;\n    mrt = _16265;\n    float2 _11284 = ddx(i.uv);\n    float2 _11288 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_958_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _958_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11284;\n        float2 param_74 = _11288;\n        float param_75 = _958_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11284;\n        float2 param_80 = _11288;\n        float4 param_81 = param_76;\n        float param_82 = _958_fa_vt[3].w;\n        float4 _11327 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11284;\n        float2 param_84 = _11288;\n        float4 param_85 = param_77;\n        float param_86 = _958_fa_vt[3].w;\n        float4 _11338 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11327.xy, _11327.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11338.xy, _11338.zw), param_78.xxxx);\n        if (_958_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _958_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _958_fa_env_horizon.w);\n    }\n    float param_90 = _958_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11397 = fa_tex_fix(param_92, param_93);\n    float2 _11409 = ddx(i.uv);\n    float2 _11413 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_958_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _958_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11409;\n        float2 param_97 = _11413;\n        float param_98 = _958_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11409;\n        float2 param_103 = _11413;\n        float4 param_104 = param_99;\n        float param_105 = _958_fa_vt[4].w;\n        float4 _11452 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11409;\n        float2 param_107 = _11413;\n        float4 param_108 = param_100;\n        float param_109 = _958_fa_vt[4].w;\n        float4 _11463 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11452.xy, _11452.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11463.xy, _11463.zw), param_101.xxxx);\n        if (_958_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _958_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _958_fa_env_horizon.w);\n    }\n    float param_113 = _958_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11527 = fa_tex_fix(param_115, param_116);\n    float _15906 = _958_fa_layers_a.x;\n    float _15907 = _958_fa_layers_a.y;\n    float _15910 = _958_fa_layers_a.z;\n    float _15909 = _958_fa_layers_b.w;\n    float _15912 = _958_fa_layers_c.x;\n    if (_958_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_958_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _15906 *= _11397.y;\n            _15907 *= _11397.z;\n            _15909 *= occ_t.w;\n        }\n        if (_958_fa_layers_c.z > 1.5f)\n        {\n            _15910 *= mrt.x;\n            _15912 *= mrt.w;\n        }\n    }\n    Surface _15951 = { _10976.xyz, _10976.w, _15901, clamp(_958_fa_pbr.x * _11260.z, 0.0f, 1.0f), clamp(_958_fa_pbr.y * _11260.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_958_fa_maps.y * (_11397.x - 1.0f)), _958_fa_emissive.xyz + (_958_fa_model_emissive.xyz * _11527), _15906, _15907, _958_fa_layers_b.xyz, _15909, _15910, _958_fa_layers_a.w, _15912, _958_fa_layers_c.y, _958_fa_layers_d.xyz, _958_fa_tr_a.x, _958_fa_tr_a.y, _958_fa_tr_b.xyz, _958_fa_tr_a.z, _958_fa_layers_e.x, _958_fa_layers_e.y, _958_fa_layers_e.z, _958_fa_layers_f.xyz, _958_fa_layers_e.w, _15924 };\n    return _15951;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0f));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2147 = rect.zw - rect.xy;\n    float2 _2151 = _2147 * atlas;\n    float2 _2155 = ddx * _2151;\n    float2 _2159 = ddy * _2151;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2147), clamp(0.5f * log2(max(max(dot(_2155, _2155), dot(_2159, _2159)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2192 = _958_fa_counts.y < 0.5f;\n    bool _2199;\n    if (!_2192)\n    {\n        _2199 = _958_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2199 = _2192;\n    }\n    if (_2199)\n    {\n        return;\n    }\n    float3 _2205 = ddx(world_pos);\n    float3 _2208 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2212 = fa_cluster_texel(param);\n    int _2216 = int(_2212.w);\n    if (_2216 < 1)\n    {\n        return;\n    }\n    int _2226 = int(_958_fa_counts.y + 0.5f);\n    int param_1 = _2226;\n    float4 _2230 = fa_light_texel(param_1);\n    float2 _2233 = _2230.yz;\n    int _2237 = int(_2230.w);\n    int param_2 = _2226 + 1;\n    float4 _2242 = fa_light_texel(param_2);\n    float _2243 = _2242.x;\n    int _2249 = int(_958_fa_counts.w + 0.5f) - 1;\n    int _2253 = int(_2212.z);\n    float3 _2518;\n    for (int k = 0; k < _2216; k++)\n    {\n        int _2266 = _2253 + k;\n        int param_3 = _2237 + (_2266 >> 2);\n        int _2283 = (_2226 + 2) + (int(fa_light_texel(param_3)[_2266 & 3]) * 7);\n        int param_4 = _2283 + 6;\n        float4 _2288 = fa_light_texel(param_4);\n        if (((int(_2288.w + 0.5f) >> _2249) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2283;\n        float4 _2303 = fa_light_texel(param_5);\n        int param_6 = _2283 + 1;\n        float4 _2308 = fa_light_texel(param_6);\n        int param_7 = _2283 + 2;\n        float4 _2313 = fa_light_texel(param_7);\n        float3 _2316 = _2303.xyz;\n        float _2321 = dot(_2316, world_pos) + _2303.w;\n        float3 _2323 = _2308.xyz;\n        float _2328 = dot(_2323, world_pos) + _2308.w;\n        float3 _2330 = _2313.xyz;\n        float _2335 = dot(_2330, world_pos) + _2313.w;\n        bool _2340 = abs(_2321) > 0.5f;\n        bool _2348;\n        if (!_2340)\n        {\n            _2348 = abs(_2328) > 0.5f;\n        }\n        else\n        {\n            _2348 = _2340;\n        }\n        bool _2356;\n        if (!_2348)\n        {\n            _2356 = abs(_2335) > 0.5f;\n        }\n        else\n        {\n            _2356 = _2348;\n        }\n        if (_2356)\n        {\n            continue;\n        }\n        float _2371 = clamp(dot(geo_normal, normalize(_2330)) * _2288.z, 0.0f, 1.0f);\n        if (_2371 <= 0.0f)\n        {\n            continue;\n        }\n        float _2391 = (clamp((0.5f - abs(_2335)) * 10.0f, 0.0f, 1.0f) * _2371) * _2288.x;\n        float2 _2399 = float2(_2321 + 0.5f, 0.5f - _2328);\n        float2 _2409 = float2(dot(_2316, _2205), dot(_2323, _2205));\n        float2 _2419 = float2(dot(_2316, _2208), dot(_2323, _2208));\n        int param_8 = _2283 + 5;\n        float4 _2424 = fa_light_texel(param_8);\n        int param_9 = _2283 + 3;\n        float4 _2429 = fa_light_texel(param_9);\n        int param_10 = _2283 + 4;\n        float4 _2434 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2424.xyz;\n        bool _2444 = _2429.z > _2429.x;\n        if (_2444)\n        {\n            float4 param_11 = _2429;\n            float2 param_12 = _2399;\n            float2 param_13 = _2233;\n            float2 param_14 = _2409;\n            float2 param_15 = _2419;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2243 > 0.5f) && (_2243 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2470 = fa_dc_to_linear(param_16);\n                float4 _16002 = tx;\n                _16002.x = _2470.x;\n                _16002.y = _2470.y;\n                _16002.z = _2470.z;\n                tx = _16002;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2391 * tex_a) * _2424.w, 0.0f, 1.0f).xxx);\n        if (_2434.z > _2434.x)\n        {\n            float4 param_17 = _2434;\n            float2 param_18 = _2399;\n            float2 param_19 = _2233;\n            float2 param_20 = _2409;\n            float2 param_21 = _2419;\n            float4 _2514 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2243 > 1.5f)\n            {\n                float3 param_22 = _2514.xyz;\n                float3 _2524 = fa_dc_to_srgb(param_22);\n                _2518 = _2524;\n            }\n            else\n            {\n                _2518 = _2514.xyz;\n            }\n            float3 _2533 = (_2518 * 2.0f) - 1.0f.xxx;\n            float2 _2538 = _2533.xy * _2288.y;\n            float3 _2560 = (normalize(_2316) * _2538.x) + (normalize(_2323) * _2538.y);\n            float3 _2563 = normalize(normal);\n            normal = normalize(lerp(_2563, normalize((_2563 * max(_2533.z, 0.0500000007450580596923828125f)) + (_2560 - (_2563 * dot(_2563, _2560)))), clamp(_2391 * (_2444 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11856 = ix < org.x;\n    bool _11865;\n    if (!_11856)\n    {\n        _11865 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11865 = _11856;\n    }\n    bool _11873;\n    if (!_11865)\n    {\n        _11873 = iz < org.y;\n    }\n    else\n    {\n        _11873 = _11865;\n    }\n    bool _11882;\n    if (!_11873)\n    {\n        _11882 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11882 = _11873;\n    }\n    if (_11882)\n    {\n        return 0.0f;\n    }\n    int _11892 = ((ix & 31) * 32) + (iz & 31);\n    int _11897 = base + (_11892 >> 2);\n    float4 _11908 = fa_light_tex.Load(int3(int2(_11897 & 1023, _11897 >> 10), 0));\n    int _11911 = _11892 & 3;\n    float _11915;\n    if (_11911 == 0)\n    {\n        _11915 = _11908.x;\n    }\n    else\n    {\n        float _11923;\n        if (_11911 == 1)\n        {\n            _11923 = _11908.y;\n        }\n        else\n        {\n            float _11931;\n            if (_11911 == 2)\n            {\n                _11931 = _11908.z;\n            }\n            else\n            {\n                _11931 = _11908.w;\n            }\n            _11923 = _11931;\n        }\n        _11915 = _11923;\n    }\n    return float(y < (_11915 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_958_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11961 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11966 = _11961.xz - 0.5f.xx;\n    float2 _11969 = floor(_11966);\n    float2 _11973 = _11966 - _11969;\n    int _11977 = int(_11969.x);\n    int _11981 = int(_11969.y);\n    int _11985 = int(_958_fa_weather3.x);\n    int2 _11993 = int2(int(_958_fa_weather3.y), int(_958_fa_weather3.z));\n    int param = _11977;\n    int param_1 = _11981;\n    float _12001 = _11961.y;\n    float param_2 = _12001;\n    int param_3 = _11985;\n    int2 param_4 = _11993;\n    int _12009 = _11977 + 1;\n    int param_5 = _12009;\n    int param_6 = _11981;\n    float param_7 = _12001;\n    int param_8 = _11985;\n    int2 param_9 = _11993;\n    int _12023 = _11981 + 1;\n    int param_10 = _11977;\n    int param_11 = _12023;\n    float param_12 = _12001;\n    int param_13 = _11985;\n    int2 param_14 = _11993;\n    int param_15 = _12009;\n    int param_16 = _12023;\n    float param_17 = _12001;\n    int param_18 = _11985;\n    int2 param_19 = _11993;\n    float _12053 = _11973.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12053), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12053), _11973.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _958_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11643 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11653 = _11643 + dot(_11643, _11643.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11653.x + _11653.y) * _11653.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11667 = floor(p);\n    float2 _11670 = frac(p);\n    float2 _11678 = (_11670 * _11670) * (3.0f.xx - (_11670 * 2.0f));\n    float2 _11683 = mod(_11667, period.xx);\n    float2 _11690 = mod(_11667 + 1.0f.xx, period.xx);\n    float2 param = _11683;\n    float2 param_1 = float2(_11690.x, _11683.y);\n    float _11702 = _11678.x;\n    float2 param_2 = float2(_11683.x, _11690.y);\n    float2 param_3 = _11690;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11702), lerp(fa_hash21(param_2), fa_hash21(param_3), _11702), _11678.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11745 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11745 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11753 = xz * 3.0f;\n    float2 _11759 = mod(floor(_11753), 3840.0f.xx);\n    float2 param = _11759 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11777 = frac(_11753) - 0.5f.xx;\n    float2 param_1 = _11759 + 3.0f.xx;\n    float2 param_2 = _11759 + 29.0f.xx;\n    float2 _11795 = _11777 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11759 + 17.0f.xx;\n    float _11807 = frac((_958_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11810 = length(_11795);\n    float _11815 = _11810 - (_11807 * 0.3499999940395355224609375f);\n    return (_11795 / max(_11810, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11815 * 70.0f) * (((1.0f - _11807) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11815)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11777.x), abs(_11777.y))))) * _11745);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12069 = clamp(_958_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12069;\n    float _12073 = clamp(_958_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12073;\n    float _12077 = clamp(_958_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12077;\n    if (((_12069 <= 0.0f) && (_12073 <= 0.0f)) && (_12077 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12095 = 1.0f - fa_shelter(param);\n    float _12097 = wet;\n    float _12098 = _12097 * _12095;\n    wet = _12098;\n    float _12100 = snow;\n    float _12101 = _12100 * _12095;\n    snow = _12101;\n    float _12103 = pud;\n    float _12104 = _12103 * _12095;\n    pud = _12104;\n    if (((_12098 <= 0.0f) && (_12101 <= 0.0f)) && (_12104 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12119 = s.normal;\n    float _12123 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12119).y);\n    float _12126 = s.metallic;\n    float _12128 = 1.0f - clamp(_12126, 0.0f, 1.0f);\n    float _12132 = 1.0f - _12123;\n    float _12133 = wet * _12132;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12133) * _12128));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12133);\n    float _12156 = (0.300000011920928955078125f * _12133) * _12128;\n    if (_12156 > s.clearcoat)\n    {\n        s.clearcoat = _12156;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12169;\n    if (pud > 0.0f)\n    {\n        _12169 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12169 = 0.0f;\n    }\n    if (_12169 > 0.0f)\n    {\n        float2 _12187 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12187 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12187 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12220 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12169) * _12132;\n        if (_12220 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12220.xxx);\n            float _12235 = clamp(_958_fa_weather2.x, 0.0f, 1.0f);\n            if (_12235 > 0.0f)\n            {\n                float2 param_5 = _12187;\n                float param_6 = _12235;\n                float param_7 = fa_footprint;\n                float2 _12247 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12247.x, 0.0f, _12247.y) * _12220);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12220));\n            s.metallic *= (1.0f - _12220);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12220);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12220);\n            s.clearcoat = max(s.clearcoat, _12220);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_958_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12123 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12132;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12123);\n    s.clearcoat *= _12132;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _12949 = float(3 << rootLevel);\n    float span = _12949;\n    float3 _12955 = floor(rel / _12949.xxx);\n    bool _12958 = any(bool3(_12955.x < 0.0f.xxx.x, _12955.y < 0.0f.xxx.y, _12955.z < 0.0f.xxx.z));\n    bool _12966;\n    if (!_12958)\n    {\n        _12966 = any(bool3(_12955.x >= dims.x, _12955.y >= dims.y, _12955.z >= dims.z));\n    }\n    else\n    {\n        _12966 = _12958;\n    }\n    if (_12966)\n    {\n        return 0;\n    }\n    int _12986 = int((_12955.x + (dims.x * (_12955.y + (dims.y * _12955.z)))) + 0.5f);\n    int param = base + (_12986 / 4);\n    int code = int(fa_light_texel(param)[_12986 & 3]);\n    float3 org = _12955 * span;\n    int _13004 = rootLevel + 2;\n    for (int k = 0; (k < _13004) && (code > 0); k++)\n    {\n        float _13017 = span;\n        float _13018 = _13017 * 0.5f;\n        span = _13018;\n        float3 _13020 = org;\n        float3 _13025 = step(_13020 + _13018.xxx, rel);\n        org = _13020 + (_13025 * _13018);\n        int _13043 = int(((_13025.x + (2.0f * _13025.y)) + (4.0f * _13025.z)) + 0.5f);\n        int param_1 = (base + code) + (_13043 / 4);\n        code = int(fa_light_texel(param_1)[_13043 & 3]);\n    }\n    int _13060;\n    if (code < 0)\n    {\n        _13060 = -code;\n    }\n    else\n    {\n        _13060 = 0;\n    }\n    return _13060;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6197_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6197_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6158 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6161 = _6158.x;\n    float _6163 = _6158.z;\n    float2 e = float2(_6161, _6163);\n    if (_6158.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6163)) * ((_6161 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6161)) * ((_6163 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13075 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13083 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13091 = fa_light_texel(param_2);\n    float _13095 = max(_13075.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13103 = (fa_world_pos - _13075.xyz) / _13095.xxx;\n    int _13110 = region + int(_13091.x + 0.5f);\n    int param_3 = _13110;\n    float3 param_4 = _13103;\n    float3 param_5 = _13083.xyz;\n    int param_6 = int(_13083.w + 0.5f);\n    int _13124 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13124 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13138 = _13103 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13142 = _13110 + _13124;\n    int param_7 = _13142;\n    float4 _13144 = fa_light_texel(param_7);\n    bool _13148 = _13144.x < 0.0f;\n    int _13151;\n    if (_13148)\n    {\n        _13151 = min(int(_13144.y + 0.5f), 8);\n    }\n    else\n    {\n        _13151 = 1;\n    }\n    float _13165 = 0.3257350027561187744140625f * n.y;\n    float _13169 = 0.3257350027561187744140625f * n.z;\n    float _13173 = 0.3257350027561187744140625f * n.x;\n    float _13180 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13187 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13196 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13203 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13216 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13226 = 8 + int(_13091.w);\n    int _13238;\n    float _13394;\n    float _13407;\n    float _13421;\n    for (int i = 0; i < _13151; i++)\n    {\n        if (_13148)\n        {\n            int param_8 = (_13142 + 1) + (i / 4);\n            _13238 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13238 = _13124;\n        }\n        float4 brick = _13144;\n        if (_13148)\n        {\n            int param_9 = _13110 + _13238;\n            brick = fa_light_texel(param_9);\n        }\n        int _13271 = int(brick.x + 0.5f);\n        int _13274 = _13271 & 15;\n        float _13278 = float(1 << _13274);\n        bool _13281 = !_13148;\n        bool _13287;\n        if (_13281)\n        {\n            _13287 = (_13271 & 16) != 0;\n        }\n        else\n        {\n            _13287 = _13281;\n        }\n        bool _13291 = (_13271 & 32) != 0;\n        float3 spot = _13103;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13148)\n        {\n            float3 _13300 = spot;\n            float3 _13309 = clamp(_13300, brick.yzw, brick.yzw + (3.0f * _13278).xxx);\n            float _13316 = 1.0f - (length(_13300 - _13309) / _13278);\n            within = _13316;\n            spot = _13309;\n            if (!(_13316 > 0.0f))\n            {\n                continue;\n            }\n            float _13326 = 1.0f - within;\n            pull = within / max(_13326 * _13326, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13095 * _13278;\n            info.x = float(_13274);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13353 = (spot - brick.yzw) / _13278.xxx;\n        float3 _13356 = floor(_13353);\n        float3 _13357 = clamp(_13356, 0.0f.xxx, 2.0f.xxx);\n        float3 _13362 = clamp(_13353 - _13357, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13226; k++)\n        {\n            float _13380 = float(k & 1);\n            float _13384 = float((k >> 1) & 1);\n            float _13388 = float((k >> 2) & 1);\n            if (_13380 > 0.5f)\n            {\n                _13394 = _13362.x;\n            }\n            else\n            {\n                _13394 = 1.0f - _13362.x;\n            }\n            if (_13384 > 0.5f)\n            {\n                _13407 = _13362.y;\n            }\n            else\n            {\n                _13407 = 1.0f - _13362.y;\n            }\n            if (_13388 > 0.5f)\n            {\n                _13421 = _13362.z;\n            }\n            else\n            {\n                _13421 = 1.0f - _13362.z;\n            }\n            float w = (_13394 * _13407) * _13421;\n            float3 _13435 = _13357 + float3(_13380, _13384, _13388);\n            int _13448 = int(((_13435.x + (4.0f * _13435.y)) + (16.0f * _13435.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13110 + _13238) + 1) + (_13448 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13468 = int(blocks[_13448 & 3]);\n            if (_13468 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13468 < 0))\n            {\n                continue;\n            }\n            float2 _13495 = float2(float(_13468 % 102) * 10.0f, 1024.0f + (float(_13468 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13291)\n            {\n                float2 param_11 = _13495 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13518 = ((_13138 - (brick.yzw + (_13435 * _13278))) * _13095) - moved;\n            float _13521 = length(_13518);\n            if (_13521 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13530 = _13518 / _13521.xxx;\n                float _13537 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13530, n)) * 0.5f);\n                w *= (_13537 * _13537);\n                if (!_13287)\n                {\n                    float3 param_12 = _13530;\n                    float2 param_13 = (_13495 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13558 = fa_gi_fetch(param_13);\n                    float _13565 = min(_13521 / _13091.y, 1.0f);\n                    float _13568 = _13558.x;\n                    if (_13565 > _13568)\n                    {\n                        float _13581 = max(_13558.y - (_13568 * _13568), 0.0f);\n                        float _13586 = _13565 - _13568;\n                        float _13595 = _13581 / max(_13581 + (_13586 * _13586), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13595 * _13595) * _13595);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13495 + float2(0.5f, 10.5f);\n            float4 _13615 = fa_gi_fetch(param_14);\n            float2 param_15 = _13495 + float2(1.5f, 10.5f);\n            float4 _13620 = fa_gi_fetch(param_15);\n            float2 param_16 = _13495 + float2(2.5f, 10.5f);\n            float4 _13625 = fa_gi_fetch(param_16);\n            float2 param_17 = _13495 + float2(3.5f, 10.5f);\n            float4 _13630 = fa_gi_fetch(param_17);\n            float2 param_18 = _13495 + float2(4.5f, 10.5f);\n            float4 _13635 = fa_gi_fetch(param_18);\n            float2 param_19 = _13495 + float2(5.5f, 10.5f);\n            float4 _13640 = fa_gi_fetch(param_19);\n            float2 param_20 = _13495 + float2(6.5f, 10.5f);\n            here += ((((((((((_13615.xyz * 0.2820948064327239990234375f) + (float3(_13615.w, _13620.xy) * _13165)) + (float3(_13620.zw, _13625.x) * _13169)) + (_13625.yzw * _13173)) + (_13630.xyz * _13180)) + (float3(_13630.w, _13635.xy) * _13187)) + (float3(_13635.zw, _13640.x) * _13196)) + (_13640.yzw * _13203)) + (fa_gi_fetch(param_20).xyz * _13216)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13731 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13731 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13731 / total));\n        weights += _13731;\n        if (_13281 || (_13731 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13356, 1.0f.xxx), 2.0f);\n        }\n        if (_13148 && (_13731 > strongest))\n        {\n            strongest = _13731;\n            spacing = _13095 * _13278;\n            info.x = float(_13274);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13091.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13805 = !moving;\n    bool _13812;\n    if (_13805)\n    {\n        _13812 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13812 = _13805;\n    }\n    if (_13812)\n    {\n        return;\n    }\n    float4 _13817 = slot;\n    float _13819 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13817;\n    spacing = _13819;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13828 = left * layer.w;\n    bool _13831 = !(left > 0.001000000047497451305389404296875f);\n    bool _13838;\n    if (!_13831)\n    {\n        _13838 = !(_13828 > 0.0f);\n    }\n    else\n    {\n        _13838 = _13831;\n    }\n    if (_13838)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13828);\n    left -= _13828;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13856 = int(_958_fa_pv.x + 0.5f);\n    int _13861 = int(_958_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13861) && (i < 8); i++)\n    {\n        int param = _13856;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13903 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13903;\n        if (!(_13903.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13861 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6978 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6986 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6989 = int(_6978);\n    int _6992 = int(_6986);\n    float _7002 = _6986 - float(_6992);\n    int _7056 = (_6989 * 9) + _6992;\n    int _7076 = ((_6989 + 1) * 9) + _6992;\n    return lerp(lerp(_7052[_7056], _7052[_7056 + 1], _7002), lerp(_7052[_7076], _7052[_7076 + 1], _7002), _6978 - float(_6989));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _15810 = false;\n    float _15811 = 1.0f;\n    float _15812 = 1.0f;\n    float _15813 = 1.0f;\n    float _15814 = 0.0f;\n    float _15815 = 0.0f;\n    float _15816 = 0.0f;\n    float _15817 = 0.0f;\n    float _15819 = 1.0f;\n    bool _15820 = false;\n    float3 _15821 = 0.0f.xxx;\n    float _15822 = 1.0f;\n    float _15823 = 1.0f;\n    float _15824 = 1.0f;\n    float _15825 = 0.0f;\n    float _15826 = 0.0f;\n    float3 _15827 = float3(1.0f, 0.0f, 0.0f);\n    float3 _15828 = float3(0.0f, 0.0f, 1.0f);\n    float _15829 = 1.0f;\n    float _15830 = 1.0f;\n    bool _15831 = false;\n    float _15832 = 0.0f;\n    float3 _15833 = float3(1.0f, 0.0f, 0.0f);\n    float _15834 = 0.0f;\n    float _15835 = 0.0f;\n    float3 _15836 = 1.0f.xxx;\n    float _15837 = 0.0f;\n    float _7135 = clamp(s.specular, 0.0f, 1.0f);\n    float _7139 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7144 = (_7135 != 1.0f) || (_7139 != 1.5f);\n    bool _7152;\n    if (!_7144)\n    {\n        _7152 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7152 = _7144;\n    }\n    if (_7152)\n    {\n        float _7160 = (_7139 - 1.0f) / (_7139 + 1.0f);\n        f0 = lerp(min((_7160 * _7160).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7135, s.albedo, metallic.xxx);\n        _15811 = lerp(_7135, 1.0f, metallic);\n        _15810 = true;\n    }\n    float _7187 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7187 > 0.0f)\n    {\n        float _7195 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _15814 = _7187;\n        _15815 = _7195;\n        float _7202 = _7195 * _7195;\n        _15816 = _7202;\n        _15817 = _7202 * _7202;\n        float _7214 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _15819 = _7214;\n        _15812 = 1.0f - (_7187 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7214, 0.0f, 1.0f), 5.0f))));\n        _15810 = true;\n    }\n    float3 _7233 = max(s.sheen_color, 0.0f.xxx);\n    float _7242 = max(_7233.x, max(_7233.y, _7233.z));\n    if (_7242 > 0.0f)\n    {\n        float _7250 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _15820 = true;\n        _15821 = _7233;\n        _15822 = _7250;\n        _15823 = _7250 * _7250;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7250;\n        float _7267 = fa_sheen_albedo(param, param_1);\n        _15825 = _7267;\n        _15824 = 1.0f - min(_7242 * _7267, 1.0f);\n        _15810 = true;\n    }\n    _15813 = _15812 * _15824;\n    float _7286 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7286 != 0.0f)\n    {\n        float3 _7301 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7301;\n        if (dot(_7301, _7301) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7313 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7313.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7313.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7313.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7317 = t;\n        float3 _7318 = normalize(_7317);\n        t = _7318;\n        float3 _7343 = normalize((_7318 * cos(s.anisotropy_rotation)) + ((cross(n, _7318) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _15827 = _7343;\n        _15828 = cross(n, _7343);\n        float _7353 = roughness * roughness;\n        float _7359 = lerp(_7353, 1.0f, _7286 * _7286);\n        bool _7361 = _7286 > 0.0f;\n        _15829 = _7361 ? _7359 : _7353;\n        _15830 = _7361 ? _7353 : _7359;\n        _15826 = _7286;\n        _15810 = true;\n    }\n    float _7378 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7378 > 0.0f)\n    {\n        float3 _7393 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7393;\n        if (dot(_7393, _7393) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7404 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7404.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7404.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7404.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7408 = t_1;\n        float3 _7409 = normalize(_7408);\n        t_1 = _7409;\n        float3 _7418 = cross(n, _7409) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _15833 = normalize((t_1 * s.hair_flow.x) + (_7418 * s.hair_flow.y));\n        }\n        else\n        {\n            _15833 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7418 * sin(s.anisotropy_rotation)));\n        }\n        _15831 = true;\n        _15832 = _7378;\n        _15834 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _15835 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _15836 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _15837 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7378;\n        _15810 = true;\n    }\n    FaLayers _15866 = { _15810, _15811, _15812, _15813, _15814, _15815, _15816, _15817, i.world_normal, _15819, _15820, _15821, _15822, _15823, _15824, _15825, _15826, _15827, _15828, _15829, _15830, _15831, _15832, _15833, _15834, _15835, _15836, _15837 };\n    return _15866;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_958_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6138 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6138;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_958_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6790 = (1.0f - _958_fa_rpa_tile.w) - _958_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6795 = _958_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6790 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6795)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _958_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6790;\n            }\n        }\n        else\n        {\n            amb = _958_fa_ambient.xyz * _6790;\n        }\n    }\n    bool _6845 = _958_fa_rpa_tile.w > 0.0f;\n    if (_6845)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _958_fa_rpa_tile.xy;\n            float param_4 = _958_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _958_fa_rpa_tile.w);\n        }\n    }\n    bool _6876 = _958_fa_rpb_tile.w > 0.0f;\n    if (_6876)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _958_fa_rpb_tile.xy;\n            float param_7 = _958_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _958_fa_rpb_tile.w);\n        }\n    }\n    if ((_6795 || _6845) || _6876)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12335 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12340 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12345 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12350 = fa_light_texel(param_3);\n    bool _12353 = _12350.z < 0.5f;\n    bool _12361;\n    if (!_12353)\n    {\n        _12361 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12361 = _12353;\n    }\n    if (_12361)\n    {\n        return 0.0f.xxx;\n    }\n    float _12368 = max(_12335.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12371 = _12340.xyz;\n    float3 _12375 = _12335.xyz;\n    float3 _12379 = (fa_world_pos - _12375) / _12368.xxx;\n    float3 _12388 = min(_12379 + 0.5f.xxx, (_12371 - 0.5f.xxx) - _12379);\n    float _12397 = min(_12388.x, min(_12388.y, _12388.z));\n    if (!(_12397 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12412 = _12371 - 1.0f.xxx;\n    float3 _12413 = clamp(_12379, 0.0f.xxx, _12412);\n    float3 _12421 = min(floor(_12413), max(_12371 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12425 = _12413 - _12421;\n    float3 _12436 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12368));\n    int _12441 = int(_12345.y + 0.5f);\n    float _12446 = 0.3257350027561187744140625f * n.y;\n    float _12450 = 0.3257350027561187744140625f * n.z;\n    float _12454 = 0.3257350027561187744140625f * n.x;\n    float _12461 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12468 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12477 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12484 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12497 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12504 = 8 + int(_12350.w);\n    float _12531;\n    float _12544;\n    float _12558;\n    for (int k = 0; k < _12504; k++)\n    {\n        float _12517 = float(k & 1);\n        float _12521 = float((k >> 1) & 1);\n        float _12525 = float((k >> 2) & 1);\n        if (_12517 > 0.5f)\n        {\n            _12531 = _12425.x;\n        }\n        else\n        {\n            _12531 = 1.0f - _12425.x;\n        }\n        if (_12521 > 0.5f)\n        {\n            _12544 = _12425.y;\n        }\n        else\n        {\n            _12544 = 1.0f - _12425.y;\n        }\n        if (_12525 > 0.5f)\n        {\n            _12558 = _12425.z;\n        }\n        else\n        {\n            _12558 = 1.0f - _12425.z;\n        }\n        float _12568 = (_12531 * _12544) * _12558;\n        if (!(_12568 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12581 = min(_12421 + float3(_12517, _12521, _12525), _12412);\n        int _12601 = int(((_12345.x + _12581.x) + (_12340.x * (_12581.y + (_12340.y * _12581.z)))) + 0.5f);\n        float2 _12615 = float2(float(_12601 % _12441) * 10.0f, 1024.0f + (float(_12601 / _12441) * 11.0f));\n        float2 param_4 = _12615 + float2(9.5f, 10.5f);\n        float4 _12623 = fa_gi_fetch(param_4);\n        bool _12626 = _12623.y < 0.5f;\n        bool _12635;\n        if (!_12626)\n        {\n            _12635 = _12623.x > _12350.y;\n        }\n        else\n        {\n            _12635 = _12626;\n        }\n        if (_12635)\n        {\n            continue;\n        }\n        float3 _12647 = _12436 - (_12375 + (_12581 * _12368));\n        float _12650 = length(_12647);\n        float3 _12656 = _12647 / max(_12650, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12666 = max(9.9999997473787516355514526367188e-05f, (dot(-_12656, n) + 1.0f) * 0.5f);\n        float w = _12568 * (_12666 * _12666);\n        float3 param_5 = _12656;\n        float2 param_6 = (_12615 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12685 = fa_gi_fetch(param_6);\n        float _12692 = _12650 / max(_12345.z, 9.9999997473787516355514526367188e-05f);\n        float _12695 = _12685.x;\n        if (_12692 > _12695)\n        {\n            float _12708 = max(_12685.y - (_12695 * _12695), 0.0f);\n            float _12713 = _12692 - _12695;\n            float _12722 = _12708 / max(_12708 + (_12713 * _12713), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12722 * _12722) * _12722);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12615 + float2(0.5f, 10.5f);\n        float2 param_8 = _12615 + float2(1.5f, 10.5f);\n        float2 param_9 = _12615 + float2(2.5f, 10.5f);\n        float2 param_10 = _12615 + float2(3.5f, 10.5f);\n        float2 param_11 = _12615 + float2(4.5f, 10.5f);\n        float2 param_12 = _12615 + float2(5.5f, 10.5f);\n        float2 param_13 = _12615 + float2(6.5f, 10.5f);\n        float2 param_14 = _12615 + float2(7.5f, 10.5f);\n        float2 param_15 = _12615 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12446)) + (fa_gi_fetch(param_9).xyz * _12450)) + (fa_gi_fetch(param_10).xyz * _12454)) + (fa_gi_fetch(param_11).xyz * _12461)) + (fa_gi_fetch(param_12).xyz * _12468)) + (fa_gi_fetch(param_13).xyz * _12477)) + (fa_gi_fetch(param_14).xyz * _12484)) + (fa_gi_fetch(param_15).xyz * _12497)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12397 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12846;\n    if (_958_fa_gi.z > 0.5f)\n    {\n        _12846 = _12350.x;\n    }\n    else\n    {\n        _12846 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12345.w * _12846);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12866 = _958_fa_stereo_px.x > 0.0f;\n    bool _12874;\n    if (_12866)\n    {\n        _12874 = gl_FragCoord.x >= _958_fa_stereo_px.x;\n    }\n    else\n    {\n        _12874 = _12866;\n    }\n    float4 _12875;\n    if (_12874)\n    {\n        _12875 = _958_fa_camera_pos_r;\n    }\n    else\n    {\n        _12875 = _958_fa_camera_pos;\n    }\n    float3 _12887 = normalize(_12875.xyz - fa_world_pos);\n    int _12892 = int(_958_fa_gi.x + 0.5f);\n    int _12897 = int(_958_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12897) && (k < 8); k++)\n    {\n        int param = _12892 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12887;\n        float3 _12922 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12927 = param_3 * left;\n        acc += (_12922 * _12927);\n        left -= _12927;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14240 = 1.0f - fa_pv_cover;\n    float left = _14240;\n    if ((_958_fa_gi.y > 0.5f) && (_14240 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14255 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14255;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_958_fa_gi_px.x > 0.5f)\n    {\n        float4 _14296 = float4(fa_world_pos, 1.0f);\n        float2 _14315 = float2(dot(_958_fa_ct_vpx, _14296), dot(_958_fa_ct_vpy, _14296)) / max(dot(_958_fa_ct_vpw, _14296), 9.9999997473787516355514526367188e-05f).xx;\n        float _14324;\n        if (_958_fa_ct_a.y > 0.5f)\n        {\n            _14324 = (_14315.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14324 = 0.5f - (_14315.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14315.x * 0.5f) + 0.5f, _14324) * _958_fa_ct_a.zw), int2(0, 0), int2(_958_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_958_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _958_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_958_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_958_fa_cl_info.x) + int(_958_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_958_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8964;\n    if (fa_lm.z > 0.5f)\n    {\n        _8964 = 0.0f;\n    }\n    else\n    {\n        _8964 = (1.0f - clamp(_958_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _8980 = _958_fa_gi_px.y > 0.5f;\n    if ((_8964 >= 1.0f) && (!_8980))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8995 = fa_light_texel(param_1);\n    bool _9010;\n    if (_8980)\n    {\n        _9010 = (int(_8995.y + 0.5f) & (int(_958_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9010 = _8980;\n    }\n    if (_9010)\n    {\n        return 0.0f;\n    }\n    bool _9015 = _8964 < 1.0f;\n    bool _9021;\n    if (_9015)\n    {\n        _9021 = _8995.w > 0.5f;\n    }\n    else\n    {\n        _9021 = _9015;\n    }\n    return _9021 ? _8964 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9283 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9289;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9289 = normalize(_9283);\n    }\n    else\n    {\n        _9289 = normalize(_9283 - world_pos);\n    }\n    float3 _9304;\n    if (dot(gn, _9289) < 0.0f)\n    {\n        _9304 = -gn;\n    }\n    else\n    {\n        _9304 = gn;\n    }\n    return _9304;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1026_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1026_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1145 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1158 = (c - (ru * hx)) - p;\n        float3 _1164 = ru * (2.0f * hx);\n        float _1170 = max(dot(_1164, _1164), 9.9999999392252902907785028219223e-09f);\n        float _1174 = dot(_1158, _1164);\n        float t = clamp((-_1174) / _1170, 0.0f, 1.0f);\n        if (_1145)\n        {\n            float _1189 = dot(r, _1164);\n            float _1195 = _1170 - (_1189 * _1189);\n            if (abs(_1195) > (9.9999997473787516355514526367188e-06f * _1170))\n            {\n                t = clamp(((dot(r, _1158) * _1189) - _1174) / _1195, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1158) + (_1164 * t);\n    }\n    float3 q = p;\n    float _1227 = dot(r, axis);\n    bool _1235;\n    if (_1145)\n    {\n        _1235 = abs(_1227) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1235 = _1145;\n    }\n    if (_1235)\n    {\n        float _1245 = dot(c - p, axis) / _1227;\n        if (_1245 > 0.0f)\n        {\n            q = p + (r * _1245);\n        }\n    }\n    float3 _1258 = q - c;\n    float2 xy = float2(dot(_1258, ru), dot(_1258, uu));\n    if (shape > 0.5f)\n    {\n        float _1273 = length(xy);\n        if (_1273 > hx)\n        {\n            xy *= (hx / _1273);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _831 = abs(d);\n    float _833 = _831.x;\n    float _835 = _831.y;\n    bool _836 = _833 >= _835;\n    bool _844;\n    if (_836)\n    {\n        _844 = _833 >= _831.z;\n    }\n    else\n    {\n        _844 = _836;\n    }\n    int _845;\n    if (_844)\n    {\n        _845 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _858;\n        if (_835 >= _831.z)\n        {\n            _858 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _858 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _845 = _858;\n    }\n    return _845;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1064 = dot(d, right);\n    float _1068 = dot(d, up);\n    float _1079;\n    if (((_1064 * _1064) + (_1068 * _1068)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1079 = atan2(_1068, _1064) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1079 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1079 - floor(_1079)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1311 = fa_light_base(param);\n    bool _1315 = _958_fa_ambient.w > 4.5f;\n    int param_1 = _1311;\n    float4 _1319 = fa_light_texel(param_1);\n    int param_2 = _1311 + 1;\n    float4 _1324 = fa_light_texel(param_2);\n    float _1327 = _1324.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1337 = _1315 && (_1327 > 2.5f);\n    fa_light_is_area = _1337;\n    bool _1339 = _1327 < 0.5f;\n    float3 l;\n    if (_1339)\n    {\n        l = normalize(_1319.xyz);\n        if (_1315)\n        {\n            int param_3 = _1311 + 6;\n            float4 _1353 = fa_light_texel(param_3);\n            if (_1353.z > 0.5f)\n            {\n                int param_4 = _1311 + 4;\n                float4 _1363 = fa_light_texel(param_4);\n                int param_5 = _1311 + 5;\n                float4 _1368 = fa_light_texel(param_5);\n                float2 param_6 = _1353.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1363.xyz) * _1363.w, (-dot(world_pos, _1368.xyz)) * _1368.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1398 = _1319.xyz;\n        float3 _1400 = _1398 - world_pos;\n        float3 to_light = _1400;\n        float _1403 = length(_1400);\n        float reach = _1403;\n        bool front = true;\n        if (_1337)\n        {\n            int param_8 = _1311 + 7;\n            reach = max(_1403 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1311 + 4;\n            float4 _1427 = fa_light_texel(param_9);\n            int param_10 = _1311 + 5;\n            float4 _1432 = fa_light_texel(param_10);\n            int param_11 = _1311 + 6;\n            float4 _1437 = fa_light_texel(param_11);\n            float _1438 = _1437.w;\n            int param_12 = _1311 + 2;\n            float3 _1445 = normalize(fa_light_texel(param_12).xyz);\n            bool _1447 = _1438 > 1.5f;\n            bool _1455;\n            if (!_1447)\n            {\n                _1455 = dot(_1445, to_light) < 0.0f;\n            }\n            else\n            {\n                _1455 = _1447;\n            }\n            front = _1455;\n            float3 r = 0.0f.xxx;\n            bool _1461 = _958_fa_stereo_px.x > 0.0f;\n            bool _1472;\n            if (_1461)\n            {\n                _1472 = gl_FragCoord.x >= _958_fa_stereo_px.x;\n            }\n            else\n            {\n                _1472 = _1461;\n            }\n            float4 _1473;\n            if (_1472)\n            {\n                _1473 = _958_fa_camera_pos_r;\n            }\n            else\n            {\n                _1473 = _958_fa_camera_pos;\n            }\n            float3 _1486 = _1473.xyz - world_pos;\n            bool _1490 = dot(n, n) > 0.5f;\n            bool _1498;\n            if (_1490)\n            {\n                _1498 = dot(_1486, _1486) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1498 = _1490;\n            }\n            if (_1498)\n            {\n                r = reflect(-normalize(_1486), normalize(n));\n            }\n            float3 param_13 = _1398;\n            float3 param_14 = _1445;\n            float3 param_15 = _1427.xyz;\n            float3 param_16 = _1432.xyz;\n            float param_17 = _1427.w;\n            float param_18 = _1432.w;\n            float param_19 = _1438;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1534 = length(to_light);\n        dist = _1534;\n        l = to_light / max(_1534, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1548 = reach / max(_1319.w, 0.001000000047497451305389404296875f);\n        float _1554 = clamp(1.0f - (_1548 * _1548), 0.0f, 1.0f);\n        float _1556;\n        if (front)\n        {\n            _1556 = _1554 * _1554;\n        }\n        else\n        {\n            _1556 = 0.0f;\n        }\n        atten = _1556;\n        bool _1567 = _1327 < 2.5f;\n        if ((_1327 > 1.5f) && _1567)\n        {\n            int param_22 = _1311 + 2;\n            float4 _1575 = fa_light_texel(param_22);\n            float _1585 = _1575.w;\n            int param_23 = _1311 + 3;\n            float4 _1590 = fa_light_texel(param_23);\n            float _1591 = _1590.x;\n            float cos_inner = _1591;\n            if (_1591 > 1.5f)\n            {\n                cos_inner = lerp(_1585, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1585, cos_inner, dot(-l, normalize(_1575.xyz)));\n        }\n        if (_1315 && (_1327 < 1.5f))\n        {\n            int param_24 = _1311 + 6;\n            float4 _1615 = fa_light_texel(param_24);\n            if (_1615.z > 0.5f)\n            {\n                float3 _1623 = -to_light;\n                int param_25 = _1311 + 4;\n                int param_26 = _1311 + 5;\n                float3 _1637 = fa_light_texel(param_25).xyz;\n                float3 _1641 = fa_light_texel(param_26).xyz;\n                float3 _1650 = float3(dot(_1623, _1637), dot(_1623, _1641), dot(_1623, cross(_1637, _1641)));\n                float3 param_27 = _1650;\n                int _1654 = fa_cube_face(param_27);\n                int param_28 = _1654;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1681 = float2(dot(_1650, cross(param_29, param_30)), dot(_1650, param_30)) / max(dot(_1650, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1685 = _1654 / 3;\n                float2 param_31 = _1615.xy + (float2(float(_1654 - (_1685 * 3)), float(_1685)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1681.x), 0.5f - (0.5f * _1681.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1311 + 7;\n            float4 _1715 = fa_light_texel(param_33);\n            if (_1715.z > 0.5f)\n            {\n                int param_34 = _1311 + 2;\n                int param_35 = _1311 + 4;\n                int param_36 = _1311 + 5;\n                float2 param_37 = _1715.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1315 && _1567)\n            {\n                int param_42 = _1311 + 6;\n                float4 _1762 = fa_light_texel(param_42);\n                int param_43 = _1311 + 7;\n                float4 _1767 = fa_light_texel(param_43);\n                bool _1770 = _1762.z > 0.5f;\n                bool _1777;\n                if (!_1770)\n                {\n                    _1777 = _1767.z > 0.5f;\n                }\n                else\n                {\n                    _1777 = _1770;\n                }\n                if (_1777)\n                {\n                    int param_44 = _1311 + 2;\n                    float4 _1784 = fa_light_texel(param_44);\n                    float3 _1788 = normalize(_1784.xyz);\n                    int param_45 = _1311 + 4;\n                    float4 _1793 = fa_light_texel(param_45);\n                    int param_46 = _1311 + 5;\n                    float4 _1798 = fa_light_texel(param_46);\n                    if (_1770)\n                    {\n                        float3 _1806 = -to_light;\n                        float _1813 = _1784.w;\n                        float _1829 = 0.5f / max(dot(_1806, _1788) * (sqrt(max(1.0f - (_1813 * _1813), 0.0f)) / max(_1813, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1762.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1806, _1793.xyz) * _1829), 0.5f - (dot(_1806, _1798.xyz) * _1829));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1767.z > 0.5f)\n                    {\n                        float2 param_49 = _1767.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1788;\n                        float3 param_52 = _1793.xyz;\n                        float3 param_53 = _1798.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _15798 = _1324.xyz * atten;\n    if (_1315)\n    {\n        _15798 *= fa_light_tint;\n    }\n    int _1898;\n    if (_1339)\n    {\n        _1898 = 0;\n    }\n    else\n    {\n        _1898 = ((_1327 > 1.5f) && (_1327 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _15809 = { l, _15798, atten, 1.0f, dist, _1898 };\n    return _15809;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2642;\n    if (i == 0)\n    {\n        _2642 = _2654_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2660;\n        if (i == 1)\n        {\n            _2660 = _2654_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2668;\n            if (i == 2)\n            {\n                _2668 = _2654_fa_shadow_split.z;\n            }\n            else\n            {\n                _2668 = _2654_fa_shadow_split.w;\n            }\n            _2660 = _2668;\n        }\n        _2642 = _2660;\n    }\n    return _2642;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2654_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3110 = fa_vsm_texel(param);\n    int _3113 = entry & 3;\n    float _3116;\n    if (_3113 == 0)\n    {\n        _3116 = _3110.x;\n    }\n    else\n    {\n        float _3124;\n        if (_3113 == 1)\n        {\n            _3124 = _3110.y;\n        }\n        else\n        {\n            float _3132;\n            if (_3113 == 2)\n            {\n                _3132 = _3110.z;\n            }\n            else\n            {\n                _3132 = _3110.w;\n            }\n            _3124 = _3132;\n        }\n        _3116 = _3124;\n    }\n    return _3116;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3159 = 0.125f * exp2(float(level));\n    float _3165 = exp2(float(got - level));\n    float _3188 = _3159 * _3165;\n    return float4(_2654_fa_vsm_win[got].xy + (floor((page + floor(((_2654_fa_vsm_win[level].xy - _2654_fa_vsm_win[got].xy) / _3159.xx) + 0.5f.xx)) / _3165.xx) * _3188), _3188, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3207 = 0.125f * exp2(float(level));\n    float2 _3216 = floor((at - _2654_fa_vsm_win[level].xy) / _3207.xx);\n    float _3218 = _3216.x;\n    bool _3219 = _3218 < 0.0f;\n    bool _3226;\n    if (!_3219)\n    {\n        _3226 = _3216.y < 0.0f;\n    }\n    else\n    {\n        _3226 = _3219;\n    }\n    bool _3233;\n    if (!_3226)\n    {\n        _3233 = _3218 >= 64.0f;\n    }\n    else\n    {\n        _3233 = _3226;\n    }\n    bool _3240;\n    if (!_3233)\n    {\n        _3240 = _3216.y >= 64.0f;\n    }\n    else\n    {\n        _3240 = _3233;\n    }\n    if (_3240)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3256 = (int2(_2654_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3216)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3256.y * 64) + _3256.x;\n    float _3268 = fa_vsm_entry(param, param_1);\n    if (_3268 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3280 = (int(_3268 + 0.5f) >> 14) & 15;\n    if (_3280 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3280;\n        float2 param_4 = _3216;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3268);\n    }\n    return float4(_2654_fa_vsm_win[level].xy + (_3216 * _3207), _3207, _3268);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3317 = int(found.w + 0.5f);\n    int _3325 = (_3317 & 16383) - 1;\n    int _3331 = int(_2654_fa_vsm_az.w + 0.5f);\n    float _3335 = found.z * 0.0078125f;\n    float _3340;\n    if (_2654_fa_shadow_bias.y > 0.0f)\n    {\n        _3340 = _2654_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3340 = found.z * 0.01171875f;\n    }\n    float _3353 = _3340 * b.z;\n    int _3379 = _3325 / _3331;\n    float2 _3390 = float2(float(_3325 - (_3379 * _3331)), float(_3379)) * 136.0f;\n    uv = ((_3390 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3353)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2654_fa_vsm_atlas.xy;\n    rect = float4((_3390 + 0.5f.xx) / _2654_fa_vsm_atlas.xy, (_3390 + 135.5f.xx) / _2654_fa_vsm_atlas.xy);\n    float _3424 = max(_2654_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3429;\n    if (_2654_fa_shadow_bias.x > 0.0f)\n    {\n        _3429 = _2654_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3429 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3353)) - _2654_fa_vsm_ax.w) * _2654_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3429 * (1.0f + (0.5f * b.w))) / _3424), _3335, _3424, ((_3335 * min(b.w, 3.0f)) * 0.5f) / _3424);\n    fa_vsm_fresh = float(_3317 >> 18);\n    return (_3317 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2957 = max(_2654_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2962 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2968 = sqrt(1.0f - (_2962 * _2962));\n    float _2976 = min(_2968 / max(_2962, 0.20000000298023223876953125f), 4.0f);\n    float _2981;\n    if (_2654_fa_shadow_bias.y > 0.0f)\n    {\n        _2981 = _2654_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2981 = 1.5f * _2654_fa_shadow_info[ci].x;\n    }\n    float4 _3006 = mul(float4(world + (n * (_2981 * _2968)), 1.0f), _2654_fa_shadow_mat[ci]);\n    rect = _2654_fa_shadow_rect[ci];\n    uv = _3006.xy;\n    z = 0.0f.xxxx;\n    float _3014 = _3006.x;\n    bool _3017 = _3014 < rect.x;\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3014 > rect.z;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3006.y < rect.y;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3006.y > rect.w;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3051;\n    if (!_3044)\n    {\n        _3051 = _3006.z > 1.0f;\n    }\n    else\n    {\n        _3051 = _3044;\n    }\n    if (_3051)\n    {\n        return false;\n    }\n    float _3060;\n    if (_2654_fa_shadow_bias.x > 0.0f)\n    {\n        _3060 = _2654_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3060 = 1.5f * _2654_fa_shadow_info[ci].x;\n    }\n    z = float4(_3006.z - ((_3060 * (1.0f + (0.5f * _2976))) / _2957), _2654_fa_shadow_info[ci].x, _2957, ((_2654_fa_shadow_info[ci].x * min(_2976, 3.0f)) * 0.5f) / _2957);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2701 = fa_shadow_depth(param, param_1);\n    float _2705;\n    if (conv.x < 0.5f)\n    {\n        _2705 = _2701;\n    }\n    else\n    {\n        _2705 = (conv.y * conv.z) / (conv.z - (_2701 * (conv.z - conv.y)));\n    }\n    return _2705;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2603;\n    if (gl_FragCoord.x >= _958_fa_stereo_px.x)\n    {\n        _2603 = _958_fa_stereo_px.x;\n    }\n    else\n    {\n        _2603 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2603, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2751 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2757 = float2(cos(_2751), sin(_2751));\n    float2 dir = _2757;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2766;\n        if (k < 0.0f)\n        {\n            _2766 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2766 = k;\n        }\n        float _2788 = clamp((_2766 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2806 = sqrt((float(i) + 0.5f) * 0.0625f) * _2788;\n            float2 param_3 = uv + (dir * (_2654_fa_shadow_bias.zw * _2806));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2820 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2820 < (zr - (_2806 * plane)))\n            {\n                sum += _2820;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2848 = sum / cnt;\n        float _2858;\n        if (k < 0.0f)\n        {\n            _2858 = (-k) / max(_2848, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2858 = k;\n        }\n        fa_shadow_want = ((max(zr - _2848, 0.0f) * unit) * _2858) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2757;\n    }\n    float lit = 0.0f;\n    int _2892 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2892; i_1++)\n    {\n        float _2911 = sqrt((float(i_1) + 0.5f) / float(_2892)) * radius;\n        float2 param_7 = uv + (dir * (_2654_fa_shadow_bias.zw * _2911));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2911 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2892);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_958_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4413 = int(_2654_fa_shadow_cfg.x + 0.5f);\n    if (_4413 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4422 = _2654_fa_shadow_lcfg.y > 0.5f;\n    float _4432 = dot(world - _2654_fa_shadow_eye.xyz, _2654_fa_shadow_fwd.xyz);\n    float _4435;\n    if (_4422)\n    {\n        _4435 = _2654_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4413 - 1;\n        _4435 = fa_shadow_split_at(param);\n    }\n    if (_4432 > _4435)\n    {\n        return 1.0f;\n    }\n    int _4457 = int(_2654_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4422)\n    {\n        int _4474 = int(_2654_fa_vsm_sel.w + 0.5f);\n        float _4489 = log2(max(((_2654_fa_vsm_sel.x * _4432) + _2654_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2654_fa_vsm_sel.z;\n        int _4494 = clamp(int(floor(_4489)), 0, _4474);\n        own = _4494;\n        if (((_2654_fa_shadow_cfg.y > 0.0f) && (_4489 > 0.0f)) && (_4494 < _4474))\n        {\n            t = clamp((frac(_4489) - (1.0f - _2654_fa_shadow_cfg.y)) / _2654_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4519 = (_4457 == 2) && (own < _4474);\n        wide = _4519;\n        int _4521;\n        if (_4519)\n        {\n            _4521 = min((own + 2), _4474);\n        }\n        else\n        {\n            _4521 = own;\n        }\n        m = _4521;\n        end = _4474 + 1;\n        tries = _4474 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4537 = _4413 > 1;\n        bool _4544;\n        if (_4537)\n        {\n            _4544 = _4432 > _2654_fa_shadow_split.x;\n        }\n        else\n        {\n            _4544 = _4537;\n        }\n        if (_4544)\n        {\n            m = 1;\n        }\n        bool _4548 = _4413 > 2;\n        bool _4555;\n        if (_4548)\n        {\n            _4555 = _4432 > _2654_fa_shadow_split.y;\n        }\n        else\n        {\n            _4555 = _4548;\n        }\n        if (_4555)\n        {\n            m = 2;\n        }\n        bool _4559 = _4413 > 3;\n        bool _4566;\n        if (_4559)\n        {\n            _4566 = _4432 > _2654_fa_shadow_split.z;\n        }\n        else\n        {\n            _4566 = _4559;\n        }\n        if (_4566)\n        {\n            m = 3;\n        }\n        int _4570 = min(_4413, 4);\n        end = _4570;\n        tries = _4570;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4422)\n    {\n        pa = float4(dot(world, _2654_fa_vsm_ax.xyz), dot(world, _2654_fa_vsm_ay.xyz), dot(n, _2654_fa_vsm_ax.xyz), dot(n, _2654_fa_vsm_ay.xyz));\n        float _4606 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4612 = sqrt(1.0f - (_4606 * _4606));\n        pb = float4(dot(world, _2654_fa_vsm_az.xyz), dot(n, _2654_fa_vsm_az.xyz), _4612, min(_4612 / max(_4606, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4705;\n    int _4776;\n    float _4804;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4422)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4659 = fa_vsm_page_at(param_1, param_2);\n            float _4661 = _4659.w;\n            bool _4662 = _4661 >= 0.0f;\n            has = _4662;\n            none = (_4661 > (-1.5f)) && (!_4662);\n            if (_4662)\n            {\n                float4 param_3 = _4659;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4682 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4682;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4698 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4698;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4705 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4705 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4457;\n            float param_25 = _2654_fa_shadow_cfg.w;\n            float param_26 = _4705;\n            float _4747 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4747;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4776 = end;\n            }\n            else\n            {\n                _4776 = m + 1;\n            }\n            m = _4776;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4422)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2654_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4804 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4804 = _2654_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4823 = _2654_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4804, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4432 - (fa_shadow_split_at(param_29) - _4823)) / _4823, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4422)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4422)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4872 = max(_2654_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2654_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4432 - (_2654_fa_shadow_split.x - _4872)) / _4872, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4893;\n        if ((found + 1) < _4413)\n        {\n            _4893 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4893 = 1.0f;\n        }\n        s = lerp(s, _4893, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5083 = _958_fa_ct_b.y > 0.5f;\n    bool _5089;\n    if (_5083)\n    {\n        _5089 = _958_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5089 = _5083;\n    }\n    if (_5089)\n    {\n        float _5103 = dot(_958_fa_ct_fwd.xyz, fa_world_pos) + _958_fa_ct_fwd.w;\n        float4 _5111 = float4(fa_world_pos, 1.0f);\n        float _5117 = dot(_958_fa_ct_vpw, _5111);\n        if (_5117 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5136 = float2(dot(_958_fa_ct_vpx, _5111), dot(_958_fa_ct_vpy, _5111)) / _5117.xx;\n            float _5141 = (_5136.x * 0.5f) + 0.5f;\n            float _5145;\n            if (_958_fa_ct_a.y > 0.5f)\n            {\n                _5145 = (_5136.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5145 = 0.5f - (_5136.y * 0.5f);\n            }\n            bool _5161 = _5141 >= 0.0f;\n            bool _5167;\n            if (_5161)\n            {\n                _5167 = _5141 < 1.0f;\n            }\n            else\n            {\n                _5167 = _5161;\n            }\n            bool _5173;\n            if (_5167)\n            {\n                _5173 = _5145 >= 0.0f;\n            }\n            else\n            {\n                _5173 = _5167;\n            }\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5145 < 1.0f;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            if (_5179)\n            {\n                int2 _5195 = clamp(int2(float2(_5141, _5145) * _958_fa_ct_a.zw), int2(0, 0), int2(_958_fa_ct_a.zw) - int2(1, 1));\n                float4 _5203 = fa_screen_tex.Load(int3(_5195, 0));\n                bool _5206 = _5203.w > 0.5f;\n                bool _5222;\n                if (_5206)\n                {\n                    _5222 = abs(_5103 - _5203.x) <= (((0.00200000009499490261077880859375f * _5103) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5222 = _5206;\n                }\n                if (_5222)\n                {\n                    rt_hit = true;\n                    rt_vis = _5203.y;\n                    if (_958_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5242 = fa_screen_tex.Load(int3(_5195 + int2(int(_958_fa_ct_a.z), 0), 0));\n                        float _5243 = _5242.x;\n                        if (_5243 < 16777214.0f)\n                        {\n                            float param = _5243;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5256 = _958_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5256)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5269 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5269;\n    }\n    if (rt_hit)\n    {\n        float _5274;\n        if (_5256)\n        {\n            _5274 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5274 = rt_vis;\n        }\n        return _5274;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5292 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5299 = fa_screen_tex.Load(int3(_5292, 0));\n    bool _5302 = _5299.w > 0.5f;\n    bool _5312;\n    if (_5302)\n    {\n        _5312 = abs(d - _5299.x) <= tol;\n    }\n    else\n    {\n        _5312 = _5302;\n    }\n    if (_5312)\n    {\n        best = min(best, mod(floor(_5299.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5292;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3488 = int(face.y + 0.5f);\n    int _3499 = 32 >> _3488;\n    int _3502 = 32 >> ((want < _3488) ? _3488 : want);\n    int n = _3502;\n    float2 _3514 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3526 = int2(clamp(floor(_3514 * float(_3502)), 0.0f.xx, float(_3502 - 1).xx));\n    int2 page = _3526;\n    int _3544 = (((((_3499 * _3499) - (_3502 * _3502)) * 4) / 3) + (_3526.y * _3502)) + _3526.x;\n    int param = int(face.x + 0.5f) + (_3544 >> 2);\n    float4 _3554 = fa_light_texel(param);\n    int _3557 = _3544 & 3;\n    float _3561;\n    if (_3557 == 0)\n    {\n        _3561 = _3554.x;\n    }\n    else\n    {\n        float _3569;\n        if (_3557 == 1)\n        {\n            _3569 = _3554.y;\n        }\n        else\n        {\n            float _3577;\n            if (_3557 == 2)\n            {\n                _3577 = _3554.z;\n            }\n            else\n            {\n                _3577 = _3554.w;\n            }\n            _3569 = _3577;\n        }\n        _3561 = _3569;\n    }\n    if (_3561 < 0.5f)\n    {\n        return -1;\n    }\n    int _3596 = int(_3561 + 0.5f);\n    int _3600 = (_3596 >> 14) & 15;\n    int _3602 = 32 >> _3600;\n    n = _3602;\n    float _3605 = float(_3602);\n    page = int2(clamp(floor(_3514 * _3605), 0.0f.xx, float(_3602 - 1).xx));\n    int _3617 = (_3596 & 16383) - 1;\n    int _3622 = int(_2654_fa_vsm_az.w + 0.5f);\n    float _3633 = ((2.0f * face.z) * q.z) / (_3605 * 128.0f);\n    float _3638;\n    if (biases.y > 0.0f)\n    {\n        _3638 = biases.y;\n    }\n    else\n    {\n        _3638 = 1.5f * _3633;\n    }\n    float3 _3652 = q + (dq * _3638);\n    float _3660 = _3652.z;\n    int _3680 = _3617 / _3622;\n    float2 _3690 = float2(float(_3617 - (_3680 * _3622)), float(_3680)) * 136.0f;\n    uv = ((_3690 + 4.0f.xx) + clamp(((((_3652.xy / ((2.0f * face.z) * max(_3660, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2654_fa_vsm_atlas.xy;\n    rect = float4((_3690 + 0.5f.xx) / _2654_fa_vsm_atlas.xy, (_3690 + 135.5f.xx) / _2654_fa_vsm_atlas.xy);\n    float _3720;\n    if (biases.x > 0.0f)\n    {\n        _3720 = biases.x;\n    }\n    else\n    {\n        _3720 = 1.5f * _3633;\n    }\n    z = float4(_3660 - (_3720 * (1.0f + (0.5f * biases.z))), _3633, (_3633 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3596 >> 18);\n    return _3600;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3754 = _958_fa_pbr.z < 0.5f;\n    bool _3761;\n    if (!_3754)\n    {\n        _3761 = _2654_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3761 = _3754;\n    }\n    if (_3761)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2654_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3774 = fa_light_texel(param);\n    float _3775 = _3774.x;\n    if (_3775 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3784 = int(_3775 + 0.5f);\n    int param_1 = _3784;\n    float4 _3788 = fa_light_texel(param_1);\n    int param_2 = _3784 + 1;\n    float4 _3793 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3796 = _3788.y;\n    if (_3796 > 0.0f)\n    {\n        float _3813 = 1.0f - smoothstep(0.75f * _3796, _3796, length(world - _2654_fa_shadow_eye.xyz));\n        fade = _3813;\n        if (_3813 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3821 = _3788.x;\n    bool _3822 = _3821 > 2.5f;\n    int face = 0;\n    bool _3826 = _3821 > 3.5f;\n    bool _3838;\n    if (!_3826)\n    {\n        bool _3831 = !_3822;\n        bool _3837;\n        if (_3831)\n        {\n            _3837 = _3821 > 1.5f;\n        }\n        else\n        {\n            _3837 = _3831;\n        }\n        _3838 = _3837;\n    }\n    else\n    {\n        _3838 = _3826;\n    }\n    if (_3838)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3852 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3858 = sqrt(1.0f - (_3852 * _3852));\n    int _3863 = int(_3788.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3822)\n    {\n        int param_4 = _3784 + 2;\n        float4 _3882 = fa_light_texel(param_4);\n        int param_5 = (_3784 + 3) + face;\n        float4 _3889 = fa_light_texel(param_5);\n        if (_3889.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3900 = world - lpos;\n        float3 axis;\n        if (_3826)\n        {\n            int param_6 = face;\n            float3 param_7 = _3900;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3858;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3784 + 4;\n            float3 _3930 = fa_light_texel(param_12).xyz;\n            int param_13 = _3784 + 5;\n            float3 _3936 = fa_light_texel(param_13).xyz;\n            int param_14 = _3784 + 6;\n            float3 _3942 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3900, _3930), dot(_3900, _3936), dot(_3900, _3942));\n            float3 _3962 = float3(dot(n, _3930), dot(n, _3936), dot(n, _3942));\n            axis = _3962;\n            dq = _3962 * _3858;\n        }\n        planes = _3882.xy;\n        bool _3972 = q.z < _3882.x;\n        bool _3981;\n        if (!_3972)\n        {\n            _3981 = q.z > planes.y;\n        }\n        else\n        {\n            _3981 = _3972;\n        }\n        bool _3994;\n        if (!_3981)\n        {\n            _3994 = abs(q.x) > (_3882.w * q.z);\n        }\n        else\n        {\n            _3994 = _3981;\n        }\n        bool _4007;\n        if (!_3994)\n        {\n            _4007 = abs(q.y) > (_3882.w * q.z);\n        }\n        else\n        {\n            _4007 = _3994;\n        }\n        if (_4007)\n        {\n            return 1.0f;\n        }\n        float _4014 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3793.xy, min(sqrt(1.0f - (_4014 * _4014)) / max(abs(dot(n, _3900)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3889.xy, _3882.w, 0.0f);\n        int _4087 = clamp(int(floor(log2(max(max((_2654_fa_vsm_sel.x * dot(world - _2654_fa_shadow_eye.xyz, _2654_fa_shadow_fwd.xyz)) + _2654_fa_vsm_sel.y, 0.0f) / max(_3882.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3793.z)), int(_3889.z + 0.5f), 5);\n        own = _4087;\n        bool _4092 = (_3863 == 2) && (_4087 < 5);\n        wide = _4092;\n        tries = _4092 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4101 = (_3784 + 2) + (face * 6);\n        int param_15 = _4101;\n        int param_16 = _4101 + 1;\n        int param_17 = _4101 + 3;\n        float4 _4115 = fa_light_texel(param_17);\n        int param_18 = _4101 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4101 + 5;\n        float4 _4124 = fa_light_texel(param_19);\n        float _4136 = _4124.x * max(dot(_4115, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4153 = clamp(dot(n, _4115.xyz), -1.0f, 1.0f);\n        float _4172 = min(sqrt(1.0f - (_4153 * _4153)) / max(abs(dot(n, world - lpos)) / max(dot(_4115, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4175 = _3793.y;\n        float _4177;\n        if (_4175 > 0.0f)\n        {\n            _4177 = _4175;\n        }\n        else\n        {\n            _4177 = 1.5f * _4136;\n        }\n        float4 _4197 = float4(world + (n * (_4177 * _3858)), 1.0f);\n        float _4201 = dot(_4115, _4197);\n        if (_4201 < _4124.y)\n        {\n            return 1.0f;\n        }\n        float2 _4218 = float2(dot(fa_light_texel(param_15), _4197), dot(fa_light_texel(param_16), _4197)) / _4201.xx;\n        uv = _4218;\n        bool _4223 = _4218.x < rect.x;\n        bool _4232;\n        if (!_4223)\n        {\n            _4232 = uv.x > rect.z;\n        }\n        else\n        {\n            _4232 = _4223;\n        }\n        bool _4241;\n        if (!_4232)\n        {\n            _4241 = uv.y < rect.y;\n        }\n        else\n        {\n            _4241 = _4232;\n        }\n        bool _4250;\n        if (!_4241)\n        {\n            _4250 = uv.y > rect.w;\n        }\n        else\n        {\n            _4250 = _4241;\n        }\n        if (_4250)\n        {\n            return 1.0f;\n        }\n        float _4256 = _3793.x;\n        float _4258;\n        if (_4256 > 0.0f)\n        {\n            _4258 = _4256;\n        }\n        else\n        {\n            _4258 = 1.5f * _4136;\n        }\n        z = float4(_4201 - (_4258 * (1.0f + (0.5f * _4172))), _4136, (_4136 * min(_4172, 3.0f)) * 0.5f, 0.0f);\n        planes = _4124.yz;\n    }\n    float s = -1.0f;\n    int _4298;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4330;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3822)\n        {\n            if (wide)\n            {\n                _4298 = min((own + 2), 5);\n            }\n            else\n            {\n                _4298 = own;\n            }\n            int param_20 = _4298;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4319 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4319;\n            if (_4319 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4330 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4330 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3863;\n        float param_37 = _3788.w;\n        float param_38 = _4330;\n        float _4373 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4373 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4373;\n        if (_3822)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4393;\n    if (s < 0.0f)\n    {\n        _4393 = 1.0f;\n    }\n    else\n    {\n        _4393 = lerp(1.0f, s, fade);\n    }\n    return _4393;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5675 = _958_fa_ct_b.w > 0.5f;\n    bool _5681;\n    if (_5675)\n    {\n        _5681 = _958_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5681 = _5675;\n    }\n    bool _5687;\n    if (_5681)\n    {\n        _5687 = _2654_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5687 = _5681;\n    }\n    if (_5687)\n    {\n        int param = (int(_2654_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5699 = fa_light_texel(param);\n        float _5700 = _5699.z;\n        if (_5700 > 0.5f)\n        {\n            traced = true;\n            float _5713 = dot(_958_fa_ct_fwd.xyz, world) + _958_fa_ct_fwd.w;\n            float _5718 = fa_rt_slope;\n            float _5719 = ((0.00200000009499490261077880859375f * _5713) + 0.00999999977648258209228515625f) + _5718;\n            float4 _5725 = float4(world, 1.0f);\n            float _5730 = dot(_958_fa_ct_vpw, _5725);\n            if (_5730 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5747 = float2(dot(_958_fa_ct_vpx, _5725), dot(_958_fa_ct_vpy, _5725)) / _5730.xx;\n                float _5752 = (_5747.x * 0.5f) + 0.5f;\n                float _5756;\n                if (_958_fa_ct_a.y > 0.5f)\n                {\n                    _5756 = (_5747.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5756 = 0.5f - (_5747.y * 0.5f);\n                }\n                bool _5772 = _5752 >= 0.0f;\n                bool _5778;\n                if (_5772)\n                {\n                    _5778 = _5752 < 1.0f;\n                }\n                else\n                {\n                    _5778 = _5772;\n                }\n                bool _5784;\n                if (_5778)\n                {\n                    _5784 = _5756 >= 0.0f;\n                }\n                else\n                {\n                    _5784 = _5778;\n                }\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5756 < 1.0f;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                if (_5790)\n                {\n                    int2 _5797 = int2(_958_fa_ct_a.zw);\n                    int2 _5808 = clamp(int2(float2(_5752, _5756) * _958_fa_ct_a.zw), int2(0, 0), _5797 - int2(1, 1));\n                    bool _5811 = _5700 < 1.5f;\n                    float _5812;\n                    if (_5811)\n                    {\n                        _5812 = 1.0f;\n                    }\n                    else\n                    {\n                        _5812 = (_5700 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5826 = fa_screen_tex.Load(int3(_5808, 0));\n                    bool _5829 = _5826.w > 0.5f;\n                    bool _5839;\n                    if (_5829)\n                    {\n                        _5839 = abs(_5713 - _5826.x) <= _5719;\n                    }\n                    else\n                    {\n                        _5839 = _5829;\n                    }\n                    if (_5839)\n                    {\n                        best = mod(floor(_5826.z / _5812), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5808;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5808 + int2(-1, -1);\n                        int2 param_2 = _5797;\n                        float param_3 = _5713;\n                        float param_4 = _5719;\n                        float param_5 = _5812;\n                        float param_6 = best;\n                        float _5864 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5864;\n                        int2 param_7 = _5808 + int2(0, -1);\n                        int2 param_8 = _5797;\n                        float param_9 = _5713;\n                        float param_10 = _5719;\n                        float param_11 = _5812;\n                        float param_12 = _5864;\n                        float _5878 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5878;\n                        int2 param_13 = _5808 + int2(1, -1);\n                        int2 param_14 = _5797;\n                        float param_15 = _5713;\n                        float param_16 = _5719;\n                        float param_17 = _5812;\n                        float param_18 = _5878;\n                        float _5892 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5892;\n                        int2 param_19 = _5808 + int2(-1, 0);\n                        int2 param_20 = _5797;\n                        float param_21 = _5713;\n                        float param_22 = _5719;\n                        float param_23 = _5812;\n                        float param_24 = _5892;\n                        float _5906 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5906;\n                        int2 param_25 = _5808 + int2(1, 0);\n                        int2 param_26 = _5797;\n                        float param_27 = _5713;\n                        float param_28 = _5719;\n                        float param_29 = _5812;\n                        float param_30 = _5906;\n                        float _5920 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5920;\n                        int2 param_31 = _5808 + int2(-1, 1);\n                        int2 param_32 = _5797;\n                        float param_33 = _5713;\n                        float param_34 = _5719;\n                        float param_35 = _5812;\n                        float param_36 = _5920;\n                        float _5934 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5934;\n                        int2 param_37 = _5808 + int2(0, 1);\n                        int2 param_38 = _5797;\n                        float param_39 = _5713;\n                        float param_40 = _5719;\n                        float param_41 = _5812;\n                        float param_42 = _5934;\n                        float _5948 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5948;\n                        int2 param_43 = _5808 + int2(1, 1);\n                        int2 param_44 = _5797;\n                        float param_45 = _5713;\n                        float param_46 = _5719;\n                        float param_47 = _5812;\n                        float param_48 = _5948;\n                        float _5962 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5962;\n                    }\n                    if ((_958_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5981 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5797.x, 0), 0));\n                        float _5985;\n                        if (_5811)\n                        {\n                            _5985 = _5981.y;\n                        }\n                        else\n                        {\n                            float _5993;\n                            if (_5700 < 2.5f)\n                            {\n                                _5993 = _5981.z;\n                            }\n                            else\n                            {\n                                _5993 = _5981.w;\n                            }\n                            _5985 = _5993;\n                        }\n                        if (_5985 < 16777214.0f)\n                        {\n                            float param_49 = _5985;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6012 = !traced;\n    bool _6019;\n    if (!_6012)\n    {\n        _6019 = _958_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6019 = _6012;\n    }\n    if (_6019)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6032 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6032;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8163 = _958_fa_ct_a.x < 0.5f;\n    bool _8170;\n    if (!_8163)\n    {\n        _8170 = _2654_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8170 = _8163;\n    }\n    if (_8170)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2654_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8183 = fa_light_texel(param);\n    float _8184 = _8183.y;\n    float len = _8184;\n    if (_8184 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8194 = _958_fa_stereo_px.x > 0.0f;\n    bool _8202;\n    if (_8194)\n    {\n        _8202 = gl_FragCoord.x >= _958_fa_stereo_px.x;\n    }\n    else\n    {\n        _8202 = _8194;\n    }\n    float4 _8203;\n    if (_8202)\n    {\n        _8203 = _958_fa_camera_pos_r;\n    }\n    else\n    {\n        _8203 = _958_fa_camera_pos;\n    }\n    float _8214 = length(world - _8203.xyz);\n    float _8223 = 1.0f - smoothstep(0.5f * _958_fa_ct_b.x, _958_fa_ct_b.x, _8214);\n    if (_8223 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8229 = len;\n    float _8232 = min(_8229, 0.89999997615814208984375f * dist);\n    len = _8232;\n    float _8237 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8214);\n    float _8242 = _8237 + (0.5f * _8232);\n    float3 _8248 = world + (gn * _8237);\n    float _8250 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8311;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8265 = (float(k) + _8250) * 0.083333335816860198974609375f;\n        float3 _8273 = _8248 + (l * (_8265 * len));\n        float4 _8279 = float4(_8273, 1.0f);\n        float _8284 = dot(_958_fa_ct_vpw, _8279);\n        if (_8284 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8302 = float2(dot(_958_fa_ct_vpx, _8279), dot(_958_fa_ct_vpy, _8279)) / _8284.xx;\n        float _8306 = _8302.x * 0.5f;\n        float _8307 = _8306 + 0.5f;\n        if (_958_fa_ct_a.y > 0.5f)\n        {\n            _8311 = (_8302.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8311 = 0.5f - (_8302.y * 0.5f);\n        }\n        bool _8327 = _8307 < 0.0f;\n        bool _8334;\n        if (!_8327)\n        {\n            _8334 = _8307 >= 1.0f;\n        }\n        else\n        {\n            _8334 = _8327;\n        }\n        bool _8341;\n        if (!_8334)\n        {\n            _8341 = _8311 < 0.0f;\n        }\n        else\n        {\n            _8341 = _8334;\n        }\n        bool _8348;\n        if (!_8341)\n        {\n            _8348 = _8311 >= 1.0f;\n        }\n        else\n        {\n            _8348 = _8341;\n        }\n        if (_8348)\n        {\n            break;\n        }\n        float4 _8372 = fa_screen_tex.Load(int3(clamp(int2(float2(_8307, _8311) * _958_fa_ct_a.zw), int2(0, 0), int2(_958_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8372.w < 0.5f)\n        {\n            continue;\n        }\n        float _8390 = (dot(_958_fa_ct_fwd.xyz, _8273) + _958_fa_ct_fwd.w) - _8372.x;\n        if ((_8390 > _8237) && (_8390 < _8242))\n        {\n            occ = max(occ, (1.0f - (_8265 * _8265)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8307, 0.5f - _8306), min(_8311, 1.0f - _8311))));\n        }\n    }\n    return 1.0f - (occ * _8223);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9088 = fa_baked_keep(param);\n    if (_9088 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _15879 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _15879;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9114 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _15881 = _9114.color;\n    float _15882 = _9114.attenuation;\n    float _15883 = _9114.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9118 = shadow_always || fa_light_is_area;\n    bool _9125;\n    if (!_9118)\n    {\n        _9125 = _2654_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9125 = _9118;\n    }\n    bool _9134;\n    if (!_9125)\n    {\n        _9134 = dot(seen, _9114.direction) > 0.0f;\n    }\n    else\n    {\n        _9134 = _9125;\n    }\n    bool _9143;\n    if (!_9134)\n    {\n        _9143 = dot(coat, _9114.direction) > 0.0f;\n    }\n    else\n    {\n        _9143 = _9134;\n    }\n    bool _9150;\n    if (_9143)\n    {\n        _9150 = _9114.type == 0;\n    }\n    else\n    {\n        _9150 = _9143;\n    }\n    if (_9150 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9114.direction;\n        float _9161 = fa_shadow_factor(param_5, param_6);\n        _15883 = _9161;\n        _15881 = (_15881 * _9161) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9178;\n        if (_9143)\n        {\n            _9178 = _9114.type != 0;\n        }\n        else\n        {\n            _9178 = _9143;\n        }\n        bool _9184;\n        if (_9178)\n        {\n            _9184 = _15882 > 0.0f;\n        }\n        else\n        {\n            _9184 = _9178;\n        }\n        if (_9184)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9114.direction;\n            float _9203 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15883 = _9203;\n            _15881 = (_15881 * _9203) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9222;\n    if (_9143)\n    {\n        _9222 = _958_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9222 = _9143;\n    }\n    bool _9228;\n    if (_9222)\n    {\n        _9228 = _15882 > 0.0f;\n    }\n    else\n    {\n        _9228 = _9222;\n    }\n    if (_9228)\n    {\n        float _9235;\n        if (_9114.type == 0)\n        {\n            _9235 = 1000000000.0f;\n        }\n        else\n        {\n            _9235 = _9114._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9114.direction;\n        float param_18 = _9235;\n        float _9253 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15883 *= _9253;\n        _15881 *= _9253;\n    }\n    float _9266 = _15882;\n    float _9267 = _9266 * _9088;\n    _15882 = _9267;\n    float3 _9271 = _15881;\n    float3 _9272 = _9271 * _9088;\n    _15881 = _9272;\n    LightSample _15898 = { _9114.direction, _9272, _9267, _15883, _9114._distance, _9114.type };\n    return _15898;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9343 = v - (n * dot(v, n));\n    float3 t = _9343;\n    float _9347 = dot(_9343, _9343);\n    float l2 = _9347;\n    if (_9347 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9357;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9357 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9357 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9357;\n        l2 = dot(_9357, _9357);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9744;\n    if ((j == 0) || (j == 7))\n    {\n        _9744 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9754;\n        if ((j == 3) || (j == 4))\n        {\n            _9754 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9754 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9744 = _9754;\n    }\n    float _9775;\n    if ((j == 1) || (j == 2))\n    {\n        _9775 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9784;\n        if ((j == 5) || (j == 6))\n        {\n            _9784 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9784 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9775 = _9784;\n    }\n    return (pc + (ex * _9744)) + (ey * _9775);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9392 = dot(a, a);\n    float _9396 = dot(b, b);\n    if ((_9392 < 1.0000000195414813782625560981111e-24f) || (_9396 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9410 = a * rsqrt(_9392);\n    float3 _9415 = b * rsqrt(_9396);\n    float _9419 = dot(_9410, _9415);\n    float _9422 = abs(_9419);\n    float g = (((((((((((0.0416471660137176513671875f * _9422) - 0.1924748718738555908203125f) * _9422) + 0.4179156124591827392578125f) * _9422) - 0.616057217121124267578125f) * _9422) + 0.777722418308258056640625f) * _9422) - 0.999542415142059326171875f) * _9422) + 1.570791721343994140625f;\n    if (_9419 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9419 * _9419), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9410, _9415) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9479 = a.z > 0.0f;\n    bool _9483 = b.z > 0.0f;\n    if (_9479 && _9483)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9479 != _9483)\n        {\n            float3 _9518 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9518.z = 0.0f;\n            if (_9479)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9518;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9518;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9518;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9518;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9567 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9593 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9619 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9645 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9567;\n    float3 param_1 = _9593;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9593;\n    float3 param_7 = _9619;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9619;\n    float3 param_13 = _9645;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9645;\n    float3 param_19 = _9567;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9813 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9831;\n    for (int k = 0; k < (2 * _9813); k++)\n    {\n        bool _9828 = k >= _9813;\n        if (_9828)\n        {\n            _9831 = k - _9813;\n        }\n        else\n        {\n            _9831 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9813 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9877 = 2 * _9831;\n            int param_4 = _9877 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9877 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9877 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9914 = _9828.xxxx;\n        float4 param_16 = float4(_9914.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9914.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9914.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9914.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9925 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9828)\n        {\n            float2 _16218 = sum;\n            _16218.y = _16218.y + _9925;\n            sum = _16218;\n        }\n        else\n        {\n            float2 _16221 = sum;\n            _16221.x = _16221.x + _9925;\n            sum = _16221;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9949 = fa_light_base(param);\n    int param_1 = _9949;\n    int param_2 = _9949 + 1;\n    int param_3 = _9949 + 2;\n    int param_4 = _9949 + 4;\n    float4 _9971 = fa_light_texel(param_4);\n    int param_5 = _9949 + 5;\n    float4 _9976 = fa_light_texel(param_5);\n    int param_6 = _9949 + 6;\n    float4 _9981 = fa_light_texel(param_6);\n    float _9982 = _9981.w;\n    float3 _9987 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9989 = _9982 < 1.5f;\n    bool _9996;\n    if (_9989)\n    {\n        _9996 = dot(normalize(fa_light_texel(param_3).xyz), _9987) >= 0.0f;\n    }\n    else\n    {\n        _9996 = _9989;\n    }\n    if (_9996)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10005 = (_9982 > 0.5f) && _9989;\n    float _10009 = _10005 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10012 = _9971.xyz;\n    float _10014 = _9971.w;\n    float3 _10020 = _9976.xyz;\n    float _10022 = _9976.w;\n    float3 up = _10020 * (_10022 * _10009);\n    float _10028;\n    if (_10005)\n    {\n        _10028 = (3.1415927410125732421875f * _10014) * _10014;\n    }\n    else\n    {\n        _10028 = (4.0f * _10014) * _10022;\n    }\n    if (_9982 > 1.5f)\n    {\n        float3 _10054 = cross(_10012, -_9987);\n        float3 perp = _10054;\n        float _10058 = dot(_10054, _10054);\n        float3 _10061;\n        if (_10058 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10061 = perp * rsqrt(_10058);\n        }\n        else\n        {\n            _10061 = _10020;\n        }\n        perp = _10061;\n        up = _10061 * _10022;\n    }\n    float _10082 = max(_10028, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10092 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10092;\n    float3 param_10 = n;\n    float3 param_11 = _9987;\n    float3 param_12 = _10092;\n    float3 param_13 = n;\n    float3 param_14 = _10012 * (_10014 * _10009);\n    float3 param_15 = _10092;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10123 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10123;\n    float2 param_21 = _10123 + float2(64.0f, 0.0f);\n    float4 _10133 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9982;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10145 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10145.x) + (((f0 * _10133.x) + ((f90.xxx - f0) * _10133.y)) * _10145.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9987, _9987)) + _10082) / _10082) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7774 = 1.0f / alpha;\n    return ((2.0f + _7774) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7774)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7809 = max(dot(L.nc, l), 0.0f);\n    float _7815 = max(dot(L.nc, h), 0.0f);\n    float _7824 = ((_7815 * _7815) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7824) * _7824)) * (0.5f / max(lerp((2.0f * _7809) * L.coat_ndv, _7809 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7809)) * _7809;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10182;\n    if (L.sheen_on)\n    {\n        _10182 = L.sheen_scale;\n    }\n    else\n    {\n        _10182 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10182);\n    float3 _10195 = normalize(l + v);\n    int param = li;\n    float3 _10206 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10215 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10195), 0.0f);\n        float param_3 = _10215;\n        float param_4 = ndv;\n        result += ((L.sheen * _10206) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10215)) * _10215) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10195;\n        float param_8 = max(dot(v, _10195), 0.0f);\n        result += (_10206 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7677 = tdh / at;\n    float _7681 = bdh / ab;\n    float _7693 = ((_7677 * _7677) + (_7681 * _7681)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7693) * _7693);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7877 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7881 = max(_7877 * 0.25f, 1.0f);\n    float _7903 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7907 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7903) * pow(sqrt(max(1.0f - (_7903 * _7903), 0.0f)), _7877)) * (_7877 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7907) * pow(sqrt(max(1.0f - (_7907 * _7907), 0.0f)), _7881)) * (_7881 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7954 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7967 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8033 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8033) * _8033);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7967 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7954);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7967;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7967 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7954, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7954));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5333 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5340 = fa_screen_tex.Load(int3(_5333, 0));\n    float _5346 = abs(d - _5340.x);\n    if ((_5340.w > 0.5f) && (_5346 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5346;\n        fa_rt_many_px = _5333;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5363 = float4(world, 1.0f);\n    float2 _5382 = float2(dot(_958_fa_ct_vpx, _5363), dot(_958_fa_ct_vpy, _5363)) / max(dot(_958_fa_ct_vpw, _5363), 9.9999997473787516355514526367188e-05f).xx;\n    float _5391;\n    if (_958_fa_ct_a.y > 0.5f)\n    {\n        _5391 = (_5382.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5391 = 0.5f - (_5382.y * 0.5f);\n    }\n    int2 _5409 = int2(_958_fa_ct_a.zw);\n    int2 _5420 = clamp(int2(float2((_5382.x * 0.5f) + 0.5f, _5391) * _958_fa_ct_a.zw), int2(0, 0), _5409 - int2(1, 1));\n    float _5429 = dot(_958_fa_ct_fwd.xyz, world) + _958_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5420;\n    int2 param_1 = _5409;\n    float param_2 = _5429;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5429)))\n    {\n        int2 param_3 = _5420 + int2(-1, 0);\n        int2 param_4 = _5409;\n        float param_5 = _5429;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5420 + int2(1, 0);\n        int2 param_7 = _5409;\n        float param_8 = _5429;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5420 + int2(0, -1);\n        int2 param_10 = _5409;\n        float param_11 = _5429;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5420 + int2(0, 1);\n        int2 param_13 = _5409;\n        float param_14 = _5429;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5420 + int2(-1, -1);\n        int2 param_16 = _5409;\n        float param_17 = _5429;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5420 + int2(1, -1);\n        int2 param_19 = _5409;\n        float param_20 = _5429;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5420 + int2(-1, 1);\n        int2 param_22 = _5409;\n        float param_23 = _5429;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5420 + int2(1, 1);\n        int2 param_25 = _5409;\n        float param_26 = _5429;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5420 + int2(-2, 0);\n        int2 param_28 = _5409;\n        float param_29 = _5429;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5420 + int2(2, 0);\n        int2 param_31 = _5409;\n        float param_32 = _5429;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5420 + int2(0, -2);\n        int2 param_34 = _5409;\n        float param_35 = _5429;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5420 + int2(0, 2);\n        int2 param_37 = _5409;\n        float param_38 = _5429;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5420 + int2(-2, -2);\n        int2 param_40 = _5409;\n        float param_41 = _5429;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5420 + int2(2, -2);\n        int2 param_43 = _5409;\n        float param_44 = _5429;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5420 + int2(-2, 2);\n        int2 param_46 = _5409;\n        float param_47 = _5429;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5420 + int2(2, 2);\n        int2 param_49 = _5409;\n        float param_50 = _5429;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5420 + int2(-3, 0);\n        int2 param_52 = _5409;\n        float param_53 = _5429;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5420 + int2(3, 0);\n        int2 param_55 = _5409;\n        float param_56 = _5429;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5420 + int2(0, -3);\n        int2 param_58 = _5409;\n        float param_59 = _5429;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5420 + int2(0, 3);\n        int2 param_61 = _5409;\n        float param_62 = _5429;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5643 = _5409.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5643, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5643, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6942 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6945 = _6942.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6945 * _6945, exp2((-9.27999973297119140625f) * ndv)) * _6945) + _6942.y)) + _6942.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6377 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6384 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6391 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6397 = dot(bx.xyz, d);\n    float _6401 = dot(by.xyz, d);\n    float _6405 = dot(bz.xyz, d);\n    float _6411;\n    if (_6397 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6411 = (1.0f - _6377) / _6397;\n    }\n    else\n    {\n        float _6425;\n        if (_6397 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6425 = ((-1.0f) - _6377) / _6397;\n        }\n        else\n        {\n            _6425 = 1000000015047466219876688855040.0f;\n        }\n        _6411 = _6425;\n    }\n    float tx = _6411;\n    float _6442;\n    if (_6401 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6442 = (1.0f - _6384) / _6401;\n    }\n    else\n    {\n        float _6455;\n        if (_6401 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6455 = ((-1.0f) - _6384) / _6401;\n        }\n        else\n        {\n            _6455 = 1000000015047466219876688855040.0f;\n        }\n        _6442 = _6455;\n    }\n    float ty = _6442;\n    float _6471;\n    if (_6405 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6471 = (1.0f - _6391) / _6405;\n    }\n    else\n    {\n        float _6484;\n        if (_6405 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6484 = ((-1.0f) - _6391) / _6405;\n        }\n        else\n        {\n            _6484 = 1000000015047466219876688855040.0f;\n        }\n        _6471 = _6484;\n    }\n    float _6496 = tx;\n    float _6499 = (_6496 > 0.0f) ? _6496 : 1000000015047466219876688855040.0f;\n    tx = _6499;\n    float _6500 = ty;\n    float _6503 = (_6500 > 0.0f) ? _6500 : 1000000015047466219876688855040.0f;\n    ty = _6503;\n    float _6513 = min(_6499, min(_6503, (_6471 > 0.0f) ? _6471 : 1000000015047466219876688855040.0f));\n    if (_6513 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6529 = (fa_world_pos + (d * _6513)) - posw.xyz;\n    float3 _6534;\n    if (dot(_6529, _6529) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6534 = normalize(_6529);\n    }\n    else\n    {\n        _6534 = d;\n    }\n    return _6534;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6210;\n    if (lv == 0)\n    {\n        _6210 = 0.0f;\n    }\n    else\n    {\n        _6210 = res + 2.0f;\n    }\n    float _6220;\n    if (lv == 0)\n    {\n        _6220 = 0.0f;\n    }\n    else\n    {\n        _6220 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6210, _6220)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6266;\n    if (res > 64.5f)\n    {\n        _6266 = 5.0f;\n    }\n    else\n    {\n        _6266 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6281 = clamp(rough, 0.0f, 1.0f) * (_6266 - 1.0f);\n    int _6288 = int(min(floor(_6281), _6266 - 2.0f));\n    float _6293 = _6281 - float(_6288);\n    float3 param = d;\n    float2 _6297 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6288;\n    float2 param_4 = _6297;\n    float3 _6307 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6293 < 0.00200000009499490261077880859375f)\n    {\n        return _6307;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6288 + 1;\n    float2 param_8 = _6297;\n    return lerp(_6307, fa_probe_level(param_5, param_6, param_7, param_8), _6293.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6560 = (1.0f - _958_fa_rpa_tile.w) - _958_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6564 = _6560 > 0.0005000000237487256526947021484375f;\n    bool _6570;\n    if (_6564)\n    {\n        _6570 = _958_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6570 = _6564;\n    }\n    if (_6570)\n    {\n        float _6576 = rough * rough;\n        float _6605 = 0.60000002384185791015625f * _6576;\n        outc = lerp(lerp(_958_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_958_fa_env_horizon.xyz, _958_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6576)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6605, 0.0500000007450580596923828125f + _6605, d.y).xxx), ((_958_fa_env_sky.xyz + _958_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6576 * 0.60000002384185791015625f).xxx) * _6560;\n    }\n    float4 _6669;\n    float4 _6690;\n    float4 _6704;\n    float4 _6718;\n    float4 _6732;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _958_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6560;\n        bool _6659;\n        if (_6564)\n        {\n            _6659 = _958_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6659 = _6564;\n        }\n        bool run = _6659;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6669 = _958_fa_rpa_tile;\n            }\n            else\n            {\n                _6669 = _958_fa_rpb_tile;\n            }\n            origin = _6669.xy;\n            res = _6669.z;\n            wgt = _6669.w;\n            run = _6669.w > 0.0f;\n            if (t == 1)\n            {\n                _6690 = _958_fa_rpa_pos;\n            }\n            else\n            {\n                _6690 = _958_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6704 = _958_fa_rpa_bx;\n            }\n            else\n            {\n                _6704 = _958_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6718 = _958_fa_rpa_by;\n            }\n            else\n            {\n                _6718 = _958_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6732 = _958_fa_rpa_bz;\n            }\n            else\n            {\n                _6732 = _958_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6690;\n                float4 param_2 = _6704;\n                float4 param_3 = _6718;\n                float4 param_4 = _6732;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7497 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7497, _7497) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7497), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7525;\n            if (L.aniso >= 0.0f)\n            {\n                _7525 = L.b;\n            }\n            else\n            {\n                _7525 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7525, v), _7525), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7556 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7556.x) + (L.f90.xxx * _7556.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7626 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7626.x) + _7626.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14137 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14137 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14137);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_958_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_958_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8493 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8497 = fa_xm_origin(param_1);\n    float2 _8503 = (uv * _8493) - 0.5f.xx;\n    float2 _8506 = frac(_8503);\n    float2 _8509 = floor(_8503);\n    float2 param_2 = _8493;\n    float2 param_3 = _8497;\n    float2 param_4 = _8509;\n    float2 param_5 = _8493;\n    float2 param_6 = _8497;\n    float2 param_7 = _8509 + float2(1.0f, 0.0f);\n    float2 param_8 = _8493;\n    float2 param_9 = _8497;\n    float2 param_10 = _8509 + float2(0.0f, 1.0f);\n    float2 param_11 = _8493;\n    float2 param_12 = _8497;\n    float2 param_13 = _8509 + 1.0f.xx;\n    float3 _8551 = _8506.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8551), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8551), _8506.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8570 = max(_958_fa_tr_b.w - 1.0f, 0.0f);\n    float _8574 = clamp(lod, 0.0f, _8570);\n    int _8578 = int(floor(_8574));\n    int param = _8578;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8588 = float(_8578);\n    float _8589 = _8574 - _8588;\n    bool _8591 = _8589 > 0.001000000047497451305389404296875f;\n    bool _8598;\n    if (_8591)\n    {\n        _8598 = _8588 < _8570;\n    }\n    else\n    {\n        _8598 = _8591;\n    }\n    if (_8598)\n    {\n        int param_2 = _8578 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8589.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8624 = fa_env_brdf(param, param_1);\n    float3 _8648 = ((1.0f.xxx - clamp((f0 * _8624.x) + (f90.xxx * _8624.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8648;\n    float _8654 = max(s.thickness, 0.0f);\n    bool _8659 = _8654 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8659)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8654);\n    }\n    bool _8684 = _958_fa_tr_a.w > 1.5f;\n    bool _8690;\n    if (_8684)\n    {\n        _8690 = _958_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8690 = _8684;\n    }\n    bool _8697;\n    if (!_8690)\n    {\n        _8697 = _958_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8697 = _8690;\n    }\n    if (_8697)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8712 = float4(fa_world_pos, 1.0f);\n    float _8717 = dot(_958_fa_ct_vpw, _8712);\n    float2 uv0 = 0.5f.xx;\n    if (_8717 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8735 = float2(dot(_958_fa_ct_vpx, _8712), dot(_958_fa_ct_vpy, _8712)) / _8717.xx;\n        float _8743;\n        if (_958_fa_ct_a.y > 0.5f)\n        {\n            _8743 = (_8735.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8743 = 0.5f - (_8735.y * 0.5f);\n        }\n        uv0 = float2((_8735.x * 0.5f) + 0.5f, _8743);\n    }\n    if (_958_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8764 = fa_xm_size(param_2);\n        float2 _8772 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8764);\n        if (fa_screen_tex.Load(int3(int2(_8772), 0)).w > 0.5f)\n        {\n            int _8792 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8814 = abs(dx) > _8792;\n                    bool _8822;\n                    if (!_8814)\n                    {\n                        _8822 = abs(dy) > _8792;\n                    }\n                    else\n                    {\n                        _8822 = _8814;\n                    }\n                    if (_8822)\n                    {\n                        continue;\n                    }\n                    float4 _8843 = fa_screen_tex.Load(int3(int2(clamp(_8772 + float2(float(dx), float(dy)), 0.0f.xx, _8764 - 1.0f.xx)), 0));\n                    if (_8843.w > 0.5f)\n                    {\n                        acc += _8843.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8648 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8659)\n    {\n        float4 _8891 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8654), 1.0f);\n        float _8896 = dot(_958_fa_ct_vpw, _8891);\n        uv = 0.5f.xx;\n        if (_8896 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8913 = float2(dot(_958_fa_ct_vpx, _8891), dot(_958_fa_ct_vpy, _8891)) / _8896.xx;\n            float _8921;\n            if (_958_fa_ct_a.y > 0.5f)\n            {\n                _8921 = (_8913.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8921 = 0.5f - (_8913.y * 0.5f);\n            }\n            uv = float2((_8913.x * 0.5f) + 0.5f, _8921);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_958_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2654_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2654_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4937 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4940;\n            if (_4937 == 0)\n            {\n                _4940 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4948;\n                if (_4937 == 1)\n                {\n                    _4948 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4956;\n                    if (_4937 == 2)\n                    {\n                        _4956 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4964;\n                        if (_4937 == 3)\n                        {\n                            _4964 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4974 = (_4937 == 4).xxx;\n                            _4964 = float3(_4974.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4974.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4974.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4956 = _4964;\n                    }\n                    _4948 = _4956;\n                }\n                _4940 = _4948;\n            }\n            paint = lerp(_4940, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4996 = int(_2654_fa_shadow_cfg.x + 0.5f);\n    float _5006 = dot(world - _2654_fa_shadow_eye.xyz, _2654_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5009 = _4996 > 0;\n    bool _5018;\n    if (_5009)\n    {\n        int param = _4996 - 1;\n        _5018 = _5006 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5018 = _5009;\n    }\n    if (_5018)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5022 = _4996 > 1;\n        bool _5029;\n        if (_5022)\n        {\n            _5029 = _5006 > _2654_fa_shadow_split.x;\n        }\n        else\n        {\n            _5029 = _5022;\n        }\n        if (_5029)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5033 = _4996 > 2;\n        bool _5040;\n        if (_5033)\n        {\n            _5040 = _5006 > _2654_fa_shadow_split.y;\n        }\n        else\n        {\n            _5040 = _5033;\n        }\n        if (_5040)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5044 = _4996 > 3;\n        bool _5051;\n        if (_5044)\n        {\n            _5051 = _5006 > _2654_fa_shadow_split.z;\n        }\n        else\n        {\n            _5051 = _5044;\n        }\n        if (_5051)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_958_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14189 = int(fa_pv_info.x + 0.5f);\n    float3 _14193;\n    if (_14189 == 0)\n    {\n        _14193 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14200;\n        if (_14189 == 1)\n        {\n            _14200 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14210 = (_14189 == 2).xxx;\n            _14200 = float3(_14210.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14210.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14210.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14193 = _14200;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14193 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10735 = int2(frag) & int2(3, 3);\n    int _10738 = _10735.x;\n    int _10741 = _10735.y;\n    int _10742 = _10741 & 1;\n    int _10755 = _10741 >> 1;\n    return (float((4 * ((2 * ((_10738 & 1) ^ _10742)) + _10742)) + ((2 * ((_10738 >> 1) ^ _10755)) + _10755)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10778 = _958_fa_retro.z > 0.5f;\n    if (_10778)\n    {\n        float3 param = c;\n        float3 _10783 = fa_linear_to_srgb(param);\n        c = _10783;\n    }\n    float _10788 = exp2(_958_fa_retro.x) - 1.0f;\n    float _10793;\n    if (_958_fa_retro.y > 0.5f)\n    {\n        float _10803;\n        if (gl_FragCoord.x >= _958_fa_stereo_px.x)\n        {\n            _10803 = _958_fa_stereo_px.x;\n        }\n        else\n        {\n            _10803 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10803, 0.0f);\n        _10793 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10793 = 0.5f;\n    }\n    c = floor((c * _10788) + _10793.xxx) / _10788.xxx;\n    if (_10778)\n    {\n        float3 param_2 = c;\n        float3 _10833 = fa_srgb_to_linear(param_2);\n        c = _10833;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _15402 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _15402 = -_15402;\n    }\n    float2 param = fa_uv;\n    float2 _14442 = fa_retro_uv(param);\n    bool _14449 = _958_fa_stereo_px.x > 0.0f;\n    bool _14457;\n    if (_14449)\n    {\n        _14457 = gl_FragCoord.x >= _958_fa_stereo_px.x;\n    }\n    else\n    {\n        _14457 = _14449;\n    }\n    float4 _14458;\n    if (_14457)\n    {\n        _14458 = _958_fa_camera_pos_r;\n    }\n    else\n    {\n        _14458 = _958_fa_camera_pos;\n    }\n    float3 _14470 = normalize(_14458.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _15415 = { fa_world_pos, _15402, fa_world_tangent, _14442, fa_vertex_color, _14470, gl_FrontFacing };\n    SurfaceInput param_2 = _15415;\n    Surface _14478 = fa_standard_surface(param_2);\n    float3 _15433 = _14478.albedo;\n    float _15434 = _14478.alpha;\n    float3 _15435 = _14478.normal;\n    float _15436 = _14478.metallic;\n    float _15437 = _14478.roughness;\n    float _15438 = _14478.occlusion;\n    float3 _15439 = _14478.emission;\n    float _15440 = _14478.clearcoat;\n    float _15441 = _14478.clearcoat_roughness;\n    float3 _15442 = _14478.sheen_color;\n    float _15443 = _14478.sheen_roughness;\n    float _15444 = _14478.anisotropy;\n    float _15445 = _14478.anisotropy_rotation;\n    float _15446 = _14478.specular;\n    float _15447 = _14478.ior;\n    float3 _15448 = _14478.specular_color;\n    float _15449 = _14478.transmission;\n    float _15450 = _14478.thickness;\n    float3 _15451 = _14478.attenuation_color;\n    float _15452 = _14478.attenuation_distance;\n    float _15453 = _14478.hair;\n    float _15454 = _14478.hair_shift;\n    float _15455 = _14478.hair_secondary_shift;\n    float3 _15456 = _14478.hair_secondary_color;\n    float _15457 = _14478.hair_wrap;\n    float2 _15458 = _14478.hair_flow;\n    SurfaceInput _15423 = { fa_world_pos, _15402, fa_world_tangent, _14442, fa_vertex_color, _14470, gl_FrontFacing };\n    SurfaceInput param_3 = _15423;\n    Surface param_4 = _14478;\n    surface(param_3, param_4);\n    _15433 = param_4.albedo;\n    _15434 = param_4.alpha;\n    _15435 = param_4.normal;\n    _15436 = param_4.metallic;\n    _15437 = param_4.roughness;\n    _15438 = param_4.occlusion;\n    _15439 = param_4.emission;\n    _15440 = param_4.clearcoat;\n    _15441 = param_4.clearcoat_roughness;\n    _15442 = param_4.sheen_color;\n    _15443 = param_4.sheen_roughness;\n    _15444 = param_4.anisotropy;\n    _15445 = param_4.anisotropy_rotation;\n    _15446 = param_4.specular;\n    _15447 = param_4.ior;\n    _15448 = param_4.specular_color;\n    _15449 = param_4.transmission;\n    _15450 = param_4.thickness;\n    _15451 = param_4.attenuation_color;\n    _15452 = param_4.attenuation_distance;\n    _15453 = param_4.hair;\n    _15454 = param_4.hair_shift;\n    _15455 = param_4.hair_secondary_shift;\n    _15456 = param_4.hair_secondary_color;\n    _15457 = param_4.hair_wrap;\n    _15458 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _15402;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _15433 = param_7;\n    _15435 = param_8;\n    if (_958_fa_emissive.w < 0.5f)\n    {\n        Surface _15564 = { _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454, _15455, _15456, _15457, _15458 };\n        Surface param_9 = _15564;\n        float3 param_10 = _15402;\n        fa_apply_weather(param_9, param_10);\n        _15433 = param_9.albedo;\n        _15434 = param_9.alpha;\n        _15435 = param_9.normal;\n        _15436 = param_9.metallic;\n        _15437 = param_9.roughness;\n        _15438 = param_9.occlusion;\n        _15439 = param_9.emission;\n        _15440 = param_9.clearcoat;\n        _15441 = param_9.clearcoat_roughness;\n        _15442 = param_9.sheen_color;\n        _15443 = param_9.sheen_roughness;\n        _15444 = param_9.anisotropy;\n        _15445 = param_9.anisotropy_rotation;\n        _15446 = param_9.specular;\n        _15447 = param_9.ior;\n        _15448 = param_9.specular_color;\n        _15449 = param_9.transmission;\n        _15450 = param_9.thickness;\n        _15451 = param_9.attenuation_color;\n        _15452 = param_9.attenuation_distance;\n        _15453 = param_9.hair;\n        _15454 = param_9.hair_shift;\n        _15455 = param_9.hair_secondary_shift;\n        _15456 = param_9.hair_secondary_color;\n        _15457 = param_9.hair_wrap;\n        _15458 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_958_fa_emissive.w > 0.5f)\n    {\n        result = _15433;\n    }\n    else\n    {\n        float3 _14530 = normalize(_15435);\n        bool _14536 = _958_fa_pv.y > 0.5f;\n        bool _14542;\n        if (_14536)\n        {\n            _14542 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _14542 = _14536;\n        }\n        if (_14542)\n        {\n            float3 param_11 = _14530;\n            float3 param_12 = _14470;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _14553 = clamp(_15436, 0.0f, 1.0f);\n        float _14557 = clamp(_15437, 0.0500000007450580596923828125f, 1.0f);\n        float _14561 = _14557 * _14557;\n        float _14565 = _14561 * _14561;\n        float _14570 = max(dot(_14530, _14470), 9.9999997473787516355514526367188e-05f);\n        float _14576 = 1.0f - _14553;\n        float _14577 = clamp(_15449, 0.0f, 1.0f) * _14576;\n        float3 _14586 = (_15433 * _14576) * (1.0f - _14577);\n        float3 _14593 = lerp(0.039999999105930328369140625f.xxx, _15433, _14553.xxx);\n        float3 f0 = _14593;\n        SurfaceInput _15431 = { fa_world_pos, _15402, fa_world_tangent, _14442, fa_vertex_color, _14470, gl_FrontFacing };\n        SurfaceInput param_13 = _15431;\n        Surface _15617 = { _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454, _15455, _15456, _15457, _15458 };\n        Surface param_14 = _15617;\n        float3 param_15 = _14530;\n        float3 param_16 = _14470;\n        float param_17 = _14553;\n        float param_18 = _14557;\n        float3 param_19 = _14593;\n        FaLayers _14609 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        float3 param_20 = _14530;\n        float3 lit = (fa_indirect_diffuse(param_20) * _14586) * _15438;\n        if (_14609.on)\n        {\n            lit *= _14609.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_958_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _14707;\n        float _14778;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _14650 = fa_cl_light(param_21);\n            int param_22 = _14650;\n            if (fa_baked_keep(param_22) <= 0.0f)\n            {\n                continue;\n            }\n            bool _14664 = (_958_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _14671;\n            if (_14664)\n            {\n                int param_23 = _14650;\n                _14671 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _14671 = _14664;\n            }\n            if (_14671)\n            {\n                continue;\n            }\n            float3 sgn = _15402;\n            bool _14680 = _958_fa_leaf_a.x > 0.0f;\n            bool _14687;\n            if (_14680)\n            {\n                int param_24 = _14650;\n                _14687 = fa_light_type(param_24) < 2.5f;\n            }\n            else\n            {\n                _14687 = _14680;\n            }\n            if (_14687)\n            {\n                int param_25 = _14650;\n                float3 param_26 = fa_world_pos;\n                float3 param_27 = _15402;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _14706;\n            if (_14609.on)\n            {\n                _14706 = _14609.coat > 0.0f;\n            }\n            else\n            {\n                _14706 = _14609.on;\n            }\n            if (_14706)\n            {\n                _14707 = _14609.nc;\n            }\n            else\n            {\n                _14707 = _14530;\n            }\n            bool _14727;\n            if (!_14680)\n            {\n                _14727 = _14609.on && _14609.hair_on;\n            }\n            else\n            {\n                _14727 = _14680;\n            }\n            int param_28 = _14650;\n            float3 param_29 = fa_world_pos;\n            float3 param_30 = sgn;\n            float3 param_31 = _14530;\n            float3 param_32 = _14707;\n            bool param_33 = _14727;\n            LightSample _14742 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _14749 = dot(_14530, _14742.direction);\n            float _14750 = max(_14749, 0.0f);\n            float _14756 = _14742.attenuation * _14742.shadow;\n            float3 _14761 = normalize(_14742.direction + _14470);\n            float _14766 = max(dot(_14530, _14761), 0.0f);\n            float _14771 = max(dot(_14470, _14761), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_14609.on)\n                {\n                    _14778 = _14609.f90;\n                }\n                else\n                {\n                    _14778 = 1.0f;\n                }\n                int param_34 = _14650;\n                float3 param_35 = fa_world_pos;\n                float3 param_36 = _14530;\n                float3 param_37 = _14470;\n                float3 param_38 = _14586;\n                float3 param_39 = f0;\n                float param_40 = _14778;\n                float param_41 = _14557;\n                float param_42 = _14570;\n                float param_43 = _14756;\n                float3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_14609.on)\n                {\n                    FaLayers param_44 = _14609;\n                    float3 param_45 = area;\n                    int param_46 = _14650;\n                    float3 param_47 = _14530;\n                    float3 param_48 = _14470;\n                    float3 param_49 = _14742.direction;\n                    float param_50 = _14570;\n                    float param_51 = _14756;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14609.on)\n                {\n                    FaLayers param_52 = _14609;\n                    float3 param_53 = _14586;\n                    float3 param_54 = f0;\n                    float3 param_55 = _14530;\n                    float3 param_56 = _14470;\n                    float3 param_57 = _14742.direction;\n                    float3 param_58 = _14761;\n                    float param_59 = _14750;\n                    float param_60 = _14570;\n                    float param_61 = _14766;\n                    float param_62 = _14771;\n                    float param_63 = _14561;\n                    float param_64 = _14565;\n                    int param_65 = _14650;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _14756));\n                }\n                else\n                {\n                    float _14882 = ((_14766 * _14766) * (_14565 - 1.0f)) + 1.0f;\n                    int param_66 = _14650;\n                    lit += (((_14586 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _14771, 5.0f))) * (((_14565 / ((3.1415927410125732421875f * _14882) * _14882)) * (0.5f / max(lerp((2.0f * _14750) * _14570, _14750 + _14570, _14561), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _14750))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_14750 * _14756));\n                }\n            }\n            if (_14680 && (!fa_light_is_area))\n            {\n                float _14950 = clamp(-_14749, 0.0f, 1.0f);\n                if (_14950 > 0.0f)\n                {\n                    int param_67 = _14650;\n                    lit += (((_14586 * _958_fa_leaf_b.xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_14756 * _14950) * pow(clamp(dot(_14470, -_14742.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _958_fa_leaf_a.y)) * _958_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_958_fa_gi_px.z > 0.5f)\n        {\n            float3 param_68 = fa_world_pos;\n            float3 param_69 = _14586;\n            float3 param_70 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _15002 = fa_rt_many(param_68, param_69, param_70);\n            lit += _15002;\n        }\n        FaLayers param_71 = _14609;\n        float3 param_72 = _14530;\n        float3 param_73 = _14470;\n        float3 param_74 = f0;\n        float param_75 = _14557;\n        float param_76 = _15438;\n        float3 param_77 = _14530;\n        float param_78 = _14557;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_14577 > 0.0f)\n        {\n            float _15033;\n            if (_14609.on)\n            {\n                _15033 = _14609.f90;\n            }\n            else\n            {\n                _15033 = 1.0f;\n            }\n            float _15041;\n            if (_14609.on)\n            {\n                _15041 = _14609.base_scale;\n            }\n            else\n            {\n                _15041 = 1.0f;\n            }\n            Surface _15644 = { _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454, _15455, _15456, _15457, _15458 };\n            Surface param_79 = _15644;\n            float3 param_80 = _14530;\n            float3 param_81 = _14470;\n            float param_82 = _14557;\n            float3 param_83 = f0;\n            float param_84 = _15033;\n            float param_85 = _15041;\n            float param_86 = _14577;\n            float param_87 = fa_tr_blend;\n            float3 _15065 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _15065;\n        }\n        result = lit;\n    }\n    float3 _15072 = result;\n    float3 _15073 = _15072 + _15439;\n    result = _15073;\n    float3 param_88 = _15073;\n    float3 param_89 = fa_world_pos;\n    float3 _15079 = fa_shadow_debug(param_88, param_89);\n    result = _15079;\n    float3 param_90 = _15079;\n    result = fa_pv_debug(param_90);\n    bool _15085 = _958_fa_fog.w > 0.0f;\n    bool _15092;\n    if (!_15085)\n    {\n        _15092 = _958_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15092 = _15085;\n    }\n    if (_15092)\n    {\n        bool _15108;\n        if (_14449)\n        {\n            _15108 = gl_FragCoord.x >= _958_fa_stereo_px.x;\n        }\n        else\n        {\n            _15108 = _14449;\n        }\n        float4 _15109;\n        if (_15108)\n        {\n            _15109 = _958_fa_camera_pos_r;\n        }\n        else\n        {\n            _15109 = _958_fa_camera_pos;\n        }\n        float3 _15119 = fa_world_pos - _15109.xyz;\n        float _15125 = dot(_15119, _958_fa_fog_c.xyz);\n        bool _15129 = _958_fa_fog_c.w > 0.5f;\n        float _15130;\n        if (_15129)\n        {\n            _15130 = _15125;\n        }\n        else\n        {\n            _15130 = length(_15119);\n        }\n        float _15142 = _15130 - _958_fa_fog_b.x;\n        if (_15142 > 0.0f)\n        {\n            float _15151 = _958_fa_fog.w * _15142;\n            float tau = _15151 * _15151;\n            if (_958_fa_fog_b.y > 0.0f)\n            {\n                float _15167;\n                if (_15129)\n                {\n                    _15167 = fa_world_pos.y - (_958_fa_fog_c.y * _15125);\n                }\n                else\n                {\n                    bool _15187;\n                    if (_14449)\n                    {\n                        _15187 = gl_FragCoord.x >= _958_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15187 = _14449;\n                    }\n                    float4 _15188;\n                    if (_15187)\n                    {\n                        _15188 = _958_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15188 = _958_fa_camera_pos;\n                    }\n                    _15167 = _15188.y;\n                }\n                float _15207 = lerp(_15167, fa_world_pos.y, clamp(_958_fa_fog_b.x / _15130, 0.0f, 1.0f));\n                float _15211 = fa_world_pos.y - _15207;\n                float _15216 = _15207 - _958_fa_fog_b.z;\n                float _15221 = fa_world_pos.y - _958_fa_fog_b.z;\n                bool _15224 = _15216 <= 0.0f;\n                bool _15225 = !_15224;\n                bool _15231;\n                if (_15225)\n                {\n                    _15231 = _958_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15231 = _15224;\n                }\n                float _15232;\n                if (_15231)\n                {\n                    _15232 = _958_fa_fog_b.y;\n                }\n                else\n                {\n                    _15232 = _958_fa_fog_b.y * exp(-min(_958_fa_fog_b.w * _15216, 80.0f));\n                }\n                bool _15259;\n                if (_15225)\n                {\n                    _15259 = _958_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15259 = _15224;\n                }\n                float _15260;\n                if (_15259)\n                {\n                    _15260 = _958_fa_fog_b.y * _15216;\n                }\n                else\n                {\n                    _15260 = (_958_fa_fog_b.y * (1.0f - exp(-min(_958_fa_fog_b.w * _15216, 80.0f)))) / _958_fa_fog_b.w;\n                }\n                bool _15285 = _15221 <= 0.0f;\n                bool _15292;\n                if (!_15285)\n                {\n                    _15292 = _958_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15292 = _15285;\n                }\n                float _15293;\n                if (_15292)\n                {\n                    _15293 = _958_fa_fog_b.y * _15221;\n                }\n                else\n                {\n                    _15293 = (_958_fa_fog_b.y * (1.0f - exp(-min(_958_fa_fog_b.w * _15221, 80.0f)))) / _958_fa_fog_b.w;\n                }\n                float _15320;\n                if (abs(_15211) < 0.001000000047497451305389404296875f)\n                {\n                    _15320 = _15232;\n                }\n                else\n                {\n                    _15320 = (_15293 - _15260) / _15211;\n                }\n                tau += (_15142 * max(_15320, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_958_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15130 - _958_fa_retro_b.x) / max(_958_fa_retro_b.y - _958_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _958_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _15373 = 1.0f - fa_tr_blend;\n        result /= _15373.xxx;\n        _15434 *= _15373;\n    }\n    if (_958_fa_retro.x > 0.0f)\n    {\n        float3 param_91 = result;\n        float3 _15390 = fa_retro_depth(param_91);\n        result = _15390;\n    }\n    fa_frag_color = float4(result, _15434);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "inst_name": "_62",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_958",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _98_fa_view_proj : packoffset(c0);\n    row_major float4x4 _98_fa_light_vp : packoffset(c4);\n    float4 _98_fa_uv_scale : packoffset(c8);\n    float4 _98_fa_time : packoffset(c9);\n    float4 _98_fa_lm_so : packoffset(c10);\n    float4 _98_fa_retro : packoffset(c11);\n    float4 _98_fa_weather : packoffset(c12);\n    float4 _98_fa_weather2 : packoffset(c13);\n    float4 _98_fa_wind_a : packoffset(c14);\n    float4 _98_fa_wind_b : packoffset(c15);\n    row_major float4x4 _98_fa_view_proj_r : packoffset(c16);\n    float4 _98_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _376_fa_skin_info : packoffset(c0);\n    float4 _376_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _205 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_205 >> 16) & 255), float((_205 >> 8) & 255), float(_205 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _379 = int(_376_fa_skin_info.y);\n    return (_379 == (-2)) ? fa_anim_header : _379;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _389 = fa_morph_header();\n    if (_389 < 0)\n    {\n        return;\n    }\n    int param = _389;\n    float4 _398 = fa_pal_texel(param);\n    int _404 = min(int(_398.x), 64);\n    int _408 = int(_398.y);\n    int _413 = max(int(_398.z), 1);\n    int _417 = int(_398.w);\n    int _420 = _417 & 1;\n    int _421 = 1 + _420;\n    int _425 = _421 + ((_417 >> 1) & 1);\n    if (gl_VertexIndex >= _408)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _464;\n    for (int i = 0; i < _404; i++)\n    {\n        int param_1 = (_389 + 1) + (i >> 1);\n        float4 _459 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _464 = _459.xy;\n        }\n        else\n        {\n            _464 = _459.zw;\n        }\n        int _482 = ((int(_464.x) * _408) + gl_VertexIndex) * _425;\n        int param_2 = _482;\n        int param_3 = _413;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _464.y);\n        if (shading)\n        {\n            if (_420 != 0)\n            {\n                int param_4 = _482 + 1;\n                int param_5 = _413;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _464.y);\n            }\n            if ((_417 & 2) != 0)\n            {\n                int param_6 = _482 + _421;\n                int param_7 = _413;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _464.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _541 = tangent;\n    float3 _543 = _541.xyz + dt;\n    tangent.x = _543.x;\n    tangent.y = _543.y;\n    tangent.z = _543.z;\n    bool _557;\n    if (shading)\n    {\n        _557 = int(_376_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _557 = shading;\n    }\n    if (_557)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_417 & 2) != 0)\n        {\n            float4 _573 = tangent;\n            float4 _575 = tangent;\n            float4 _580 = tangent;\n            float3 _582 = _580.xyz * rsqrt(max(dot(_573.xyz, _575.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _582.x;\n            tangent.y = _582.y;\n            tangent.z = _582.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _267 = (dot(model[0].xyz, _263) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _819 = { mul(float4(position, 1.0f), model).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _267, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _267), texcoord0 * _98_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _819;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _106 = _98_fa_stereo.x > 0.5f;\n    bool _116;\n    if (_106)\n    {\n        _116 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _116 = _106;\n    }\n    float4x4 _118;\n    if (_116)\n    {\n        _118 = _98_fa_view_proj_r;\n    }\n    else\n    {\n        _118 = _98_fa_view_proj;\n    }\n    return _118;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _135 = _98_fa_retro.x > 0.0f;\n    bool _142;\n    if (_135)\n    {\n        _142 = p.w > 0.0f;\n    }\n    else\n    {\n        _142 = _135;\n    }\n    if (_142)\n    {\n        float2 _155 = float2(_98_fa_retro.x * _98_fa_retro.y, _98_fa_retro.x) * 0.5f;\n        float4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        float2 _171 = (floor(((_156.xy / _159.xx) * _155) + 0.5f.xx) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _183;\n    if (_98_fa_retro.z > 0.5f)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _614 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _823 = _614.uv;\n    VertexData param_6 = _614;\n    vertex(param_6);\n    _823 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _643 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _643;\n    float4 param_7 = _643;\n    float4 _646 = fa_retro_snap(param_7);\n    clip = _646;\n    float2 param_8 = _823;\n    float4 param_9 = _646;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_98_fa_stereo.x > 0.5f)\n    {\n        float _665 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _853 = clip;\n        inside = _853.w + (_665 * _853.x);\n        _853.x = (0.5f * _853.x) + ((0.5f * _665) * _853.w);\n        clip = _853;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = float3((fa_attr_uv1 * _98_fa_lm_so.xy) + _98_fa_lm_so.zw, float(_98_fa_lm_so.x > 0.0f));\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "inst_name": "_94",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_347",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_958",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _89_fa_view_proj : packoffset(c0);\n    row_major float4x4 _89_fa_light_vp : packoffset(c4);\n    float4 _89_fa_uv_scale : packoffset(c8);\n    float4 _89_fa_time : packoffset(c9);\n    float4 _89_fa_lm_so : packoffset(c10);\n    float4 _89_fa_retro : packoffset(c11);\n    float4 _89_fa_weather : packoffset(c12);\n    float4 _89_fa_weather2 : packoffset(c13);\n    float4 _89_fa_wind_a : packoffset(c14);\n    float4 _89_fa_wind_b : packoffset(c15);\n    row_major float4x4 _89_fa_view_proj_r : packoffset(c16);\n    float4 _89_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _388_fa_skin_info : packoffset(c0);\n    float4 _388_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _354 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _354) & 65535u);\n    return float((weights[i >> 1] >> _354) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_388_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _401 = int(_388_fa_skin_layout.x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = asfloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0f) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0f)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0f))\n        {\n            float4 _534 = total.xxxx;\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _792 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _89_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _792;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _96 = _89_fa_stereo.x > 0.5f;\n    bool _106;\n    if (_96)\n    {\n        _106 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _106 = _96;\n    }\n    float4x4 _108;\n    if (_106)\n    {\n        _108 = _89_fa_view_proj_r;\n    }\n    else\n    {\n        _108 = _89_fa_view_proj;\n    }\n    return _108;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _125 = _89_fa_retro.x > 0.0f;\n    bool _132;\n    if (_125)\n    {\n        _132 = p.w > 0.0f;\n    }\n    else\n    {\n        _132 = _125;\n    }\n    if (_132)\n    {\n        float2 _145 = float2(_89_fa_retro.x * _89_fa_retro.y, _89_fa_retro.x) * 0.5f;\n        float4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        float2 _161 = (floor(((_146.xy / _149.xx) * _145) + 0.5f.xx) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _173;\n    if (_89_fa_retro.z > 0.5f)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _608 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _796 = _608.uv;\n    VertexData param_6 = _608;\n    vertex(param_6);\n    _796 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _637 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _637;\n    float4 param_7 = _637;\n    float4 _640 = fa_retro_snap(param_7);\n    clip = _640;\n    float2 param_8 = _796;\n    float4 param_9 = _640;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_89_fa_stereo.x > 0.5f)\n    {\n        float _659 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _830 = clip;\n        inside = _830.w + (_659 * _830.x);\n        _830.x = (0.5f * _830.x) + ((0.5f * _659) * _830.w);\n        clip = _830;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _758 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_758, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_958",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _114_fa_view_proj : packoffset(c0);\n    row_major float4x4 _114_fa_light_vp : packoffset(c4);\n    float4 _114_fa_uv_scale : packoffset(c8);\n    float4 _114_fa_time : packoffset(c9);\n    float4 _114_fa_lm_so : packoffset(c10);\n    float4 _114_fa_retro : packoffset(c11);\n    float4 _114_fa_weather : packoffset(c12);\n    float4 _114_fa_weather2 : packoffset(c13);\n    float4 _114_fa_wind_a : packoffset(c14);\n    float4 _114_fa_wind_b : packoffset(c15);\n    row_major float4x4 _114_fa_view_proj_r : packoffset(c16);\n    float4 _114_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _413_fa_skin_info : packoffset(c0);\n    float4 _413_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _220 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_220 >> 16) & 255), float((_220 >> 8) & 255), float(_220 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _638 = int(_413_fa_skin_info.y);\n    return (_638 == (-2)) ? fa_anim_header : _638;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _648 = fa_morph_header();\n    if (_648 < 0)\n    {\n        return;\n    }\n    int param = _648;\n    float4 _657 = fa_pal_texel(param);\n    int _663 = min(int(_657.x), 64);\n    int _667 = int(_657.y);\n    int _672 = max(int(_657.z), 1);\n    int _676 = int(_657.w);\n    int _679 = _676 & 1;\n    int _680 = 1 + _679;\n    int _684 = _680 + ((_676 >> 1) & 1);\n    if (gl_VertexIndex >= _667)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _723;\n    for (int i = 0; i < _663; i++)\n    {\n        int param_1 = (_648 + 1) + (i >> 1);\n        float4 _718 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _723 = _718.xy;\n        }\n        else\n        {\n            _723 = _718.zw;\n        }\n        int _741 = ((int(_723.x) * _667) + gl_VertexIndex) * _684;\n        int param_2 = _741;\n        int param_3 = _672;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _723.y);\n        if (shading)\n        {\n            if (_679 != 0)\n            {\n                int param_4 = _741 + 1;\n                int param_5 = _672;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _723.y);\n            }\n            if ((_676 & 2) != 0)\n            {\n                int param_6 = _741 + _680;\n                int param_7 = _672;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _723.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _800 = tangent;\n    float3 _802 = _800.xyz + dt;\n    tangent.x = _802.x;\n    tangent.y = _802.y;\n    tangent.z = _802.z;\n    bool _816;\n    if (shading)\n    {\n        _816 = int(_413_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _816 = shading;\n    }\n    if (_816)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_676 & 2) != 0)\n        {\n            float4 _832 = tangent;\n            float4 _834 = tangent;\n            float4 _839 = tangent;\n            float3 _841 = _839.xyz * rsqrt(max(dot(_832.xyz, _834.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _841.x;\n            tangent.y = _841.y;\n            tangent.z = _841.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _379 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _379) & 65535u);\n    return float((weights[i >> 1] >> _379) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_413_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _426 = int(_413_fa_skin_layout.x);\n    if (_426 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _443 = asfloat(weights[i]);\n            int _456 = base + ((int(joints[i]) + ((_443 < 0.0f) ? 256 : 0)) * 3);\n            float _459 = abs(_443);\n            int param = _456;\n            r0 += (fa_pal_texel(param) * _459);\n            int param_1 = _456 + 1;\n            r1 += (fa_pal_texel(param_1) * _459);\n            int param_2 = _456 + 2;\n            r2 += (fa_pal_texel(param_2) * _459);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _426)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _510 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_510 == 0.0f)\n            {\n                break;\n            }\n            int _521 = base + (param_6 * 3);\n            total += _510;\n            int param_7 = _521;\n            r0 += (fa_pal_texel(param_7) * _510);\n            int param_8 = _521 + 1;\n            r1 += (fa_pal_texel(param_8) * _510);\n            int param_9 = _521 + 2;\n            r2 += (fa_pal_texel(param_9) * _510);\n        }\n        if ((_426 < 8) && (total > 0.0f))\n        {\n            float4 _559 = total.xxxx;\n            r0 /= _559;\n            r1 /= _559;\n            r2 /= _559;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _278 = cross(model[1].xyz, model[2].xyz);\n    float _282 = (dot(model[0].xyz, _278) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1072 = { mul(float4(position, 1.0f), model).xyz, (((_278 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _282, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _282), texcoord0 * _114_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1072;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _121 = _114_fa_stereo.x > 0.5f;\n    bool _131;\n    if (_121)\n    {\n        _131 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _131 = _121;\n    }\n    float4x4 _133;\n    if (_131)\n    {\n        _133 = _114_fa_view_proj_r;\n    }\n    else\n    {\n        _133 = _114_fa_view_proj;\n    }\n    return _133;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _150 = _114_fa_retro.x > 0.0f;\n    bool _157;\n    if (_150)\n    {\n        _157 = p.w > 0.0f;\n    }\n    else\n    {\n        _157 = _150;\n    }\n    if (_157)\n    {\n        float2 _170 = float2(_114_fa_retro.x * _114_fa_retro.y, _114_fa_retro.x) * 0.5f;\n        float4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        float2 _186 = (floor(((_171.xy / _174.xx) * _170) + 0.5f.xx) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _198;\n    if (_114_fa_retro.z > 0.5f)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _873 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1076 = _873.uv;\n    VertexData param_6 = _873;\n    vertex(param_6);\n    _1076 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _902 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _902;\n    float4 param_7 = _902;\n    float4 _905 = fa_retro_snap(param_7);\n    clip = _905;\n    float2 param_8 = _1076;\n    float4 param_9 = _905;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_114_fa_stereo.x > 0.5f)\n    {\n        float _924 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1118 = clip;\n        inside = _1118.w + (_924 * _1118.x);\n        _1118.x = (0.5f * _1118.x) + ((0.5f * _924) * _1118.w);\n        clip = _1118;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1043 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1043, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_384",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_958",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2654",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _83_fa_view_proj : packoffset(c0);\n    row_major float4x4 _83_fa_light_vp : packoffset(c4);\n    float4 _83_fa_uv_scale : packoffset(c8);\n    float4 _83_fa_time : packoffset(c9);\n    float4 _83_fa_lm_so : packoffset(c10);\n    float4 _83_fa_retro : packoffset(c11);\n    float4 _83_fa_weather : packoffset(c12);\n    float4 _83_fa_weather2 : packoffset(c13);\n    float4 _83_fa_wind_a : packoffset(c14);\n    float4 _83_fa_wind_b : packoffset(c15);\n    row_major float4x4 _83_fa_view_proj_r : packoffset(c16);\n    float4 _83_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _383_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _383_fa_vel_prev_vp : packoffset(c4);\n    float4 _383_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nfloat4 fa_time_now()\n{\n    return _83_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _657 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _83_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _657;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _92 = _83_fa_stereo.x > 0.5f;\n    bool _102;\n    if (_92)\n    {\n        _102 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83_fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83_fa_view_proj;\n    }\n    return _104;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _83_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83_fa_retro.x * _83_fa_retro.y, _83_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_83_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _387;\n    if (has_prev)\n    {\n        _387 = _383_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _387 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _402 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _658 = _402.world_pos;\n    float2 _661 = _402.uv;\n    VertexData param_6 = _402;\n    vertex(param_6);\n    _658 = param_6.world_pos;\n    _661 = param_6.uv;\n    float4 _416 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _434 = mul(_416, fa_view_proj_eye());\n    float4 clip = _434;\n    float4 param_7 = _434;\n    float4 _440 = fa_retro_snap(param_7);\n    clip = _440;\n    float2 param_8 = _661;\n    float4 param_9 = _440;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_658, 1.0f), _83_fa_light_vp).z;\n    fa_pre_r0 = float3(_83_fa_light_vp[0].x, _83_fa_light_vp[1].x, _83_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83_fa_light_vp[0].y, _83_fa_light_vp[1].y, _83_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83_fa_light_vp[0].z, _83_fa_light_vp[1].z, _83_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_387)\n    {\n        fa_vtime.x = _383_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_416, _383_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _383_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _665_fa_camera_pos : packoffset(c0);\n    float4 _665_fa_ambient : packoffset(c1);\n    float4 _665_fa_base_color : packoffset(c2);\n    float4 _665_fa_emissive : packoffset(c3);\n    float4 _665_fa_model_emissive : packoffset(c4);\n    float4 _665_fa_pbr : packoffset(c5);\n    float4 _665_fa_maps : packoffset(c6);\n    float4 _665_fa_fog : packoffset(c7);\n    float4 _665_fa_fog_b : packoffset(c8);\n    float4 _665_fa_fog_c : packoffset(c9);\n    float4 _665_fa_counts : packoffset(c10);\n    float4 _665_fa_env_sky : packoffset(c11);\n    float4 _665_fa_env_horizon : packoffset(c12);\n    float4 _665_fa_time : packoffset(c13);\n    float4 _665_fa_cl_vpx : packoffset(c14);\n    float4 _665_fa_cl_vpy : packoffset(c15);\n    float4 _665_fa_cl_vpw : packoffset(c16);\n    float4 _665_fa_cl_fwd : packoffset(c17);\n    float4 _665_fa_cl_grid : packoffset(c18);\n    float4 _665_fa_cl_info : packoffset(c19);\n    float4 _665_fa_layers_a : packoffset(c20);\n    float4 _665_fa_layers_b : packoffset(c21);\n    float4 _665_fa_layers_c : packoffset(c22);\n    float4 _665_fa_layers_d : packoffset(c23);\n    float4 _665_fa_ct_a : packoffset(c24);\n    float4 _665_fa_ct_b : packoffset(c25);\n    float4 _665_fa_ct_vpx : packoffset(c26);\n    float4 _665_fa_ct_vpy : packoffset(c27);\n    float4 _665_fa_ct_vpw : packoffset(c28);\n    float4 _665_fa_ct_fwd : packoffset(c29);\n    float4 _665_fa_tr_a : packoffset(c30);\n    float4 _665_fa_tr_b : packoffset(c31);\n    float4 _665_fa_probe_sh[9] : packoffset(c32);\n    float4 _665_fa_atlas : packoffset(c41);\n    float4 _665_fa_rpa_tile : packoffset(c42);\n    float4 _665_fa_rpa_pos : packoffset(c43);\n    float4 _665_fa_rpa_bx : packoffset(c44);\n    float4 _665_fa_rpa_by : packoffset(c45);\n    float4 _665_fa_rpa_bz : packoffset(c46);\n    float4 _665_fa_rpb_tile : packoffset(c47);\n    float4 _665_fa_rpb_pos : packoffset(c48);\n    float4 _665_fa_rpb_bx : packoffset(c49);\n    float4 _665_fa_rpb_by : packoffset(c50);\n    float4 _665_fa_rpb_bz : packoffset(c51);\n    float4 _665_fa_gi : packoffset(c52);\n    float4 _665_fa_gi_px : packoffset(c53);\n    float4 _665_fa_pv : packoffset(c54);\n    float4 _665_fa_retro : packoffset(c55);\n    float4 _665_fa_retro_b : packoffset(c56);\n    float4 _665_fa_layers_e : packoffset(c57);\n    float4 _665_fa_layers_f : packoffset(c58);\n    float4 _665_fa_leaf_a : packoffset(c59);\n    float4 _665_fa_leaf_b : packoffset(c60);\n    float4 _665_fa_weather : packoffset(c61);\n    float4 _665_fa_weather2 : packoffset(c62);\n    float4 _665_fa_vt[5] : packoffset(c63);\n    float4 _665_fa_weather3 : packoffset(c68);\n    float4 _665_fa_weather4 : packoffset(c69);\n    float4 _665_fa_camera_pos_r : packoffset(c70);\n    float4 _665_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> fa_light_tex : register(t5);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _671;\n    if (_665_fa_retro_b.z > 0.5f)\n    {\n        _671 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _671 = uv;\n    }\n    return _671;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _214;\n    if (info.x < 0.0f)\n    {\n        _214 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _214 = info.x;\n    }\n    int _226 = int(_214);\n    int param = _226 + (level >> 1);\n    float4 _233 = fa_vt_texel(param);\n    float2 _238;\n    if ((level & 1) == 0)\n    {\n        _238 = _233.xy;\n    }\n    else\n    {\n        _238 = _233.zw;\n    }\n    float2 _257 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _260 = frac(uv);\n    float2 _275 = min(floor((_260 * _257) * 0.0078125f.xx), ceil(_257 * 0.0078125f.xx) - 1.0f.xx);\n    int _291 = (int(_238.x) + (int(_275.y) * int(_238.y))) + int(_275.x);\n    int param_1 = (_226 + 8) + (_291 >> 2);\n    float4 _300 = fa_vt_texel(param_1);\n    int _303 = _291 & 3;\n    float _307;\n    if (_303 == 0)\n    {\n        _307 = _300.x;\n    }\n    else\n    {\n        float _315;\n        if (_303 == 1)\n        {\n            _315 = _300.y;\n        }\n        else\n        {\n            float _323;\n            if (_303 == 2)\n            {\n                _323 = _300.z;\n            }\n            else\n            {\n                _323 = _300.w;\n            }\n            _315 = _323;\n        }\n        _307 = _315;\n    }\n    float _337 = max(_307 - 1.0f, 0.0f);\n    float _342 = floor(_337 * 0.000244140625f);\n    float _347 = _337 - (_342 * 4096.0f);\n    float _352 = floor(_347 * 0.015625f);\n    float2 _368 = max(floor(info.yz * exp2(-_342)), 1.0f.xx);\n    return float4((((float2(_347 - (_352 * 64.0f), _352) * 136.0f) + 4.0f.xx) + clamp((_260 * _368) - (min(floor(_275 * exp2(float(level) - _342)), ceil(_368 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _368 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _425 = dx * info.yz;\n    float2 _430 = dy * info.yz;\n    float _434 = dot(_425, _425);\n    float _438 = dot(_430, _430);\n    float _460 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _471 = clamp((0.5f * log2(max(max(min(_434, _438), max(_434, _438) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _460);\n    float _474 = floor(_471);\n    weight = _471 - _474;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_474);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_474 + 1.0f, _460));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _501 = dx * tap.zw;\n    float2 _506 = dy * tap.zw;\n    float _514 = max(length(_501), length(_506)) * side;\n    float _518;\n    if (_514 > 4.0f)\n    {\n        _518 = 4.0f / _514;\n    }\n    else\n    {\n        _518 = 1.0f;\n    }\n    return float4(_501 * _518, _506 * _518);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _560 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _566 = min(_560, 128.0f.xx - _560);\n    float3 _581 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _590 = (min(_566.x, _566.y) < 2.0f).xxx;\n    return float4(float3(_590.x ? 0.0f.xxx.x : _581.x, _590.y ? 0.0f.xxx.y : _581.y, _590.z ? 0.0f.xxx.z : _581.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _647 = fa_linear_to_srgb(param);\n        c = _647;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _655 = fa_srgb_to_linear(param_1);\n            c = _655;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    float3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    float3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    float3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _698 = ddx(i.uv);\n    float2 _702 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_665_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _665_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _698;\n        float2 param_3 = _702;\n        float param_4 = _665_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _698;\n        float2 param_9 = _702;\n        float4 param_10 = param_5;\n        float param_11 = _665_fa_vt[0].w;\n        float4 _744 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _698;\n        float2 param_13 = _702;\n        float4 param_14 = param_6;\n        float param_15 = _665_fa_vt[0].w;\n        float4 _755 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _744.xy, _744.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _755.xy, _755.zw), param_7.xxxx);\n        if (_665_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _665_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _665_fa_env_horizon.w);\n    }\n    float param_19 = _665_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _814 = fa_tex_fix(param_21, param_22);\n    float4 _1915 = base_t;\n    _1915.x = _814.x;\n    _1915.y = _814.y;\n    _1915.z = _814.z;\n    base_t = _1915;\n    float4 _828 = (_1915 * _665_fa_base_color) * i.vertex_color;\n    float3 _1847 = i.world_normal;\n    float2 _1870 = 0.0f.xx;\n    if (_665_fa_maps.z > 0.5f)\n    {\n        float2 _850 = ddx(i.uv);\n        float2 _854 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_665_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _665_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _850;\n            float2 param_26 = _854;\n            float param_27 = _665_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _850;\n            float2 param_32 = _854;\n            float4 param_33 = param_28;\n            float param_34 = _665_fa_vt[1].w;\n            float4 _893 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _850;\n            float2 param_36 = _854;\n            float4 param_37 = param_29;\n            float param_38 = _665_fa_vt[1].w;\n            float4 _904 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _893.xy, _893.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _904.xy, _904.zw), param_30.xxxx);\n            if (_665_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _665_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _665_fa_env_horizon.w);\n        }\n        float param_42 = _665_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _963 = fa_tex_fix(param_44, param_45);\n        float3 m = (_963 * 2.0f) - 1.0f.xxx;\n        bool _970 = _665_fa_layers_f.w > 0.5f;\n        bool _977;\n        if (_970)\n        {\n            _977 = _665_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _977 = _970;\n        }\n        if (_977)\n        {\n            _1870 = m.xy;\n        }\n        else\n        {\n            float3 _986 = m;\n            float2 _988 = _986.xy * _665_fa_maps.x;\n            float3 _1924 = _986;\n            _1924.x = _988.x;\n            _1924.y = _988.y;\n            m = _1924;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1924;\n            _1847 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1002 = ddx(i.uv);\n    float2 _1006 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_665_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _665_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1002;\n        float2 param_51 = _1006;\n        float param_52 = _665_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1002;\n        float2 param_57 = _1006;\n        float4 param_58 = param_53;\n        float param_59 = _665_fa_vt[2].w;\n        float4 _1045 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1002;\n        float2 param_61 = _1006;\n        float4 param_62 = param_54;\n        float param_63 = _665_fa_vt[2].w;\n        float4 _1056 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1045.xy, _1045.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1056.xy, _1056.zw), param_55.xxxx);\n        if (_665_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _665_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _665_fa_env_horizon.w);\n    }\n    float param_67 = _665_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1114 = fa_tex_fix(param_69, param_70);\n    float4 _1928 = mrt;\n    _1928.x = _1114.x;\n    _1928.y = _1114.y;\n    _1928.z = _1114.z;\n    mrt = _1928;\n    float2 _1140 = ddx(i.uv);\n    float2 _1144 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_665_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _665_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1140;\n        float2 param_74 = _1144;\n        float param_75 = _665_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1140;\n        float2 param_80 = _1144;\n        float4 param_81 = param_76;\n        float param_82 = _665_fa_vt[3].w;\n        float4 _1183 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1140;\n        float2 param_84 = _1144;\n        float4 param_85 = param_77;\n        float param_86 = _665_fa_vt[3].w;\n        float4 _1194 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1183.xy, _1183.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1194.xy, _1194.zw), param_78.xxxx);\n        if (_665_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _665_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _665_fa_env_horizon.w);\n    }\n    float param_90 = _665_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1254 = fa_tex_fix(param_92, param_93);\n    float2 _1266 = ddx(i.uv);\n    float2 _1270 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_665_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _665_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1266;\n        float2 param_97 = _1270;\n        float param_98 = _665_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1266;\n        float2 param_103 = _1270;\n        float4 param_104 = param_99;\n        float param_105 = _665_fa_vt[4].w;\n        float4 _1309 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1266;\n        float2 param_107 = _1270;\n        float4 param_108 = param_100;\n        float param_109 = _665_fa_vt[4].w;\n        float4 _1320 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1309.xy, _1309.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1320.xy, _1320.zw), param_101.xxxx);\n        if (_665_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _665_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _665_fa_env_horizon.w);\n    }\n    float param_113 = _665_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1384 = fa_tex_fix(param_115, param_116);\n    float _1852 = _665_fa_layers_a.x;\n    float _1853 = _665_fa_layers_a.y;\n    float _1856 = _665_fa_layers_a.z;\n    float _1855 = _665_fa_layers_b.w;\n    float _1858 = _665_fa_layers_c.x;\n    if (_665_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_665_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1852 *= _1254.y;\n            _1853 *= _1254.z;\n            _1855 *= occ_t.w;\n        }\n        if (_665_fa_layers_c.z > 1.5f)\n        {\n            _1856 *= mrt.x;\n            _1858 *= mrt.w;\n        }\n    }\n    Surface _1897 = { _828.xyz, _828.w, _1847, clamp(_665_fa_pbr.x * _1114.z, 0.0f, 1.0f), clamp(_665_fa_pbr.y * _1114.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_665_fa_maps.y * (_1254.x - 1.0f)), _665_fa_emissive.xyz + (_665_fa_model_emissive.xyz * _1384), _1852, _1853, _665_fa_layers_b.xyz, _1855, _1856, _665_fa_layers_a.w, _1858, _665_fa_layers_c.y, _665_fa_layers_d.xyz, _665_fa_tr_a.x, _665_fa_tr_a.y, _665_fa_tr_b.xyz, _665_fa_tr_a.z, _665_fa_layers_e.x, _665_fa_layers_e.y, _665_fa_layers_e.z, _665_fa_layers_f.xyz, _665_fa_layers_e.w, _1870 };\n    return _1897;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0f));\n}\n\nvoid frag_main()\n{\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1718 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1718 = -_1718;\n    }\n    float2 param = fa_uv;\n    float2 _1552 = fa_retro_uv(param);\n    bool _1560 = _665_fa_stereo_px.x > 0.0f;\n    bool _1568;\n    if (_1560)\n    {\n        _1568 = gl_FragCoord.x >= _665_fa_stereo_px.x;\n    }\n    else\n    {\n        _1568 = _1560;\n    }\n    float4 _1569;\n    if (_1568)\n    {\n        _1569 = _665_fa_camera_pos_r;\n    }\n    else\n    {\n        _1569 = _665_fa_camera_pos;\n    }\n    float3 _1582 = normalize(_1569.xyz - fa_world_pos);\n    SurfaceInput _1731 = { fa_world_pos, _1718, fa_world_tangent, _1552, fa_vertex_color, _1582, gl_FrontFacing };\n    SurfaceInput param_1 = _1731;\n    SurfaceInput _1739 = { fa_world_pos, _1718, fa_world_tangent, _1552, fa_vertex_color, _1582, gl_FrontFacing };\n    SurfaceInput param_2 = _1739;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1597 = normalize(param_3.normal);\n    float3 _1612 = normalize(float3(dot(fa_pre_r0, _1597), dot(fa_pre_r1, _1597), dot(fa_pre_r2, _1597)));\n    float _1624 = _1612.z;\n    float2 e = _1612.xy / ((abs(_1612.x) + abs(_1612.y)) + abs(_1624)).xx;\n    if (_1624 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1667 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1674;\n    if (_1667)\n    {\n        _1674 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1674 = _1667;\n    }\n    if (_1674)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "inst_name": "_80",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_354",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _120_fa_view_proj : packoffset(c0);\n    row_major float4x4 _120_fa_light_vp : packoffset(c4);\n    float4 _120_fa_uv_scale : packoffset(c8);\n    float4 _120_fa_time : packoffset(c9);\n    float4 _120_fa_lm_so : packoffset(c10);\n    float4 _120_fa_retro : packoffset(c11);\n    float4 _120_fa_weather : packoffset(c12);\n    float4 _120_fa_weather2 : packoffset(c13);\n    float4 _120_fa_wind_a : packoffset(c14);\n    float4 _120_fa_wind_b : packoffset(c15);\n    row_major float4x4 _120_fa_view_proj_r : packoffset(c16);\n    float4 _120_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _400_fa_skin_info : packoffset(c0);\n    float4 _400_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _835_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _835_fa_vel_prev_vp : packoffset(c4);\n    float4 _835_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _226 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_226 >> 16) & 255), float((_226 >> 8) & 255), float(_226 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _403 = int(_400_fa_skin_info.y);\n    return (_403 == (-2)) ? fa_anim_header : _403;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _413 = fa_morph_header();\n    if (_413 < 0)\n    {\n        return;\n    }\n    int param = _413;\n    float4 _422 = fa_pal_texel(param);\n    int _428 = min(int(_422.x), 64);\n    int _432 = int(_422.y);\n    int _437 = max(int(_422.z), 1);\n    int _441 = int(_422.w);\n    int _444 = _441 & 1;\n    int _445 = 1 + _444;\n    int _449 = _445 + ((_441 >> 1) & 1);\n    if (gl_VertexIndex >= _432)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _488;\n    for (int i = 0; i < _428; i++)\n    {\n        int param_1 = (_413 + 1) + (i >> 1);\n        float4 _483 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _488 = _483.xy;\n        }\n        else\n        {\n            _488 = _483.zw;\n        }\n        int _506 = ((int(_488.x) * _432) + gl_VertexIndex) * _449;\n        int param_2 = _506;\n        int param_3 = _437;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _488.y);\n        if (shading)\n        {\n            if (_444 != 0)\n            {\n                int param_4 = _506 + 1;\n                int param_5 = _437;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _488.y);\n            }\n            if ((_441 & 2) != 0)\n            {\n                int param_6 = _506 + _445;\n                int param_7 = _437;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _488.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _565 = tangent;\n    float3 _567 = _565.xyz + dt;\n    tangent.x = _567.x;\n    tangent.y = _567.y;\n    tangent.z = _567.z;\n    bool _581;\n    if (shading)\n    {\n        _581 = int(_400_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _581 = shading;\n    }\n    if (_581)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_441 & 2) != 0)\n        {\n            float4 _597 = tangent;\n            float4 _599 = tangent;\n            float4 _604 = tangent;\n            float3 _606 = _604.xyz * rsqrt(max(dot(_597.xyz, _599.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _606.x;\n            tangent.y = _606.y;\n            tangent.z = _606.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _120_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _288 = cross(model[1].xyz, model[2].xyz);\n    float _292 = (dot(model[0].xyz, _288) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1131 = { mul(float4(position, 1.0f), model).xyz, (((_288 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _292, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _292), texcoord0 * _120_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1131;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _128 = _120_fa_stereo.x > 0.5f;\n    bool _138;\n    if (_128)\n    {\n        _138 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _138 = _128;\n    }\n    float4x4 _140;\n    if (_138)\n    {\n        _140 = _120_fa_view_proj_r;\n    }\n    else\n    {\n        _140 = _120_fa_view_proj;\n    }\n    return _140;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _156 = _120_fa_retro.x > 0.0f;\n    bool _163;\n    if (_156)\n    {\n        _163 = p.w > 0.0f;\n    }\n    else\n    {\n        _163 = _156;\n    }\n    if (_163)\n    {\n        float2 _176 = float2(_120_fa_retro.x * _120_fa_retro.y, _120_fa_retro.x) * 0.5f;\n        float4 _177 = p;\n        float _180 = p.w;\n        float _191 = p.w;\n        float2 _192 = (floor(((_177.xy / _180.xx) * _176) + 0.5f.xx) / _176) * _191;\n        p.x = _192.x;\n        p.y = _192.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _204;\n    if (_120_fa_retro.z > 0.5f)\n    {\n        _204 = uv * p.w;\n    }\n    else\n    {\n        _204 = uv;\n    }\n    return _204;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _633 = fa_pal_texel(param);\n    int _638 = min(int(_633.x), 64);\n    int _642 = int(_633.y);\n    int _647 = max(int(_633.z), 1);\n    int _651 = int(_633.w);\n    int _659 = (1 + (_651 & 1)) + ((_651 >> 1) & 1);\n    if (gl_VertexIndex >= _642)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _690;\n    for (int i = 0; i < _638; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _685 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _690 = _685.xy;\n        }\n        else\n        {\n            _690 = _685.zw;\n        }\n        int param_2 = ((int(_690.x) * _642) + gl_VertexIndex) * _659;\n        int param_3 = _647;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _690.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _726 = int(_400_fa_skin_info.z);\n    int hp = _726;\n    if (_726 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _839;\n    if (has_prev)\n    {\n        _839 = _835_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _839 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1132 = _854.world_pos;\n    float2 _1135 = _854.uv;\n    VertexData param_6 = _854;\n    vertex(param_6);\n    _1132 = param_6.world_pos;\n    _1135 = param_6.uv;\n    float4 _868 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _886 = mul(_868, fa_view_proj_eye());\n    float4 clip = _886;\n    float4 param_7 = _886;\n    float4 _892 = fa_retro_snap(param_7);\n    clip = _892;\n    float2 param_8 = _1135;\n    float4 param_9 = _892;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1132, 1.0f), _120_fa_light_vp).z;\n    fa_pre_r0 = float3(_120_fa_light_vp[0].x, _120_fa_light_vp[1].x, _120_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_120_fa_light_vp[0].y, _120_fa_light_vp[1].y, _120_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_120_fa_light_vp[0].z, _120_fa_light_vp[1].z, _120_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_839)\n    {\n        fa_vtime.x = _835_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_868, _835_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _835_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
            "inst_name": "_117",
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_808",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _113_fa_view_proj : packoffset(c0);\n    row_major float4x4 _113_fa_light_vp : packoffset(c4);\n    float4 _113_fa_uv_scale : packoffset(c8);\n    float4 _113_fa_time : packoffset(c9);\n    float4 _113_fa_lm_so : packoffset(c10);\n    float4 _113_fa_retro : packoffset(c11);\n    float4 _113_fa_weather : packoffset(c12);\n    float4 _113_fa_weather2 : packoffset(c13);\n    float4 _113_fa_wind_a : packoffset(c14);\n    float4 _113_fa_wind_b : packoffset(c15);\n    row_major float4x4 _113_fa_view_proj_r : packoffset(c16);\n    float4 _113_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _414_fa_skin_info : packoffset(c0);\n    float4 _414_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _894_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _894_fa_vel_prev_vp : packoffset(c4);\n    float4 _894_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _380 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _380) & 65535u);\n    return float((weights[i >> 1] >> _380) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_414_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _426 = int(_414_fa_skin_layout.x);\n    if (_426 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _443 = asfloat(weights[i]);\n            int _456 = base + ((int(joints[i]) + ((_443 < 0.0f) ? 256 : 0)) * 3);\n            float _459 = abs(_443);\n            int param = _456;\n            r0 += (fa_pal_texel(param) * _459);\n            int param_1 = _456 + 1;\n            r1 += (fa_pal_texel(param_1) * _459);\n            int param_2 = _456 + 2;\n            r2 += (fa_pal_texel(param_2) * _459);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _426)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _510 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_510 == 0.0f)\n            {\n                break;\n            }\n            int _521 = base + (param_6 * 3);\n            total += _510;\n            int param_7 = _521;\n            r0 += (fa_pal_texel(param_7) * _510);\n            int param_8 = _521 + 1;\n            r1 += (fa_pal_texel(param_8) * _510);\n            int param_9 = _521 + 2;\n            r2 += (fa_pal_texel(param_9) * _510);\n        }\n        if ((_426 < 8) && (total > 0.0f))\n        {\n            float4 _559 = total.xxxx;\n            r0 /= _559;\n            r1 /= _559;\n            r2 /= _559;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _113_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _284 = (dot(model[0].xyz, _280) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1194 = { mul(float4(position, 1.0f), model).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _284, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _284), texcoord0 * _113_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1194;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _120 = _113_fa_stereo.x > 0.5f;\n    bool _130;\n    if (_120)\n    {\n        _130 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _130 = _120;\n    }\n    float4x4 _132;\n    if (_130)\n    {\n        _132 = _113_fa_view_proj_r;\n    }\n    else\n    {\n        _132 = _113_fa_view_proj;\n    }\n    return _132;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _148 = _113_fa_retro.x > 0.0f;\n    bool _155;\n    if (_148)\n    {\n        _155 = p.w > 0.0f;\n    }\n    else\n    {\n        _155 = _148;\n    }\n    if (_155)\n    {\n        float2 _168 = float2(_113_fa_retro.x * _113_fa_retro.y, _113_fa_retro.x) * 0.5f;\n        float4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        float2 _184 = (floor(((_169.xy / _172.xx) * _168) + 0.5f.xx) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _196;\n    if (_113_fa_retro.z > 0.5f)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_414_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _644 = int(_414_fa_skin_layout.x);\n    if (_644 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _661 = asfloat(weights[i]);\n            int _673 = base + ((int(joints[i]) + ((_661 < 0.0f) ? 256 : 0)) * 3);\n            float _676 = abs(_661);\n            int param = _673;\n            r0 += (fa_prev_pal_texel(param) * _676);\n            int param_1 = _673 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _676);\n            int param_2 = _673 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _676);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _644)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _727 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_727 == 0.0f)\n            {\n                break;\n            }\n            int _738 = base + (param_6 * 3);\n            total += _727;\n            int param_7 = _738;\n            r0 += (fa_prev_pal_texel(param_7) * _727);\n            int param_8 = _738 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _727);\n            int param_9 = _738 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _727);\n        }\n        if ((_644 < 8) && (total > 0.0f))\n        {\n            float4 _776 = total.xxxx;\n            r0 /= _776;\n            r1 /= _776;\n            r2 /= _776;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1097 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(_1097, fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _898;\n    if (has_prev)\n    {\n        _898 = _894_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _898 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _913 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1195 = _913.world_pos;\n    float2 _1198 = _913.uv;\n    VertexData param_6 = _913;\n    vertex(param_6);\n    _1195 = param_6.world_pos;\n    _1198 = param_6.uv;\n    float4 _927 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _945 = mul(_927, fa_view_proj_eye());\n    float4 clip = _945;\n    float4 param_7 = _945;\n    float4 _951 = fa_retro_snap(param_7);\n    clip = _951;\n    float2 param_8 = _1198;\n    float4 param_9 = _951;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1195, 1.0f), _113_fa_light_vp).z;\n    fa_pre_r0 = float3(_113_fa_light_vp[0].x, _113_fa_light_vp[1].x, _113_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_113_fa_light_vp[0].y, _113_fa_light_vp[1].y, _113_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_113_fa_light_vp[0].z, _113_fa_light_vp[1].z, _113_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_898)\n    {\n        fa_vtime.x = _894_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_927, _894_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _894_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _1157 = fa_skin_matrix(param, param_1, param_2);\n    float4x4 param_3 = mul(_1157, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 14
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 15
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
            "inst_name": "_866",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _144_fa_view_proj : packoffset(c0);\n    row_major float4x4 _144_fa_light_vp : packoffset(c4);\n    float4 _144_fa_uv_scale : packoffset(c8);\n    float4 _144_fa_time : packoffset(c9);\n    float4 _144_fa_lm_so : packoffset(c10);\n    float4 _144_fa_retro : packoffset(c11);\n    float4 _144_fa_weather : packoffset(c12);\n    float4 _144_fa_weather2 : packoffset(c13);\n    float4 _144_fa_wind_a : packoffset(c14);\n    float4 _144_fa_wind_b : packoffset(c15);\n    row_major float4x4 _144_fa_view_proj_r : packoffset(c16);\n    float4 _144_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _445_fa_skin_info : packoffset(c0);\n    float4 _445_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1313_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1313_fa_vel_prev_vp : packoffset(c4);\n    float4 _1313_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t0);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    float4 fa_prev_r0 : TEXCOORD13;\n    float4 fa_prev_r1 : TEXCOORD14;\n    float4 fa_prev_r2 : TEXCOORD15;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _249 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_249 >> 16) & 255), float((_249 >> 8) & 255), float(_249 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _886 = int(_445_fa_skin_info.y);\n    return (_886 == (-2)) ? fa_anim_header : _886;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _896 = fa_morph_header();\n    if (_896 < 0)\n    {\n        return;\n    }\n    int param = _896;\n    float4 _905 = fa_pal_texel(param);\n    int _911 = min(int(_905.x), 64);\n    int _915 = int(_905.y);\n    int _920 = max(int(_905.z), 1);\n    int _924 = int(_905.w);\n    int _927 = _924 & 1;\n    int _928 = 1 + _927;\n    int _932 = _928 + ((_924 >> 1) & 1);\n    if (gl_VertexIndex >= _915)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _971;\n    for (int i = 0; i < _911; i++)\n    {\n        int param_1 = (_896 + 1) + (i >> 1);\n        float4 _966 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _971 = _966.xy;\n        }\n        else\n        {\n            _971 = _966.zw;\n        }\n        int _989 = ((int(_971.x) * _915) + gl_VertexIndex) * _932;\n        int param_2 = _989;\n        int param_3 = _920;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _971.y);\n        if (shading)\n        {\n            if (_927 != 0)\n            {\n                int param_4 = _989 + 1;\n                int param_5 = _920;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _971.y);\n            }\n            if ((_924 & 2) != 0)\n            {\n                int param_6 = _989 + _928;\n                int param_7 = _920;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _971.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1048 = tangent;\n    float3 _1050 = _1048.xyz + dt;\n    tangent.x = _1050.x;\n    tangent.y = _1050.y;\n    tangent.z = _1050.z;\n    bool _1064;\n    if (shading)\n    {\n        _1064 = int(_445_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1064 = shading;\n    }\n    if (_1064)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_924 & 2) != 0)\n        {\n            float4 _1080 = tangent;\n            float4 _1082 = tangent;\n            float4 _1087 = tangent;\n            float3 _1089 = _1087.xyz * rsqrt(max(dot(_1080.xyz, _1082.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1089.x;\n            tangent.y = _1089.y;\n            tangent.z = _1089.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _411 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _411) & 65535u);\n    return float((weights[i >> 1] >> _411) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_445_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _457 = int(_445_fa_skin_layout.x);\n    if (_457 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _474 = asfloat(weights[i]);\n            int _487 = base + ((int(joints[i]) + ((_474 < 0.0f) ? 256 : 0)) * 3);\n            float _490 = abs(_474);\n            int param = _487;\n            r0 += (fa_pal_texel(param) * _490);\n            int param_1 = _487 + 1;\n            r1 += (fa_pal_texel(param_1) * _490);\n            int param_2 = _487 + 2;\n            r2 += (fa_pal_texel(param_2) * _490);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _457)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _541 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_541 == 0.0f)\n            {\n                break;\n            }\n            int _552 = base + (param_6 * 3);\n            total += _541;\n            int param_7 = _552;\n            r0 += (fa_pal_texel(param_7) * _541);\n            int param_8 = _552 + 1;\n            r1 += (fa_pal_texel(param_8) * _541);\n            int param_9 = _552 + 2;\n            r2 += (fa_pal_texel(param_9) * _541);\n        }\n        if ((_457 < 8) && (total > 0.0f))\n        {\n            float4 _590 = total.xxxx;\n            r0 /= _590;\n            r1 /= _590;\n            r2 /= _590;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _144_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _311 = cross(model[1].xyz, model[2].xyz);\n    float _315 = (dot(model[0].xyz, _311) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1630 = { mul(float4(position, 1.0f), model).xyz, (((_311 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _315, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _315), texcoord0 * _144_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1630;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _151 = _144_fa_stereo.x > 0.5f;\n    bool _161;\n    if (_151)\n    {\n        _161 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _161 = _151;\n    }\n    float4x4 _163;\n    if (_161)\n    {\n        _163 = _144_fa_view_proj_r;\n    }\n    else\n    {\n        _163 = _144_fa_view_proj;\n    }\n    return _163;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _179 = _144_fa_retro.x > 0.0f;\n    bool _186;\n    if (_179)\n    {\n        _186 = p.w > 0.0f;\n    }\n    else\n    {\n        _186 = _179;\n    }\n    if (_186)\n    {\n        float2 _199 = float2(_144_fa_retro.x * _144_fa_retro.y, _144_fa_retro.x) * 0.5f;\n        float4 _200 = p;\n        float _203 = p.w;\n        float _214 = p.w;\n        float2 _215 = (floor(((_200.xy / _203.xx) * _199) + 0.5f.xx) / _199) * _214;\n        p.x = _215.x;\n        p.y = _215.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _227;\n    if (_144_fa_retro.z > 0.5f)\n    {\n        _227 = uv * p.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_445_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _675 = int(_445_fa_skin_layout.x);\n    if (_675 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _692 = asfloat(weights[i]);\n            int _704 = base + ((int(joints[i]) + ((_692 < 0.0f) ? 256 : 0)) * 3);\n            float _707 = abs(_692);\n            int param = _704;\n            r0 += (fa_prev_pal_texel(param) * _707);\n            int param_1 = _704 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _707);\n            int param_2 = _704 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _707);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _675)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _758 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_758 == 0.0f)\n            {\n                break;\n            }\n            int _769 = base + (param_6 * 3);\n            total += _758;\n            int param_7 = _769;\n            r0 += (fa_prev_pal_texel(param_7) * _758);\n            int param_8 = _769 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _758);\n            int param_9 = _769 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _758);\n        }\n        if ((_675 < 8) && (total > 0.0f))\n        {\n            float4 _807 = total.xxxx;\n            r0 /= _807;\n            r1 /= _807;\n            r2 /= _807;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1116 = fa_pal_texel(param);\n    int _1121 = min(int(_1116.x), 64);\n    int _1125 = int(_1116.y);\n    int _1130 = max(int(_1116.z), 1);\n    int _1134 = int(_1116.w);\n    int _1142 = (1 + (_1134 & 1)) + ((_1134 >> 1) & 1);\n    if (gl_VertexIndex >= _1125)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1173;\n    for (int i = 0; i < _1121; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1168 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1173 = _1168.xy;\n        }\n        else\n        {\n            _1173 = _1168.zw;\n        }\n        int param_2 = ((int(_1173.x) * _1125) + gl_VertexIndex) * _1142;\n        int param_3 = _1130;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1173.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1209 = int(_445_fa_skin_info.z);\n    int hp = _1209;\n    if (_1209 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1515 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1515, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1317;\n    if (has_prev)\n    {\n        _1317 = _1313_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1317 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1631 = _1332.world_pos;\n    float2 _1634 = _1332.uv;\n    VertexData param_6 = _1332;\n    vertex(param_6);\n    _1631 = param_6.world_pos;\n    _1634 = param_6.uv;\n    float4 _1346 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1364 = mul(_1346, fa_view_proj_eye());\n    float4 clip = _1364;\n    float4 param_7 = _1364;\n    float4 _1370 = fa_retro_snap(param_7);\n    clip = _1370;\n    float2 param_8 = _1634;\n    float4 param_9 = _1370;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1631, 1.0f), _144_fa_light_vp).z;\n    fa_pre_r0 = float3(_144_fa_light_vp[0].x, _144_fa_light_vp[1].x, _144_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_144_fa_light_vp[0].y, _144_fa_light_vp[1].y, _144_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_144_fa_light_vp[0].z, _144_fa_light_vp[1].z, _144_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1317)\n    {\n        fa_vtime.x = _1313_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1346, _1313_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1313_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    float4x4 _1597 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1597, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "type": "vec2",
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
          },
          {
            "slot": 14,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 14
          },
          {
            "slot": 15,
            "type": "vec4",
            "base_type": "Float",
            "hlsl_sem_name": "TEXCOORD",
            "hlsl_sem_index": 15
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_417",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1286",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _175_fa_view_proj : packoffset(c0);\n    row_major float4x4 _175_fa_light_vp : packoffset(c4);\n    float4 _175_fa_uv_scale : packoffset(c8);\n    float4 _175_fa_time : packoffset(c9);\n    float4 _175_fa_lm_so : packoffset(c10);\n    float4 _175_fa_retro : packoffset(c11);\n    float4 _175_fa_weather : packoffset(c12);\n    float4 _175_fa_weather2 : packoffset(c13);\n    float4 _175_fa_wind_a : packoffset(c14);\n    float4 _175_fa_wind_b : packoffset(c15);\n    row_major float4x4 _175_fa_view_proj_r : packoffset(c16);\n    float4 _175_fa_stereo : packoffset(c20);\n};\n\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _338 = { mul(float4(position, 1.0f), model).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * _175_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _338;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mul(float4(param_6.world_pos, 1.0f), _175_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 9,
            "type": "vec2",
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
            "inst_name": "_175",
            "hlsl_register_b_n": 0
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _205_fa_view_proj : packoffset(c0);\n    row_major float4x4 _205_fa_light_vp : packoffset(c4);\n    float4 _205_fa_uv_scale : packoffset(c8);\n    float4 _205_fa_time : packoffset(c9);\n    float4 _205_fa_lm_so : packoffset(c10);\n    float4 _205_fa_retro : packoffset(c11);\n    float4 _205_fa_weather : packoffset(c12);\n    float4 _205_fa_weather2 : packoffset(c13);\n    float4 _205_fa_wind_a : packoffset(c14);\n    float4 _205_fa_wind_b : packoffset(c15);\n    row_major float4x4 _205_fa_view_proj_r : packoffset(c16);\n    float4 _205_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _269_fa_skin_info : packoffset(c0);\n    float4 _269_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _273 = int(_269_fa_skin_info.y);\n    return (_273 == (-2)) ? fa_anim_header : _273;\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _283 = fa_morph_header();\n    if (_283 < 0)\n    {\n        return;\n    }\n    int param = _283;\n    float4 _292 = fa_pal_texel(param);\n    int _298 = min(int(_292.x), 64);\n    int _302 = int(_292.y);\n    int _307 = max(int(_292.z), 1);\n    int _311 = int(_292.w);\n    int _314 = _311 & 1;\n    int _315 = 1 + _314;\n    int _319 = _315 + ((_311 >> 1) & 1);\n    if (gl_VertexIndex >= _302)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _359;\n    for (int i = 0; i < _298; i++)\n    {\n        int param_1 = (_283 + 1) + (i >> 1);\n        float4 _354 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _359 = _354.xy;\n        }\n        else\n        {\n            _359 = _354.zw;\n        }\n        int _377 = ((int(_359.x) * _302) + gl_VertexIndex) * _319;\n        int param_2 = _377;\n        int param_3 = _307;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _359.y);\n        if (shading)\n        {\n            if (_314 != 0)\n            {\n                int param_4 = _377 + 1;\n                int param_5 = _307;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _359.y);\n            }\n            if ((_311 & 2) != 0)\n            {\n                int param_6 = _377 + _315;\n                int param_7 = _307;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _359.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _436 = tangent;\n    float3 _438 = _436.xyz + dt;\n    tangent.x = _438.x;\n    tangent.y = _438.y;\n    tangent.z = _438.z;\n    bool _452;\n    if (shading)\n    {\n        _452 = int(_269_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _452 = shading;\n    }\n    if (_452)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_311 & 2) != 0)\n        {\n            float4 _468 = tangent;\n            float4 _470 = tangent;\n            float4 _475 = tangent;\n            float3 _477 = _475.xyz * rsqrt(max(dot(_468.xyz, _470.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _477.x;\n            tangent.y = _477.y;\n            tangent.z = _477.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _654 = { mul(float4(position, 1.0f), model).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * _205_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _654;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _205_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 9,
            "type": "vec2",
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
            "inst_name": "_205",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_269",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _194_fa_view_proj : packoffset(c0);\n    row_major float4x4 _194_fa_light_vp : packoffset(c4);\n    float4 _194_fa_uv_scale : packoffset(c8);\n    float4 _194_fa_time : packoffset(c9);\n    float4 _194_fa_lm_so : packoffset(c10);\n    float4 _194_fa_retro : packoffset(c11);\n    float4 _194_fa_weather : packoffset(c12);\n    float4 _194_fa_weather2 : packoffset(c13);\n    float4 _194_fa_wind_a : packoffset(c14);\n    float4 _194_fa_wind_b : packoffset(c15);\n    row_major float4x4 _194_fa_view_proj_r : packoffset(c16);\n    float4 _194_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _280_fa_skin_info : packoffset(c0);\n    float4 _280_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\n\nstatic float4 gl_Position;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _246 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _246) & 65535u);\n    return float((weights[i >> 1] >> _246) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_280_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _294 = int(_280_fa_skin_layout.x);\n    if (_294 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _311 = asfloat(weights[i]);\n            int _324 = base + ((int(joints[i]) + ((_311 < 0.0f) ? 256 : 0)) * 3);\n            float _327 = abs(_311);\n            int param = _324;\n            r0 += (fa_pal_texel(param) * _327);\n            int param_1 = _324 + 1;\n            r1 += (fa_pal_texel(param_1) * _327);\n            int param_2 = _324 + 2;\n            r2 += (fa_pal_texel(param_2) * _327);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _294)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _378 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_378 == 0.0f)\n            {\n                break;\n            }\n            int _389 = base + (param_6 * 3);\n            total += _378;\n            int param_7 = _389;\n            r0 += (fa_pal_texel(param_7) * _378);\n            int param_8 = _389 + 1;\n            r1 += (fa_pal_texel(param_8) * _378);\n            int param_9 = _389 + 2;\n            r2 += (fa_pal_texel(param_9) * _378);\n        }\n        if ((_294 < 8) && (total > 0.0f))\n        {\n            float4 _427 = total.xxxx;\n            r0 /= _427;\n            r1 /= _427;\n            r2 /= _427;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _640 = { mul(float4(position, 1.0f), model).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * _194_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _640;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _560 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    float4x4 param_3 = mul(_560, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_4 = fa_position;\n    float3 param_5 = fa_normal;\n    float4 param_6 = fa_tangent;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _194_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 11,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_194",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_280",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _220_fa_view_proj : packoffset(c0);\n    row_major float4x4 _220_fa_light_vp : packoffset(c4);\n    float4 _220_fa_uv_scale : packoffset(c8);\n    float4 _220_fa_time : packoffset(c9);\n    float4 _220_fa_lm_so : packoffset(c10);\n    float4 _220_fa_retro : packoffset(c11);\n    float4 _220_fa_weather : packoffset(c12);\n    float4 _220_fa_weather2 : packoffset(c13);\n    float4 _220_fa_wind_a : packoffset(c14);\n    float4 _220_fa_wind_b : packoffset(c15);\n    row_major float4x4 _220_fa_view_proj_r : packoffset(c16);\n    float4 _220_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _306_fa_skin_info : packoffset(c0);\n    float4 _306_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_pal_tex : register(t0);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t1);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    float2 fa_attr_uv1 : TEXCOORD11;\n    float4 fa_attr_color1 : TEXCOORD12;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _272 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _272) & 65535u);\n    return float((weights[i >> 1] >> _272) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_306_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _320 = int(_306_fa_skin_layout.x);\n    if (_320 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _337 = asfloat(weights[i]);\n            int _350 = base + ((int(joints[i]) + ((_337 < 0.0f) ? 256 : 0)) * 3);\n            float _353 = abs(_337);\n            int param = _350;\n            r0 += (fa_pal_texel(param) * _353);\n            int param_1 = _350 + 1;\n            r1 += (fa_pal_texel(param_1) * _353);\n            int param_2 = _350 + 2;\n            r2 += (fa_pal_texel(param_2) * _353);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _320)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _404 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_404 == 0.0f)\n            {\n                break;\n            }\n            int _415 = base + (param_6 * 3);\n            total += _404;\n            int param_7 = _415;\n            r0 += (fa_pal_texel(param_7) * _404);\n            int param_8 = _415 + 1;\n            r1 += (fa_pal_texel(param_8) * _404);\n            int param_9 = _415 + 2;\n            r2 += (fa_pal_texel(param_9) * _404);\n        }\n        if ((_320 < 8) && (total > 0.0f))\n        {\n            float4 _453 = total.xxxx;\n            r0 /= _453;\n            r1 /= _453;\n            r2 /= _453;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_header()\n{\n    int _532 = int(_306_fa_skin_info.y);\n    return (_532 == (-2)) ? fa_anim_header : _532;\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _542 = fa_morph_header();\n    if (_542 < 0)\n    {\n        return;\n    }\n    int param = _542;\n    float4 _551 = fa_pal_texel(param);\n    int _557 = min(int(_551.x), 64);\n    int _561 = int(_551.y);\n    int _566 = max(int(_551.z), 1);\n    int _570 = int(_551.w);\n    int _573 = _570 & 1;\n    int _574 = 1 + _573;\n    int _578 = _574 + ((_570 >> 1) & 1);\n    if (gl_VertexIndex >= _561)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _618;\n    for (int i = 0; i < _557; i++)\n    {\n        int param_1 = (_542 + 1) + (i >> 1);\n        float4 _613 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _618 = _613.xy;\n        }\n        else\n        {\n            _618 = _613.zw;\n        }\n        int _636 = ((int(_618.x) * _561) + gl_VertexIndex) * _578;\n        int param_2 = _636;\n        int param_3 = _566;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _618.y);\n        if (shading)\n        {\n            if (_573 != 0)\n            {\n                int param_4 = _636 + 1;\n                int param_5 = _566;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _618.y);\n            }\n            if ((_570 & 2) != 0)\n            {\n                int param_6 = _636 + _574;\n                int param_7 = _566;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _618.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _695 = tangent;\n    float3 _697 = _695.xyz + dt;\n    tangent.x = _697.x;\n    tangent.y = _697.y;\n    tangent.z = _697.z;\n    bool _711;\n    if (shading)\n    {\n        _711 = int(_306_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _711 = shading;\n    }\n    if (_711)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_570 & 2) != 0)\n        {\n            float4 _727 = tangent;\n            float4 _729 = tangent;\n            float4 _734 = tangent;\n            float3 _736 = _734.xyz * rsqrt(max(dot(_727.xyz, _729.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _736.x;\n            tangent.y = _736.y;\n            tangent.z = _736.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _161 = cross(model[1].xyz, model[2].xyz);\n    float _166 = (dot(model[0].xyz, _161) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _923 = { mul(float4(position, 1.0f), model).xyz, (((_161 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _166, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _166), texcoord0 * _220_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _923;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    float4x4 _827 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_827, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _220_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
          },
          {
            "slot": 11,
            "type": "vec2",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_220",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_306",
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
