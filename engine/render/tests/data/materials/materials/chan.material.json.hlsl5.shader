{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "0f567010bf1eee8f2b26a8cc121ea7781e4cc99581d4f792f4e3a0a3ddcd7bc1",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _6969[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _874_fa_camera_pos : packoffset(c0);\n    float4 _874_fa_ambient : packoffset(c1);\n    float4 _874_fa_base_color : packoffset(c2);\n    float4 _874_fa_emissive : packoffset(c3);\n    float4 _874_fa_model_emissive : packoffset(c4);\n    float4 _874_fa_pbr : packoffset(c5);\n    float4 _874_fa_maps : packoffset(c6);\n    float4 _874_fa_fog : packoffset(c7);\n    float4 _874_fa_fog_b : packoffset(c8);\n    float4 _874_fa_fog_c : packoffset(c9);\n    float4 _874_fa_counts : packoffset(c10);\n    float4 _874_fa_env_sky : packoffset(c11);\n    float4 _874_fa_env_horizon : packoffset(c12);\n    float4 _874_fa_time : packoffset(c13);\n    float4 _874_fa_cl_vpx : packoffset(c14);\n    float4 _874_fa_cl_vpy : packoffset(c15);\n    float4 _874_fa_cl_vpw : packoffset(c16);\n    float4 _874_fa_cl_fwd : packoffset(c17);\n    float4 _874_fa_cl_grid : packoffset(c18);\n    float4 _874_fa_cl_info : packoffset(c19);\n    float4 _874_fa_layers_a : packoffset(c20);\n    float4 _874_fa_layers_b : packoffset(c21);\n    float4 _874_fa_layers_c : packoffset(c22);\n    float4 _874_fa_layers_d : packoffset(c23);\n    float4 _874_fa_ct_a : packoffset(c24);\n    float4 _874_fa_ct_b : packoffset(c25);\n    float4 _874_fa_ct_vpx : packoffset(c26);\n    float4 _874_fa_ct_vpy : packoffset(c27);\n    float4 _874_fa_ct_vpw : packoffset(c28);\n    float4 _874_fa_ct_fwd : packoffset(c29);\n    float4 _874_fa_tr_a : packoffset(c30);\n    float4 _874_fa_tr_b : packoffset(c31);\n    float4 _874_fa_probe_sh[9] : packoffset(c32);\n    float4 _874_fa_atlas : packoffset(c41);\n    float4 _874_fa_rpa_tile : packoffset(c42);\n    float4 _874_fa_rpa_pos : packoffset(c43);\n    float4 _874_fa_rpa_bx : packoffset(c44);\n    float4 _874_fa_rpa_by : packoffset(c45);\n    float4 _874_fa_rpa_bz : packoffset(c46);\n    float4 _874_fa_rpb_tile : packoffset(c47);\n    float4 _874_fa_rpb_pos : packoffset(c48);\n    float4 _874_fa_rpb_bx : packoffset(c49);\n    float4 _874_fa_rpb_by : packoffset(c50);\n    float4 _874_fa_rpb_bz : packoffset(c51);\n    float4 _874_fa_gi : packoffset(c52);\n    float4 _874_fa_gi_px : packoffset(c53);\n    float4 _874_fa_retro : packoffset(c54);\n    float4 _874_fa_retro_b : packoffset(c55);\n    float4 _874_fa_layers_e : packoffset(c56);\n    float4 _874_fa_layers_f : packoffset(c57);\n    float4 _874_fa_leaf_a : packoffset(c58);\n    float4 _874_fa_leaf_b : packoffset(c59);\n    float4 _874_fa_weather : packoffset(c60);\n    float4 _874_fa_weather2 : packoffset(c61);\n    float4 _874_fa_weather3 : packoffset(c62);\n    float4 _874_fa_weather4 : packoffset(c63);\n    float4 _874_fa_camera_pos_r : packoffset(c64);\n    float4 _874_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2571_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2571_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2571_fa_shadow_info[4] : packoffset(c20);\n    float4 _2571_fa_shadow_split : packoffset(c24);\n    float4 _2571_fa_shadow_cfg : packoffset(c25);\n    float4 _2571_fa_shadow_bias : packoffset(c26);\n    float4 _2571_fa_shadow_eye : packoffset(c27);\n    float4 _2571_fa_shadow_fwd : packoffset(c28);\n    float4 _2571_fa_shadow_lcfg : packoffset(c29);\n    float4 _2571_fa_vsm_win[12] : packoffset(c30);\n    float4 _2571_fa_vsm_ax : packoffset(c42);\n    float4 _2571_fa_vsm_ay : packoffset(c43);\n    float4 _2571_fa_vsm_az : packoffset(c44);\n    float4 _2571_fa_vsm_sel : packoffset(c45);\n    float4 _2571_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10247;\n    if (_874_fa_retro_b.z > 0.5f)\n    {\n        _10247 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10247 = uv;\n    }\n    return _10247;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1833 = _874_fa_cl_info.x < 0.0f;\n    bool _1840;\n    if (!_1833)\n    {\n        _1840 = _874_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1840 = _1833;\n    }\n    bool _1848;\n    if (!_1840)\n    {\n        _1848 = _874_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1848 = _1840;\n    }\n    bool _1855;\n    if (!_1848)\n    {\n        _1855 = _874_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1855 = _1848;\n    }\n    bool _1862;\n    if (!_1855)\n    {\n        _1862 = _874_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1862 = _1855;\n    }\n    if (_1862)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1872 = float4(world_pos, 1.0f);\n    float _1878 = dot(_874_fa_cl_vpw, _1872);\n    if (!(_1878 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1900 = float2(dot(_874_fa_cl_vpx, _1872), dot(_874_fa_cl_vpy, _1872)) / _1878.xx;\n    int _1904 = int(_874_fa_cl_grid.x);\n    int _1908 = int(_874_fa_cl_grid.y);\n    int param = (int(_874_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_874_fa_cl_fwd.xyz, world_pos) + _874_fa_cl_fwd.w, _874_fa_cl_grid.w) / _874_fa_cl_grid.w) * _874_fa_cl_grid.z)), 0, int(_874_fa_cl_info.y) - 1) * _1908) + clamp(int(floor(((_1900.y * 0.5f) + 0.5f) * _874_fa_cl_grid.y)), 0, _1908 - 1)) * _1904)) + clamp(int(floor(((_1900.x * 0.5f) + 0.5f) * _874_fa_cl_grid.x)), 0, _1904 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1984 = fa_cluster_texel(param);\n    return int2(int(_1984.x), int(_1984.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _8948 = dot(_874_fa_ct_fwd.xyz, world_pos) + _874_fa_ct_fwd.w;\n    float _8951 = fwidth(_8948);\n    bool _8954 = _874_fa_ct_b.y > 0.5f;\n    bool _8961;\n    if (!_8954)\n    {\n        _8961 = _874_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _8961 = _8954;\n    }\n    if (_8961)\n    {\n        fa_rt_slope = min(1.5f * _8951, 0.100000001490116119384765625f * _8948);\n    }\n    fa_cl_ndir = int(_874_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _8976 = fa_cluster_lookup(param);\n    fa_cl_slot = _8976.x;\n    fa_cl_local = _8976.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10231 = fa_linear_to_srgb(param);\n        c = _10231;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10239 = fa_srgb_to_linear(param_1);\n            c = _10239;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _683;\n    if (i.front_facing)\n    {\n        _683 = i.world_normal;\n    }\n    else\n    {\n        _683 = -i.world_normal;\n    }\n    float3 _707 = normalize(i.world_tangent.xyz - (_683 * dot(_683, i.world_tangent.xyz)));\n    float3 _734 = normalize(((_707 * m.x) + ((cross(_683, _707) * i.world_tangent.w) * m.y)) + (_683 * m.z));\n    float3 _737;\n    if (i.front_facing)\n    {\n        _737 = _734;\n    }\n    else\n    {\n        _737 = -_734;\n    }\n    return _737;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _874_fa_env_horizon.w);\n    float param = _874_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _10393 = fa_tex_fix(param_2, param_3);\n    float4 _13949 = base_t;\n    _13949.x = _10393.x;\n    _13949.y = _10393.y;\n    _13949.z = _10393.z;\n    base_t = _13949;\n    float4 _10407 = (_13949 * _874_fa_base_color) * i.vertex_color;\n    float3 _13609 = i.world_normal;\n    float2 _13632 = 0.0f.xx;\n    if (_874_fa_maps.z > 0.5f)\n    {\n        float param_4 = _874_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _874_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _10442 = fa_tex_fix(param_6, param_7);\n        float3 m = (_10442 * 2.0f) - 1.0f.xxx;\n        bool _10449 = _874_fa_layers_f.w > 0.5f;\n        bool _10456;\n        if (_10449)\n        {\n            _10456 = _874_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _10456 = _10449;\n        }\n        if (_10456)\n        {\n            _13632 = m.xy;\n        }\n        else\n        {\n            float3 _10465 = m;\n            float2 _10467 = _10465.xy * _874_fa_maps.x;\n            float3 _13957 = _10465;\n            _13957.x = _10467.x;\n            _13957.y = _10467.y;\n            m = _13957;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _13957;\n            _13609 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _874_fa_env_horizon.w);\n    float param_10 = _874_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _10497 = fa_tex_fix(param_12, param_13);\n    float4 _13960 = mrt;\n    _13960.x = _10497.x;\n    _13960.y = _10497.y;\n    _13960.z = _10497.z;\n    mrt = _13960;\n    float4 _10527 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _874_fa_env_horizon.w);\n    float param_14 = _874_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _10527.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _10538 = fa_tex_fix(param_16, param_17);\n    float param_18 = _874_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _874_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _10570 = fa_tex_fix(param_20, param_21);\n    float _13614 = _874_fa_layers_a.x;\n    float _13615 = _874_fa_layers_a.y;\n    float _13618 = _874_fa_layers_a.z;\n    float _13617 = _874_fa_layers_b.w;\n    float _13620 = _874_fa_layers_c.x;\n    if (_874_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_874_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _13614 *= _10538.y;\n            _13615 *= _10538.z;\n            _13617 *= _10527.w;\n        }\n        if (_874_fa_layers_c.z > 1.5f)\n        {\n            _13618 *= mrt.x;\n            _13620 *= mrt.w;\n        }\n    }\n    Surface _13659 = { _10407.xyz, _10407.w, _13609, clamp(_874_fa_pbr.x * _10497.z, 0.0f, 1.0f), clamp(_874_fa_pbr.y * _10497.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_874_fa_maps.y * (_10538.x - 1.0f)), _874_fa_emissive.xyz + (_874_fa_model_emissive.xyz * _10570), _13614, _13615, _874_fa_layers_b.xyz, _13617, _13618, _874_fa_layers_a.w, _13620, _874_fa_layers_c.y, _874_fa_layers_d.xyz, _874_fa_tr_a.x, _874_fa_tr_a.y, _874_fa_tr_b.xyz, _874_fa_tr_a.z, _874_fa_layers_e.x, _874_fa_layers_e.y, _874_fa_layers_e.z, _874_fa_layers_f.xyz, _874_fa_layers_e.w, _13632 };\n    return _13659;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0f));\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2064 = rect.zw - rect.xy;\n    float2 _2068 = _2064 * atlas;\n    float2 _2072 = ddx * _2068;\n    float2 _2076 = ddy * _2068;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2064), clamp(0.5f * log2(max(max(dot(_2072, _2072), dot(_2076, _2076)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2109 = _874_fa_counts.y < 0.5f;\n    bool _2116;\n    if (!_2109)\n    {\n        _2116 = _874_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2116 = _2109;\n    }\n    if (_2116)\n    {\n        return;\n    }\n    float3 _2122 = ddx(world_pos);\n    float3 _2125 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2129 = fa_cluster_texel(param);\n    int _2133 = int(_2129.w);\n    if (_2133 < 1)\n    {\n        return;\n    }\n    int _2143 = int(_874_fa_counts.y + 0.5f);\n    int param_1 = _2143;\n    float4 _2147 = fa_light_texel(param_1);\n    float2 _2150 = _2147.yz;\n    int _2154 = int(_2147.w);\n    int param_2 = _2143 + 1;\n    float4 _2159 = fa_light_texel(param_2);\n    float _2160 = _2159.x;\n    int _2166 = int(_874_fa_counts.w + 0.5f) - 1;\n    int _2170 = int(_2129.z);\n    float3 _2435;\n    for (int k = 0; k < _2133; k++)\n    {\n        int _2183 = _2170 + k;\n        int param_3 = _2154 + (_2183 >> 2);\n        int _2200 = (_2143 + 2) + (int(fa_light_texel(param_3)[_2183 & 3]) * 7);\n        int param_4 = _2200 + 6;\n        float4 _2205 = fa_light_texel(param_4);\n        if (((int(_2205.w + 0.5f) >> _2166) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2200;\n        float4 _2220 = fa_light_texel(param_5);\n        int param_6 = _2200 + 1;\n        float4 _2225 = fa_light_texel(param_6);\n        int param_7 = _2200 + 2;\n        float4 _2230 = fa_light_texel(param_7);\n        float3 _2233 = _2220.xyz;\n        float _2238 = dot(_2233, world_pos) + _2220.w;\n        float3 _2240 = _2225.xyz;\n        float _2245 = dot(_2240, world_pos) + _2225.w;\n        float3 _2247 = _2230.xyz;\n        float _2252 = dot(_2247, world_pos) + _2230.w;\n        bool _2257 = abs(_2238) > 0.5f;\n        bool _2265;\n        if (!_2257)\n        {\n            _2265 = abs(_2245) > 0.5f;\n        }\n        else\n        {\n            _2265 = _2257;\n        }\n        bool _2273;\n        if (!_2265)\n        {\n            _2273 = abs(_2252) > 0.5f;\n        }\n        else\n        {\n            _2273 = _2265;\n        }\n        if (_2273)\n        {\n            continue;\n        }\n        float _2288 = clamp(dot(geo_normal, normalize(_2247)) * _2205.z, 0.0f, 1.0f);\n        if (_2288 <= 0.0f)\n        {\n            continue;\n        }\n        float _2308 = (clamp((0.5f - abs(_2252)) * 10.0f, 0.0f, 1.0f) * _2288) * _2205.x;\n        float2 _2316 = float2(_2238 + 0.5f, 0.5f - _2245);\n        float2 _2326 = float2(dot(_2233, _2122), dot(_2240, _2122));\n        float2 _2336 = float2(dot(_2233, _2125), dot(_2240, _2125));\n        int param_8 = _2200 + 5;\n        float4 _2341 = fa_light_texel(param_8);\n        int param_9 = _2200 + 3;\n        float4 _2346 = fa_light_texel(param_9);\n        int param_10 = _2200 + 4;\n        float4 _2351 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2341.xyz;\n        bool _2361 = _2346.z > _2346.x;\n        if (_2361)\n        {\n            float4 param_11 = _2346;\n            float2 param_12 = _2316;\n            float2 param_13 = _2150;\n            float2 param_14 = _2326;\n            float2 param_15 = _2336;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2160 > 0.5f) && (_2160 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2387 = fa_dc_to_linear(param_16);\n                float4 _13710 = tx;\n                _13710.x = _2387.x;\n                _13710.y = _2387.y;\n                _13710.z = _2387.z;\n                tx = _13710;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2308 * tex_a) * _2341.w, 0.0f, 1.0f).xxx);\n        if (_2351.z > _2351.x)\n        {\n            float4 param_17 = _2351;\n            float2 param_18 = _2316;\n            float2 param_19 = _2150;\n            float2 param_20 = _2326;\n            float2 param_21 = _2336;\n            float4 _2431 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2160 > 1.5f)\n            {\n                float3 param_22 = _2431.xyz;\n                float3 _2441 = fa_dc_to_srgb(param_22);\n                _2435 = _2441;\n            }\n            else\n            {\n                _2435 = _2431.xyz;\n            }\n            float3 _2450 = (_2435 * 2.0f) - 1.0f.xxx;\n            float2 _2455 = _2450.xy * _2205.y;\n            float3 _2477 = (normalize(_2233) * _2455.x) + (normalize(_2240) * _2455.y);\n            float3 _2480 = normalize(normal);\n            normal = normalize(lerp(_2480, normalize((_2480 * max(_2450.z, 0.0500000007450580596923828125f)) + (_2477 - (_2480 * dot(_2480, _2477)))), clamp(_2308 * (_2361 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _10899 = ix < org.x;\n    bool _10908;\n    if (!_10899)\n    {\n        _10908 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10908 = _10899;\n    }\n    bool _10916;\n    if (!_10908)\n    {\n        _10916 = iz < org.y;\n    }\n    else\n    {\n        _10916 = _10908;\n    }\n    bool _10925;\n    if (!_10916)\n    {\n        _10925 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10925 = _10916;\n    }\n    if (_10925)\n    {\n        return 0.0f;\n    }\n    int _10935 = ((ix & 31) * 32) + (iz & 31);\n    int _10940 = base + (_10935 >> 2);\n    float4 _10951 = fa_light_tex.Load(int3(int2(_10940 & 1023, _10940 >> 10), 0));\n    int _10954 = _10935 & 3;\n    float _10958;\n    if (_10954 == 0)\n    {\n        _10958 = _10951.x;\n    }\n    else\n    {\n        float _10966;\n        if (_10954 == 1)\n        {\n            _10966 = _10951.y;\n        }\n        else\n        {\n            float _10974;\n            if (_10954 == 2)\n            {\n                _10974 = _10951.z;\n            }\n            else\n            {\n                _10974 = _10951.w;\n            }\n            _10966 = _10974;\n        }\n        _10958 = _10966;\n    }\n    return float(y < (_10958 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_874_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _11004 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _11009 = _11004.xz - 0.5f.xx;\n    float2 _11012 = floor(_11009);\n    float2 _11016 = _11009 - _11012;\n    int _11020 = int(_11012.x);\n    int _11024 = int(_11012.y);\n    int _11028 = int(_874_fa_weather3.x);\n    int2 _11036 = int2(int(_874_fa_weather3.y), int(_874_fa_weather3.z));\n    int param = _11020;\n    int param_1 = _11024;\n    float _11044 = _11004.y;\n    float param_2 = _11044;\n    int param_3 = _11028;\n    int2 param_4 = _11036;\n    int _11052 = _11020 + 1;\n    int param_5 = _11052;\n    int param_6 = _11024;\n    float param_7 = _11044;\n    int param_8 = _11028;\n    int2 param_9 = _11036;\n    int _11066 = _11024 + 1;\n    int param_10 = _11020;\n    int param_11 = _11066;\n    float param_12 = _11044;\n    int param_13 = _11028;\n    int2 param_14 = _11036;\n    int param_15 = _11052;\n    int param_16 = _11066;\n    float param_17 = _11044;\n    int param_18 = _11028;\n    int2 param_19 = _11036;\n    float _11096 = _11016.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11096), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11096), _11016.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _874_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _10686 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _10696 = _10686 + dot(_10686, _10686.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_10696.x + _10696.y) * _10696.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _10710 = floor(p);\n    float2 _10713 = frac(p);\n    float2 _10721 = (_10713 * _10713) * (3.0f.xx - (_10713 * 2.0f));\n    float2 _10726 = mod(_10710, period.xx);\n    float2 _10733 = mod(_10710 + 1.0f.xx, period.xx);\n    float2 param = _10726;\n    float2 param_1 = float2(_10733.x, _10726.y);\n    float _10745 = _10721.x;\n    float2 param_2 = float2(_10726.x, _10733.y);\n    float2 param_3 = _10733;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _10745), lerp(fa_hash21(param_2), fa_hash21(param_3), _10745), _10721.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _10788 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_10788 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _10796 = xz * 3.0f;\n    float2 _10802 = mod(floor(_10796), 3840.0f.xx);\n    float2 param = _10802 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _10820 = frac(_10796) - 0.5f.xx;\n    float2 param_1 = _10802 + 3.0f.xx;\n    float2 param_2 = _10802 + 29.0f.xx;\n    float2 _10838 = _10820 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _10802 + 17.0f.xx;\n    float _10850 = frac((_874_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _10853 = length(_10838);\n    float _10858 = _10853 - (_10850 * 0.3499999940395355224609375f);\n    return (_10838 / max(_10853, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_10858 * 70.0f) * (((1.0f - _10850) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_10858)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_10820.x), abs(_10820.y))))) * _10788);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _11112 = clamp(_874_fa_weather.x, 0.0f, 1.0f);\n    float wet = _11112;\n    float _11116 = clamp(_874_fa_weather.y, 0.0f, 1.0f);\n    float snow = _11116;\n    float _11120 = clamp(_874_fa_weather.w, 0.0f, 1.0f);\n    float pud = _11120;\n    if (((_11112 <= 0.0f) && (_11116 <= 0.0f)) && (_11120 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _11138 = 1.0f - fa_shelter(param);\n    float _11140 = wet;\n    float _11141 = _11140 * _11138;\n    wet = _11141;\n    float _11143 = snow;\n    float _11144 = _11143 * _11138;\n    snow = _11144;\n    float _11146 = pud;\n    float _11147 = _11146 * _11138;\n    pud = _11147;\n    if (((_11141 <= 0.0f) && (_11144 <= 0.0f)) && (_11147 <= 0.0f))\n    {\n        return;\n    }\n    float3 _11162 = s.normal;\n    float _11166 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_11162).y);\n    float _11169 = s.metallic;\n    float _11171 = 1.0f - clamp(_11169, 0.0f, 1.0f);\n    float _11175 = 1.0f - _11166;\n    float _11176 = wet * _11175;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _11176) * _11171));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _11176);\n    float _11199 = (0.300000011920928955078125f * _11176) * _11171;\n    if (_11199 > s.clearcoat)\n    {\n        s.clearcoat = _11199;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _11212;\n    if (pud > 0.0f)\n    {\n        _11212 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _11212 = 0.0f;\n    }\n    if (_11212 > 0.0f)\n    {\n        float2 _11230 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _11230 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_11230 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _11263 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _11212) * _11175;\n        if (_11263 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _11263.xxx);\n            float _11278 = clamp(_874_fa_weather2.x, 0.0f, 1.0f);\n            if (_11278 > 0.0f)\n            {\n                float2 param_5 = _11230;\n                float param_6 = _11278;\n                float param_7 = fa_footprint;\n                float2 _11290 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_11290.x, 0.0f, _11290.y) * _11263);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _11263));\n            s.metallic *= (1.0f - _11263);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _11263);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _11263);\n            s.clearcoat = max(s.clearcoat, _11263);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_874_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_11166 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _11175;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _11166);\n    s.clearcoat *= _11175;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6895 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6903 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _6906 = int(_6895);\n    int _6909 = int(_6903);\n    float _6919 = _6903 - float(_6909);\n    int _6973 = (_6906 * 9) + _6909;\n    int _6993 = ((_6906 + 1) * 9) + _6909;\n    return lerp(lerp(_6969[_6973], _6969[_6973 + 1], _6919), lerp(_6969[_6993], _6969[_6993 + 1], _6919), _6895 - float(_6906));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _13518 = false;\n    float _13519 = 1.0f;\n    float _13520 = 1.0f;\n    float _13521 = 1.0f;\n    float _13522 = 0.0f;\n    float _13523 = 0.0f;\n    float _13524 = 0.0f;\n    float _13525 = 0.0f;\n    float _13527 = 1.0f;\n    bool _13528 = false;\n    float3 _13529 = 0.0f.xxx;\n    float _13530 = 1.0f;\n    float _13531 = 1.0f;\n    float _13532 = 1.0f;\n    float _13533 = 0.0f;\n    float _13534 = 0.0f;\n    float3 _13535 = float3(1.0f, 0.0f, 0.0f);\n    float3 _13536 = float3(0.0f, 0.0f, 1.0f);\n    float _13537 = 1.0f;\n    float _13538 = 1.0f;\n    bool _13539 = false;\n    float _13540 = 0.0f;\n    float3 _13541 = float3(1.0f, 0.0f, 0.0f);\n    float _13542 = 0.0f;\n    float _13543 = 0.0f;\n    float3 _13544 = 1.0f.xxx;\n    float _13545 = 0.0f;\n    float _7052 = clamp(s.specular, 0.0f, 1.0f);\n    float _7056 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7061 = (_7052 != 1.0f) || (_7056 != 1.5f);\n    bool _7069;\n    if (!_7061)\n    {\n        _7069 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7069 = _7061;\n    }\n    if (_7069)\n    {\n        float _7077 = (_7056 - 1.0f) / (_7056 + 1.0f);\n        f0 = lerp(min((_7077 * _7077).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7052, s.albedo, metallic.xxx);\n        _13519 = lerp(_7052, 1.0f, metallic);\n        _13518 = true;\n    }\n    float _7104 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7104 > 0.0f)\n    {\n        float _7112 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _13522 = _7104;\n        _13523 = _7112;\n        float _7119 = _7112 * _7112;\n        _13524 = _7119;\n        _13525 = _7119 * _7119;\n        float _7131 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _13527 = _7131;\n        _13520 = 1.0f - (_7104 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7131, 0.0f, 1.0f), 5.0f))));\n        _13518 = true;\n    }\n    float3 _7150 = max(s.sheen_color, 0.0f.xxx);\n    float _7159 = max(_7150.x, max(_7150.y, _7150.z));\n    if (_7159 > 0.0f)\n    {\n        float _7167 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _13528 = true;\n        _13529 = _7150;\n        _13530 = _7167;\n        _13531 = _7167 * _7167;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7167;\n        float _7184 = fa_sheen_albedo(param, param_1);\n        _13533 = _7184;\n        _13532 = 1.0f - min(_7159 * _7184, 1.0f);\n        _13518 = true;\n    }\n    _13521 = _13520 * _13532;\n    float _7203 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7203 != 0.0f)\n    {\n        float3 _7218 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7218;\n        if (dot(_7218, _7218) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7230 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7230.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7230.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7230.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7234 = t;\n        float3 _7235 = normalize(_7234);\n        t = _7235;\n        float3 _7260 = normalize((_7235 * cos(s.anisotropy_rotation)) + ((cross(n, _7235) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _13535 = _7260;\n        _13536 = cross(n, _7260);\n        float _7270 = roughness * roughness;\n        float _7276 = lerp(_7270, 1.0f, _7203 * _7203);\n        bool _7278 = _7203 > 0.0f;\n        _13537 = _7278 ? _7276 : _7270;\n        _13538 = _7278 ? _7270 : _7276;\n        _13534 = _7203;\n        _13518 = true;\n    }\n    float _7295 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7295 > 0.0f)\n    {\n        float3 _7310 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7310;\n        if (dot(_7310, _7310) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7321 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7321.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7321.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7321.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7325 = t_1;\n        float3 _7326 = normalize(_7325);\n        t_1 = _7326;\n        float3 _7335 = cross(n, _7326) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _13541 = normalize((t_1 * s.hair_flow.x) + (_7335 * s.hair_flow.y));\n        }\n        else\n        {\n            _13541 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7335 * sin(s.anisotropy_rotation)));\n        }\n        _13539 = true;\n        _13540 = _7295;\n        _13542 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _13543 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _13544 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _13545 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7295;\n        _13518 = true;\n    }\n    FaLayers _13574 = { _13518, _13519, _13520, _13521, _13522, _13523, _13524, _13525, i.world_normal, _13527, _13528, _13529, _13530, _13531, _13532, _13533, _13534, _13535, _13536, _13537, _13538, _13539, _13540, _13541, _13542, _13543, _13544, _13545 };\n    return _13574;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6114_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6114_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_874_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6055 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6055;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_874_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6707 = (1.0f - _874_fa_rpa_tile.w) - _874_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6712 = _874_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6707 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6712)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _874_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6707;\n            }\n        }\n        else\n        {\n            amb = _874_fa_ambient.xyz * _6707;\n        }\n    }\n    bool _6762 = _874_fa_rpa_tile.w > 0.0f;\n    if (_6762)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _874_fa_rpa_tile.xy;\n            float param_4 = _874_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _874_fa_rpa_tile.w);\n        }\n    }\n    bool _6793 = _874_fa_rpb_tile.w > 0.0f;\n    if (_6793)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _874_fa_rpb_tile.xy;\n            float param_7 = _874_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _874_fa_rpb_tile.w);\n        }\n    }\n    if ((_6712 || _6762) || _6793)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6075 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6078 = _6075.x;\n    float _6080 = _6075.z;\n    float2 e = float2(_6078, _6080);\n    if (_6075.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6080)) * ((_6078 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6078)) * ((_6080 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _11378 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _11383 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _11388 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _11393 = fa_light_texel(param_3);\n    bool _11396 = _11393.z < 0.5f;\n    bool _11404;\n    if (!_11396)\n    {\n        _11404 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _11404 = _11396;\n    }\n    if (_11404)\n    {\n        return 0.0f.xxx;\n    }\n    float _11411 = max(_11378.w, 9.9999997473787516355514526367188e-05f);\n    float3 _11414 = _11383.xyz;\n    float3 _11418 = _11378.xyz;\n    float3 _11422 = (fa_world_pos - _11418) / _11411.xxx;\n    float3 _11431 = min(_11422 + 0.5f.xxx, (_11414 - 0.5f.xxx) - _11422);\n    float _11440 = min(_11431.x, min(_11431.y, _11431.z));\n    if (!(_11440 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _11455 = _11414 - 1.0f.xxx;\n    float3 _11456 = clamp(_11422, 0.0f.xxx, _11455);\n    float3 _11464 = min(floor(_11456), max(_11414 - 2.0f.xxx, 0.0f.xxx));\n    float3 _11468 = _11456 - _11464;\n    float3 _11479 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _11411));\n    int _11484 = int(_11388.y + 0.5f);\n    float _11489 = 0.3257350027561187744140625f * n.y;\n    float _11493 = 0.3257350027561187744140625f * n.z;\n    float _11497 = 0.3257350027561187744140625f * n.x;\n    float _11504 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _11511 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _11520 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _11527 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _11540 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _11547 = 8 + int(_11393.w);\n    float _11574;\n    float _11587;\n    float _11601;\n    for (int k = 0; k < _11547; k++)\n    {\n        float _11560 = float(k & 1);\n        float _11564 = float((k >> 1) & 1);\n        float _11568 = float((k >> 2) & 1);\n        if (_11560 > 0.5f)\n        {\n            _11574 = _11468.x;\n        }\n        else\n        {\n            _11574 = 1.0f - _11468.x;\n        }\n        if (_11564 > 0.5f)\n        {\n            _11587 = _11468.y;\n        }\n        else\n        {\n            _11587 = 1.0f - _11468.y;\n        }\n        if (_11568 > 0.5f)\n        {\n            _11601 = _11468.z;\n        }\n        else\n        {\n            _11601 = 1.0f - _11468.z;\n        }\n        float _11611 = (_11574 * _11587) * _11601;\n        if (!(_11611 > 0.0f))\n        {\n            continue;\n        }\n        float3 _11624 = min(_11464 + float3(_11560, _11564, _11568), _11455);\n        int _11644 = int(((_11388.x + _11624.x) + (_11383.x * (_11624.y + (_11383.y * _11624.z)))) + 0.5f);\n        float2 _11658 = float2(float(_11644 % _11484) * 10.0f, 1024.0f + (float(_11644 / _11484) * 11.0f));\n        float2 param_4 = _11658 + float2(9.5f, 10.5f);\n        float4 _11666 = fa_gi_fetch(param_4);\n        bool _11669 = _11666.y < 0.5f;\n        bool _11678;\n        if (!_11669)\n        {\n            _11678 = _11666.x > _11393.y;\n        }\n        else\n        {\n            _11678 = _11669;\n        }\n        if (_11678)\n        {\n            continue;\n        }\n        float3 _11690 = _11479 - (_11418 + (_11624 * _11411));\n        float _11693 = length(_11690);\n        float3 _11699 = _11690 / max(_11693, 9.9999997473787516355514526367188e-05f).xxx;\n        float _11709 = max(9.9999997473787516355514526367188e-05f, (dot(-_11699, n) + 1.0f) * 0.5f);\n        float w = _11611 * (_11709 * _11709);\n        float3 param_5 = _11699;\n        float2 param_6 = (_11658 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _11728 = fa_gi_fetch(param_6);\n        float _11735 = _11693 / max(_11388.z, 9.9999997473787516355514526367188e-05f);\n        float _11738 = _11728.x;\n        if (_11735 > _11738)\n        {\n            float _11751 = max(_11728.y - (_11738 * _11738), 0.0f);\n            float _11756 = _11735 - _11738;\n            float _11765 = _11751 / max(_11751 + (_11756 * _11756), 9.9999999600419720025001879548654e-13f);\n            w *= ((_11765 * _11765) * _11765);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _11658 + float2(0.5f, 10.5f);\n        float2 param_8 = _11658 + float2(1.5f, 10.5f);\n        float2 param_9 = _11658 + float2(2.5f, 10.5f);\n        float2 param_10 = _11658 + float2(3.5f, 10.5f);\n        float2 param_11 = _11658 + float2(4.5f, 10.5f);\n        float2 param_12 = _11658 + float2(5.5f, 10.5f);\n        float2 param_13 = _11658 + float2(6.5f, 10.5f);\n        float2 param_14 = _11658 + float2(7.5f, 10.5f);\n        float2 param_15 = _11658 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _11489)) + (fa_gi_fetch(param_9).xyz * _11493)) + (fa_gi_fetch(param_10).xyz * _11497)) + (fa_gi_fetch(param_11).xyz * _11504)) + (fa_gi_fetch(param_12).xyz * _11511)) + (fa_gi_fetch(param_13).xyz * _11520)) + (fa_gi_fetch(param_14).xyz * _11527)) + (fa_gi_fetch(param_15).xyz * _11540)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_11440 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _11889;\n    if (_874_fa_gi.z > 0.5f)\n    {\n        _11889 = _11393.x;\n    }\n    else\n    {\n        _11889 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_11388.w * _11889);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _11910 = _874_fa_stereo_px.x > 0.0f;\n    bool _11918;\n    if (_11910)\n    {\n        _11918 = gl_FragCoord.x >= _874_fa_stereo_px.x;\n    }\n    else\n    {\n        _11918 = _11910;\n    }\n    float4 _11919;\n    if (_11918)\n    {\n        _11919 = _874_fa_camera_pos_r;\n    }\n    else\n    {\n        _11919 = _874_fa_camera_pos;\n    }\n    float3 _11931 = normalize(_11919.xyz - fa_world_pos);\n    int _11936 = int(_874_fa_gi.x + 0.5f);\n    int _11941 = int(_874_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _11941) && (k < 8); k++)\n    {\n        int param = _11936 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _11931;\n        float3 _11966 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11971 = param_3 * left;\n        acc += (_11966 * _11971);\n        left -= _11971;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_874_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _12000 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12000;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_874_fa_gi_px.x > 0.5f)\n    {\n        float4 _12041 = float4(fa_world_pos, 1.0f);\n        float2 _12060 = float2(dot(_874_fa_ct_vpx, _12041), dot(_874_fa_ct_vpy, _12041)) / max(dot(_874_fa_ct_vpw, _12041), 9.9999997473787516355514526367188e-05f).xx;\n        float _12069;\n        if (_874_fa_ct_a.y > 0.5f)\n        {\n            _12069 = (_12060.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _12069 = 0.5f - (_12060.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_12060.x * 0.5f) + 0.5f, _12069) * _874_fa_ct_a.zw), int2(0, 0), int2(_874_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_874_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _874_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_874_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_874_fa_cl_info.x) + int(_874_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_874_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8881;\n    if (fa_lm.z > 0.5f)\n    {\n        _8881 = 0.0f;\n    }\n    else\n    {\n        _8881 = 1.0f - clamp(_874_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _8894 = _874_fa_gi_px.y > 0.5f;\n    if ((_8881 >= 1.0f) && (!_8894))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _8909 = fa_light_texel(param_1);\n    bool _8924;\n    if (_8894)\n    {\n        _8924 = (int(_8909.y + 0.5f) & (int(_874_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _8924 = _8894;\n    }\n    if (_8924)\n    {\n        return 0.0f;\n    }\n    bool _8929 = _8881 < 1.0f;\n    bool _8935;\n    if (_8929)\n    {\n        _8935 = _8909.w > 0.5f;\n    }\n    else\n    {\n        _8935 = _8929;\n    }\n    return _8935 ? _8881 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9197 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9203;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9203 = normalize(_9197);\n    }\n    else\n    {\n        _9203 = normalize(_9197 - world_pos);\n    }\n    float3 _9218;\n    if (dot(gn, _9203) < 0.0f)\n    {\n        _9218 = -gn;\n    }\n    else\n    {\n        _9218 = gn;\n    }\n    return _9218;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _942_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _942_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1061 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1074 = (c - (ru * hx)) - p;\n        float3 _1080 = ru * (2.0f * hx);\n        float _1086 = max(dot(_1080, _1080), 9.9999999392252902907785028219223e-09f);\n        float _1090 = dot(_1074, _1080);\n        float t = clamp((-_1090) / _1086, 0.0f, 1.0f);\n        if (_1061)\n        {\n            float _1105 = dot(r, _1080);\n            float _1111 = _1086 - (_1105 * _1105);\n            if (abs(_1111) > (9.9999997473787516355514526367188e-06f * _1086))\n            {\n                t = clamp(((dot(r, _1074) * _1105) - _1090) / _1111, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1074) + (_1080 * t);\n    }\n    float3 q = p;\n    float _1143 = dot(r, axis);\n    bool _1151;\n    if (_1061)\n    {\n        _1151 = abs(_1143) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1151 = _1061;\n    }\n    if (_1151)\n    {\n        float _1161 = dot(c - p, axis) / _1143;\n        if (_1161 > 0.0f)\n        {\n            q = p + (r * _1161);\n        }\n    }\n    float3 _1174 = q - c;\n    float2 xy = float2(dot(_1174, ru), dot(_1174, uu));\n    if (shape > 0.5f)\n    {\n        float _1189 = length(xy);\n        if (_1189 > hx)\n        {\n            xy *= (hx / _1189);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _749 = abs(d);\n    float _751 = _749.x;\n    float _753 = _749.y;\n    bool _754 = _751 >= _753;\n    bool _762;\n    if (_754)\n    {\n        _762 = _751 >= _749.z;\n    }\n    else\n    {\n        _762 = _754;\n    }\n    int _763;\n    if (_762)\n    {\n        _763 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _776;\n        if (_753 >= _749.z)\n        {\n            _776 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _776 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _763 = _776;\n    }\n    return _763;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _980 = dot(d, right);\n    float _984 = dot(d, up);\n    float _995;\n    if (((_980 * _980) + (_984 * _984)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _995 = atan2(_984, _980) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _995 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_995 - floor(_995)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1227 = fa_light_base(param);\n    bool _1231 = _874_fa_ambient.w > 4.5f;\n    int param_1 = _1227;\n    float4 _1235 = fa_light_texel(param_1);\n    int param_2 = _1227 + 1;\n    float4 _1240 = fa_light_texel(param_2);\n    float _1243 = _1240.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1253 = _1231 && (_1243 > 2.5f);\n    fa_light_is_area = _1253;\n    bool _1255 = _1243 < 0.5f;\n    float3 l;\n    if (_1255)\n    {\n        l = normalize(_1235.xyz);\n        if (_1231)\n        {\n            int param_3 = _1227 + 6;\n            float4 _1269 = fa_light_texel(param_3);\n            if (_1269.z > 0.5f)\n            {\n                int param_4 = _1227 + 4;\n                float4 _1279 = fa_light_texel(param_4);\n                int param_5 = _1227 + 5;\n                float4 _1284 = fa_light_texel(param_5);\n                float2 param_6 = _1269.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1279.xyz) * _1279.w, (-dot(world_pos, _1284.xyz)) * _1284.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1314 = _1235.xyz;\n        float3 _1316 = _1314 - world_pos;\n        float3 to_light = _1316;\n        float _1319 = length(_1316);\n        float reach = _1319;\n        bool front = true;\n        if (_1253)\n        {\n            int param_8 = _1227 + 7;\n            reach = max(_1319 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1227 + 4;\n            float4 _1343 = fa_light_texel(param_9);\n            int param_10 = _1227 + 5;\n            float4 _1348 = fa_light_texel(param_10);\n            int param_11 = _1227 + 6;\n            float4 _1353 = fa_light_texel(param_11);\n            float _1354 = _1353.w;\n            int param_12 = _1227 + 2;\n            float3 _1361 = normalize(fa_light_texel(param_12).xyz);\n            bool _1363 = _1354 > 1.5f;\n            bool _1371;\n            if (!_1363)\n            {\n                _1371 = dot(_1361, to_light) < 0.0f;\n            }\n            else\n            {\n                _1371 = _1363;\n            }\n            front = _1371;\n            float3 r = 0.0f.xxx;\n            bool _1378 = _874_fa_stereo_px.x > 0.0f;\n            bool _1389;\n            if (_1378)\n            {\n                _1389 = gl_FragCoord.x >= _874_fa_stereo_px.x;\n            }\n            else\n            {\n                _1389 = _1378;\n            }\n            float4 _1390;\n            if (_1389)\n            {\n                _1390 = _874_fa_camera_pos_r;\n            }\n            else\n            {\n                _1390 = _874_fa_camera_pos;\n            }\n            float3 _1403 = _1390.xyz - world_pos;\n            bool _1407 = dot(n, n) > 0.5f;\n            bool _1415;\n            if (_1407)\n            {\n                _1415 = dot(_1403, _1403) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1415 = _1407;\n            }\n            if (_1415)\n            {\n                r = reflect(-normalize(_1403), normalize(n));\n            }\n            float3 param_13 = _1314;\n            float3 param_14 = _1361;\n            float3 param_15 = _1343.xyz;\n            float3 param_16 = _1348.xyz;\n            float param_17 = _1343.w;\n            float param_18 = _1348.w;\n            float param_19 = _1354;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1451 = length(to_light);\n        dist = _1451;\n        l = to_light / max(_1451, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1465 = reach / max(_1235.w, 0.001000000047497451305389404296875f);\n        float _1471 = clamp(1.0f - (_1465 * _1465), 0.0f, 1.0f);\n        float _1473;\n        if (front)\n        {\n            _1473 = _1471 * _1471;\n        }\n        else\n        {\n            _1473 = 0.0f;\n        }\n        atten = _1473;\n        bool _1484 = _1243 < 2.5f;\n        if ((_1243 > 1.5f) && _1484)\n        {\n            int param_22 = _1227 + 2;\n            float4 _1492 = fa_light_texel(param_22);\n            float _1502 = _1492.w;\n            int param_23 = _1227 + 3;\n            float4 _1507 = fa_light_texel(param_23);\n            float _1508 = _1507.x;\n            float cos_inner = _1508;\n            if (_1508 > 1.5f)\n            {\n                cos_inner = lerp(_1502, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1502, cos_inner, dot(-l, normalize(_1492.xyz)));\n        }\n        if (_1231 && (_1243 < 1.5f))\n        {\n            int param_24 = _1227 + 6;\n            float4 _1532 = fa_light_texel(param_24);\n            if (_1532.z > 0.5f)\n            {\n                float3 _1540 = -to_light;\n                int param_25 = _1227 + 4;\n                int param_26 = _1227 + 5;\n                float3 _1554 = fa_light_texel(param_25).xyz;\n                float3 _1558 = fa_light_texel(param_26).xyz;\n                float3 _1567 = float3(dot(_1540, _1554), dot(_1540, _1558), dot(_1540, cross(_1554, _1558)));\n                float3 param_27 = _1567;\n                int _1571 = fa_cube_face(param_27);\n                int param_28 = _1571;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1598 = float2(dot(_1567, cross(param_29, param_30)), dot(_1567, param_30)) / max(dot(_1567, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1602 = _1571 / 3;\n                float2 param_31 = _1532.xy + (float2(float(_1571 - (_1602 * 3)), float(_1602)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1598.x), 0.5f - (0.5f * _1598.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1227 + 7;\n            float4 _1632 = fa_light_texel(param_33);\n            if (_1632.z > 0.5f)\n            {\n                int param_34 = _1227 + 2;\n                int param_35 = _1227 + 4;\n                int param_36 = _1227 + 5;\n                float2 param_37 = _1632.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1231 && _1484)\n            {\n                int param_42 = _1227 + 6;\n                float4 _1679 = fa_light_texel(param_42);\n                int param_43 = _1227 + 7;\n                float4 _1684 = fa_light_texel(param_43);\n                bool _1687 = _1679.z > 0.5f;\n                bool _1694;\n                if (!_1687)\n                {\n                    _1694 = _1684.z > 0.5f;\n                }\n                else\n                {\n                    _1694 = _1687;\n                }\n                if (_1694)\n                {\n                    int param_44 = _1227 + 2;\n                    float4 _1701 = fa_light_texel(param_44);\n                    float3 _1705 = normalize(_1701.xyz);\n                    int param_45 = _1227 + 4;\n                    float4 _1710 = fa_light_texel(param_45);\n                    int param_46 = _1227 + 5;\n                    float4 _1715 = fa_light_texel(param_46);\n                    if (_1687)\n                    {\n                        float3 _1723 = -to_light;\n                        float _1730 = _1701.w;\n                        float _1746 = 0.5f / max(dot(_1723, _1705) * (sqrt(max(1.0f - (_1730 * _1730), 0.0f)) / max(_1730, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1679.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1723, _1710.xyz) * _1746), 0.5f - (dot(_1723, _1715.xyz) * _1746));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1684.z > 0.5f)\n                    {\n                        float2 param_49 = _1684.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1705;\n                        float3 param_52 = _1710.xyz;\n                        float3 param_53 = _1715.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _13506 = _1240.xyz * atten;\n    if (_1231)\n    {\n        _13506 *= fa_light_tint;\n    }\n    int _1815;\n    if (_1255)\n    {\n        _1815 = 0;\n    }\n    else\n    {\n        _1815 = ((_1243 > 1.5f) && (_1243 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _13517 = { l, _13506, atten, 1.0f, dist, _1815 };\n    return _13517;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2559;\n    if (i == 0)\n    {\n        _2559 = _2571_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2577;\n        if (i == 1)\n        {\n            _2577 = _2571_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2585;\n            if (i == 2)\n            {\n                _2585 = _2571_fa_shadow_split.z;\n            }\n            else\n            {\n                _2585 = _2571_fa_shadow_split.w;\n            }\n            _2577 = _2585;\n        }\n        _2559 = _2577;\n    }\n    return _2559;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2571_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3027 = fa_vsm_texel(param);\n    int _3030 = entry & 3;\n    float _3033;\n    if (_3030 == 0)\n    {\n        _3033 = _3027.x;\n    }\n    else\n    {\n        float _3041;\n        if (_3030 == 1)\n        {\n            _3041 = _3027.y;\n        }\n        else\n        {\n            float _3049;\n            if (_3030 == 2)\n            {\n                _3049 = _3027.z;\n            }\n            else\n            {\n                _3049 = _3027.w;\n            }\n            _3041 = _3049;\n        }\n        _3033 = _3041;\n    }\n    return _3033;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3076 = 0.125f * exp2(float(level));\n    float _3082 = exp2(float(got - level));\n    float _3105 = _3076 * _3082;\n    return float4(_2571_fa_vsm_win[got].xy + (floor((page + floor(((_2571_fa_vsm_win[level].xy - _2571_fa_vsm_win[got].xy) / _3076.xx) + 0.5f.xx)) / _3082.xx) * _3105), _3105, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3124 = 0.125f * exp2(float(level));\n    float2 _3133 = floor((at - _2571_fa_vsm_win[level].xy) / _3124.xx);\n    float _3135 = _3133.x;\n    bool _3136 = _3135 < 0.0f;\n    bool _3143;\n    if (!_3136)\n    {\n        _3143 = _3133.y < 0.0f;\n    }\n    else\n    {\n        _3143 = _3136;\n    }\n    bool _3150;\n    if (!_3143)\n    {\n        _3150 = _3135 >= 64.0f;\n    }\n    else\n    {\n        _3150 = _3143;\n    }\n    bool _3157;\n    if (!_3150)\n    {\n        _3157 = _3133.y >= 64.0f;\n    }\n    else\n    {\n        _3157 = _3150;\n    }\n    if (_3157)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3173 = (int2(_2571_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3133)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3173.y * 64) + _3173.x;\n    float _3185 = fa_vsm_entry(param, param_1);\n    if (_3185 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3197 = (int(_3185 + 0.5f) >> 14) & 15;\n    if (_3197 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3197;\n        float2 param_4 = _3133;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3185);\n    }\n    return float4(_2571_fa_vsm_win[level].xy + (_3133 * _3124), _3124, _3185);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3234 = int(found.w + 0.5f);\n    int _3242 = (_3234 & 16383) - 1;\n    int _3248 = int(_2571_fa_vsm_az.w + 0.5f);\n    float _3252 = found.z * 0.0078125f;\n    float _3257;\n    if (_2571_fa_shadow_bias.y > 0.0f)\n    {\n        _3257 = _2571_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3257 = found.z * 0.01171875f;\n    }\n    float _3270 = _3257 * b.z;\n    int _3296 = _3242 / _3248;\n    float2 _3307 = float2(float(_3242 - (_3296 * _3248)), float(_3296)) * 136.0f;\n    uv = ((_3307 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3270)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2571_fa_vsm_atlas.xy;\n    rect = float4((_3307 + 0.5f.xx) / _2571_fa_vsm_atlas.xy, (_3307 + 135.5f.xx) / _2571_fa_vsm_atlas.xy);\n    float _3341 = max(_2571_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3346;\n    if (_2571_fa_shadow_bias.x > 0.0f)\n    {\n        _3346 = _2571_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3346 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3270)) - _2571_fa_vsm_ax.w) * _2571_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3346 * (1.0f + (0.5f * b.w))) / _3341), _3252, _3341, ((_3252 * min(b.w, 3.0f)) * 0.5f) / _3341);\n    fa_vsm_fresh = float(_3234 >> 18);\n    return (_3234 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2874 = max(_2571_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2879 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2885 = sqrt(1.0f - (_2879 * _2879));\n    float _2893 = min(_2885 / max(_2879, 0.20000000298023223876953125f), 4.0f);\n    float _2898;\n    if (_2571_fa_shadow_bias.y > 0.0f)\n    {\n        _2898 = _2571_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2898 = 1.5f * _2571_fa_shadow_info[ci].x;\n    }\n    float4 _2923 = mul(float4(world + (n * (_2898 * _2885)), 1.0f), _2571_fa_shadow_mat[ci]);\n    rect = _2571_fa_shadow_rect[ci];\n    uv = _2923.xy;\n    z = 0.0f.xxxx;\n    float _2931 = _2923.x;\n    bool _2934 = _2931 < rect.x;\n    bool _2943;\n    if (!_2934)\n    {\n        _2943 = _2931 > rect.z;\n    }\n    else\n    {\n        _2943 = _2934;\n    }\n    bool _2952;\n    if (!_2943)\n    {\n        _2952 = _2923.y < rect.y;\n    }\n    else\n    {\n        _2952 = _2943;\n    }\n    bool _2961;\n    if (!_2952)\n    {\n        _2961 = _2923.y > rect.w;\n    }\n    else\n    {\n        _2961 = _2952;\n    }\n    bool _2968;\n    if (!_2961)\n    {\n        _2968 = _2923.z > 1.0f;\n    }\n    else\n    {\n        _2968 = _2961;\n    }\n    if (_2968)\n    {\n        return false;\n    }\n    float _2977;\n    if (_2571_fa_shadow_bias.x > 0.0f)\n    {\n        _2977 = _2571_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2977 = 1.5f * _2571_fa_shadow_info[ci].x;\n    }\n    z = float4(_2923.z - ((_2977 * (1.0f + (0.5f * _2893))) / _2874), _2571_fa_shadow_info[ci].x, _2874, ((_2571_fa_shadow_info[ci].x * min(_2893, 3.0f)) * 0.5f) / _2874);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2618 = fa_shadow_depth(param, param_1);\n    float _2622;\n    if (conv.x < 0.5f)\n    {\n        _2622 = _2618;\n    }\n    else\n    {\n        _2622 = (conv.y * conv.z) / (conv.z - (_2618 * (conv.z - conv.y)));\n    }\n    return _2622;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2520;\n    if (gl_FragCoord.x >= _874_fa_stereo_px.x)\n    {\n        _2520 = _874_fa_stereo_px.x;\n    }\n    else\n    {\n        _2520 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2520, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2668 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2674 = float2(cos(_2668), sin(_2668));\n    float2 dir = _2674;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2683;\n        if (k < 0.0f)\n        {\n            _2683 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2683 = k;\n        }\n        float _2705 = clamp((_2683 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2723 = sqrt((float(i) + 0.5f) * 0.0625f) * _2705;\n            float2 param_3 = uv + (dir * (_2571_fa_shadow_bias.zw * _2723));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2737 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2737 < (zr - (_2723 * plane)))\n            {\n                sum += _2737;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2765 = sum / cnt;\n        float _2775;\n        if (k < 0.0f)\n        {\n            _2775 = (-k) / max(_2765, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2775 = k;\n        }\n        fa_shadow_want = ((max(zr - _2765, 0.0f) * unit) * _2775) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2674;\n    }\n    float lit = 0.0f;\n    int _2809 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2809; i_1++)\n    {\n        float _2828 = sqrt((float(i_1) + 0.5f) / float(_2809)) * radius;\n        float2 param_7 = uv + (dir * (_2571_fa_shadow_bias.zw * _2828));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2828 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2809);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_874_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4330 = int(_2571_fa_shadow_cfg.x + 0.5f);\n    if (_4330 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4339 = _2571_fa_shadow_lcfg.y > 0.5f;\n    float _4349 = dot(world - _2571_fa_shadow_eye.xyz, _2571_fa_shadow_fwd.xyz);\n    float _4352;\n    if (_4339)\n    {\n        _4352 = _2571_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4330 - 1;\n        _4352 = fa_shadow_split_at(param);\n    }\n    if (_4349 > _4352)\n    {\n        return 1.0f;\n    }\n    int _4374 = int(_2571_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4339)\n    {\n        int _4391 = int(_2571_fa_vsm_sel.w + 0.5f);\n        float _4406 = log2(max(((_2571_fa_vsm_sel.x * _4349) + _2571_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2571_fa_vsm_sel.z;\n        int _4411 = clamp(int(floor(_4406)), 0, _4391);\n        own = _4411;\n        if (((_2571_fa_shadow_cfg.y > 0.0f) && (_4406 > 0.0f)) && (_4411 < _4391))\n        {\n            t = clamp((frac(_4406) - (1.0f - _2571_fa_shadow_cfg.y)) / _2571_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4436 = (_4374 == 2) && (own < _4391);\n        wide = _4436;\n        int _4438;\n        if (_4436)\n        {\n            _4438 = min((own + 2), _4391);\n        }\n        else\n        {\n            _4438 = own;\n        }\n        m = _4438;\n        end = _4391 + 1;\n        tries = _4391 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4454 = _4330 > 1;\n        bool _4461;\n        if (_4454)\n        {\n            _4461 = _4349 > _2571_fa_shadow_split.x;\n        }\n        else\n        {\n            _4461 = _4454;\n        }\n        if (_4461)\n        {\n            m = 1;\n        }\n        bool _4465 = _4330 > 2;\n        bool _4472;\n        if (_4465)\n        {\n            _4472 = _4349 > _2571_fa_shadow_split.y;\n        }\n        else\n        {\n            _4472 = _4465;\n        }\n        if (_4472)\n        {\n            m = 2;\n        }\n        bool _4476 = _4330 > 3;\n        bool _4483;\n        if (_4476)\n        {\n            _4483 = _4349 > _2571_fa_shadow_split.z;\n        }\n        else\n        {\n            _4483 = _4476;\n        }\n        if (_4483)\n        {\n            m = 3;\n        }\n        int _4487 = min(_4330, 4);\n        end = _4487;\n        tries = _4487;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4339)\n    {\n        pa = float4(dot(world, _2571_fa_vsm_ax.xyz), dot(world, _2571_fa_vsm_ay.xyz), dot(n, _2571_fa_vsm_ax.xyz), dot(n, _2571_fa_vsm_ay.xyz));\n        float _4523 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4529 = sqrt(1.0f - (_4523 * _4523));\n        pb = float4(dot(world, _2571_fa_vsm_az.xyz), dot(n, _2571_fa_vsm_az.xyz), _4529, min(_4529 / max(_4523, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4622;\n    int _4693;\n    float _4721;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4339)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4576 = fa_vsm_page_at(param_1, param_2);\n            float _4578 = _4576.w;\n            bool _4579 = _4578 >= 0.0f;\n            has = _4579;\n            none = (_4578 > (-1.5f)) && (!_4579);\n            if (_4579)\n            {\n                float4 param_3 = _4576;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4599 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4599;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4615 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4615;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4622 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4622 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4374;\n            float param_25 = _2571_fa_shadow_cfg.w;\n            float param_26 = _4622;\n            float _4664 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4664;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4693 = end;\n            }\n            else\n            {\n                _4693 = m + 1;\n            }\n            m = _4693;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4339)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2571_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4721 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4721 = _2571_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4740 = _2571_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4721, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4349 - (fa_shadow_split_at(param_29) - _4740)) / _4740, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4339)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4339)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4789 = max(_2571_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2571_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4349 - (_2571_fa_shadow_split.x - _4789)) / _4789, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4810;\n        if ((found + 1) < _4330)\n        {\n            _4810 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4810 = 1.0f;\n        }\n        s = lerp(s, _4810, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5000 = _874_fa_ct_b.y > 0.5f;\n    bool _5006;\n    if (_5000)\n    {\n        _5006 = _874_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5006 = _5000;\n    }\n    if (_5006)\n    {\n        float _5020 = dot(_874_fa_ct_fwd.xyz, fa_world_pos) + _874_fa_ct_fwd.w;\n        float4 _5028 = float4(fa_world_pos, 1.0f);\n        float _5034 = dot(_874_fa_ct_vpw, _5028);\n        if (_5034 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5053 = float2(dot(_874_fa_ct_vpx, _5028), dot(_874_fa_ct_vpy, _5028)) / _5034.xx;\n            float _5058 = (_5053.x * 0.5f) + 0.5f;\n            float _5062;\n            if (_874_fa_ct_a.y > 0.5f)\n            {\n                _5062 = (_5053.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5062 = 0.5f - (_5053.y * 0.5f);\n            }\n            bool _5078 = _5058 >= 0.0f;\n            bool _5084;\n            if (_5078)\n            {\n                _5084 = _5058 < 1.0f;\n            }\n            else\n            {\n                _5084 = _5078;\n            }\n            bool _5090;\n            if (_5084)\n            {\n                _5090 = _5062 >= 0.0f;\n            }\n            else\n            {\n                _5090 = _5084;\n            }\n            bool _5096;\n            if (_5090)\n            {\n                _5096 = _5062 < 1.0f;\n            }\n            else\n            {\n                _5096 = _5090;\n            }\n            if (_5096)\n            {\n                int2 _5112 = clamp(int2(float2(_5058, _5062) * _874_fa_ct_a.zw), int2(0, 0), int2(_874_fa_ct_a.zw) - int2(1, 1));\n                float4 _5120 = fa_screen_tex.Load(int3(_5112, 0));\n                bool _5123 = _5120.w > 0.5f;\n                bool _5139;\n                if (_5123)\n                {\n                    _5139 = abs(_5020 - _5120.x) <= (((0.00200000009499490261077880859375f * _5020) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5139 = _5123;\n                }\n                if (_5139)\n                {\n                    rt_hit = true;\n                    rt_vis = _5120.y;\n                    if (_874_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5159 = fa_screen_tex.Load(int3(_5112 + int2(int(_874_fa_ct_a.z), 0), 0));\n                        float _5160 = _5159.x;\n                        if (_5160 < 16777214.0f)\n                        {\n                            float param = _5160;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5173 = _874_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5173)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5186 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5186;\n    }\n    if (rt_hit)\n    {\n        float _5191;\n        if (_5173)\n        {\n            _5191 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5191 = rt_vis;\n        }\n        return _5191;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5209 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5216 = fa_screen_tex.Load(int3(_5209, 0));\n    bool _5219 = _5216.w > 0.5f;\n    bool _5229;\n    if (_5219)\n    {\n        _5229 = abs(d - _5216.x) <= tol;\n    }\n    else\n    {\n        _5229 = _5219;\n    }\n    if (_5229)\n    {\n        best = min(best, mod(floor(_5216.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5209;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3405 = int(face.y + 0.5f);\n    int _3416 = 32 >> _3405;\n    int _3419 = 32 >> ((want < _3405) ? _3405 : want);\n    int n = _3419;\n    float2 _3431 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3443 = int2(clamp(floor(_3431 * float(_3419)), 0.0f.xx, float(_3419 - 1).xx));\n    int2 page = _3443;\n    int _3461 = (((((_3416 * _3416) - (_3419 * _3419)) * 4) / 3) + (_3443.y * _3419)) + _3443.x;\n    int param = int(face.x + 0.5f) + (_3461 >> 2);\n    float4 _3471 = fa_light_texel(param);\n    int _3474 = _3461 & 3;\n    float _3478;\n    if (_3474 == 0)\n    {\n        _3478 = _3471.x;\n    }\n    else\n    {\n        float _3486;\n        if (_3474 == 1)\n        {\n            _3486 = _3471.y;\n        }\n        else\n        {\n            float _3494;\n            if (_3474 == 2)\n            {\n                _3494 = _3471.z;\n            }\n            else\n            {\n                _3494 = _3471.w;\n            }\n            _3486 = _3494;\n        }\n        _3478 = _3486;\n    }\n    if (_3478 < 0.5f)\n    {\n        return -1;\n    }\n    int _3513 = int(_3478 + 0.5f);\n    int _3517 = (_3513 >> 14) & 15;\n    int _3519 = 32 >> _3517;\n    n = _3519;\n    float _3522 = float(_3519);\n    page = int2(clamp(floor(_3431 * _3522), 0.0f.xx, float(_3519 - 1).xx));\n    int _3534 = (_3513 & 16383) - 1;\n    int _3539 = int(_2571_fa_vsm_az.w + 0.5f);\n    float _3550 = ((2.0f * face.z) * q.z) / (_3522 * 128.0f);\n    float _3555;\n    if (biases.y > 0.0f)\n    {\n        _3555 = biases.y;\n    }\n    else\n    {\n        _3555 = 1.5f * _3550;\n    }\n    float3 _3569 = q + (dq * _3555);\n    float _3577 = _3569.z;\n    int _3597 = _3534 / _3539;\n    float2 _3607 = float2(float(_3534 - (_3597 * _3539)), float(_3597)) * 136.0f;\n    uv = ((_3607 + 4.0f.xx) + clamp(((((_3569.xy / ((2.0f * face.z) * max(_3577, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2571_fa_vsm_atlas.xy;\n    rect = float4((_3607 + 0.5f.xx) / _2571_fa_vsm_atlas.xy, (_3607 + 135.5f.xx) / _2571_fa_vsm_atlas.xy);\n    float _3637;\n    if (biases.x > 0.0f)\n    {\n        _3637 = biases.x;\n    }\n    else\n    {\n        _3637 = 1.5f * _3550;\n    }\n    z = float4(_3577 - (_3637 * (1.0f + (0.5f * biases.z))), _3550, (_3550 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3513 >> 18);\n    return _3517;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3671 = _874_fa_pbr.z < 0.5f;\n    bool _3678;\n    if (!_3671)\n    {\n        _3678 = _2571_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3678 = _3671;\n    }\n    if (_3678)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2571_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3691 = fa_light_texel(param);\n    float _3692 = _3691.x;\n    if (_3692 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3701 = int(_3692 + 0.5f);\n    int param_1 = _3701;\n    float4 _3705 = fa_light_texel(param_1);\n    int param_2 = _3701 + 1;\n    float4 _3710 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3713 = _3705.y;\n    if (_3713 > 0.0f)\n    {\n        float _3730 = 1.0f - smoothstep(0.75f * _3713, _3713, length(world - _2571_fa_shadow_eye.xyz));\n        fade = _3730;\n        if (_3730 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3738 = _3705.x;\n    bool _3739 = _3738 > 2.5f;\n    int face = 0;\n    bool _3743 = _3738 > 3.5f;\n    bool _3755;\n    if (!_3743)\n    {\n        bool _3748 = !_3739;\n        bool _3754;\n        if (_3748)\n        {\n            _3754 = _3738 > 1.5f;\n        }\n        else\n        {\n            _3754 = _3748;\n        }\n        _3755 = _3754;\n    }\n    else\n    {\n        _3755 = _3743;\n    }\n    if (_3755)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3769 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3775 = sqrt(1.0f - (_3769 * _3769));\n    int _3780 = int(_3705.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3739)\n    {\n        int param_4 = _3701 + 2;\n        float4 _3799 = fa_light_texel(param_4);\n        int param_5 = (_3701 + 3) + face;\n        float4 _3806 = fa_light_texel(param_5);\n        if (_3806.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3817 = world - lpos;\n        float3 axis;\n        if (_3743)\n        {\n            int param_6 = face;\n            float3 param_7 = _3817;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3775;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3701 + 4;\n            float3 _3847 = fa_light_texel(param_12).xyz;\n            int param_13 = _3701 + 5;\n            float3 _3853 = fa_light_texel(param_13).xyz;\n            int param_14 = _3701 + 6;\n            float3 _3859 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3817, _3847), dot(_3817, _3853), dot(_3817, _3859));\n            float3 _3879 = float3(dot(n, _3847), dot(n, _3853), dot(n, _3859));\n            axis = _3879;\n            dq = _3879 * _3775;\n        }\n        planes = _3799.xy;\n        bool _3889 = q.z < _3799.x;\n        bool _3898;\n        if (!_3889)\n        {\n            _3898 = q.z > planes.y;\n        }\n        else\n        {\n            _3898 = _3889;\n        }\n        bool _3911;\n        if (!_3898)\n        {\n            _3911 = abs(q.x) > (_3799.w * q.z);\n        }\n        else\n        {\n            _3911 = _3898;\n        }\n        bool _3924;\n        if (!_3911)\n        {\n            _3924 = abs(q.y) > (_3799.w * q.z);\n        }\n        else\n        {\n            _3924 = _3911;\n        }\n        if (_3924)\n        {\n            return 1.0f;\n        }\n        float _3931 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3710.xy, min(sqrt(1.0f - (_3931 * _3931)) / max(abs(dot(n, _3817)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3806.xy, _3799.w, 0.0f);\n        int _4004 = clamp(int(floor(log2(max(max((_2571_fa_vsm_sel.x * dot(world - _2571_fa_shadow_eye.xyz, _2571_fa_shadow_fwd.xyz)) + _2571_fa_vsm_sel.y, 0.0f) / max(_3799.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3710.z)), int(_3806.z + 0.5f), 5);\n        own = _4004;\n        bool _4009 = (_3780 == 2) && (_4004 < 5);\n        wide = _4009;\n        tries = _4009 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4018 = (_3701 + 2) + (face * 6);\n        int param_15 = _4018;\n        int param_16 = _4018 + 1;\n        int param_17 = _4018 + 3;\n        float4 _4032 = fa_light_texel(param_17);\n        int param_18 = _4018 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4018 + 5;\n        float4 _4041 = fa_light_texel(param_19);\n        float _4053 = _4041.x * max(dot(_4032, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4070 = clamp(dot(n, _4032.xyz), -1.0f, 1.0f);\n        float _4089 = min(sqrt(1.0f - (_4070 * _4070)) / max(abs(dot(n, world - lpos)) / max(dot(_4032, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4092 = _3710.y;\n        float _4094;\n        if (_4092 > 0.0f)\n        {\n            _4094 = _4092;\n        }\n        else\n        {\n            _4094 = 1.5f * _4053;\n        }\n        float4 _4114 = float4(world + (n * (_4094 * _3775)), 1.0f);\n        float _4118 = dot(_4032, _4114);\n        if (_4118 < _4041.y)\n        {\n            return 1.0f;\n        }\n        float2 _4135 = float2(dot(fa_light_texel(param_15), _4114), dot(fa_light_texel(param_16), _4114)) / _4118.xx;\n        uv = _4135;\n        bool _4140 = _4135.x < rect.x;\n        bool _4149;\n        if (!_4140)\n        {\n            _4149 = uv.x > rect.z;\n        }\n        else\n        {\n            _4149 = _4140;\n        }\n        bool _4158;\n        if (!_4149)\n        {\n            _4158 = uv.y < rect.y;\n        }\n        else\n        {\n            _4158 = _4149;\n        }\n        bool _4167;\n        if (!_4158)\n        {\n            _4167 = uv.y > rect.w;\n        }\n        else\n        {\n            _4167 = _4158;\n        }\n        if (_4167)\n        {\n            return 1.0f;\n        }\n        float _4173 = _3710.x;\n        float _4175;\n        if (_4173 > 0.0f)\n        {\n            _4175 = _4173;\n        }\n        else\n        {\n            _4175 = 1.5f * _4053;\n        }\n        z = float4(_4118 - (_4175 * (1.0f + (0.5f * _4089))), _4053, (_4053 * min(_4089, 3.0f)) * 0.5f, 0.0f);\n        planes = _4041.yz;\n    }\n    float s = -1.0f;\n    int _4215;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4247;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3739)\n        {\n            if (wide)\n            {\n                _4215 = min((own + 2), 5);\n            }\n            else\n            {\n                _4215 = own;\n            }\n            int param_20 = _4215;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4236 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4236;\n            if (_4236 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4247 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4247 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3780;\n        float param_37 = _3705.w;\n        float param_38 = _4247;\n        float _4290 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4290 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4290;\n        if (_3739)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4310;\n    if (s < 0.0f)\n    {\n        _4310 = 1.0f;\n    }\n    else\n    {\n        _4310 = lerp(1.0f, s, fade);\n    }\n    return _4310;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5592 = _874_fa_ct_b.w > 0.5f;\n    bool _5598;\n    if (_5592)\n    {\n        _5598 = _874_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5598 = _5592;\n    }\n    bool _5604;\n    if (_5598)\n    {\n        _5604 = _2571_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5604 = _5598;\n    }\n    if (_5604)\n    {\n        int param = (int(_2571_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5616 = fa_light_texel(param);\n        float _5617 = _5616.z;\n        if (_5617 > 0.5f)\n        {\n            traced = true;\n            float _5630 = dot(_874_fa_ct_fwd.xyz, world) + _874_fa_ct_fwd.w;\n            float _5635 = fa_rt_slope;\n            float _5636 = ((0.00200000009499490261077880859375f * _5630) + 0.00999999977648258209228515625f) + _5635;\n            float4 _5642 = float4(world, 1.0f);\n            float _5647 = dot(_874_fa_ct_vpw, _5642);\n            if (_5647 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5664 = float2(dot(_874_fa_ct_vpx, _5642), dot(_874_fa_ct_vpy, _5642)) / _5647.xx;\n                float _5669 = (_5664.x * 0.5f) + 0.5f;\n                float _5673;\n                if (_874_fa_ct_a.y > 0.5f)\n                {\n                    _5673 = (_5664.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5673 = 0.5f - (_5664.y * 0.5f);\n                }\n                bool _5689 = _5669 >= 0.0f;\n                bool _5695;\n                if (_5689)\n                {\n                    _5695 = _5669 < 1.0f;\n                }\n                else\n                {\n                    _5695 = _5689;\n                }\n                bool _5701;\n                if (_5695)\n                {\n                    _5701 = _5673 >= 0.0f;\n                }\n                else\n                {\n                    _5701 = _5695;\n                }\n                bool _5707;\n                if (_5701)\n                {\n                    _5707 = _5673 < 1.0f;\n                }\n                else\n                {\n                    _5707 = _5701;\n                }\n                if (_5707)\n                {\n                    int2 _5714 = int2(_874_fa_ct_a.zw);\n                    int2 _5725 = clamp(int2(float2(_5669, _5673) * _874_fa_ct_a.zw), int2(0, 0), _5714 - int2(1, 1));\n                    bool _5728 = _5617 < 1.5f;\n                    float _5729;\n                    if (_5728)\n                    {\n                        _5729 = 1.0f;\n                    }\n                    else\n                    {\n                        _5729 = (_5617 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5743 = fa_screen_tex.Load(int3(_5725, 0));\n                    bool _5746 = _5743.w > 0.5f;\n                    bool _5756;\n                    if (_5746)\n                    {\n                        _5756 = abs(_5630 - _5743.x) <= _5636;\n                    }\n                    else\n                    {\n                        _5756 = _5746;\n                    }\n                    if (_5756)\n                    {\n                        best = mod(floor(_5743.z / _5729), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5725;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5725 + int2(-1, -1);\n                        int2 param_2 = _5714;\n                        float param_3 = _5630;\n                        float param_4 = _5636;\n                        float param_5 = _5729;\n                        float param_6 = best;\n                        float _5781 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5781;\n                        int2 param_7 = _5725 + int2(0, -1);\n                        int2 param_8 = _5714;\n                        float param_9 = _5630;\n                        float param_10 = _5636;\n                        float param_11 = _5729;\n                        float param_12 = _5781;\n                        float _5795 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5795;\n                        int2 param_13 = _5725 + int2(1, -1);\n                        int2 param_14 = _5714;\n                        float param_15 = _5630;\n                        float param_16 = _5636;\n                        float param_17 = _5729;\n                        float param_18 = _5795;\n                        float _5809 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5809;\n                        int2 param_19 = _5725 + int2(-1, 0);\n                        int2 param_20 = _5714;\n                        float param_21 = _5630;\n                        float param_22 = _5636;\n                        float param_23 = _5729;\n                        float param_24 = _5809;\n                        float _5823 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5823;\n                        int2 param_25 = _5725 + int2(1, 0);\n                        int2 param_26 = _5714;\n                        float param_27 = _5630;\n                        float param_28 = _5636;\n                        float param_29 = _5729;\n                        float param_30 = _5823;\n                        float _5837 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5837;\n                        int2 param_31 = _5725 + int2(-1, 1);\n                        int2 param_32 = _5714;\n                        float param_33 = _5630;\n                        float param_34 = _5636;\n                        float param_35 = _5729;\n                        float param_36 = _5837;\n                        float _5851 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5851;\n                        int2 param_37 = _5725 + int2(0, 1);\n                        int2 param_38 = _5714;\n                        float param_39 = _5630;\n                        float param_40 = _5636;\n                        float param_41 = _5729;\n                        float param_42 = _5851;\n                        float _5865 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5865;\n                        int2 param_43 = _5725 + int2(1, 1);\n                        int2 param_44 = _5714;\n                        float param_45 = _5630;\n                        float param_46 = _5636;\n                        float param_47 = _5729;\n                        float param_48 = _5865;\n                        float _5879 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5879;\n                    }\n                    if ((_874_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5898 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5714.x, 0), 0));\n                        float _5902;\n                        if (_5728)\n                        {\n                            _5902 = _5898.y;\n                        }\n                        else\n                        {\n                            float _5910;\n                            if (_5617 < 2.5f)\n                            {\n                                _5910 = _5898.z;\n                            }\n                            else\n                            {\n                                _5910 = _5898.w;\n                            }\n                            _5902 = _5910;\n                        }\n                        if (_5902 < 16777214.0f)\n                        {\n                            float param_49 = _5902;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _5929 = !traced;\n    bool _5936;\n    if (!_5929)\n    {\n        _5936 = _874_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _5936 = _5929;\n    }\n    if (_5936)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _5949 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5949;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8080 = _874_fa_ct_a.x < 0.5f;\n    bool _8087;\n    if (!_8080)\n    {\n        _8087 = _2571_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8087 = _8080;\n    }\n    if (_8087)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2571_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8100 = fa_light_texel(param);\n    float _8101 = _8100.y;\n    float len = _8101;\n    if (_8101 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8111 = _874_fa_stereo_px.x > 0.0f;\n    bool _8119;\n    if (_8111)\n    {\n        _8119 = gl_FragCoord.x >= _874_fa_stereo_px.x;\n    }\n    else\n    {\n        _8119 = _8111;\n    }\n    float4 _8120;\n    if (_8119)\n    {\n        _8120 = _874_fa_camera_pos_r;\n    }\n    else\n    {\n        _8120 = _874_fa_camera_pos;\n    }\n    float _8131 = length(world - _8120.xyz);\n    float _8140 = 1.0f - smoothstep(0.5f * _874_fa_ct_b.x, _874_fa_ct_b.x, _8131);\n    if (_8140 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8146 = len;\n    float _8149 = min(_8146, 0.89999997615814208984375f * dist);\n    len = _8149;\n    float _8154 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8131);\n    float _8159 = _8154 + (0.5f * _8149);\n    float3 _8165 = world + (gn * _8154);\n    float _8167 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8228;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8182 = (float(k) + _8167) * 0.083333335816860198974609375f;\n        float3 _8190 = _8165 + (l * (_8182 * len));\n        float4 _8196 = float4(_8190, 1.0f);\n        float _8201 = dot(_874_fa_ct_vpw, _8196);\n        if (_8201 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8219 = float2(dot(_874_fa_ct_vpx, _8196), dot(_874_fa_ct_vpy, _8196)) / _8201.xx;\n        float _8223 = _8219.x * 0.5f;\n        float _8224 = _8223 + 0.5f;\n        if (_874_fa_ct_a.y > 0.5f)\n        {\n            _8228 = (_8219.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8228 = 0.5f - (_8219.y * 0.5f);\n        }\n        bool _8244 = _8224 < 0.0f;\n        bool _8251;\n        if (!_8244)\n        {\n            _8251 = _8224 >= 1.0f;\n        }\n        else\n        {\n            _8251 = _8244;\n        }\n        bool _8258;\n        if (!_8251)\n        {\n            _8258 = _8228 < 0.0f;\n        }\n        else\n        {\n            _8258 = _8251;\n        }\n        bool _8265;\n        if (!_8258)\n        {\n            _8265 = _8228 >= 1.0f;\n        }\n        else\n        {\n            _8265 = _8258;\n        }\n        if (_8265)\n        {\n            break;\n        }\n        float4 _8289 = fa_screen_tex.Load(int3(clamp(int2(float2(_8224, _8228) * _874_fa_ct_a.zw), int2(0, 0), int2(_874_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8289.w < 0.5f)\n        {\n            continue;\n        }\n        float _8307 = (dot(_874_fa_ct_fwd.xyz, _8190) + _874_fa_ct_fwd.w) - _8289.x;\n        if ((_8307 > _8154) && (_8307 < _8159))\n        {\n            occ = max(occ, (1.0f - (_8182 * _8182)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8224, 0.5f - _8223), min(_8228, 1.0f - _8228))));\n        }\n    }\n    return 1.0f - (occ * _8140);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9002 = fa_baked_keep(param);\n    if (_9002 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _13587 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _13587;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9028 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _13589 = _9028.color;\n    float _13590 = _9028.attenuation;\n    float _13591 = _9028.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9032 = shadow_always || fa_light_is_area;\n    bool _9039;\n    if (!_9032)\n    {\n        _9039 = _2571_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9039 = _9032;\n    }\n    bool _9048;\n    if (!_9039)\n    {\n        _9048 = dot(seen, _9028.direction) > 0.0f;\n    }\n    else\n    {\n        _9048 = _9039;\n    }\n    bool _9057;\n    if (!_9048)\n    {\n        _9057 = dot(coat, _9028.direction) > 0.0f;\n    }\n    else\n    {\n        _9057 = _9048;\n    }\n    bool _9064;\n    if (_9057)\n    {\n        _9064 = _9028.type == 0;\n    }\n    else\n    {\n        _9064 = _9057;\n    }\n    if (_9064 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9028.direction;\n        float _9075 = fa_shadow_factor(param_5, param_6);\n        _13591 = _9075;\n        _13589 = (_13589 * _9075) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9092;\n        if (_9057)\n        {\n            _9092 = _9028.type != 0;\n        }\n        else\n        {\n            _9092 = _9057;\n        }\n        bool _9098;\n        if (_9092)\n        {\n            _9098 = _13590 > 0.0f;\n        }\n        else\n        {\n            _9098 = _9092;\n        }\n        if (_9098)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9028.direction;\n            float _9117 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13591 = _9117;\n            _13589 = (_13589 * _9117) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9136;\n    if (_9057)\n    {\n        _9136 = _874_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9136 = _9057;\n    }\n    bool _9142;\n    if (_9136)\n    {\n        _9142 = _13590 > 0.0f;\n    }\n    else\n    {\n        _9142 = _9136;\n    }\n    if (_9142)\n    {\n        float _9149;\n        if (_9028.type == 0)\n        {\n            _9149 = 1000000000.0f;\n        }\n        else\n        {\n            _9149 = _9028._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9028.direction;\n        float param_18 = _9149;\n        float _9167 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13591 *= _9167;\n        _13589 *= _9167;\n    }\n    float _9180 = _13590;\n    float _9181 = _9180 * _9002;\n    _13590 = _9181;\n    float3 _9185 = _13589;\n    float3 _9186 = _9185 * _9002;\n    _13589 = _9186;\n    LightSample _13606 = { _9028.direction, _9186, _9181, _13591, _9028._distance, _9028.type };\n    return _13606;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9257 = v - (n * dot(v, n));\n    float3 t = _9257;\n    float _9261 = dot(_9257, _9257);\n    float l2 = _9261;\n    if (_9261 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9271;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9271 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9271 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9271;\n        l2 = dot(_9271, _9271);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9658;\n    if ((j == 0) || (j == 7))\n    {\n        _9658 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9668;\n        if ((j == 3) || (j == 4))\n        {\n            _9668 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9668 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9658 = _9668;\n    }\n    float _9689;\n    if ((j == 1) || (j == 2))\n    {\n        _9689 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9698;\n        if ((j == 5) || (j == 6))\n        {\n            _9698 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9698 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9689 = _9698;\n    }\n    return (pc + (ex * _9658)) + (ey * _9689);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9306 = dot(a, a);\n    float _9310 = dot(b, b);\n    if ((_9306 < 1.0000000195414813782625560981111e-24f) || (_9310 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9324 = a * rsqrt(_9306);\n    float3 _9329 = b * rsqrt(_9310);\n    float _9333 = dot(_9324, _9329);\n    float _9336 = abs(_9333);\n    float g = (((((((((((0.0416471660137176513671875f * _9336) - 0.1924748718738555908203125f) * _9336) + 0.4179156124591827392578125f) * _9336) - 0.616057217121124267578125f) * _9336) + 0.777722418308258056640625f) * _9336) - 0.999542415142059326171875f) * _9336) + 1.570791721343994140625f;\n    if (_9333 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9333 * _9333), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9324, _9329) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9393 = a.z > 0.0f;\n    bool _9397 = b.z > 0.0f;\n    if (_9393 && _9397)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9393 != _9397)\n        {\n            float3 _9432 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9432.z = 0.0f;\n            if (_9393)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9432;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9432;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9432;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9432;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9481 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9507 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9533 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9559 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9481;\n    float3 param_1 = _9507;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9507;\n    float3 param_7 = _9533;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9533;\n    float3 param_13 = _9559;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9559;\n    float3 param_19 = _9481;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9727 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9745;\n    for (int k = 0; k < (2 * _9727); k++)\n    {\n        bool _9742 = k >= _9727;\n        if (_9742)\n        {\n            _9745 = k - _9727;\n        }\n        else\n        {\n            _9745 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9727 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9791 = 2 * _9745;\n            int param_4 = _9791 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9791 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9791 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9828 = _9742.xxxx;\n        float4 param_16 = float4(_9828.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9828.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9828.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9828.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9839 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9742)\n        {\n            float2 _13926 = sum;\n            _13926.y = _13926.y + _9839;\n            sum = _13926;\n        }\n        else\n        {\n            float2 _13929 = sum;\n            _13929.x = _13929.x + _9839;\n            sum = _13929;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9863 = fa_light_base(param);\n    int param_1 = _9863;\n    int param_2 = _9863 + 1;\n    int param_3 = _9863 + 2;\n    int param_4 = _9863 + 4;\n    float4 _9885 = fa_light_texel(param_4);\n    int param_5 = _9863 + 5;\n    float4 _9890 = fa_light_texel(param_5);\n    int param_6 = _9863 + 6;\n    float4 _9895 = fa_light_texel(param_6);\n    float _9896 = _9895.w;\n    float3 _9901 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9903 = _9896 < 1.5f;\n    bool _9910;\n    if (_9903)\n    {\n        _9910 = dot(normalize(fa_light_texel(param_3).xyz), _9901) >= 0.0f;\n    }\n    else\n    {\n        _9910 = _9903;\n    }\n    if (_9910)\n    {\n        return 0.0f.xxx;\n    }\n    bool _9919 = (_9896 > 0.5f) && _9903;\n    float _9923 = _9919 ? 1.0539000034332275390625f : 1.0f;\n    float3 _9926 = _9885.xyz;\n    float _9928 = _9885.w;\n    float3 _9934 = _9890.xyz;\n    float _9936 = _9890.w;\n    float3 up = _9934 * (_9936 * _9923);\n    float _9942;\n    if (_9919)\n    {\n        _9942 = (3.1415927410125732421875f * _9928) * _9928;\n    }\n    else\n    {\n        _9942 = (4.0f * _9928) * _9936;\n    }\n    if (_9896 > 1.5f)\n    {\n        float3 _9968 = cross(_9926, -_9901);\n        float3 perp = _9968;\n        float _9972 = dot(_9968, _9968);\n        float3 _9975;\n        if (_9972 > 1.0000000133514319600180897396058e-10f)\n        {\n            _9975 = perp * rsqrt(_9972);\n        }\n        else\n        {\n            _9975 = _9934;\n        }\n        perp = _9975;\n        up = _9975 * _9936;\n    }\n    float _9996 = max(_9942, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10006 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10006;\n    float3 param_10 = n;\n    float3 param_11 = _9901;\n    float3 param_12 = _10006;\n    float3 param_13 = n;\n    float3 param_14 = _9926 * (_9928 * _9923);\n    float3 param_15 = _10006;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10037 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10037;\n    float2 param_21 = _10037 + float2(64.0f, 0.0f);\n    float4 _10047 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9896;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10059 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10059.x) + (((f0 * _10047.x) + ((f90.xxx - f0) * _10047.y)) * _10059.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_9901, _9901)) + _9996) / _9996) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7691 = 1.0f / alpha;\n    return ((2.0f + _7691) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7691)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7726 = max(dot(L.nc, l), 0.0f);\n    float _7732 = max(dot(L.nc, h), 0.0f);\n    float _7741 = ((_7732 * _7732) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7741) * _7741)) * (0.5f / max(lerp((2.0f * _7726) * L.coat_ndv, _7726 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7726)) * _7726;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10096;\n    if (L.sheen_on)\n    {\n        _10096 = L.sheen_scale;\n    }\n    else\n    {\n        _10096 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10096);\n    float3 _10109 = normalize(l + v);\n    int param = li;\n    float3 _10120 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10129 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10109), 0.0f);\n        float param_3 = _10129;\n        float param_4 = ndv;\n        result += ((L.sheen * _10120) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10129)) * _10129) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10109;\n        float param_8 = max(dot(v, _10109), 0.0f);\n        result += (_10120 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7594 = tdh / at;\n    float _7598 = bdh / ab;\n    float _7610 = ((_7594 * _7594) + (_7598 * _7598)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7610) * _7610);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7794 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7798 = max(_7794 * 0.25f, 1.0f);\n    float _7820 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7824 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7820) * pow(sqrt(max(1.0f - (_7820 * _7820), 0.0f)), _7794)) * (_7794 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7824) * pow(sqrt(max(1.0f - (_7824 * _7824), 0.0f)), _7798)) * (_7798 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7871 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7884 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7950 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _7950) * _7950);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7884 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7871);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7884;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7884 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7871, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7871));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5250 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5257 = fa_screen_tex.Load(int3(_5250, 0));\n    float _5263 = abs(d - _5257.x);\n    if ((_5257.w > 0.5f) && (_5263 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5263;\n        fa_rt_many_px = _5250;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5280 = float4(world, 1.0f);\n    float2 _5299 = float2(dot(_874_fa_ct_vpx, _5280), dot(_874_fa_ct_vpy, _5280)) / max(dot(_874_fa_ct_vpw, _5280), 9.9999997473787516355514526367188e-05f).xx;\n    float _5308;\n    if (_874_fa_ct_a.y > 0.5f)\n    {\n        _5308 = (_5299.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5308 = 0.5f - (_5299.y * 0.5f);\n    }\n    int2 _5326 = int2(_874_fa_ct_a.zw);\n    int2 _5337 = clamp(int2(float2((_5299.x * 0.5f) + 0.5f, _5308) * _874_fa_ct_a.zw), int2(0, 0), _5326 - int2(1, 1));\n    float _5346 = dot(_874_fa_ct_fwd.xyz, world) + _874_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5337;\n    int2 param_1 = _5326;\n    float param_2 = _5346;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5346)))\n    {\n        int2 param_3 = _5337 + int2(-1, 0);\n        int2 param_4 = _5326;\n        float param_5 = _5346;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5337 + int2(1, 0);\n        int2 param_7 = _5326;\n        float param_8 = _5346;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5337 + int2(0, -1);\n        int2 param_10 = _5326;\n        float param_11 = _5346;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5337 + int2(0, 1);\n        int2 param_13 = _5326;\n        float param_14 = _5346;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5337 + int2(-1, -1);\n        int2 param_16 = _5326;\n        float param_17 = _5346;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5337 + int2(1, -1);\n        int2 param_19 = _5326;\n        float param_20 = _5346;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5337 + int2(-1, 1);\n        int2 param_22 = _5326;\n        float param_23 = _5346;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5337 + int2(1, 1);\n        int2 param_25 = _5326;\n        float param_26 = _5346;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5337 + int2(-2, 0);\n        int2 param_28 = _5326;\n        float param_29 = _5346;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5337 + int2(2, 0);\n        int2 param_31 = _5326;\n        float param_32 = _5346;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5337 + int2(0, -2);\n        int2 param_34 = _5326;\n        float param_35 = _5346;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5337 + int2(0, 2);\n        int2 param_37 = _5326;\n        float param_38 = _5346;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5337 + int2(-2, -2);\n        int2 param_40 = _5326;\n        float param_41 = _5346;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5337 + int2(2, -2);\n        int2 param_43 = _5326;\n        float param_44 = _5346;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5337 + int2(-2, 2);\n        int2 param_46 = _5326;\n        float param_47 = _5346;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5337 + int2(2, 2);\n        int2 param_49 = _5326;\n        float param_50 = _5346;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5337 + int2(-3, 0);\n        int2 param_52 = _5326;\n        float param_53 = _5346;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5337 + int2(3, 0);\n        int2 param_55 = _5326;\n        float param_56 = _5346;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5337 + int2(0, -3);\n        int2 param_58 = _5326;\n        float param_59 = _5346;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5337 + int2(0, 3);\n        int2 param_61 = _5326;\n        float param_62 = _5346;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5560 = _5326.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5560, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5560, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6859 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6862 = _6859.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6862 * _6862, exp2((-9.27999973297119140625f) * ndv)) * _6862) + _6859.y)) + _6859.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6294 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6301 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6308 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6314 = dot(bx.xyz, d);\n    float _6318 = dot(by.xyz, d);\n    float _6322 = dot(bz.xyz, d);\n    float _6328;\n    if (_6314 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6328 = (1.0f - _6294) / _6314;\n    }\n    else\n    {\n        float _6342;\n        if (_6314 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6342 = ((-1.0f) - _6294) / _6314;\n        }\n        else\n        {\n            _6342 = 1000000015047466219876688855040.0f;\n        }\n        _6328 = _6342;\n    }\n    float tx = _6328;\n    float _6359;\n    if (_6318 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6359 = (1.0f - _6301) / _6318;\n    }\n    else\n    {\n        float _6372;\n        if (_6318 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6372 = ((-1.0f) - _6301) / _6318;\n        }\n        else\n        {\n            _6372 = 1000000015047466219876688855040.0f;\n        }\n        _6359 = _6372;\n    }\n    float ty = _6359;\n    float _6388;\n    if (_6322 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6388 = (1.0f - _6308) / _6322;\n    }\n    else\n    {\n        float _6401;\n        if (_6322 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6401 = ((-1.0f) - _6308) / _6322;\n        }\n        else\n        {\n            _6401 = 1000000015047466219876688855040.0f;\n        }\n        _6388 = _6401;\n    }\n    float _6413 = tx;\n    float _6416 = (_6413 > 0.0f) ? _6413 : 1000000015047466219876688855040.0f;\n    tx = _6416;\n    float _6417 = ty;\n    float _6420 = (_6417 > 0.0f) ? _6417 : 1000000015047466219876688855040.0f;\n    ty = _6420;\n    float _6430 = min(_6416, min(_6420, (_6388 > 0.0f) ? _6388 : 1000000015047466219876688855040.0f));\n    if (_6430 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6446 = (fa_world_pos + (d * _6430)) - posw.xyz;\n    float3 _6451;\n    if (dot(_6446, _6446) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6451 = normalize(_6446);\n    }\n    else\n    {\n        _6451 = d;\n    }\n    return _6451;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6127;\n    if (lv == 0)\n    {\n        _6127 = 0.0f;\n    }\n    else\n    {\n        _6127 = res + 2.0f;\n    }\n    float _6137;\n    if (lv == 0)\n    {\n        _6137 = 0.0f;\n    }\n    else\n    {\n        _6137 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6127, _6137)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6183;\n    if (res > 64.5f)\n    {\n        _6183 = 5.0f;\n    }\n    else\n    {\n        _6183 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6198 = clamp(rough, 0.0f, 1.0f) * (_6183 - 1.0f);\n    int _6205 = int(min(floor(_6198), _6183 - 2.0f));\n    float _6210 = _6198 - float(_6205);\n    float3 param = d;\n    float2 _6214 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6205;\n    float2 param_4 = _6214;\n    float3 _6224 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6210 < 0.00200000009499490261077880859375f)\n    {\n        return _6224;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6205 + 1;\n    float2 param_8 = _6214;\n    return lerp(_6224, fa_probe_level(param_5, param_6, param_7, param_8), _6210.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6477 = (1.0f - _874_fa_rpa_tile.w) - _874_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6481 = _6477 > 0.0005000000237487256526947021484375f;\n    bool _6487;\n    if (_6481)\n    {\n        _6487 = _874_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6487 = _6481;\n    }\n    if (_6487)\n    {\n        float _6493 = rough * rough;\n        float _6522 = 0.60000002384185791015625f * _6493;\n        outc = lerp(lerp(_874_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_874_fa_env_horizon.xyz, _874_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6493)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6522, 0.0500000007450580596923828125f + _6522, d.y).xxx), ((_874_fa_env_sky.xyz + _874_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6493 * 0.60000002384185791015625f).xxx) * _6477;\n    }\n    float4 _6586;\n    float4 _6607;\n    float4 _6621;\n    float4 _6635;\n    float4 _6649;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _874_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6477;\n        bool _6576;\n        if (_6481)\n        {\n            _6576 = _874_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6576 = _6481;\n        }\n        bool run = _6576;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6586 = _874_fa_rpa_tile;\n            }\n            else\n            {\n                _6586 = _874_fa_rpb_tile;\n            }\n            origin = _6586.xy;\n            res = _6586.z;\n            wgt = _6586.w;\n            run = _6586.w > 0.0f;\n            if (t == 1)\n            {\n                _6607 = _874_fa_rpa_pos;\n            }\n            else\n            {\n                _6607 = _874_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6621 = _874_fa_rpa_bx;\n            }\n            else\n            {\n                _6621 = _874_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6635 = _874_fa_rpa_by;\n            }\n            else\n            {\n                _6635 = _874_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6649 = _874_fa_rpa_bz;\n            }\n            else\n            {\n                _6649 = _874_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6607;\n                float4 param_2 = _6621;\n                float4 param_3 = _6635;\n                float4 param_4 = _6649;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7414 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7414, _7414) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7414), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7442;\n            if (L.aniso >= 0.0f)\n            {\n                _7442 = L.b;\n            }\n            else\n            {\n                _7442 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7442, v), _7442), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7473 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7473.x) + (L.f90.xxx * _7473.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7543 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7543.x) + _7543.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_874_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_874_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8410 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8414 = fa_xm_origin(param_1);\n    float2 _8420 = (uv * _8410) - 0.5f.xx;\n    float2 _8423 = frac(_8420);\n    float2 _8426 = floor(_8420);\n    float2 param_2 = _8410;\n    float2 param_3 = _8414;\n    float2 param_4 = _8426;\n    float2 param_5 = _8410;\n    float2 param_6 = _8414;\n    float2 param_7 = _8426 + float2(1.0f, 0.0f);\n    float2 param_8 = _8410;\n    float2 param_9 = _8414;\n    float2 param_10 = _8426 + float2(0.0f, 1.0f);\n    float2 param_11 = _8410;\n    float2 param_12 = _8414;\n    float2 param_13 = _8426 + 1.0f.xx;\n    float3 _8468 = _8423.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8468), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8468), _8423.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _8487 = max(_874_fa_tr_b.w - 1.0f, 0.0f);\n    float _8491 = clamp(lod, 0.0f, _8487);\n    int _8495 = int(floor(_8491));\n    int param = _8495;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _8505 = float(_8495);\n    float _8506 = _8491 - _8505;\n    bool _8508 = _8506 > 0.001000000047497451305389404296875f;\n    bool _8515;\n    if (_8508)\n    {\n        _8515 = _8505 < _8487;\n    }\n    else\n    {\n        _8515 = _8508;\n    }\n    if (_8515)\n    {\n        int param_2 = _8495 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8506.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8541 = fa_env_brdf(param, param_1);\n    float3 _8565 = ((1.0f.xxx - clamp((f0 * _8541.x) + (f90.xxx * _8541.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8565;\n    float _8571 = max(s.thickness, 0.0f);\n    bool _8576 = _8571 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8576)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8571);\n    }\n    bool _8601 = _874_fa_tr_a.w > 1.5f;\n    bool _8607;\n    if (_8601)\n    {\n        _8607 = _874_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8607 = _8601;\n    }\n    bool _8614;\n    if (!_8607)\n    {\n        _8614 = _874_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8614 = _8607;\n    }\n    if (_8614)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8629 = float4(fa_world_pos, 1.0f);\n    float _8634 = dot(_874_fa_ct_vpw, _8629);\n    float2 uv0 = 0.5f.xx;\n    if (_8634 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8652 = float2(dot(_874_fa_ct_vpx, _8629), dot(_874_fa_ct_vpy, _8629)) / _8634.xx;\n        float _8660;\n        if (_874_fa_ct_a.y > 0.5f)\n        {\n            _8660 = (_8652.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8660 = 0.5f - (_8652.y * 0.5f);\n        }\n        uv0 = float2((_8652.x * 0.5f) + 0.5f, _8660);\n    }\n    if (_874_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8681 = fa_xm_size(param_2);\n        float2 _8689 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8681);\n        if (fa_screen_tex.Load(int3(int2(_8689), 0)).w > 0.5f)\n        {\n            int _8709 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8731 = abs(dx) > _8709;\n                    bool _8739;\n                    if (!_8731)\n                    {\n                        _8739 = abs(dy) > _8709;\n                    }\n                    else\n                    {\n                        _8739 = _8731;\n                    }\n                    if (_8739)\n                    {\n                        continue;\n                    }\n                    float4 _8760 = fa_screen_tex.Load(int3(int2(clamp(_8689 + float2(float(dx), float(dy)), 0.0f.xx, _8681 - 1.0f.xx)), 0));\n                    if (_8760.w > 0.5f)\n                    {\n                        acc += _8760.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8565 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8576)\n    {\n        float4 _8808 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8571), 1.0f);\n        float _8813 = dot(_874_fa_ct_vpw, _8808);\n        uv = 0.5f.xx;\n        if (_8813 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8830 = float2(dot(_874_fa_ct_vpx, _8808), dot(_874_fa_ct_vpy, _8808)) / _8813.xx;\n            float _8838;\n            if (_874_fa_ct_a.y > 0.5f)\n            {\n                _8838 = (_8830.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8838 = 0.5f - (_8830.y * 0.5f);\n            }\n            uv = float2((_8830.x * 0.5f) + 0.5f, _8838);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_874_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2571_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2571_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4854 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4857;\n            if (_4854 == 0)\n            {\n                _4857 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4865;\n                if (_4854 == 1)\n                {\n                    _4865 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4873;\n                    if (_4854 == 2)\n                    {\n                        _4873 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4881;\n                        if (_4854 == 3)\n                        {\n                            _4881 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4891 = (_4854 == 4).xxx;\n                            _4881 = float3(_4891.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4891.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4891.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4873 = _4881;\n                    }\n                    _4865 = _4873;\n                }\n                _4857 = _4865;\n            }\n            paint = lerp(_4857, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _4913 = int(_2571_fa_shadow_cfg.x + 0.5f);\n    float _4923 = dot(world - _2571_fa_shadow_eye.xyz, _2571_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _4926 = _4913 > 0;\n    bool _4935;\n    if (_4926)\n    {\n        int param = _4913 - 1;\n        _4935 = _4923 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4935 = _4926;\n    }\n    if (_4935)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _4939 = _4913 > 1;\n        bool _4946;\n        if (_4939)\n        {\n            _4946 = _4923 > _2571_fa_shadow_split.x;\n        }\n        else\n        {\n            _4946 = _4939;\n        }\n        if (_4946)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _4950 = _4913 > 2;\n        bool _4957;\n        if (_4950)\n        {\n            _4957 = _4923 > _2571_fa_shadow_split.y;\n        }\n        else\n        {\n            _4957 = _4950;\n        }\n        if (_4957)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _4961 = _4913 > 3;\n        bool _4968;\n        if (_4961)\n        {\n            _4968 = _4923 > _2571_fa_shadow_split.z;\n        }\n        else\n        {\n            _4968 = _4961;\n        }\n        if (_4968)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10263 = int2(frag) & int2(3, 3);\n    int _10266 = _10263.x;\n    int _10269 = _10263.y;\n    int _10270 = _10269 & 1;\n    int _10283 = _10269 >> 1;\n    return (float((4 * ((2 * ((_10266 & 1) ^ _10270)) + _10270)) + ((2 * ((_10266 >> 1) ^ _10283)) + _10283)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10306 = _874_fa_retro.z > 0.5f;\n    if (_10306)\n    {\n        float3 param = c;\n        float3 _10311 = fa_linear_to_srgb(param);\n        c = _10311;\n    }\n    float _10316 = exp2(_874_fa_retro.x) - 1.0f;\n    float _10321;\n    if (_874_fa_retro.y > 0.5f)\n    {\n        float _10331;\n        if (gl_FragCoord.x >= _874_fa_stereo_px.x)\n        {\n            _10331 = _874_fa_stereo_px.x;\n        }\n        else\n        {\n            _10331 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10331, 0.0f);\n        _10321 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10321 = 0.5f;\n    }\n    c = floor((c * _10316) + _10321.xxx) / _10316.xxx;\n    if (_10306)\n    {\n        float3 param_2 = c;\n        float3 _10361 = fa_srgb_to_linear(param_2);\n        c = _10361;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _13110 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13110 = -_13110;\n    }\n    float2 param = fa_uv;\n    float2 _12175 = fa_retro_uv(param);\n    bool _12182 = _874_fa_stereo_px.x > 0.0f;\n    bool _12190;\n    if (_12182)\n    {\n        _12190 = gl_FragCoord.x >= _874_fa_stereo_px.x;\n    }\n    else\n    {\n        _12190 = _12182;\n    }\n    float4 _12191;\n    if (_12190)\n    {\n        _12191 = _874_fa_camera_pos_r;\n    }\n    else\n    {\n        _12191 = _874_fa_camera_pos;\n    }\n    float3 _12203 = normalize(_12191.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _13123 = { fa_world_pos, _13110, fa_world_tangent, _12175, fa_vertex_color, _12203, gl_FrontFacing };\n    SurfaceInput param_2 = _13123;\n    Surface _12211 = fa_standard_surface(param_2);\n    float3 _13141 = _12211.albedo;\n    float _13142 = _12211.alpha;\n    float3 _13143 = _12211.normal;\n    float _13144 = _12211.metallic;\n    float _13145 = _12211.roughness;\n    float _13146 = _12211.occlusion;\n    float3 _13147 = _12211.emission;\n    float _13148 = _12211.clearcoat;\n    float _13149 = _12211.clearcoat_roughness;\n    float3 _13150 = _12211.sheen_color;\n    float _13151 = _12211.sheen_roughness;\n    float _13152 = _12211.anisotropy;\n    float _13153 = _12211.anisotropy_rotation;\n    float _13154 = _12211.specular;\n    float _13155 = _12211.ior;\n    float3 _13156 = _12211.specular_color;\n    float _13157 = _12211.transmission;\n    float _13158 = _12211.thickness;\n    float3 _13159 = _12211.attenuation_color;\n    float _13160 = _12211.attenuation_distance;\n    float _13161 = _12211.hair;\n    float _13162 = _12211.hair_shift;\n    float _13163 = _12211.hair_secondary_shift;\n    float3 _13164 = _12211.hair_secondary_color;\n    float _13165 = _12211.hair_wrap;\n    float2 _13166 = _12211.hair_flow;\n    SurfaceInput _13131 = { fa_world_pos, _13110, fa_world_tangent, _12175, fa_vertex_color, _12203, gl_FrontFacing };\n    SurfaceInput param_3 = _13131;\n    Surface param_4 = _12211;\n    surface(param_3, param_4);\n    _13141 = param_4.albedo;\n    _13142 = param_4.alpha;\n    _13143 = param_4.normal;\n    _13144 = param_4.metallic;\n    _13145 = param_4.roughness;\n    _13146 = param_4.occlusion;\n    _13147 = param_4.emission;\n    _13148 = param_4.clearcoat;\n    _13149 = param_4.clearcoat_roughness;\n    _13150 = param_4.sheen_color;\n    _13151 = param_4.sheen_roughness;\n    _13152 = param_4.anisotropy;\n    _13153 = param_4.anisotropy_rotation;\n    _13154 = param_4.specular;\n    _13155 = param_4.ior;\n    _13156 = param_4.specular_color;\n    _13157 = param_4.transmission;\n    _13158 = param_4.thickness;\n    _13159 = param_4.attenuation_color;\n    _13160 = param_4.attenuation_distance;\n    _13161 = param_4.hair;\n    _13162 = param_4.hair_shift;\n    _13163 = param_4.hair_secondary_shift;\n    _13164 = param_4.hair_secondary_color;\n    _13165 = param_4.hair_wrap;\n    _13166 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _13110;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13141 = param_7;\n    _13143 = param_8;\n    if (_874_fa_emissive.w < 0.5f)\n    {\n        Surface _13272 = { _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164, _13165, _13166 };\n        Surface param_9 = _13272;\n        float3 param_10 = _13110;\n        fa_apply_weather(param_9, param_10);\n        _13141 = param_9.albedo;\n        _13142 = param_9.alpha;\n        _13143 = param_9.normal;\n        _13144 = param_9.metallic;\n        _13145 = param_9.roughness;\n        _13146 = param_9.occlusion;\n        _13147 = param_9.emission;\n        _13148 = param_9.clearcoat;\n        _13149 = param_9.clearcoat_roughness;\n        _13150 = param_9.sheen_color;\n        _13151 = param_9.sheen_roughness;\n        _13152 = param_9.anisotropy;\n        _13153 = param_9.anisotropy_rotation;\n        _13154 = param_9.specular;\n        _13155 = param_9.ior;\n        _13156 = param_9.specular_color;\n        _13157 = param_9.transmission;\n        _13158 = param_9.thickness;\n        _13159 = param_9.attenuation_color;\n        _13160 = param_9.attenuation_distance;\n        _13161 = param_9.hair;\n        _13162 = param_9.hair_shift;\n        _13163 = param_9.hair_secondary_shift;\n        _13164 = param_9.hair_secondary_color;\n        _13165 = param_9.hair_wrap;\n        _13166 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_874_fa_emissive.w > 0.5f)\n    {\n        result = _13141;\n    }\n    else\n    {\n        float3 _12263 = normalize(_13143);\n        float _12270 = clamp(_13144, 0.0f, 1.0f);\n        float _12274 = clamp(_13145, 0.0500000007450580596923828125f, 1.0f);\n        float _12278 = _12274 * _12274;\n        float _12282 = _12278 * _12278;\n        float _12287 = max(dot(_12263, _12203), 9.9999997473787516355514526367188e-05f);\n        float _12293 = 1.0f - _12270;\n        float _12294 = clamp(_13157, 0.0f, 1.0f) * _12293;\n        float3 _12303 = (_13141 * _12293) * (1.0f - _12294);\n        float3 _12310 = lerp(0.039999999105930328369140625f.xxx, _13141, _12270.xxx);\n        float3 f0 = _12310;\n        SurfaceInput _13139 = { fa_world_pos, _13110, fa_world_tangent, _12175, fa_vertex_color, _12203, gl_FrontFacing };\n        SurfaceInput param_11 = _13139;\n        Surface _13325 = { _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164, _13165, _13166 };\n        Surface param_12 = _13325;\n        float3 param_13 = _12263;\n        float3 param_14 = _12203;\n        float param_15 = _12270;\n        float param_16 = _12274;\n        float3 param_17 = _12310;\n        FaLayers _12326 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _12263;\n        float3 lit = (fa_indirect_diffuse(param_18) * _12303) * _13146;\n        if (_12326.on)\n        {\n            lit *= _12326.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_874_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _12424;\n        float _12495;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _12367 = fa_cl_light(param_19);\n            int param_20 = _12367;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            bool _12381 = (_874_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _12388;\n            if (_12381)\n            {\n                int param_21 = _12367;\n                _12388 = !fa_light_looped(param_21);\n            }\n            else\n            {\n                _12388 = _12381;\n            }\n            if (_12388)\n            {\n                continue;\n            }\n            float3 sgn = _13110;\n            bool _12397 = _874_fa_leaf_a.x > 0.0f;\n            bool _12404;\n            if (_12397)\n            {\n                int param_22 = _12367;\n                _12404 = fa_light_type(param_22) < 2.5f;\n            }\n            else\n            {\n                _12404 = _12397;\n            }\n            if (_12404)\n            {\n                int param_23 = _12367;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _13110;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            bool _12423;\n            if (_12326.on)\n            {\n                _12423 = _12326.coat > 0.0f;\n            }\n            else\n            {\n                _12423 = _12326.on;\n            }\n            if (_12423)\n            {\n                _12424 = _12326.nc;\n            }\n            else\n            {\n                _12424 = _12263;\n            }\n            bool _12444;\n            if (!_12397)\n            {\n                _12444 = _12326.on && _12326.hair_on;\n            }\n            else\n            {\n                _12444 = _12397;\n            }\n            int param_26 = _12367;\n            float3 param_27 = fa_world_pos;\n            float3 param_28 = sgn;\n            float3 param_29 = _12263;\n            float3 param_30 = _12424;\n            bool param_31 = _12444;\n            LightSample _12459 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31);\n            float _12466 = dot(_12263, _12459.direction);\n            float _12467 = max(_12466, 0.0f);\n            float _12473 = _12459.attenuation * _12459.shadow;\n            float3 _12478 = normalize(_12459.direction + _12203);\n            float _12483 = max(dot(_12263, _12478), 0.0f);\n            float _12488 = max(dot(_12203, _12478), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_12326.on)\n                {\n                    _12495 = _12326.f90;\n                }\n                else\n                {\n                    _12495 = 1.0f;\n                }\n                int param_32 = _12367;\n                float3 param_33 = fa_world_pos;\n                float3 param_34 = _12263;\n                float3 param_35 = _12203;\n                float3 param_36 = _12303;\n                float3 param_37 = f0;\n                float param_38 = _12495;\n                float param_39 = _12274;\n                float param_40 = _12287;\n                float param_41 = _12473;\n                float3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                if (_12326.on)\n                {\n                    FaLayers param_42 = _12326;\n                    float3 param_43 = area;\n                    int param_44 = _12367;\n                    float3 param_45 = _12263;\n                    float3 param_46 = _12203;\n                    float3 param_47 = _12459.direction;\n                    float param_48 = _12287;\n                    float param_49 = _12473;\n                    area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_12326.on)\n                {\n                    FaLayers param_50 = _12326;\n                    float3 param_51 = _12303;\n                    float3 param_52 = f0;\n                    float3 param_53 = _12263;\n                    float3 param_54 = _12203;\n                    float3 param_55 = _12459.direction;\n                    float3 param_56 = _12478;\n                    float param_57 = _12467;\n                    float param_58 = _12287;\n                    float param_59 = _12483;\n                    float param_60 = _12488;\n                    float param_61 = _12278;\n                    float param_62 = _12282;\n                    int param_63 = _12367;\n                    lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63) * fa_light_tint) * _12473));\n                }\n                else\n                {\n                    float _12599 = ((_12483 * _12483) * (_12282 - 1.0f)) + 1.0f;\n                    int param_64 = _12367;\n                    lit += (((_12303 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _12488, 5.0f))) * (((_12282 / ((3.1415927410125732421875f * _12599) * _12599)) * (0.5f / max(lerp((2.0f * _12467) * _12287, _12467 + _12287, _12278), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _12467))) * (fa_light_rgb(param_64) * fa_light_tint)) * (_12467 * _12473));\n                }\n            }\n            if (_12397 && (!fa_light_is_area))\n            {\n                float _12667 = clamp(-_12466, 0.0f, 1.0f);\n                if (_12667 > 0.0f)\n                {\n                    int param_65 = _12367;\n                    lit += (((_12303 * _874_fa_leaf_b.xyz) * (fa_light_rgb(param_65) * fa_light_tint)) * (((_12473 * _12667) * pow(clamp(dot(_12203, -_12459.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _874_fa_leaf_a.y)) * _874_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_874_fa_gi_px.z > 0.5f)\n        {\n            float3 param_66 = fa_world_pos;\n            float3 param_67 = _12303;\n            float3 param_68 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _12719 = fa_rt_many(param_66, param_67, param_68);\n            lit += _12719;\n        }\n        FaLayers param_69 = _12326;\n        float3 param_70 = _12263;\n        float3 param_71 = _12203;\n        float3 param_72 = f0;\n        float param_73 = _12274;\n        float param_74 = _13146;\n        lit += fa_layers_ibl(param_69, param_70, param_71, param_72, param_73, param_74);\n        if (_12294 > 0.0f)\n        {\n            float _12744;\n            if (_12326.on)\n            {\n                _12744 = _12326.f90;\n            }\n            else\n            {\n                _12744 = 1.0f;\n            }\n            float _12752;\n            if (_12326.on)\n            {\n                _12752 = _12326.base_scale;\n            }\n            else\n            {\n                _12752 = 1.0f;\n            }\n            Surface _13352 = { _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164, _13165, _13166 };\n            Surface param_75 = _13352;\n            float3 param_76 = _12263;\n            float3 param_77 = _12203;\n            float param_78 = _12274;\n            float3 param_79 = f0;\n            float param_80 = _12744;\n            float param_81 = _12752;\n            float param_82 = _12294;\n            float param_83 = fa_tr_blend;\n            float3 _12776 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _12776;\n        }\n        result = lit;\n    }\n    float3 _12783 = result;\n    float3 _12784 = _12783 + _13147;\n    result = _12784;\n    float3 param_84 = _12784;\n    float3 param_85 = fa_world_pos;\n    result = fa_shadow_debug(param_84, param_85);\n    bool _12793 = _874_fa_fog.w > 0.0f;\n    bool _12800;\n    if (!_12793)\n    {\n        _12800 = _874_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _12800 = _12793;\n    }\n    if (_12800)\n    {\n        bool _12816;\n        if (_12182)\n        {\n            _12816 = gl_FragCoord.x >= _874_fa_stereo_px.x;\n        }\n        else\n        {\n            _12816 = _12182;\n        }\n        float4 _12817;\n        if (_12816)\n        {\n            _12817 = _874_fa_camera_pos_r;\n        }\n        else\n        {\n            _12817 = _874_fa_camera_pos;\n        }\n        float3 _12827 = fa_world_pos - _12817.xyz;\n        float _12833 = dot(_12827, _874_fa_fog_c.xyz);\n        bool _12837 = _874_fa_fog_c.w > 0.5f;\n        float _12838;\n        if (_12837)\n        {\n            _12838 = _12833;\n        }\n        else\n        {\n            _12838 = length(_12827);\n        }\n        float _12850 = _12838 - _874_fa_fog_b.x;\n        if (_12850 > 0.0f)\n        {\n            float _12859 = _874_fa_fog.w * _12850;\n            float tau = _12859 * _12859;\n            if (_874_fa_fog_b.y > 0.0f)\n            {\n                float _12875;\n                if (_12837)\n                {\n                    _12875 = fa_world_pos.y - (_874_fa_fog_c.y * _12833);\n                }\n                else\n                {\n                    bool _12895;\n                    if (_12182)\n                    {\n                        _12895 = gl_FragCoord.x >= _874_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _12895 = _12182;\n                    }\n                    float4 _12896;\n                    if (_12895)\n                    {\n                        _12896 = _874_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _12896 = _874_fa_camera_pos;\n                    }\n                    _12875 = _12896.y;\n                }\n                float _12915 = lerp(_12875, fa_world_pos.y, clamp(_874_fa_fog_b.x / _12838, 0.0f, 1.0f));\n                float _12919 = fa_world_pos.y - _12915;\n                float _12924 = _12915 - _874_fa_fog_b.z;\n                float _12929 = fa_world_pos.y - _874_fa_fog_b.z;\n                bool _12932 = _12924 <= 0.0f;\n                bool _12933 = !_12932;\n                bool _12939;\n                if (_12933)\n                {\n                    _12939 = _874_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12939 = _12932;\n                }\n                float _12940;\n                if (_12939)\n                {\n                    _12940 = _874_fa_fog_b.y;\n                }\n                else\n                {\n                    _12940 = _874_fa_fog_b.y * exp(-min(_874_fa_fog_b.w * _12924, 80.0f));\n                }\n                bool _12967;\n                if (_12933)\n                {\n                    _12967 = _874_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _12967 = _12932;\n                }\n                float _12968;\n                if (_12967)\n                {\n                    _12968 = _874_fa_fog_b.y * _12924;\n                }\n                else\n                {\n                    _12968 = (_874_fa_fog_b.y * (1.0f - exp(-min(_874_fa_fog_b.w * _12924, 80.0f)))) / _874_fa_fog_b.w;\n                }\n                bool _12993 = _12929 <= 0.0f;\n                bool _13000;\n                if (!_12993)\n                {\n                    _13000 = _874_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _13000 = _12993;\n                }\n                float _13001;\n                if (_13000)\n                {\n                    _13001 = _874_fa_fog_b.y * _12929;\n                }\n                else\n                {\n                    _13001 = (_874_fa_fog_b.y * (1.0f - exp(-min(_874_fa_fog_b.w * _12929, 80.0f)))) / _874_fa_fog_b.w;\n                }\n                float _13028;\n                if (abs(_12919) < 0.001000000047497451305389404296875f)\n                {\n                    _13028 = _12940;\n                }\n                else\n                {\n                    _13028 = (_13001 - _12968) / _12919;\n                }\n                tau += (_12850 * max(_13028, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_874_fa_retro.w > 0.5f)\n            {\n                f = clamp((_12838 - _874_fa_retro_b.x) / max(_874_fa_retro_b.y - _874_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _874_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _13081 = 1.0f - fa_tr_blend;\n        result /= _13081.xxx;\n        _13142 *= _13081;\n    }\n    if (_874_fa_retro.x > 0.0f)\n    {\n        float3 param_86 = result;\n        float3 _13098 = fa_retro_depth(param_86);\n        result = _13098;\n    }\n    fa_frag_color = float4(result, _13142);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_874",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2571",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_874",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2571",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_874",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2571",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_874",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2571",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _83_fa_view_proj : packoffset(c0);\n    row_major float4x4 _83_fa_light_vp : packoffset(c4);\n    float4 _83_fa_uv_scale : packoffset(c8);\n    float4 _83_fa_time : packoffset(c9);\n    float4 _83_fa_lm_so : packoffset(c10);\n    float4 _83_fa_retro : packoffset(c11);\n    float4 _83_fa_weather : packoffset(c12);\n    float4 _83_fa_weather2 : packoffset(c13);\n    float4 _83_fa_wind_a : packoffset(c14);\n    float4 _83_fa_wind_b : packoffset(c15);\n    row_major float4x4 _83_fa_view_proj_r : packoffset(c16);\n    float4 _83_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _383_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _383_fa_vel_prev_vp : packoffset(c4);\n    float4 _383_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float2 fa_attr_uv1;\nstatic float4 fa_attr_color1;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float2 fa_attr_uv1 : TEXCOORD9;\n    float4 fa_attr_color1 : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic float4 vertex_color1;\nstatic float2 vertex_uv1;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nfloat4 fa_time_now()\n{\n    return _83_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _657 = { mul(float4(position, 1.0f), model).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * _83_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _657;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _92 = _83_fa_stereo.x > 0.5f;\n    bool _102;\n    if (_92)\n    {\n        _102 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83_fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83_fa_view_proj;\n    }\n    return _104;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _83_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83_fa_retro.x * _83_fa_retro.y, _83_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_83_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _387;\n    if (has_prev)\n    {\n        _387 = _383_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _387 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _402 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _658 = _402.world_pos;\n    float2 _661 = _402.uv;\n    VertexData param_6 = _402;\n    vertex(param_6);\n    _658 = param_6.world_pos;\n    _661 = param_6.uv;\n    float4 _416 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _434 = mul(_416, fa_view_proj_eye());\n    float4 clip = _434;\n    float4 param_7 = _434;\n    float4 _440 = fa_retro_snap(param_7);\n    clip = _440;\n    float2 param_8 = _661;\n    float4 param_9 = _440;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_658, 1.0f), _83_fa_light_vp).z;\n    fa_pre_r0 = float3(_83_fa_light_vp[0].x, _83_fa_light_vp[1].x, _83_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83_fa_light_vp[0].y, _83_fa_light_vp[1].y, _83_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83_fa_light_vp[0].z, _83_fa_light_vp[1].z, _83_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_387)\n    {\n        fa_vtime.x = _383_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_416, _383_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _383_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_attr_uv1 = stage_input.fa_attr_uv1;\n    fa_attr_color1 = stage_input.fa_attr_color1;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _213_fa_camera_pos : packoffset(c0);\n    float4 _213_fa_ambient : packoffset(c1);\n    float4 _213_fa_base_color : packoffset(c2);\n    float4 _213_fa_emissive : packoffset(c3);\n    float4 _213_fa_model_emissive : packoffset(c4);\n    float4 _213_fa_pbr : packoffset(c5);\n    float4 _213_fa_maps : packoffset(c6);\n    float4 _213_fa_fog : packoffset(c7);\n    float4 _213_fa_fog_b : packoffset(c8);\n    float4 _213_fa_fog_c : packoffset(c9);\n    float4 _213_fa_counts : packoffset(c10);\n    float4 _213_fa_env_sky : packoffset(c11);\n    float4 _213_fa_env_horizon : packoffset(c12);\n    float4 _213_fa_time : packoffset(c13);\n    float4 _213_fa_cl_vpx : packoffset(c14);\n    float4 _213_fa_cl_vpy : packoffset(c15);\n    float4 _213_fa_cl_vpw : packoffset(c16);\n    float4 _213_fa_cl_fwd : packoffset(c17);\n    float4 _213_fa_cl_grid : packoffset(c18);\n    float4 _213_fa_cl_info : packoffset(c19);\n    float4 _213_fa_layers_a : packoffset(c20);\n    float4 _213_fa_layers_b : packoffset(c21);\n    float4 _213_fa_layers_c : packoffset(c22);\n    float4 _213_fa_layers_d : packoffset(c23);\n    float4 _213_fa_ct_a : packoffset(c24);\n    float4 _213_fa_ct_b : packoffset(c25);\n    float4 _213_fa_ct_vpx : packoffset(c26);\n    float4 _213_fa_ct_vpy : packoffset(c27);\n    float4 _213_fa_ct_vpw : packoffset(c28);\n    float4 _213_fa_ct_fwd : packoffset(c29);\n    float4 _213_fa_tr_a : packoffset(c30);\n    float4 _213_fa_tr_b : packoffset(c31);\n    float4 _213_fa_probe_sh[9] : packoffset(c32);\n    float4 _213_fa_atlas : packoffset(c41);\n    float4 _213_fa_rpa_tile : packoffset(c42);\n    float4 _213_fa_rpa_pos : packoffset(c43);\n    float4 _213_fa_rpa_bx : packoffset(c44);\n    float4 _213_fa_rpa_by : packoffset(c45);\n    float4 _213_fa_rpa_bz : packoffset(c46);\n    float4 _213_fa_rpb_tile : packoffset(c47);\n    float4 _213_fa_rpb_pos : packoffset(c48);\n    float4 _213_fa_rpb_bx : packoffset(c49);\n    float4 _213_fa_rpb_by : packoffset(c50);\n    float4 _213_fa_rpb_bz : packoffset(c51);\n    float4 _213_fa_gi : packoffset(c52);\n    float4 _213_fa_gi_px : packoffset(c53);\n    float4 _213_fa_retro : packoffset(c54);\n    float4 _213_fa_retro_b : packoffset(c55);\n    float4 _213_fa_layers_e : packoffset(c56);\n    float4 _213_fa_layers_f : packoffset(c57);\n    float4 _213_fa_leaf_a : packoffset(c58);\n    float4 _213_fa_leaf_b : packoffset(c59);\n    float4 _213_fa_weather : packoffset(c60);\n    float4 _213_fa_weather2 : packoffset(c61);\n    float4 _213_fa_weather3 : packoffset(c62);\n    float4 _213_fa_weather4 : packoffset(c63);\n    float4 _213_fa_camera_pos_r : packoffset(c64);\n    float4 _213_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _219;\n    if (_213_fa_retro_b.z > 0.5f)\n    {\n        _219 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _219 = uv;\n    }\n    return _219;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _196 = fa_linear_to_srgb(param);\n        c = _196;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _205 = fa_srgb_to_linear(param_1);\n            c = _205;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w);\n    float param = _213_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _271 = fa_tex_fix(param_2, param_3);\n    float4 _981 = base_t;\n    _981.x = _271.x;\n    _981.y = _271.y;\n    _981.z = _271.z;\n    base_t = _981;\n    float4 _286 = (_981 * _213_fa_base_color) * i.vertex_color;\n    float3 _924 = i.world_normal;\n    float2 _947 = 0.0f.xx;\n    if (_213_fa_maps.z > 0.5f)\n    {\n        float param_4 = _213_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _325 = fa_tex_fix(param_6, param_7);\n        float3 m = (_325 * 2.0f) - 1.0f.xxx;\n        bool _332 = _213_fa_layers_f.w > 0.5f;\n        bool _339;\n        if (_332)\n        {\n            _339 = _213_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _339 = _332;\n        }\n        if (_339)\n        {\n            _947 = m.xy;\n        }\n        else\n        {\n            float3 _348 = m;\n            float2 _350 = _348.xy * _213_fa_maps.x;\n            float3 _989 = _348;\n            _989.x = _350.x;\n            _989.y = _350.y;\n            m = _989;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _989;\n            _924 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w);\n    float param_10 = _213_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _381 = fa_tex_fix(param_12, param_13);\n    float4 _992 = mrt;\n    _992.x = _381.x;\n    _992.y = _381.y;\n    _992.z = _381.z;\n    mrt = _992;\n    float4 _413 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w);\n    float param_14 = _213_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _413.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _425 = fa_tex_fix(param_16, param_17);\n    float param_18 = _213_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _213_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _457 = fa_tex_fix(param_20, param_21);\n    float _929 = _213_fa_layers_a.x;\n    float _930 = _213_fa_layers_a.y;\n    float _933 = _213_fa_layers_a.z;\n    float _932 = _213_fa_layers_b.w;\n    float _935 = _213_fa_layers_c.x;\n    if (_213_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_213_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _929 *= _425.y;\n            _930 *= _425.z;\n            _932 *= _413.w;\n        }\n        if (_213_fa_layers_c.z > 1.5f)\n        {\n            _933 *= mrt.x;\n            _935 *= mrt.w;\n        }\n    }\n    Surface _974 = { _286.xyz, _286.w, _924, clamp(_213_fa_pbr.x * _381.z, 0.0f, 1.0f), clamp(_213_fa_pbr.y * _381.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_213_fa_maps.y * (_425.x - 1.0f)), _213_fa_emissive.xyz + (_213_fa_model_emissive.xyz * _457), _929, _930, _213_fa_layers_b.xyz, _932, _933, _213_fa_layers_a.w, _935, _213_fa_layers_c.y, _213_fa_layers_d.xyz, _213_fa_tr_a.x, _213_fa_tr_a.y, _213_fa_tr_b.xyz, _213_fa_tr_a.z, _213_fa_layers_e.x, _213_fa_layers_e.y, _213_fa_layers_e.z, _213_fa_layers_f.xyz, _213_fa_layers_e.w, _947 };\n    return _974;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0f));\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _795 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _795 = -_795;\n    }\n    float2 param = fa_uv;\n    float2 _627 = fa_retro_uv(param);\n    bool _635 = _213_fa_stereo_px.x > 0.0f;\n    bool _643;\n    if (_635)\n    {\n        _643 = gl_FragCoord.x >= _213_fa_stereo_px.x;\n    }\n    else\n    {\n        _643 = _635;\n    }\n    float4 _644;\n    if (_643)\n    {\n        _644 = _213_fa_camera_pos_r;\n    }\n    else\n    {\n        _644 = _213_fa_camera_pos;\n    }\n    float3 _657 = normalize(_644.xyz - fa_world_pos);\n    SurfaceInput _808 = { fa_world_pos, _795, fa_world_tangent, _627, fa_vertex_color, _657, gl_FrontFacing };\n    SurfaceInput param_1 = _808;\n    SurfaceInput _816 = { fa_world_pos, _795, fa_world_tangent, _627, fa_vertex_color, _657, gl_FrontFacing };\n    SurfaceInput param_2 = _816;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _672 = normalize(param_3.normal);\n    float3 _687 = normalize(float3(dot(fa_pre_r0, _672), dot(fa_pre_r1, _672), dot(fa_pre_r2, _672)));\n    float _699 = _687.z;\n    float2 e = _687.xy / ((abs(_687.x) + abs(_687.y)) + abs(_699)).xx;\n    if (_699 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _742 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _749;\n    if (_742)\n    {\n        _749 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _749 = _742;\n    }\n    if (_749)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_213",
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
