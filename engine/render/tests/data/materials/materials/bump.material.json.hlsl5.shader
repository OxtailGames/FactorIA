{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7484[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _1277_fa_camera_pos : packoffset(c0);\n    float4 _1277_fa_ambient : packoffset(c1);\n    float4 _1277_fa_base_color : packoffset(c2);\n    float4 _1277_fa_emissive : packoffset(c3);\n    float4 _1277_fa_model_emissive : packoffset(c4);\n    float4 _1277_fa_pbr : packoffset(c5);\n    float4 _1277_fa_maps : packoffset(c6);\n    float4 _1277_fa_fog : packoffset(c7);\n    float4 _1277_fa_fog_b : packoffset(c8);\n    float4 _1277_fa_fog_c : packoffset(c9);\n    float4 _1277_fa_counts : packoffset(c10);\n    float4 _1277_fa_env_sky : packoffset(c11);\n    float4 _1277_fa_env_horizon : packoffset(c12);\n    float4 _1277_fa_time : packoffset(c13);\n    float4 _1277_fa_cl_vpx : packoffset(c14);\n    float4 _1277_fa_cl_vpy : packoffset(c15);\n    float4 _1277_fa_cl_vpw : packoffset(c16);\n    float4 _1277_fa_cl_fwd : packoffset(c17);\n    float4 _1277_fa_cl_grid : packoffset(c18);\n    float4 _1277_fa_cl_info : packoffset(c19);\n    float4 _1277_fa_layers_a : packoffset(c20);\n    float4 _1277_fa_layers_b : packoffset(c21);\n    float4 _1277_fa_layers_c : packoffset(c22);\n    float4 _1277_fa_layers_d : packoffset(c23);\n    float4 _1277_fa_ct_a : packoffset(c24);\n    float4 _1277_fa_ct_b : packoffset(c25);\n    float4 _1277_fa_ct_vpx : packoffset(c26);\n    float4 _1277_fa_ct_vpy : packoffset(c27);\n    float4 _1277_fa_ct_vpw : packoffset(c28);\n    float4 _1277_fa_ct_fwd : packoffset(c29);\n    float4 _1277_fa_tr_a : packoffset(c30);\n    float4 _1277_fa_tr_b : packoffset(c31);\n    float4 _1277_fa_probe_sh[9] : packoffset(c32);\n    float4 _1277_fa_atlas : packoffset(c41);\n    float4 _1277_fa_rpa_tile : packoffset(c42);\n    float4 _1277_fa_rpa_pos : packoffset(c43);\n    float4 _1277_fa_rpa_bx : packoffset(c44);\n    float4 _1277_fa_rpa_by : packoffset(c45);\n    float4 _1277_fa_rpa_bz : packoffset(c46);\n    float4 _1277_fa_rpb_tile : packoffset(c47);\n    float4 _1277_fa_rpb_pos : packoffset(c48);\n    float4 _1277_fa_rpb_bx : packoffset(c49);\n    float4 _1277_fa_rpb_by : packoffset(c50);\n    float4 _1277_fa_rpb_bz : packoffset(c51);\n    float4 _1277_fa_gi : packoffset(c52);\n    float4 _1277_fa_gi_px : packoffset(c53);\n    float4 _1277_fa_pv : packoffset(c54);\n    float4 _1277_fa_retro : packoffset(c55);\n    float4 _1277_fa_retro_b : packoffset(c56);\n    float4 _1277_fa_layers_e : packoffset(c57);\n    float4 _1277_fa_layers_f : packoffset(c58);\n    float4 _1277_fa_leaf_a : packoffset(c59);\n    float4 _1277_fa_leaf_b : packoffset(c60);\n    float4 _1277_fa_weather : packoffset(c61);\n    float4 _1277_fa_weather2 : packoffset(c62);\n    float4 _1277_fa_vt[5] : packoffset(c63);\n    float4 _1277_fa_weather3 : packoffset(c68);\n    float4 _1277_fa_weather4 : packoffset(c69);\n    float4 _1277_fa_camera_pos_r : packoffset(c70);\n    float4 _1277_fa_stereo_px : packoffset(c71);\n    float4 _1277_fa_fg0 : packoffset(c72);\n    float4 _1277_fa_fg1 : packoffset(c73);\n    float4 _1277_fa_fg_rect : packoffset(c74);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _3088_fa_shadow_mat[4] : packoffset(c0);\n    float4 _3088_fa_shadow_rect[4] : packoffset(c16);\n    float4 _3088_fa_shadow_info[4] : packoffset(c20);\n    float4 _3088_fa_shadow_split : packoffset(c24);\n    float4 _3088_fa_shadow_cfg : packoffset(c25);\n    float4 _3088_fa_shadow_bias : packoffset(c26);\n    float4 _3088_fa_shadow_eye : packoffset(c27);\n    float4 _3088_fa_shadow_fwd : packoffset(c28);\n    float4 _3088_fa_shadow_lcfg : packoffset(c29);\n    float4 _3088_fa_vsm_win[12] : packoffset(c30);\n    float4 _3088_fa_vsm_ax : packoffset(c42);\n    float4 _3088_fa_vsm_ay : packoffset(c43);\n    float4 _3088_fa_vsm_az : packoffset(c44);\n    float4 _3088_fa_vsm_sel : packoffset(c45);\n    float4 _3088_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_screen_tex : register(t12);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_tex : register(t8);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> height : register(t6);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _11153;\n    if (_1277_fa_retro_b.z > 0.5f)\n    {\n        _11153 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11153 = uv;\n    }\n    return _11153;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _2351 = _1277_fa_cl_info.x < 0.0f;\n    bool _2358;\n    if (!_2351)\n    {\n        _2358 = _1277_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _2358 = _2351;\n    }\n    bool _2366;\n    if (!_2358)\n    {\n        _2366 = _1277_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _2366 = _2358;\n    }\n    bool _2373;\n    if (!_2366)\n    {\n        _2373 = _1277_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _2373 = _2366;\n    }\n    bool _2380;\n    if (!_2373)\n    {\n        _2380 = _1277_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _2380 = _2373;\n    }\n    if (_2380)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _2389 = float4(world_pos, 1.0f);\n    float _2395 = dot(_1277_fa_cl_vpw, _2389);\n    if (!(_2395 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _2417 = float2(dot(_1277_fa_cl_vpx, _2389), dot(_1277_fa_cl_vpy, _2389)) / _2395.xx;\n    int _2421 = int(_1277_fa_cl_grid.x);\n    int _2425 = int(_1277_fa_cl_grid.y);\n    int param = (int(_1277_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_1277_fa_cl_fwd.xyz, world_pos) + _1277_fa_cl_fwd.w, _1277_fa_cl_grid.w) / _1277_fa_cl_grid.w) * _1277_fa_cl_grid.z)), 0, int(_1277_fa_cl_info.y) - 1) * _2425) + clamp(int(floor(((_2417.y * 0.5f) + 0.5f) * _1277_fa_cl_grid.y)), 0, _2425 - 1)) * _2421)) + clamp(int(floor(((_2417.x * 0.5f) + 0.5f) * _1277_fa_cl_grid.x)), 0, _2421 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2501 = fa_cluster_texel(param);\n    return int2(int(_2501.x), int(_2501.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9466 = dot(_1277_fa_ct_fwd.xyz, world_pos) + _1277_fa_ct_fwd.w;\n    float _9469 = fwidth(_9466);\n    bool _9472 = _1277_fa_ct_b.y > 0.5f;\n    bool _9479;\n    if (!_9472)\n    {\n        _9479 = _1277_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9479 = _9472;\n    }\n    if (_9479)\n    {\n        fa_rt_slope = min(1.5f * _9469, 0.100000001490116119384765625f * _9466);\n    }\n    fa_cl_ndir = int(_1277_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9494 = fa_cluster_lookup(param);\n    fa_cl_slot = _9494.x;\n    fa_cl_local = _9494.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10732;\n    if (info.x < 0.0f)\n    {\n        _10732 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10732 = info.x;\n    }\n    int _10743 = int(_10732);\n    int param = _10743 + (level >> 1);\n    float4 _10750 = fa_vt_texel(param);\n    float2 _10755;\n    if ((level & 1) == 0)\n    {\n        _10755 = _10750.xy;\n    }\n    else\n    {\n        _10755 = _10750.zw;\n    }\n    float2 _10773 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _10776 = frac(uv);\n    float2 _10790 = min(floor((_10776 * _10773) * 0.0078125f.xx), ceil(_10773 * 0.0078125f.xx) - 1.0f.xx);\n    int _10806 = (int(_10755.x) + (int(_10790.y) * int(_10755.y))) + int(_10790.x);\n    int param_1 = (_10743 + 8) + (_10806 >> 2);\n    float4 _10814 = fa_vt_texel(param_1);\n    int _10817 = _10806 & 3;\n    float _10821;\n    if (_10817 == 0)\n    {\n        _10821 = _10814.x;\n    }\n    else\n    {\n        float _10829;\n        if (_10817 == 1)\n        {\n            _10829 = _10814.y;\n        }\n        else\n        {\n            float _10837;\n            if (_10817 == 2)\n            {\n                _10837 = _10814.z;\n            }\n            else\n            {\n                _10837 = _10814.w;\n            }\n            _10829 = _10837;\n        }\n        _10821 = _10829;\n    }\n    float _10851 = max(_10821 - 1.0f, 0.0f);\n    float _10855 = floor(_10851 * 0.000244140625f);\n    float _10860 = _10851 - (_10855 * 4096.0f);\n    float _10864 = floor(_10860 * 0.015625f);\n    float2 _10880 = max(floor(info.yz * exp2(-_10855)), 1.0f.xx);\n    return float4((((float2(_10860 - (_10864 * 64.0f), _10864) * 136.0f) + 4.0f.xx) + clamp((_10776 * _10880) - (min(floor(_10790 * exp2(float(level) - _10855)), ceil(_10880 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10880 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10933 = dx * info.yz;\n    float2 _10938 = dy * info.yz;\n    float _10942 = dot(_10933, _10933);\n    float _10946 = dot(_10938, _10938);\n    float _10967 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10976 = clamp((0.5f * log2(max(max(min(_10942, _10946), max(_10942, _10946) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10967);\n    float _10979 = floor(_10976);\n    weight = _10976 - _10979;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10979);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10979 + 1.0f, _10967));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _11006 = dx * tap.zw;\n    float2 _11011 = dy * tap.zw;\n    float _11019 = max(length(_11006), length(_11011)) * side;\n    float _11023;\n    if (_11019 > 4.0f)\n    {\n        _11023 = 4.0f / _11019;\n    }\n    else\n    {\n        _11023 = 1.0f;\n    }\n    return float4(_11006 * _11023, _11011 * _11023);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _11065 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _11071 = min(_11065, 128.0f.xx - _11065);\n    float3 _11084 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _11092 = (min(_11071.x, _11071.y) < 2.0f).xxx;\n    return float4(float3(_11092.x ? 0.0f.xxx.x : _11084.x, _11092.y ? 0.0f.xxx.y : _11084.y, _11092.z ? 0.0f.xxx.z : _11084.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _11137 = fa_linear_to_srgb(param);\n        c = _11137;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _11145 = fa_srgb_to_linear(param_1);\n            c = _11145;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _1089;\n    if (i.front_facing)\n    {\n        _1089 = i.world_normal;\n    }\n    else\n    {\n        _1089 = -i.world_normal;\n    }\n    float3 _1112 = normalize(i.world_tangent.xyz - (_1089 * dot(_1089, i.world_tangent.xyz)));\n    float3 _1135 = normalize(((_1112 * m.x) + ((cross(_1089, _1112) * i.world_tangent.w) * m.y)) + (_1089 * m.z));\n    float3 _1138;\n    if (i.front_facing)\n    {\n        _1138 = _1135;\n    }\n    else\n    {\n        _1138 = -_1135;\n    }\n    return _1138;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _11282 = ddx(i.uv);\n    float2 _11286 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_1277_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _1277_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _11282;\n        float2 param_3 = _11286;\n        float param_4 = _1277_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _11282;\n        float2 param_9 = _11286;\n        float4 param_10 = param_5;\n        float param_11 = _1277_fa_vt[0].w;\n        float4 _11326 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _11282;\n        float2 param_13 = _11286;\n        float4 param_14 = param_6;\n        float param_15 = _1277_fa_vt[0].w;\n        float4 _11337 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _11326.xy, _11326.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _11337.xy, _11337.zw), param_7.xxxx);\n        if (_1277_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _1277_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    float param_19 = _1277_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11396 = fa_tex_fix(param_21, param_22);\n    float4 _17509 = base_t;\n    _17509.x = _11396.x;\n    _17509.y = _11396.y;\n    _17509.z = _11396.z;\n    base_t = _17509;\n    float4 _11410 = (_17509 * _1277_fa_base_color) * i.vertex_color;\n    float3 _17140 = i.world_normal;\n    float2 _17163 = 0.0f.xx;\n    if (_1277_fa_maps.z > 0.5f)\n    {\n        float2 _11430 = ddx(i.uv);\n        float2 _11434 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_1277_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _1277_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11430;\n            float2 param_26 = _11434;\n            float param_27 = _1277_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11430;\n            float2 param_32 = _11434;\n            float4 param_33 = param_28;\n            float param_34 = _1277_fa_vt[1].w;\n            float4 _11473 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11430;\n            float2 param_36 = _11434;\n            float4 param_37 = param_29;\n            float param_38 = _1277_fa_vt[1].w;\n            float4 _11484 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11473.xy, _11473.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11484.xy, _11484.zw), param_30.xxxx);\n            if (_1277_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _1277_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n        }\n        float param_42 = _1277_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11543 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11543 * 2.0f) - 1.0f.xxx;\n        bool _11550 = _1277_fa_layers_f.w > 0.5f;\n        bool _11557;\n        if (_11550)\n        {\n            _11557 = _1277_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11557 = _11550;\n        }\n        if (_11557)\n        {\n            _17163 = m.xy;\n        }\n        else\n        {\n            float3 _11566 = m;\n            float2 _11568 = _11566.xy * _1277_fa_maps.x;\n            float3 _17518 = _11566;\n            _17518.x = _11568.x;\n            _17518.y = _11568.y;\n            m = _17518;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17518;\n            _17140 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11582 = ddx(i.uv);\n    float2 _11586 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_1277_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _1277_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11582;\n        float2 param_51 = _11586;\n        float param_52 = _1277_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11582;\n        float2 param_57 = _11586;\n        float4 param_58 = param_53;\n        float param_59 = _1277_fa_vt[2].w;\n        float4 _11625 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11582;\n        float2 param_61 = _11586;\n        float4 param_62 = param_54;\n        float param_63 = _1277_fa_vt[2].w;\n        float4 _11636 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11625.xy, _11625.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11636.xy, _11636.zw), param_55.xxxx);\n        if (_1277_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _1277_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    float param_67 = _1277_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11694 = fa_tex_fix(param_69, param_70);\n    float4 _17522 = mrt;\n    _17522.x = _11694.x;\n    _17522.y = _11694.y;\n    _17522.z = _11694.z;\n    mrt = _17522;\n    float2 _11718 = ddx(i.uv);\n    float2 _11722 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_1277_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _1277_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11718;\n        float2 param_74 = _11722;\n        float param_75 = _1277_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11718;\n        float2 param_80 = _11722;\n        float4 param_81 = param_76;\n        float param_82 = _1277_fa_vt[3].w;\n        float4 _11761 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11718;\n        float2 param_84 = _11722;\n        float4 param_85 = param_77;\n        float param_86 = _1277_fa_vt[3].w;\n        float4 _11772 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11761.xy, _11761.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11772.xy, _11772.zw), param_78.xxxx);\n        if (_1277_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _1277_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    float param_90 = _1277_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11831 = fa_tex_fix(param_92, param_93);\n    float2 _11843 = ddx(i.uv);\n    float2 _11847 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_1277_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _1277_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11843;\n        float2 param_97 = _11847;\n        float param_98 = _1277_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11843;\n        float2 param_103 = _11847;\n        float4 param_104 = param_99;\n        float param_105 = _1277_fa_vt[4].w;\n        float4 _11886 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11843;\n        float2 param_107 = _11847;\n        float4 param_108 = param_100;\n        float param_109 = _1277_fa_vt[4].w;\n        float4 _11897 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11886.xy, _11886.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11897.xy, _11897.zw), param_101.xxxx);\n        if (_1277_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _1277_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _1277_fa_env_horizon.w);\n    }\n    if (_1277_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _1277_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11967 = fa_tex_fix(param_115, param_116);\n    float _17145 = _1277_fa_layers_a.x;\n    float _17146 = _1277_fa_layers_a.y;\n    float _17149 = _1277_fa_layers_a.z;\n    float _17148 = _1277_fa_layers_b.w;\n    float _17151 = _1277_fa_layers_c.x;\n    if (_1277_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_1277_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _17145 *= _11831.y;\n            _17146 *= _11831.z;\n            _17148 *= occ_t.w;\n        }\n        if (_1277_fa_layers_c.z > 1.5f)\n        {\n            _17149 *= mrt.x;\n            _17151 *= mrt.w;\n        }\n    }\n    Surface _17190 = { _11410.xyz, _11410.w, _17140, clamp(_1277_fa_pbr.x * _11694.z, 0.0f, 1.0f), clamp(_1277_fa_pbr.y * _11694.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_1277_fa_maps.y * (_11831.x - 1.0f)), _1277_fa_emissive.xyz + (_1277_fa_model_emissive.xyz * _11967), _17145, _17146, _1277_fa_layers_b.xyz, _17148, _17149, _1277_fa_layers_a.w, _17151, _1277_fa_layers_c.y, _1277_fa_layers_d.xyz, _1277_fa_tr_a.x, _1277_fa_tr_a.y, _1277_fa_tr_b.xyz, _1277_fa_tr_a.z, _1277_fa_layers_e.x, _1277_fa_layers_e.y, _1277_fa_layers_e.z, _1277_fa_layers_f.xyz, _1277_fa_layers_e.w, _17163 };\n    return _17190;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14860 = fa_light_texel(param);\n    float2 _14865;\n    if ((level & 1) == 0)\n    {\n        _14865 = _14860.xy;\n    }\n    else\n    {\n        _14865 = _14860.zw;\n    }\n    float2 _14883 = max(floor(g0.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _14897 = min(floor((uv * _14883) * 0.0078125f.xx), ceil(_14883 * 0.0078125f.xx) - 1.0f.xx);\n    int _14913 = (int(_14865.x) + (int(_14897.y) * int(_14865.y))) + int(_14897.x);\n    int param_1 = (base_levels + 8) + (_14913 >> 2);\n    float4 _14921 = fa_light_texel(param_1);\n    int _14924 = _14913 & 3;\n    float _14928;\n    if (_14924 == 0)\n    {\n        _14928 = _14921.x;\n    }\n    else\n    {\n        float _14936;\n        if (_14924 == 1)\n        {\n            _14936 = _14921.y;\n        }\n        else\n        {\n            float _14944;\n            if (_14924 == 2)\n            {\n                _14944 = _14921.z;\n            }\n            else\n            {\n                _14944 = _14921.w;\n            }\n            _14936 = _14944;\n        }\n        _14928 = _14936;\n    }\n    float _14958 = max(_14928 - 1.0f, 0.0f);\n    float _14962 = floor(_14958 * 0.000244140625f);\n    float _14967 = _14958 - (_14962 * 4096.0f);\n    float _14971 = floor(_14967 * 0.015625f);\n    float2 _14987 = max(floor(g0.yz * exp2(-_14962)), 1.0f.xx);\n    return float4(((float2(_14967 - (_14971 * 64.0f), _14971) * 136.0f) + 4.0f.xx) + clamp((uv * _14987) - (min(floor(_14897 * exp2(float(level) - _14962)), ceil(_14987 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _14987);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _15034 = int(_1277_fa_retro_b.w + 0.5f);\n    int param = _15034 - 1;\n    float4 _15039 = fa_light_texel(param);\n    int param_1 = _15034;\n    float4 _15044 = fa_light_texel(param_1);\n    int param_2 = _15034 + 1;\n    float4 _15049 = fa_light_texel(param_2);\n    int param_3 = _15034 + 2;\n    float4 _15054 = fa_light_texel(param_3);\n    int param_4 = _15034 + 3;\n    float4 _15059 = fa_light_texel(param_4);\n    int param_5 = _15034 + 4;\n    float4 _15064 = fa_light_texel(param_5);\n    float4 _15070 = float4(world, 1.0f);\n    float _15077 = dot(_15044, _15070);\n    float3 _15084 = ddx(world);\n    float3 _15087 = ddy(world);\n    float2 _15092 = _15059.xy;\n    float2 _15095 = (float3(dot(_15039, _15070), _15077, dot(_15049, _15070)).xz * _15092) + 0.5f.xx;\n    bool _15099 = any(bool2(_15095.x < 0.0f.xx.x, _15095.y < 0.0f.xx.y));\n    bool _15106;\n    if (!_15099)\n    {\n        _15106 = any(bool2(_15095.x > 1.0f.xx.x, _15095.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _15106 = _15099;\n    }\n    if (_15106)\n    {\n        return;\n    }\n    float3 _15112 = _15039.xyz;\n    float3 _15116 = _15049.xyz;\n    float2 _15124 = _15054.yz;\n    float2 _15125 = (float2(dot(_15112, _15084), dot(_15116, _15084)) * _15092) * _15124;\n    float2 _15141 = (float2(dot(_15112, _15087), dot(_15116, _15087)) * _15092) * _15124;\n    float _15145 = dot(_15125, _15125);\n    float _15149 = dot(_15141, _15141);\n    float4 param_6 = _15054;\n    int param_7 = int(_15054.x + 0.5f);\n    float2 param_8 = _15095;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_15145, _15149), max(_15145, _15149) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _15059.z - 1.0f));\n    float4 _15182 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _15187 = _15182.xy - 0.5f.xx;\n    float2 _15190 = floor(_15187);\n    int2 _15191 = int2(_15190);\n    float2 _15202 = _15187 - _15190;\n    float4 _15209 = fa_emissive_tex.Load(int3(_15191, 0));\n    float4 _15217 = fa_emissive_tex.Load(int3(_15191 + int2(1, 0), 0));\n    float4 _15225 = fa_emissive_tex.Load(int3(_15191 + int2(0, 1), 0));\n    float4 _15233 = fa_emissive_tex.Load(int3(_15191 + int2(1, 1), 0));\n    int2 _15240 = _15191 + int2(int(_15054.w + 0.5f), 0);\n    float4 _15242 = fa_emissive_tex.Load(int3(_15240, 0));\n    float4 _15252 = fa_emissive_tex.Load(int3(_15240 + int2(1, 0), 0));\n    float4 _15262 = fa_emissive_tex.Load(int3(_15240 + int2(0, 1), 0));\n    float4 _15272 = fa_emissive_tex.Load(int3(_15240 + int2(1, 1), 0));\n    float _15283 = ((_15209.w * 65280.0f) + (_15242.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15292 = ((_15217.w * 65280.0f) + (_15252.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15301 = ((_15225.w * 65280.0f) + (_15262.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15310 = ((_15233.w * 65280.0f) + (_15272.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _15317 = _15202.x;\n    float _15325 = _15202.y;\n    float _15328 = _15064.y;\n    float _15343 = 1.0f - smoothstep(0.0f, _1277_fa_leaf_b.w, (_15077 - (_15064.x + (lerp(lerp(_15283, _15292, _15317), lerp(_15301, _15310, _15317), _15325) * _15328))) * _15064.z);\n    if (_15343 <= 0.0f)\n    {\n        return;\n    }\n    float4 _15354 = _15317.xxxx;\n    float4 _15364 = _15325.xxxx;\n    float4 _15365 = lerp(lerp(_15209, _15217, _15354), lerp(_15225, _15233, _15354), _15364);\n    float4 _15382 = lerp(lerp(_15242, _15252, _15354), lerp(_15262, _15272, _15354), _15364);\n    float2 _15392 = 1.0f.xx / max(_15092 * _15182.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15430 = (_15382.xy * 2.0f) - 1.0f.xx;\n    float3 _15450 = (normalize(float3(-((lerp(_15292 - _15283, _15310 - _15301, _15325) * _15328) / _15392.x), 1.0f, -((lerp(_15301 - _15283, _15310 - _15292, _15317) * _15328) / _15392.y))) * sqrt(max(1.0f - dot(_15430, _15430), 0.0f))) + float3(_15430.x, 0.0f, _15430.y);\n    float3 _15475;\n    if (_15059.w > 0.5f)\n    {\n        float3 param_10 = _15365.xyz;\n        float param_11 = 1.0f;\n        float3 _15482 = fa_tex_fix(param_10, param_11);\n        _15475 = _15482;\n    }\n    else\n    {\n        _15475 = _15365.xyz;\n    }\n    float3 _15488 = _15343.xxx;\n    s.albedo = lerp(s.albedo, _15475, _15488);\n    s.normal = normalize(lerp(s.normal, normalize(((_15112 * _15450.x) + (_15044.xyz * _15450.y)) + (_15116 * _15450.z)), _15488));\n    s.roughness = lerp(s.roughness, _15382.z, _15343);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2581 = rect.zw - rect.xy;\n    float2 _2585 = _2581 * atlas;\n    float2 _2589 = ddx * _2585;\n    float2 _2593 = ddy * _2585;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2581), clamp(0.5f * log2(max(max(dot(_2589, _2589), dot(_2593, _2593)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2626 = _1277_fa_counts.y < 0.5f;\n    bool _2633;\n    if (!_2626)\n    {\n        _2633 = _1277_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2633 = _2626;\n    }\n    if (_2633)\n    {\n        return;\n    }\n    float3 _2639 = ddx(world_pos);\n    float3 _2642 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2646 = fa_cluster_texel(param);\n    int _2650 = int(_2646.w);\n    if (_2650 < 1)\n    {\n        return;\n    }\n    int _2660 = int(_1277_fa_counts.y + 0.5f);\n    int param_1 = _2660;\n    float4 _2664 = fa_light_texel(param_1);\n    float2 _2667 = _2664.yz;\n    int _2671 = int(_2664.w);\n    int param_2 = _2660 + 1;\n    float4 _2676 = fa_light_texel(param_2);\n    float _2677 = _2676.x;\n    int _2683 = int(_1277_fa_counts.w + 0.5f) - 1;\n    int _2687 = int(_2646.z);\n    float3 _2952;\n    for (int k = 0; k < _2650; k++)\n    {\n        int _2700 = _2687 + k;\n        int param_3 = _2671 + (_2700 >> 2);\n        int _2717 = (_2660 + 2) + (int(fa_light_texel(param_3)[_2700 & 3]) * 7);\n        int param_4 = _2717 + 6;\n        float4 _2722 = fa_light_texel(param_4);\n        if (((int(_2722.w + 0.5f) >> _2683) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2717;\n        float4 _2737 = fa_light_texel(param_5);\n        int param_6 = _2717 + 1;\n        float4 _2742 = fa_light_texel(param_6);\n        int param_7 = _2717 + 2;\n        float4 _2747 = fa_light_texel(param_7);\n        float3 _2750 = _2737.xyz;\n        float _2755 = dot(_2750, world_pos) + _2737.w;\n        float3 _2757 = _2742.xyz;\n        float _2762 = dot(_2757, world_pos) + _2742.w;\n        float3 _2764 = _2747.xyz;\n        float _2769 = dot(_2764, world_pos) + _2747.w;\n        bool _2774 = abs(_2755) > 0.5f;\n        bool _2782;\n        if (!_2774)\n        {\n            _2782 = abs(_2762) > 0.5f;\n        }\n        else\n        {\n            _2782 = _2774;\n        }\n        bool _2790;\n        if (!_2782)\n        {\n            _2790 = abs(_2769) > 0.5f;\n        }\n        else\n        {\n            _2790 = _2782;\n        }\n        if (_2790)\n        {\n            continue;\n        }\n        float _2805 = clamp(dot(geo_normal, normalize(_2764)) * _2722.z, 0.0f, 1.0f);\n        if (_2805 <= 0.0f)\n        {\n            continue;\n        }\n        float _2825 = (clamp((0.5f - abs(_2769)) * 10.0f, 0.0f, 1.0f) * _2805) * _2722.x;\n        float2 _2833 = float2(_2755 + 0.5f, 0.5f - _2762);\n        float2 _2843 = float2(dot(_2750, _2639), dot(_2757, _2639));\n        float2 _2853 = float2(dot(_2750, _2642), dot(_2757, _2642));\n        int param_8 = _2717 + 5;\n        float4 _2858 = fa_light_texel(param_8);\n        int param_9 = _2717 + 3;\n        float4 _2863 = fa_light_texel(param_9);\n        int param_10 = _2717 + 4;\n        float4 _2868 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2858.xyz;\n        bool _2878 = _2863.z > _2863.x;\n        if (_2878)\n        {\n            float4 param_11 = _2863;\n            float2 param_12 = _2833;\n            float2 param_13 = _2667;\n            float2 param_14 = _2843;\n            float2 param_15 = _2853;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2677 > 0.5f) && (_2677 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2904 = fa_dc_to_linear(param_16);\n                float4 _17259 = tx;\n                _17259.x = _2904.x;\n                _17259.y = _2904.y;\n                _17259.z = _2904.z;\n                tx = _17259;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2825 * tex_a) * _2858.w, 0.0f, 1.0f).xxx);\n        if (_2868.z > _2868.x)\n        {\n            float4 param_17 = _2868;\n            float2 param_18 = _2833;\n            float2 param_19 = _2667;\n            float2 param_20 = _2843;\n            float2 param_21 = _2853;\n            float4 _2948 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2677 > 1.5f)\n            {\n                float3 param_22 = _2948.xyz;\n                float3 _2958 = fa_dc_to_srgb(param_22);\n                _2952 = _2958;\n            }\n            else\n            {\n                _2952 = _2948.xyz;\n            }\n            float3 _2967 = (_2952 * 2.0f) - 1.0f.xxx;\n            float2 _2972 = _2967.xy * _2722.y;\n            float3 _2994 = (normalize(_2750) * _2972.x) + (normalize(_2757) * _2972.y);\n            float3 _2997 = normalize(normal);\n            normal = normalize(lerp(_2997, normalize((_2997 * max(_2967.z, 0.0500000007450580596923828125f)) + (_2994 - (_2997 * dot(_2997, _2994)))), clamp(_2825 * (_2878 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _12296 = ix < org.x;\n    bool _12305;\n    if (!_12296)\n    {\n        _12305 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12305 = _12296;\n    }\n    bool _12313;\n    if (!_12305)\n    {\n        _12313 = iz < org.y;\n    }\n    else\n    {\n        _12313 = _12305;\n    }\n    bool _12322;\n    if (!_12313)\n    {\n        _12322 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12322 = _12313;\n    }\n    if (_12322)\n    {\n        return 0.0f;\n    }\n    int _12332 = ((ix & 31) * 32) + (iz & 31);\n    int _12337 = base + (_12332 >> 2);\n    float4 _12348 = fa_light_tex.Load(int3(int2(_12337 & 1023, _12337 >> 10), 0));\n    int _12351 = _12332 & 3;\n    float _12355;\n    if (_12351 == 0)\n    {\n        _12355 = _12348.x;\n    }\n    else\n    {\n        float _12363;\n        if (_12351 == 1)\n        {\n            _12363 = _12348.y;\n        }\n        else\n        {\n            float _12371;\n            if (_12351 == 2)\n            {\n                _12371 = _12348.z;\n            }\n            else\n            {\n                _12371 = _12348.w;\n            }\n            _12363 = _12371;\n        }\n        _12355 = _12363;\n    }\n    return float(y < (_12355 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_1277_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _12401 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _12406 = _12401.xz - 0.5f.xx;\n    float2 _12409 = floor(_12406);\n    float2 _12413 = _12406 - _12409;\n    int _12417 = int(_12409.x);\n    int _12421 = int(_12409.y);\n    int _12425 = int(_1277_fa_weather3.x);\n    int2 _12433 = int2(int(_1277_fa_weather3.y), int(_1277_fa_weather3.z));\n    int param = _12417;\n    int param_1 = _12421;\n    float _12441 = _12401.y;\n    float param_2 = _12441;\n    int param_3 = _12425;\n    int2 param_4 = _12433;\n    int _12449 = _12417 + 1;\n    int param_5 = _12449;\n    int param_6 = _12421;\n    float param_7 = _12441;\n    int param_8 = _12425;\n    int2 param_9 = _12433;\n    int _12463 = _12421 + 1;\n    int param_10 = _12417;\n    int param_11 = _12463;\n    float param_12 = _12441;\n    int param_13 = _12425;\n    int2 param_14 = _12433;\n    int param_15 = _12449;\n    int param_16 = _12463;\n    float param_17 = _12441;\n    int param_18 = _12425;\n    int2 param_19 = _12433;\n    float _12493 = _12413.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12493), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12493), _12413.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _1277_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _12083 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _12093 = _12083 + dot(_12083, _12083.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_12093.x + _12093.y) * _12093.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _12107 = floor(p);\n    float2 _12110 = frac(p);\n    float2 _12118 = (_12110 * _12110) * (3.0f.xx - (_12110 * 2.0f));\n    float2 _12123 = mod(_12107, period.xx);\n    float2 _12130 = mod(_12107 + 1.0f.xx, period.xx);\n    float2 param = _12123;\n    float2 param_1 = float2(_12130.x, _12123.y);\n    float _12142 = _12118.x;\n    float2 param_2 = float2(_12123.x, _12130.y);\n    float2 param_3 = _12130;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _12142), lerp(fa_hash21(param_2), fa_hash21(param_3), _12142), _12118.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _12185 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_12185 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _12193 = xz * 3.0f;\n    float2 _12199 = mod(floor(_12193), 3840.0f.xx);\n    float2 param = _12199 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _12217 = frac(_12193) - 0.5f.xx;\n    float2 param_1 = _12199 + 3.0f.xx;\n    float2 param_2 = _12199 + 29.0f.xx;\n    float2 _12235 = _12217 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _12199 + 17.0f.xx;\n    float _12247 = frac((_1277_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _12250 = length(_12235);\n    float _12255 = _12250 - (_12247 * 0.3499999940395355224609375f);\n    return (_12235 / max(_12250, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_12255 * 70.0f) * (((1.0f - _12247) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_12255)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_12217.x), abs(_12217.y))))) * _12185);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12509 = clamp(_1277_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12509;\n    float _12513 = clamp(_1277_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12513;\n    float _12517 = clamp(_1277_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12517;\n    if (((_12509 <= 0.0f) && (_12513 <= 0.0f)) && (_12517 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12535 = 1.0f - fa_shelter(param);\n    float _12537 = wet;\n    float _12538 = _12537 * _12535;\n    wet = _12538;\n    float _12540 = snow;\n    float _12541 = _12540 * _12535;\n    snow = _12541;\n    float _12543 = pud;\n    float _12544 = _12543 * _12535;\n    pud = _12544;\n    if (((_12538 <= 0.0f) && (_12541 <= 0.0f)) && (_12544 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12559 = s.normal;\n    float _12563 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12559).y);\n    float _12566 = s.metallic;\n    float _12568 = 1.0f - clamp(_12566, 0.0f, 1.0f);\n    float _12572 = 1.0f - _12563;\n    float _12573 = wet * _12572;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12573) * _12568));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12573);\n    float _12596 = (0.300000011920928955078125f * _12573) * _12568;\n    if (_12596 > s.clearcoat)\n    {\n        s.clearcoat = _12596;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12609;\n    if (pud > 0.0f)\n    {\n        _12609 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12609 = 0.0f;\n    }\n    if (_12609 > 0.0f)\n    {\n        float2 _12627 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12627 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12627 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12659 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12609) * _12572;\n        if (_12659 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12659.xxx);\n            float _12674 = clamp(_1277_fa_weather2.x, 0.0f, 1.0f);\n            if (_12674 > 0.0f)\n            {\n                float2 param_5 = _12627;\n                float param_6 = _12674;\n                float param_7 = fa_footprint;\n                float2 _12686 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12686.x, 0.0f, _12686.y) * _12659);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12659));\n            s.metallic *= (1.0f - _12659);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12659);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12659);\n            s.clearcoat = max(s.clearcoat, _12659);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_1277_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12563 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12572;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12563);\n    s.clearcoat *= _12572;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _13388 = float(3 << rootLevel);\n    float span = _13388;\n    float3 _13394 = floor(rel / _13388.xxx);\n    bool _13397 = any(bool3(_13394.x < 0.0f.xxx.x, _13394.y < 0.0f.xxx.y, _13394.z < 0.0f.xxx.z));\n    bool _13405;\n    if (!_13397)\n    {\n        _13405 = any(bool3(_13394.x >= dims.x, _13394.y >= dims.y, _13394.z >= dims.z));\n    }\n    else\n    {\n        _13405 = _13397;\n    }\n    if (_13405)\n    {\n        return 0;\n    }\n    int _13425 = int((_13394.x + (dims.x * (_13394.y + (dims.y * _13394.z)))) + 0.5f);\n    int param = base + (_13425 / 4);\n    int code = int(fa_light_texel(param)[_13425 & 3]);\n    float3 org = _13394 * span;\n    int _13443 = rootLevel + 2;\n    for (int k = 0; (k < _13443) && (code > 0); k++)\n    {\n        float _13456 = span;\n        float _13457 = _13456 * 0.5f;\n        span = _13457;\n        float3 _13459 = org;\n        float3 _13464 = step(_13459 + _13457.xxx, rel);\n        org = _13459 + (_13464 * _13457);\n        int _13482 = int(((_13464.x + (2.0f * _13464.y)) + (4.0f * _13464.z)) + 0.5f);\n        int param_1 = (base + code) + (_13482 / 4);\n        code = int(fa_light_texel(param_1)[_13482 & 3]);\n    }\n    int _13499;\n    if (code < 0)\n    {\n        _13499 = -code;\n    }\n    else\n    {\n        _13499 = 0;\n    }\n    return _13499;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6629_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6629_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6590 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6593 = _6590.x;\n    float _6595 = _6590.z;\n    float2 e = float2(_6593, _6595);\n    if (_6590.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6595)) * ((_6593 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6593)) * ((_6595 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13514 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13522 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13530 = fa_light_texel(param_2);\n    float _13534 = max(_13514.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13542 = (fa_world_pos - _13514.xyz) / _13534.xxx;\n    int _13549 = region + int(_13530.x + 0.5f);\n    int param_3 = _13549;\n    float3 param_4 = _13542;\n    float3 param_5 = _13522.xyz;\n    int param_6 = int(_13522.w + 0.5f);\n    int _13563 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13563 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13577 = _13542 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13581 = _13549 + _13563;\n    int param_7 = _13581;\n    float4 _13583 = fa_light_texel(param_7);\n    bool _13587 = _13583.x < 0.0f;\n    int _13590;\n    if (_13587)\n    {\n        _13590 = min(int(_13583.y + 0.5f), 8);\n    }\n    else\n    {\n        _13590 = 1;\n    }\n    float _13604 = 0.3257350027561187744140625f * n.y;\n    float _13608 = 0.3257350027561187744140625f * n.z;\n    float _13612 = 0.3257350027561187744140625f * n.x;\n    float _13619 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13626 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13635 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13642 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13655 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13665 = 8 + int(_13530.w);\n    int _13677;\n    float _13833;\n    float _13846;\n    float _13860;\n    for (int i = 0; i < _13590; i++)\n    {\n        if (_13587)\n        {\n            int param_8 = (_13581 + 1) + (i / 4);\n            _13677 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13677 = _13563;\n        }\n        float4 brick = _13583;\n        if (_13587)\n        {\n            int param_9 = _13549 + _13677;\n            brick = fa_light_texel(param_9);\n        }\n        int _13710 = int(brick.x + 0.5f);\n        int _13713 = _13710 & 15;\n        float _13717 = float(1 << _13713);\n        bool _13720 = !_13587;\n        bool _13726;\n        if (_13720)\n        {\n            _13726 = (_13710 & 16) != 0;\n        }\n        else\n        {\n            _13726 = _13720;\n        }\n        bool _13730 = (_13710 & 32) != 0;\n        float3 spot = _13542;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13587)\n        {\n            float3 _13739 = spot;\n            float3 _13748 = clamp(_13739, brick.yzw, brick.yzw + (3.0f * _13717).xxx);\n            float _13755 = 1.0f - (length(_13739 - _13748) / _13717);\n            within = _13755;\n            spot = _13748;\n            if (!(_13755 > 0.0f))\n            {\n                continue;\n            }\n            float _13765 = 1.0f - within;\n            pull = within / max(_13765 * _13765, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13534 * _13717;\n            info.x = float(_13713);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13792 = (spot - brick.yzw) / _13717.xxx;\n        float3 _13795 = floor(_13792);\n        float3 _13796 = clamp(_13795, 0.0f.xxx, 2.0f.xxx);\n        float3 _13801 = clamp(_13792 - _13796, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13665; k++)\n        {\n            float _13819 = float(k & 1);\n            float _13823 = float((k >> 1) & 1);\n            float _13827 = float((k >> 2) & 1);\n            if (_13819 > 0.5f)\n            {\n                _13833 = _13801.x;\n            }\n            else\n            {\n                _13833 = 1.0f - _13801.x;\n            }\n            if (_13823 > 0.5f)\n            {\n                _13846 = _13801.y;\n            }\n            else\n            {\n                _13846 = 1.0f - _13801.y;\n            }\n            if (_13827 > 0.5f)\n            {\n                _13860 = _13801.z;\n            }\n            else\n            {\n                _13860 = 1.0f - _13801.z;\n            }\n            float w = (_13833 * _13846) * _13860;\n            float3 _13874 = _13796 + float3(_13819, _13823, _13827);\n            int _13887 = int(((_13874.x + (4.0f * _13874.y)) + (16.0f * _13874.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13549 + _13677) + 1) + (_13887 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13907 = int(blocks[_13887 & 3]);\n            if (_13907 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13907 < 0))\n            {\n                continue;\n            }\n            float2 _13934 = float2(float(_13907 % 102) * 10.0f, 1024.0f + (float(_13907 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13730)\n            {\n                float2 param_11 = _13934 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13957 = ((_13577 - (brick.yzw + (_13874 * _13717))) * _13534) - moved;\n            float _13960 = length(_13957);\n            if (_13960 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13969 = _13957 / _13960.xxx;\n                float _13976 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13969, n)) * 0.5f);\n                w *= (_13976 * _13976);\n                if (!_13726)\n                {\n                    float3 param_12 = _13969;\n                    float2 param_13 = (_13934 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13997 = fa_gi_fetch(param_13);\n                    float _14004 = min(_13960 / _13530.y, 1.0f);\n                    float _14007 = _13997.x;\n                    if (_14004 > _14007)\n                    {\n                        float _14020 = max(_13997.y - (_14007 * _14007), 0.0f);\n                        float _14025 = _14004 - _14007;\n                        float _14034 = _14020 / max(_14020 + (_14025 * _14025), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_14034 * _14034) * _14034);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13934 + float2(0.5f, 10.5f);\n            float4 _14054 = fa_gi_fetch(param_14);\n            float2 param_15 = _13934 + float2(1.5f, 10.5f);\n            float4 _14059 = fa_gi_fetch(param_15);\n            float2 param_16 = _13934 + float2(2.5f, 10.5f);\n            float4 _14064 = fa_gi_fetch(param_16);\n            float2 param_17 = _13934 + float2(3.5f, 10.5f);\n            float4 _14069 = fa_gi_fetch(param_17);\n            float2 param_18 = _13934 + float2(4.5f, 10.5f);\n            float4 _14074 = fa_gi_fetch(param_18);\n            float2 param_19 = _13934 + float2(5.5f, 10.5f);\n            float4 _14079 = fa_gi_fetch(param_19);\n            float2 param_20 = _13934 + float2(6.5f, 10.5f);\n            here += ((((((((((_14054.xyz * 0.2820948064327239990234375f) + (float3(_14054.w, _14059.xy) * _13604)) + (float3(_14059.zw, _14064.x) * _13608)) + (_14064.yzw * _13612)) + (_14069.xyz * _13619)) + (float3(_14069.w, _14074.xy) * _13626)) + (float3(_14074.zw, _14079.x) * _13635)) + (_14079.yzw * _13642)) + (fa_gi_fetch(param_20).xyz * _13655)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _14170 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_14170 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_14170 / total));\n        weights += _14170;\n        if (_13720 || (_14170 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13795, 1.0f.xxx), 2.0f);\n        }\n        if (_13587 && (_14170 > strongest))\n        {\n            strongest = _14170;\n            spacing = _13534 * _13717;\n            info.x = float(_13713);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13530.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _14244 = !moving;\n    bool _14251;\n    if (_14244)\n    {\n        _14251 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14251 = _14244;\n    }\n    if (_14251)\n    {\n        return;\n    }\n    float4 _14256 = slot;\n    float _14258 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14256;\n    spacing = _14258;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _14267 = left * layer.w;\n    bool _14270 = !(left > 0.001000000047497451305389404296875f);\n    bool _14277;\n    if (!_14270)\n    {\n        _14277 = !(_14267 > 0.0f);\n    }\n    else\n    {\n        _14277 = _14270;\n    }\n    if (_14277)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14267);\n    left -= _14267;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _14295 = int(_1277_fa_pv.x + 0.5f);\n    int _14300 = int(_1277_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _14300) && (i < 8); i++)\n    {\n        int param = _14295;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _14342 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _14342;\n        if (!(_14342.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14300 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _7410 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _7418 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _7421 = int(_7410);\n    int _7424 = int(_7418);\n    float _7434 = _7418 - float(_7424);\n    int _7488 = (_7421 * 9) + _7424;\n    int _7508 = ((_7421 + 1) * 9) + _7424;\n    return lerp(lerp(_7484[_7488], _7484[_7488 + 1], _7434), lerp(_7484[_7508], _7484[_7508 + 1], _7434), _7410 - float(_7421));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _17049 = false;\n    float _17050 = 1.0f;\n    float _17051 = 1.0f;\n    float _17052 = 1.0f;\n    float _17053 = 0.0f;\n    float _17054 = 0.0f;\n    float _17055 = 0.0f;\n    float _17056 = 0.0f;\n    float _17058 = 1.0f;\n    bool _17059 = false;\n    float3 _17060 = 0.0f.xxx;\n    float _17061 = 1.0f;\n    float _17062 = 1.0f;\n    float _17063 = 1.0f;\n    float _17064 = 0.0f;\n    float _17065 = 0.0f;\n    float3 _17066 = float3(1.0f, 0.0f, 0.0f);\n    float3 _17067 = float3(0.0f, 0.0f, 1.0f);\n    float _17068 = 1.0f;\n    float _17069 = 1.0f;\n    bool _17070 = false;\n    float _17071 = 0.0f;\n    float3 _17072 = float3(1.0f, 0.0f, 0.0f);\n    float _17073 = 0.0f;\n    float _17074 = 0.0f;\n    float3 _17075 = 1.0f.xxx;\n    float _17076 = 0.0f;\n    float _7567 = clamp(s.specular, 0.0f, 1.0f);\n    float _7571 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7576 = (_7567 != 1.0f) || (_7571 != 1.5f);\n    bool _7584;\n    if (!_7576)\n    {\n        _7584 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7584 = _7576;\n    }\n    if (_7584)\n    {\n        float _7592 = (_7571 - 1.0f) / (_7571 + 1.0f);\n        f0 = lerp(min((_7592 * _7592).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7567, s.albedo, metallic.xxx);\n        _17050 = lerp(_7567, 1.0f, metallic);\n        _17049 = true;\n    }\n    float _7619 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7619 > 0.0f)\n    {\n        float _7627 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _17053 = _7619;\n        _17054 = _7627;\n        float _7634 = _7627 * _7627;\n        _17055 = _7634;\n        _17056 = _7634 * _7634;\n        float _7646 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _17058 = _7646;\n        _17051 = 1.0f - (_7619 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7646, 0.0f, 1.0f), 5.0f))));\n        _17049 = true;\n    }\n    float3 _7665 = max(s.sheen_color, 0.0f.xxx);\n    float _7674 = max(_7665.x, max(_7665.y, _7665.z));\n    if (_7674 > 0.0f)\n    {\n        float _7682 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _17059 = true;\n        _17060 = _7665;\n        _17061 = _7682;\n        _17062 = _7682 * _7682;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7682;\n        float _7699 = fa_sheen_albedo(param, param_1);\n        _17064 = _7699;\n        _17063 = 1.0f - min(_7674 * _7699, 1.0f);\n        _17049 = true;\n    }\n    _17052 = _17051 * _17063;\n    float _7718 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7718 != 0.0f)\n    {\n        float3 _7733 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7733;\n        if (dot(_7733, _7733) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7745 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7745.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7745.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7745.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7749 = t;\n        float3 _7750 = normalize(_7749);\n        t = _7750;\n        float3 _7775 = normalize((_7750 * cos(s.anisotropy_rotation)) + ((cross(n, _7750) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _17066 = _7775;\n        _17067 = cross(n, _7775);\n        float _7785 = roughness * roughness;\n        float _7791 = lerp(_7785, 1.0f, _7718 * _7718);\n        bool _7793 = _7718 > 0.0f;\n        _17068 = _7793 ? _7791 : _7785;\n        _17069 = _7793 ? _7785 : _7791;\n        _17065 = _7718;\n        _17049 = true;\n    }\n    float _7810 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7810 > 0.0f)\n    {\n        float3 _7825 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7825;\n        if (dot(_7825, _7825) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7836 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7836.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7836.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7836.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7840 = t_1;\n        float3 _7841 = normalize(_7840);\n        t_1 = _7841;\n        float3 _7850 = cross(n, _7841) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _17072 = normalize((t_1 * s.hair_flow.x) + (_7850 * s.hair_flow.y));\n        }\n        else\n        {\n            _17072 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7850 * sin(s.anisotropy_rotation)));\n        }\n        _17070 = true;\n        _17071 = _7810;\n        _17073 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _17074 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _17075 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _17076 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7810;\n        _17049 = true;\n    }\n    FaLayers _17105 = { _17049, _17050, _17051, _17052, _17053, _17054, _17055, _17056, i.world_normal, _17058, _17059, _17060, _17061, _17062, _17063, _17064, _17065, _17066, _17067, _17068, _17069, _17070, _17071, _17072, _17073, _17074, _17075, _17076 };\n    return _17105;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_1277_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6570 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6570;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_1277_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _7222 = (1.0f - _1277_fa_rpa_tile.w) - _1277_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _7227 = _1277_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_7222 > 0.0005000000237487256526947021484375f)\n    {\n        if (_7227)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _1277_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _7222;\n            }\n        }\n        else\n        {\n            amb = _1277_fa_ambient.xyz * _7222;\n        }\n    }\n    bool _7277 = _1277_fa_rpa_tile.w > 0.0f;\n    if (_7277)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _1277_fa_rpa_tile.xy;\n            float param_4 = _1277_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _1277_fa_rpa_tile.w);\n        }\n    }\n    bool _7308 = _1277_fa_rpb_tile.w > 0.0f;\n    if (_7308)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _1277_fa_rpb_tile.xy;\n            float param_7 = _1277_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _1277_fa_rpb_tile.w);\n        }\n    }\n    if ((_7227 || _7277) || _7308)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12774 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12779 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12784 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12789 = fa_light_texel(param_3);\n    bool _12792 = _12789.z < 0.5f;\n    bool _12800;\n    if (!_12792)\n    {\n        _12800 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12800 = _12792;\n    }\n    if (_12800)\n    {\n        return 0.0f.xxx;\n    }\n    float _12807 = max(_12774.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12810 = _12779.xyz;\n    float3 _12814 = _12774.xyz;\n    float3 _12818 = (fa_world_pos - _12814) / _12807.xxx;\n    float3 _12827 = min(_12818 + 0.5f.xxx, (_12810 - 0.5f.xxx) - _12818);\n    float _12836 = min(_12827.x, min(_12827.y, _12827.z));\n    if (!(_12836 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12851 = _12810 - 1.0f.xxx;\n    float3 _12852 = clamp(_12818, 0.0f.xxx, _12851);\n    float3 _12860 = min(floor(_12852), max(_12810 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12864 = _12852 - _12860;\n    float3 _12875 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12807));\n    int _12880 = int(_12784.y + 0.5f);\n    float _12885 = 0.3257350027561187744140625f * n.y;\n    float _12889 = 0.3257350027561187744140625f * n.z;\n    float _12893 = 0.3257350027561187744140625f * n.x;\n    float _12900 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12907 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12916 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12923 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12936 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12943 = 8 + int(_12789.w);\n    float _12970;\n    float _12983;\n    float _12997;\n    for (int k = 0; k < _12943; k++)\n    {\n        float _12956 = float(k & 1);\n        float _12960 = float((k >> 1) & 1);\n        float _12964 = float((k >> 2) & 1);\n        if (_12956 > 0.5f)\n        {\n            _12970 = _12864.x;\n        }\n        else\n        {\n            _12970 = 1.0f - _12864.x;\n        }\n        if (_12960 > 0.5f)\n        {\n            _12983 = _12864.y;\n        }\n        else\n        {\n            _12983 = 1.0f - _12864.y;\n        }\n        if (_12964 > 0.5f)\n        {\n            _12997 = _12864.z;\n        }\n        else\n        {\n            _12997 = 1.0f - _12864.z;\n        }\n        float _13007 = (_12970 * _12983) * _12997;\n        if (!(_13007 > 0.0f))\n        {\n            continue;\n        }\n        float3 _13020 = min(_12860 + float3(_12956, _12960, _12964), _12851);\n        int _13040 = int(((_12784.x + _13020.x) + (_12779.x * (_13020.y + (_12779.y * _13020.z)))) + 0.5f);\n        float2 _13054 = float2(float(_13040 % _12880) * 10.0f, 1024.0f + (float(_13040 / _12880) * 11.0f));\n        float2 param_4 = _13054 + float2(9.5f, 10.5f);\n        float4 _13062 = fa_gi_fetch(param_4);\n        bool _13065 = _13062.y < 0.5f;\n        bool _13074;\n        if (!_13065)\n        {\n            _13074 = _13062.x > _12789.y;\n        }\n        else\n        {\n            _13074 = _13065;\n        }\n        if (_13074)\n        {\n            continue;\n        }\n        float3 _13086 = _12875 - (_12814 + (_13020 * _12807));\n        float _13089 = length(_13086);\n        float3 _13095 = _13086 / max(_13089, 9.9999997473787516355514526367188e-05f).xxx;\n        float _13105 = max(9.9999997473787516355514526367188e-05f, (dot(-_13095, n) + 1.0f) * 0.5f);\n        float w = _13007 * (_13105 * _13105);\n        float3 param_5 = _13095;\n        float2 param_6 = (_13054 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _13124 = fa_gi_fetch(param_6);\n        float _13131 = _13089 / max(_12784.z, 9.9999997473787516355514526367188e-05f);\n        float _13134 = _13124.x;\n        if (_13131 > _13134)\n        {\n            float _13147 = max(_13124.y - (_13134 * _13134), 0.0f);\n            float _13152 = _13131 - _13134;\n            float _13161 = _13147 / max(_13147 + (_13152 * _13152), 9.9999999600419720025001879548654e-13f);\n            w *= ((_13161 * _13161) * _13161);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _13054 + float2(0.5f, 10.5f);\n        float2 param_8 = _13054 + float2(1.5f, 10.5f);\n        float2 param_9 = _13054 + float2(2.5f, 10.5f);\n        float2 param_10 = _13054 + float2(3.5f, 10.5f);\n        float2 param_11 = _13054 + float2(4.5f, 10.5f);\n        float2 param_12 = _13054 + float2(5.5f, 10.5f);\n        float2 param_13 = _13054 + float2(6.5f, 10.5f);\n        float2 param_14 = _13054 + float2(7.5f, 10.5f);\n        float2 param_15 = _13054 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12885)) + (fa_gi_fetch(param_9).xyz * _12889)) + (fa_gi_fetch(param_10).xyz * _12893)) + (fa_gi_fetch(param_11).xyz * _12900)) + (fa_gi_fetch(param_12).xyz * _12907)) + (fa_gi_fetch(param_13).xyz * _12916)) + (fa_gi_fetch(param_14).xyz * _12923)) + (fa_gi_fetch(param_15).xyz * _12936)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12836 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _13285;\n    if (_1277_fa_gi.z > 0.5f)\n    {\n        _13285 = _12789.x;\n    }\n    else\n    {\n        _13285 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12784.w * _13285);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _13305 = _1277_fa_stereo_px.x > 0.0f;\n    bool _13313;\n    if (_13305)\n    {\n        _13313 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _13313 = _13305;\n    }\n    float4 _13314;\n    if (_13313)\n    {\n        _13314 = _1277_fa_camera_pos_r;\n    }\n    else\n    {\n        _13314 = _1277_fa_camera_pos;\n    }\n    float3 _13326 = normalize(_13314.xyz - fa_world_pos);\n    int _13331 = int(_1277_fa_gi.x + 0.5f);\n    int _13336 = int(_1277_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _13336) && (k < 8); k++)\n    {\n        int param = _13331 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _13326;\n        float3 _13361 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _13366 = param_3 * left;\n        acc += (_13361 * _13366);\n        left -= _13366;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14679 = 1.0f - fa_pv_cover;\n    float left = _14679;\n    if ((_1277_fa_gi.y > 0.5f) && (_14679 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14694 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14694;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_1277_fa_gi_px.x > 0.5f)\n    {\n        float4 _14735 = float4(fa_world_pos, 1.0f);\n        float2 _14754 = float2(dot(_1277_fa_ct_vpx, _14735), dot(_1277_fa_ct_vpy, _14735)) / max(dot(_1277_fa_ct_vpw, _14735), 9.9999997473787516355514526367188e-05f).xx;\n        float _14763;\n        if (_1277_fa_ct_a.y > 0.5f)\n        {\n            _14763 = (_14754.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14763 = 0.5f - (_14754.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14754.x * 0.5f) + 0.5f, _14763) * _1277_fa_ct_a.zw), int2(0, 0), int2(_1277_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_1277_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _1277_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_1277_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_1277_fa_cl_info.x) + int(_1277_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_1277_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _9396;\n    if (fa_lm.z > 0.5f)\n    {\n        _9396 = 0.0f;\n    }\n    else\n    {\n        _9396 = (1.0f - clamp(_1277_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _9412 = _1277_fa_gi_px.y > 0.5f;\n    if ((_9396 >= 1.0f) && (!_9412))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9427 = fa_light_texel(param_1);\n    bool _9442;\n    if (_9412)\n    {\n        _9442 = (int(_9427.y + 0.5f) & (int(_1277_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9442 = _9412;\n    }\n    if (_9442)\n    {\n        return 0.0f;\n    }\n    bool _9447 = _9396 < 1.0f;\n    bool _9453;\n    if (_9447)\n    {\n        _9453 = _9427.w > 0.5f;\n    }\n    else\n    {\n        _9453 = _9447;\n    }\n    return _9453 ? _9396 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9715 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9721;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9721 = normalize(_9715);\n    }\n    else\n    {\n        _9721 = normalize(_9715 - world_pos);\n    }\n    float3 _9736;\n    if (dot(gn, _9721) < 0.0f)\n    {\n        _9736 = -gn;\n    }\n    else\n    {\n        _9736 = gn;\n    }\n    return _9736;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1339_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1339_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_cloud_shadow(float4 e, float2 centre, float3 p, float3 l)\n{\n    float2 _1390 = ((p.xz - ((l.xz / max(l.y, 0.07999999821186065673828125f).xx) * p.y)) * float2(e.w, -e.w)) + 0.5f.xx;\n    float2 _1403 = abs(_1390 - ((centre * float2(e.w, -e.w)) + 0.5f.xx));\n    float _1409 = floor(e.z * 0.000244140625f);\n    float2 param = float2(e.z - (_1409 * 4096.0f), _1409);\n    float2 param_1 = frac(_1390);\n    return lerp(lerp(fa_cookie_sample(param, param_1), e.x.xxx, clamp((max(_1403.x, _1403.y) - 0.4199999868869781494140625f) * 12.5f, 0.0f, 1.0f).xxx), 1.0f.xxx, clamp((p.y - e.y) * 0.0024999999441206455230712890625f, 0.0f, 1.0f).xxx);\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1544 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1557 = (c - (ru * hx)) - p;\n        float3 _1563 = ru * (2.0f * hx);\n        float _1569 = max(dot(_1563, _1563), 9.9999999392252902907785028219223e-09f);\n        float _1573 = dot(_1557, _1563);\n        float t = clamp((-_1573) / _1569, 0.0f, 1.0f);\n        if (_1544)\n        {\n            float _1588 = dot(r, _1563);\n            float _1594 = _1569 - (_1588 * _1588);\n            if (abs(_1594) > (9.9999997473787516355514526367188e-06f * _1569))\n            {\n                t = clamp(((dot(r, _1557) * _1588) - _1573) / _1594, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1557) + (_1563 * t);\n    }\n    float3 q = p;\n    float _1626 = dot(r, axis);\n    bool _1633;\n    if (_1544)\n    {\n        _1633 = abs(_1626) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1633 = _1544;\n    }\n    if (_1633)\n    {\n        float _1643 = dot(c - p, axis) / _1626;\n        if (_1643 > 0.0f)\n        {\n            q = p + (r * _1643);\n        }\n    }\n    float3 _1656 = q - c;\n    float2 xy = float2(dot(_1656, ru), dot(_1656, uu));\n    if (shape > 0.5f)\n    {\n        float _1671 = length(xy);\n        if (_1671 > hx)\n        {\n            xy *= (hx / _1671);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _1150 = abs(d);\n    float _1152 = _1150.x;\n    float _1154 = _1150.y;\n    bool _1155 = _1152 >= _1154;\n    bool _1163;\n    if (_1155)\n    {\n        _1163 = _1152 >= _1150.z;\n    }\n    else\n    {\n        _1163 = _1155;\n    }\n    int _1164;\n    if (_1163)\n    {\n        _1164 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _1177;\n        if (_1154 >= _1150.z)\n        {\n            _1177 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _1177 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _1164 = _1177;\n    }\n    return _1164;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1464 = dot(d, right);\n    float _1468 = dot(d, up);\n    float _1479;\n    if (((_1464 * _1464) + (_1468 * _1468)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1479 = atan2(_1468, _1464) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1479 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1479 - floor(_1479)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1709 = fa_light_base(param);\n    bool _1713 = _1277_fa_ambient.w > 4.5f;\n    int param_1 = _1709;\n    float4 _1717 = fa_light_texel(param_1);\n    int param_2 = _1709 + 1;\n    float4 _1722 = fa_light_texel(param_2);\n    float _1725 = _1722.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1735 = _1713 && (_1725 > 2.5f);\n    fa_light_is_area = _1735;\n    bool _1737 = _1725 < 0.5f;\n    float3 l;\n    if (_1737)\n    {\n        l = normalize(_1717.xyz);\n        if (_1713)\n        {\n            int param_3 = _1709 + 6;\n            float4 _1751 = fa_light_texel(param_3);\n            float _1753 = _1751.z;\n            if (_1753 > 0.5f)\n            {\n                int param_4 = _1709 + 4;\n                float4 _1761 = fa_light_texel(param_4);\n                int param_5 = _1709 + 5;\n                float4 _1766 = fa_light_texel(param_5);\n                bool _1787 = _1753 < 1.5f;\n                bool _1794;\n                if (!_1787)\n                {\n                    _1794 = _1753 > 2.5f;\n                }\n                else\n                {\n                    _1794 = _1787;\n                }\n                if (_1794)\n                {\n                    float2 param_6 = _1751.xy;\n                    float2 param_7 = frac(float2(dot(world_pos, _1761.xyz) * _1761.w, (-dot(world_pos, _1766.xyz)) * _1766.w) + 0.5f.xx);\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1753 > 1.5f)\n                {\n                    int param_8 = _1709 + 7;\n                    int param_9 = _1709 + 2;\n                    float4 param_10 = fa_light_texel(param_8);\n                    float2 param_11 = float2(_1751.w, fa_light_texel(param_9).w);\n                    float3 param_12 = world_pos;\n                    float3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        float3 _1834 = _1717.xyz;\n        float3 _1836 = _1834 - world_pos;\n        float3 to_light = _1836;\n        float _1839 = length(_1836);\n        float reach = _1839;\n        bool front = true;\n        if (_1735)\n        {\n            int param_14 = _1709 + 7;\n            reach = max(_1839 - fa_light_texel(param_14).w, 0.0f);\n            int param_15 = _1709 + 4;\n            float4 _1862 = fa_light_texel(param_15);\n            int param_16 = _1709 + 5;\n            float4 _1867 = fa_light_texel(param_16);\n            int param_17 = _1709 + 6;\n            float4 _1872 = fa_light_texel(param_17);\n            float _1873 = _1872.w;\n            int param_18 = _1709 + 2;\n            float3 _1880 = normalize(fa_light_texel(param_18).xyz);\n            bool _1882 = _1873 > 1.5f;\n            bool _1890;\n            if (!_1882)\n            {\n                _1890 = dot(_1880, to_light) < 0.0f;\n            }\n            else\n            {\n                _1890 = _1882;\n            }\n            front = _1890;\n            float3 r = 0.0f.xxx;\n            bool _1896 = _1277_fa_stereo_px.x > 0.0f;\n            bool _1907;\n            if (_1896)\n            {\n                _1907 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n            }\n            else\n            {\n                _1907 = _1896;\n            }\n            float4 _1908;\n            if (_1907)\n            {\n                _1908 = _1277_fa_camera_pos_r;\n            }\n            else\n            {\n                _1908 = _1277_fa_camera_pos;\n            }\n            float3 _1921 = _1908.xyz - world_pos;\n            bool _1925 = dot(n, n) > 0.5f;\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = dot(_1921, _1921) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            if (_1933)\n            {\n                r = reflect(-normalize(_1921), normalize(n));\n            }\n            float3 param_19 = _1834;\n            float3 param_20 = _1880;\n            float3 param_21 = _1862.xyz;\n            float3 param_22 = _1867.xyz;\n            float param_23 = _1862.w;\n            float param_24 = _1867.w;\n            float param_25 = _1873;\n            float3 param_26 = world_pos;\n            float3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1969 = length(to_light);\n        dist = _1969;\n        l = to_light / max(_1969, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1983 = reach / max(_1717.w, 0.001000000047497451305389404296875f);\n        float _1989 = clamp(1.0f - (_1983 * _1983), 0.0f, 1.0f);\n        float _1991;\n        if (front)\n        {\n            _1991 = _1989 * _1989;\n        }\n        else\n        {\n            _1991 = 0.0f;\n        }\n        atten = _1991;\n        bool _2002 = _1725 < 2.5f;\n        if ((_1725 > 1.5f) && _2002)\n        {\n            int param_28 = _1709 + 2;\n            float4 _2010 = fa_light_texel(param_28);\n            float _2020 = _2010.w;\n            int param_29 = _1709 + 3;\n            float4 _2025 = fa_light_texel(param_29);\n            float _2026 = _2025.x;\n            float cos_inner = _2026;\n            if (_2026 > 1.5f)\n            {\n                cos_inner = lerp(_2020, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_2020, cos_inner, dot(-l, normalize(_2010.xyz)));\n        }\n        if (_1713 && (_1725 < 1.5f))\n        {\n            int param_30 = _1709 + 6;\n            float4 _2050 = fa_light_texel(param_30);\n            if (_2050.z > 0.5f)\n            {\n                float3 _2058 = -to_light;\n                int param_31 = _1709 + 4;\n                int param_32 = _1709 + 5;\n                float3 _2072 = fa_light_texel(param_31).xyz;\n                float3 _2076 = fa_light_texel(param_32).xyz;\n                float3 _2085 = float3(dot(_2058, _2072), dot(_2058, _2076), dot(_2058, cross(_2072, _2076)));\n                float3 param_33 = _2085;\n                int _2089 = fa_cube_face(param_33);\n                int param_34 = _2089;\n                float3 param_35;\n                float3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                float2 _2116 = float2(dot(_2085, cross(param_35, param_36)), dot(_2085, param_36)) / max(dot(_2085, param_35), 9.9999997473787516355514526367188e-05f).xx;\n                int _2120 = _2089 / 3;\n                float2 param_37 = _2050.xy + (float2(float(_2089 - (_2120 * 3)), float(_2120)) * 256.0f);\n                float2 param_38 = float2(0.5f + (0.5f * _2116.x), 0.5f - (0.5f * _2116.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1709 + 7;\n            float4 _2150 = fa_light_texel(param_39);\n            if (_2150.z > 0.5f)\n            {\n                int param_40 = _1709 + 2;\n                int param_41 = _1709 + 4;\n                int param_42 = _1709 + 5;\n                float2 param_43 = _2150.xy;\n                float3 param_44 = -l;\n                float3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                float3 param_46 = fa_light_texel(param_41).xyz;\n                float3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1713 && _2002)\n            {\n                int param_48 = _1709 + 6;\n                float4 _2197 = fa_light_texel(param_48);\n                int param_49 = _1709 + 7;\n                float4 _2202 = fa_light_texel(param_49);\n                bool _2205 = _2197.z > 0.5f;\n                bool _2212;\n                if (!_2205)\n                {\n                    _2212 = _2202.z > 0.5f;\n                }\n                else\n                {\n                    _2212 = _2205;\n                }\n                if (_2212)\n                {\n                    int param_50 = _1709 + 2;\n                    float4 _2219 = fa_light_texel(param_50);\n                    float3 _2223 = normalize(_2219.xyz);\n                    int param_51 = _1709 + 4;\n                    float4 _2228 = fa_light_texel(param_51);\n                    int param_52 = _1709 + 5;\n                    float4 _2233 = fa_light_texel(param_52);\n                    if (_2205)\n                    {\n                        float3 _2241 = -to_light;\n                        float _2248 = _2219.w;\n                        float _2264 = 0.5f / max(dot(_2241, _2223) * (sqrt(max(1.0f - (_2248 * _2248), 0.0f)) / max(_2248, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_53 = _2197.xy;\n                        float2 param_54 = float2(0.5f + (dot(_2241, _2228.xyz) * _2264), 0.5f - (dot(_2241, _2233.xyz) * _2264));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_2202.z > 0.5f)\n                    {\n                        float2 param_55 = _2202.xy;\n                        float3 param_56 = -l;\n                        float3 param_57 = _2223;\n                        float3 param_58 = _2228.xyz;\n                        float3 param_59 = _2233.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    float3 _17037 = _1722.xyz * atten;\n    if (_1713)\n    {\n        _17037 *= fa_light_tint;\n    }\n    int _2333;\n    if (_1737)\n    {\n        _2333 = 0;\n    }\n    else\n    {\n        _2333 = ((_1725 > 1.5f) && (_1725 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _17048 = { l, _17037, atten, 1.0f, dist, _2333 };\n    return _17048;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _3076;\n    if (i == 0)\n    {\n        _3076 = _3088_fa_shadow_split.x;\n    }\n    else\n    {\n        float _3094;\n        if (i == 1)\n        {\n            _3094 = _3088_fa_shadow_split.y;\n        }\n        else\n        {\n            float _3102;\n            if (i == 2)\n            {\n                _3102 = _3088_fa_shadow_split.z;\n            }\n            else\n            {\n                _3102 = _3088_fa_shadow_split.w;\n            }\n            _3094 = _3102;\n        }\n        _3076 = _3094;\n    }\n    return _3076;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_3088_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3544 = fa_vsm_texel(param);\n    int _3547 = entry & 3;\n    float _3550;\n    if (_3547 == 0)\n    {\n        _3550 = _3544.x;\n    }\n    else\n    {\n        float _3558;\n        if (_3547 == 1)\n        {\n            _3558 = _3544.y;\n        }\n        else\n        {\n            float _3566;\n            if (_3547 == 2)\n            {\n                _3566 = _3544.z;\n            }\n            else\n            {\n                _3566 = _3544.w;\n            }\n            _3558 = _3566;\n        }\n        _3550 = _3558;\n    }\n    return _3550;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3593 = 0.125f * exp2(float(level));\n    float _3599 = exp2(float(got - level));\n    float _3622 = _3593 * _3599;\n    return float4(_3088_fa_vsm_win[got].xy + (floor((page + floor(((_3088_fa_vsm_win[level].xy - _3088_fa_vsm_win[got].xy) / _3593.xx) + 0.5f.xx)) / _3599.xx) * _3622), _3622, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3641 = 0.125f * exp2(float(level));\n    float2 _3650 = floor((at - _3088_fa_vsm_win[level].xy) / _3641.xx);\n    float _3652 = _3650.x;\n    bool _3653 = _3652 < 0.0f;\n    bool _3660;\n    if (!_3653)\n    {\n        _3660 = _3650.y < 0.0f;\n    }\n    else\n    {\n        _3660 = _3653;\n    }\n    bool _3667;\n    if (!_3660)\n    {\n        _3667 = _3652 >= 64.0f;\n    }\n    else\n    {\n        _3667 = _3660;\n    }\n    bool _3674;\n    if (!_3667)\n    {\n        _3674 = _3650.y >= 64.0f;\n    }\n    else\n    {\n        _3674 = _3667;\n    }\n    if (_3674)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3690 = (int2(_3088_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3650)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3690.y * 64) + _3690.x;\n    float _3702 = fa_vsm_entry(param, param_1);\n    if (_3702 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3714 = (int(_3702 + 0.5f) >> 14) & 15;\n    if (_3714 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3714;\n        float2 param_4 = _3650;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3702);\n    }\n    return float4(_3088_fa_vsm_win[level].xy + (_3650 * _3641), _3641, _3702);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3751 = int(found.w + 0.5f);\n    int _3759 = (_3751 & 16383) - 1;\n    int _3765 = int(_3088_fa_vsm_az.w + 0.5f);\n    float _3769 = found.z * 0.0078125f;\n    float _3774;\n    if (_3088_fa_shadow_bias.y > 0.0f)\n    {\n        _3774 = _3088_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3774 = found.z * 0.01171875f;\n    }\n    float _3787 = _3774 * b.z;\n    int _3813 = _3759 / _3765;\n    float2 _3824 = float2(float(_3759 - (_3813 * _3765)), float(_3813)) * 136.0f;\n    uv = ((_3824 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3787)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3088_fa_vsm_atlas.xy;\n    rect = float4((_3824 + 0.5f.xx) / _3088_fa_vsm_atlas.xy, (_3824 + 135.5f.xx) / _3088_fa_vsm_atlas.xy);\n    float _3858 = max(_3088_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3863;\n    if (_3088_fa_shadow_bias.x > 0.0f)\n    {\n        _3863 = _3088_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3863 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3787)) - _3088_fa_vsm_ax.w) * _3088_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3863 * (1.0f + (0.5f * b.w))) / _3858), _3769, _3858, ((_3769 * min(b.w, 3.0f)) * 0.5f) / _3858);\n    fa_vsm_fresh = float(_3751 >> 18);\n    return (_3751 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _3391 = max(_3088_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _3396 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3402 = sqrt(1.0f - (_3396 * _3396));\n    float _3410 = min(_3402 / max(_3396, 0.20000000298023223876953125f), 4.0f);\n    float _3415;\n    if (_3088_fa_shadow_bias.y > 0.0f)\n    {\n        _3415 = _3088_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3415 = 1.5f * _3088_fa_shadow_info[ci].x;\n    }\n    float4 _3440 = mul(float4(world + (n * (_3415 * _3402)), 1.0f), _3088_fa_shadow_mat[ci]);\n    rect = _3088_fa_shadow_rect[ci];\n    uv = _3440.xy;\n    z = 0.0f.xxxx;\n    float _3448 = _3440.x;\n    bool _3451 = _3448 < rect.x;\n    bool _3460;\n    if (!_3451)\n    {\n        _3460 = _3448 > rect.z;\n    }\n    else\n    {\n        _3460 = _3451;\n    }\n    bool _3469;\n    if (!_3460)\n    {\n        _3469 = _3440.y < rect.y;\n    }\n    else\n    {\n        _3469 = _3460;\n    }\n    bool _3478;\n    if (!_3469)\n    {\n        _3478 = _3440.y > rect.w;\n    }\n    else\n    {\n        _3478 = _3469;\n    }\n    bool _3485;\n    if (!_3478)\n    {\n        _3485 = _3440.z > 1.0f;\n    }\n    else\n    {\n        _3485 = _3478;\n    }\n    if (_3485)\n    {\n        return false;\n    }\n    float _3494;\n    if (_3088_fa_shadow_bias.x > 0.0f)\n    {\n        _3494 = _3088_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3494 = 1.5f * _3088_fa_shadow_info[ci].x;\n    }\n    z = float4(_3440.z - ((_3494 * (1.0f + (0.5f * _3410))) / _3391), _3088_fa_shadow_info[ci].x, _3391, ((_3088_fa_shadow_info[ci].x * min(_3410, 3.0f)) * 0.5f) / _3391);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _3135 = fa_shadow_depth(param, param_1);\n    float _3139;\n    if (conv.x < 0.5f)\n    {\n        _3139 = _3135;\n    }\n    else\n    {\n        _3139 = (conv.y * conv.z) / (conv.z - (_3135 * (conv.z - conv.y)));\n    }\n    return _3139;\n}\n\nfloat fa_shadow_noise()\n{\n    float _3037;\n    if (gl_FragCoord.x >= _1277_fa_stereo_px.x)\n    {\n        _3037 = _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _3037 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_3037, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _3185 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _3191 = float2(cos(_3185), sin(_3185));\n    float2 dir = _3191;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _3200;\n        if (k < 0.0f)\n        {\n            _3200 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _3200 = k;\n        }\n        float _3222 = clamp((_3200 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3240 = sqrt((float(i) + 0.5f) * 0.0625f) * _3222;\n            float2 param_3 = uv + (dir * (_3088_fa_shadow_bias.zw * _3240));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _3254 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3254 < (zr - (_3240 * plane)))\n            {\n                sum += _3254;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _3282 = sum / cnt;\n        float _3292;\n        if (k < 0.0f)\n        {\n            _3292 = (-k) / max(_3282, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _3292 = k;\n        }\n        fa_shadow_want = ((max(zr - _3282, 0.0f) * unit) * _3292) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _3191;\n    }\n    float lit = 0.0f;\n    int _3326 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3326; i_1++)\n    {\n        float _3345 = sqrt((float(i_1) + 0.5f) / float(_3326)) * radius;\n        float2 param_7 = uv + (dir * (_3088_fa_shadow_bias.zw * _3345));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_3345 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3326);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_1277_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4846 = int(_3088_fa_shadow_cfg.x + 0.5f);\n    if (_4846 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4855 = _3088_fa_shadow_lcfg.y > 0.5f;\n    float _4865 = dot(world - _3088_fa_shadow_eye.xyz, _3088_fa_shadow_fwd.xyz);\n    float _4868;\n    if (_4855)\n    {\n        _4868 = _3088_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4846 - 1;\n        _4868 = fa_shadow_split_at(param);\n    }\n    if (_4865 > _4868)\n    {\n        return 1.0f;\n    }\n    int _4890 = int(_3088_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4855)\n    {\n        int _4907 = int(_3088_fa_vsm_sel.w + 0.5f);\n        float _4922 = log2(max(((_3088_fa_vsm_sel.x * _4865) + _3088_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _3088_fa_vsm_sel.z;\n        int _4927 = clamp(int(floor(_4922)), 0, _4907);\n        own = _4927;\n        if (((_3088_fa_shadow_cfg.y > 0.0f) && (_4922 > 0.0f)) && (_4927 < _4907))\n        {\n            t = clamp((frac(_4922) - (1.0f - _3088_fa_shadow_cfg.y)) / _3088_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4952 = (_4890 == 2) && (own < _4907);\n        wide = _4952;\n        int _4954;\n        if (_4952)\n        {\n            _4954 = min((own + 2), _4907);\n        }\n        else\n        {\n            _4954 = own;\n        }\n        m = _4954;\n        end = _4907 + 1;\n        tries = _4907 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4970 = _4846 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4865 > _3088_fa_shadow_split.x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            m = 1;\n        }\n        bool _4981 = _4846 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4865 > _3088_fa_shadow_split.y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            m = 2;\n        }\n        bool _4992 = _4846 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4865 > _3088_fa_shadow_split.z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            m = 3;\n        }\n        int _5003 = min(_4846, 4);\n        end = _5003;\n        tries = _5003;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4855)\n    {\n        pa = float4(dot(world, _3088_fa_vsm_ax.xyz), dot(world, _3088_fa_vsm_ay.xyz), dot(n, _3088_fa_vsm_ax.xyz), dot(n, _3088_fa_vsm_ay.xyz));\n        float _5039 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _5045 = sqrt(1.0f - (_5039 * _5039));\n        pb = float4(dot(world, _3088_fa_vsm_az.xyz), dot(n, _3088_fa_vsm_az.xyz), _5045, min(_5045 / max(_5039, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _5138;\n    int _5209;\n    float _5237;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4855)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _5092 = fa_vsm_page_at(param_1, param_2);\n            float _5094 = _5092.w;\n            bool _5095 = _5094 >= 0.0f;\n            has = _5095;\n            none = (_5094 > (-1.5f)) && (!_5095);\n            if (_5095)\n            {\n                float4 param_3 = _5092;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _5115 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5115;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _5131 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5131;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _5138 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _5138 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4890;\n            float param_25 = _3088_fa_shadow_cfg.w;\n            float param_26 = _5138;\n            float _5180 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _5180;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _5209 = end;\n            }\n            else\n            {\n                _5209 = m + 1;\n            }\n            m = _5209;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4855)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_3088_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5237 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5237 = _3088_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _5256 = _3088_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _5237, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4865 - (fa_shadow_split_at(param_29) - _5256)) / _5256, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4855)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4855)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _5305 = max(_3088_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _3088_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4865 - (_3088_fa_shadow_split.x - _5305)) / _5305, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _5326;\n        if ((found + 1) < _4846)\n        {\n            _5326 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _5326 = 1.0f;\n        }\n        s = lerp(s, _5326, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5516 = _1277_fa_ct_b.y > 0.5f;\n    bool _5522;\n    if (_5516)\n    {\n        _5522 = _1277_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    if (_5522)\n    {\n        float _5536 = dot(_1277_fa_ct_fwd.xyz, fa_world_pos) + _1277_fa_ct_fwd.w;\n        float4 _5544 = float4(fa_world_pos, 1.0f);\n        float _5550 = dot(_1277_fa_ct_vpw, _5544);\n        if (_5550 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5569 = float2(dot(_1277_fa_ct_vpx, _5544), dot(_1277_fa_ct_vpy, _5544)) / _5550.xx;\n            float _5574 = (_5569.x * 0.5f) + 0.5f;\n            float _5578;\n            if (_1277_fa_ct_a.y > 0.5f)\n            {\n                _5578 = (_5569.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5578 = 0.5f - (_5569.y * 0.5f);\n            }\n            bool _5594 = _5574 >= 0.0f;\n            bool _5600;\n            if (_5594)\n            {\n                _5600 = _5574 < 1.0f;\n            }\n            else\n            {\n                _5600 = _5594;\n            }\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5578 >= 0.0f;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5578 < 1.0f;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            if (_5612)\n            {\n                int2 _5628 = clamp(int2(float2(_5574, _5578) * _1277_fa_ct_a.zw), int2(0, 0), int2(_1277_fa_ct_a.zw) - int2(1, 1));\n                float4 _5635 = fa_screen_tex.Load(int3(_5628, 0));\n                bool _5638 = _5635.w > 0.5f;\n                bool _5654;\n                if (_5638)\n                {\n                    _5654 = abs(_5536 - _5635.x) <= (((0.00200000009499490261077880859375f * _5536) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5654 = _5638;\n                }\n                if (_5654)\n                {\n                    rt_hit = true;\n                    rt_vis = _5635.y;\n                    if (_1277_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5674 = fa_screen_tex.Load(int3(_5628 + int2(int(_1277_fa_ct_a.z), 0), 0));\n                        float _5675 = _5674.x;\n                        if (_5675 < 16777214.0f)\n                        {\n                            float param = _5675;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5688 = _1277_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5688)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5701 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5701;\n    }\n    if (rt_hit)\n    {\n        float _5706;\n        if (_5688)\n        {\n            _5706 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5706 = rt_vis;\n        }\n        return _5706;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5724 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5731 = fa_screen_tex.Load(int3(_5724, 0));\n    bool _5734 = _5731.w > 0.5f;\n    bool _5744;\n    if (_5734)\n    {\n        _5744 = abs(d - _5731.x) <= tol;\n    }\n    else\n    {\n        _5744 = _5734;\n    }\n    if (_5744)\n    {\n        best = min(best, mod(floor(_5731.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5724;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3921 = int(face.y + 0.5f);\n    int _3932 = 32 >> _3921;\n    int _3935 = 32 >> ((want < _3921) ? _3921 : want);\n    int n = _3935;\n    float2 _3947 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3959 = int2(clamp(floor(_3947 * float(_3935)), 0.0f.xx, float(_3935 - 1).xx));\n    int2 page = _3959;\n    int _3977 = (((((_3932 * _3932) - (_3935 * _3935)) * 4) / 3) + (_3959.y * _3935)) + _3959.x;\n    int param = int(face.x + 0.5f) + (_3977 >> 2);\n    float4 _3987 = fa_light_texel(param);\n    int _3990 = _3977 & 3;\n    float _3994;\n    if (_3990 == 0)\n    {\n        _3994 = _3987.x;\n    }\n    else\n    {\n        float _4002;\n        if (_3990 == 1)\n        {\n            _4002 = _3987.y;\n        }\n        else\n        {\n            float _4010;\n            if (_3990 == 2)\n            {\n                _4010 = _3987.z;\n            }\n            else\n            {\n                _4010 = _3987.w;\n            }\n            _4002 = _4010;\n        }\n        _3994 = _4002;\n    }\n    if (_3994 < 0.5f)\n    {\n        return -1;\n    }\n    int _4029 = int(_3994 + 0.5f);\n    int _4033 = (_4029 >> 14) & 15;\n    int _4035 = 32 >> _4033;\n    n = _4035;\n    float _4038 = float(_4035);\n    page = int2(clamp(floor(_3947 * _4038), 0.0f.xx, float(_4035 - 1).xx));\n    int _4050 = (_4029 & 16383) - 1;\n    int _4055 = int(_3088_fa_vsm_az.w + 0.5f);\n    float _4066 = ((2.0f * face.z) * q.z) / (_4038 * 128.0f);\n    float _4071;\n    if (biases.y > 0.0f)\n    {\n        _4071 = biases.y;\n    }\n    else\n    {\n        _4071 = 1.5f * _4066;\n    }\n    float3 _4085 = q + (dq * _4071);\n    float _4093 = _4085.z;\n    int _4113 = _4050 / _4055;\n    float2 _4123 = float2(float(_4050 - (_4113 * _4055)), float(_4113)) * 136.0f;\n    uv = ((_4123 + 4.0f.xx) + clamp(((((_4085.xy / ((2.0f * face.z) * max(_4093, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _3088_fa_vsm_atlas.xy;\n    rect = float4((_4123 + 0.5f.xx) / _3088_fa_vsm_atlas.xy, (_4123 + 135.5f.xx) / _3088_fa_vsm_atlas.xy);\n    float _4153;\n    if (biases.x > 0.0f)\n    {\n        _4153 = biases.x;\n    }\n    else\n    {\n        _4153 = 1.5f * _4066;\n    }\n    z = float4(_4093 - (_4153 * (1.0f + (0.5f * biases.z))), _4066, (_4066 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_4029 >> 18);\n    return _4033;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _4187 = _1277_fa_pbr.z < 0.5f;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = _3088_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0f;\n    }\n    int param = (int(_3088_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _4207 = fa_light_texel(param);\n    float _4208 = _4207.x;\n    if (_4208 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _4217 = int(_4208 + 0.5f);\n    int param_1 = _4217;\n    float4 _4221 = fa_light_texel(param_1);\n    int param_2 = _4217 + 1;\n    float4 _4226 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _4229 = _4221.y;\n    if (_4229 > 0.0f)\n    {\n        float _4246 = 1.0f - smoothstep(0.75f * _4229, _4229, length(world - _3088_fa_shadow_eye.xyz));\n        fade = _4246;\n        if (_4246 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _4254 = _4221.x;\n    bool _4255 = _4254 > 2.5f;\n    int face = 0;\n    bool _4259 = _4254 > 3.5f;\n    bool _4271;\n    if (!_4259)\n    {\n        bool _4264 = !_4255;\n        bool _4270;\n        if (_4264)\n        {\n            _4270 = _4254 > 1.5f;\n        }\n        else\n        {\n            _4270 = _4264;\n        }\n        _4271 = _4270;\n    }\n    else\n    {\n        _4271 = _4259;\n    }\n    if (_4271)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4285 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _4291 = sqrt(1.0f - (_4285 * _4285));\n    int _4296 = int(_4221.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4255)\n    {\n        int param_4 = _4217 + 2;\n        float4 _4315 = fa_light_texel(param_4);\n        int param_5 = (_4217 + 3) + face;\n        float4 _4322 = fa_light_texel(param_5);\n        if (_4322.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _4333 = world - lpos;\n        float3 axis;\n        if (_4259)\n        {\n            int param_6 = face;\n            float3 param_7 = _4333;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4291;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4217 + 4;\n            float3 _4363 = fa_light_texel(param_12).xyz;\n            int param_13 = _4217 + 5;\n            float3 _4369 = fa_light_texel(param_13).xyz;\n            int param_14 = _4217 + 6;\n            float3 _4375 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_4333, _4363), dot(_4333, _4369), dot(_4333, _4375));\n            float3 _4395 = float3(dot(n, _4363), dot(n, _4369), dot(n, _4375));\n            axis = _4395;\n            dq = _4395 * _4291;\n        }\n        planes = _4315.xy;\n        bool _4405 = q.z < _4315.x;\n        bool _4414;\n        if (!_4405)\n        {\n            _4414 = q.z > planes.y;\n        }\n        else\n        {\n            _4414 = _4405;\n        }\n        bool _4427;\n        if (!_4414)\n        {\n            _4427 = abs(q.x) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4427 = _4414;\n        }\n        bool _4440;\n        if (!_4427)\n        {\n            _4440 = abs(q.y) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4440 = _4427;\n        }\n        if (_4440)\n        {\n            return 1.0f;\n        }\n        float _4447 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_4226.xy, min(sqrt(1.0f - (_4447 * _4447)) / max(abs(dot(n, _4333)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_4322.xy, _4315.w, 0.0f);\n        int _4520 = clamp(int(floor(log2(max(max((_3088_fa_vsm_sel.x * dot(world - _3088_fa_shadow_eye.xyz, _3088_fa_shadow_fwd.xyz)) + _3088_fa_vsm_sel.y, 0.0f) / max(_4315.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _4226.z)), int(_4322.z + 0.5f), 5);\n        own = _4520;\n        bool _4525 = (_4296 == 2) && (_4520 < 5);\n        wide = _4525;\n        tries = _4525 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4534 = (_4217 + 2) + (face * 6);\n        int param_15 = _4534;\n        int param_16 = _4534 + 1;\n        int param_17 = _4534 + 3;\n        float4 _4548 = fa_light_texel(param_17);\n        int param_18 = _4534 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4534 + 5;\n        float4 _4557 = fa_light_texel(param_19);\n        float _4569 = _4557.x * max(dot(_4548, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4586 = clamp(dot(n, _4548.xyz), -1.0f, 1.0f);\n        float _4605 = min(sqrt(1.0f - (_4586 * _4586)) / max(abs(dot(n, world - lpos)) / max(dot(_4548, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4608 = _4226.y;\n        float _4610;\n        if (_4608 > 0.0f)\n        {\n            _4610 = _4608;\n        }\n        else\n        {\n            _4610 = 1.5f * _4569;\n        }\n        float4 _4630 = float4(world + (n * (_4610 * _4291)), 1.0f);\n        float _4634 = dot(_4548, _4630);\n        if (_4634 < _4557.y)\n        {\n            return 1.0f;\n        }\n        float2 _4651 = float2(dot(fa_light_texel(param_15), _4630), dot(fa_light_texel(param_16), _4630)) / _4634.xx;\n        uv = _4651;\n        bool _4656 = _4651.x < rect.x;\n        bool _4665;\n        if (!_4656)\n        {\n            _4665 = uv.x > rect.z;\n        }\n        else\n        {\n            _4665 = _4656;\n        }\n        bool _4674;\n        if (!_4665)\n        {\n            _4674 = uv.y < rect.y;\n        }\n        else\n        {\n            _4674 = _4665;\n        }\n        bool _4683;\n        if (!_4674)\n        {\n            _4683 = uv.y > rect.w;\n        }\n        else\n        {\n            _4683 = _4674;\n        }\n        if (_4683)\n        {\n            return 1.0f;\n        }\n        float _4689 = _4226.x;\n        float _4691;\n        if (_4689 > 0.0f)\n        {\n            _4691 = _4689;\n        }\n        else\n        {\n            _4691 = 1.5f * _4569;\n        }\n        z = float4(_4634 - (_4691 * (1.0f + (0.5f * _4605))), _4569, (_4569 * min(_4605, 3.0f)) * 0.5f, 0.0f);\n        planes = _4557.yz;\n    }\n    float s = -1.0f;\n    int _4731;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4763;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4255)\n        {\n            if (wide)\n            {\n                _4731 = min((own + 2), 5);\n            }\n            else\n            {\n                _4731 = own;\n            }\n            int param_20 = _4731;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4752 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4752;\n            if (_4752 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4763 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4763 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _4296;\n        float param_37 = _4221.w;\n        float param_38 = _4763;\n        float _4806 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4806 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4806;\n        if (_4255)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4826;\n    if (s < 0.0f)\n    {\n        _4826 = 1.0f;\n    }\n    else\n    {\n        _4826 = lerp(1.0f, s, fade);\n    }\n    return _4826;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _6107 = _1277_fa_ct_b.w > 0.5f;\n    bool _6113;\n    if (_6107)\n    {\n        _6113 = _1277_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _6113 = _6107;\n    }\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = _3088_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    if (_6119)\n    {\n        int param = (int(_3088_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _6131 = fa_light_texel(param);\n        float _6132 = _6131.z;\n        if (_6132 > 0.5f)\n        {\n            traced = true;\n            float _6145 = dot(_1277_fa_ct_fwd.xyz, world) + _1277_fa_ct_fwd.w;\n            float _6150 = fa_rt_slope;\n            float _6151 = ((0.00200000009499490261077880859375f * _6145) + 0.00999999977648258209228515625f) + _6150;\n            float4 _6157 = float4(world, 1.0f);\n            float _6162 = dot(_1277_fa_ct_vpw, _6157);\n            if (_6162 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _6179 = float2(dot(_1277_fa_ct_vpx, _6157), dot(_1277_fa_ct_vpy, _6157)) / _6162.xx;\n                float _6184 = (_6179.x * 0.5f) + 0.5f;\n                float _6188;\n                if (_1277_fa_ct_a.y > 0.5f)\n                {\n                    _6188 = (_6179.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _6188 = 0.5f - (_6179.y * 0.5f);\n                }\n                bool _6204 = _6184 >= 0.0f;\n                bool _6210;\n                if (_6204)\n                {\n                    _6210 = _6184 < 1.0f;\n                }\n                else\n                {\n                    _6210 = _6204;\n                }\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6188 >= 0.0f;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6188 < 1.0f;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                if (_6222)\n                {\n                    int2 _6229 = int2(_1277_fa_ct_a.zw);\n                    int2 _6240 = clamp(int2(float2(_6184, _6188) * _1277_fa_ct_a.zw), int2(0, 0), _6229 - int2(1, 1));\n                    bool _6243 = _6132 < 1.5f;\n                    float _6244;\n                    if (_6243)\n                    {\n                        _6244 = 1.0f;\n                    }\n                    else\n                    {\n                        _6244 = (_6132 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _6258 = fa_screen_tex.Load(int3(_6240, 0));\n                    bool _6261 = _6258.w > 0.5f;\n                    bool _6271;\n                    if (_6261)\n                    {\n                        _6271 = abs(_6145 - _6258.x) <= _6151;\n                    }\n                    else\n                    {\n                        _6271 = _6261;\n                    }\n                    if (_6271)\n                    {\n                        best = mod(floor(_6258.z / _6244), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _6240;\n                    }\n                    else\n                    {\n                        int2 param_1 = _6240 + int2(-1, -1);\n                        int2 param_2 = _6229;\n                        float param_3 = _6145;\n                        float param_4 = _6151;\n                        float param_5 = _6244;\n                        float param_6 = best;\n                        float _6296 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _6296;\n                        int2 param_7 = _6240 + int2(0, -1);\n                        int2 param_8 = _6229;\n                        float param_9 = _6145;\n                        float param_10 = _6151;\n                        float param_11 = _6244;\n                        float param_12 = _6296;\n                        float _6310 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _6310;\n                        int2 param_13 = _6240 + int2(1, -1);\n                        int2 param_14 = _6229;\n                        float param_15 = _6145;\n                        float param_16 = _6151;\n                        float param_17 = _6244;\n                        float param_18 = _6310;\n                        float _6324 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _6324;\n                        int2 param_19 = _6240 + int2(-1, 0);\n                        int2 param_20 = _6229;\n                        float param_21 = _6145;\n                        float param_22 = _6151;\n                        float param_23 = _6244;\n                        float param_24 = _6324;\n                        float _6338 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _6338;\n                        int2 param_25 = _6240 + int2(1, 0);\n                        int2 param_26 = _6229;\n                        float param_27 = _6145;\n                        float param_28 = _6151;\n                        float param_29 = _6244;\n                        float param_30 = _6338;\n                        float _6352 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _6352;\n                        int2 param_31 = _6240 + int2(-1, 1);\n                        int2 param_32 = _6229;\n                        float param_33 = _6145;\n                        float param_34 = _6151;\n                        float param_35 = _6244;\n                        float param_36 = _6352;\n                        float _6366 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _6366;\n                        int2 param_37 = _6240 + int2(0, 1);\n                        int2 param_38 = _6229;\n                        float param_39 = _6145;\n                        float param_40 = _6151;\n                        float param_41 = _6244;\n                        float param_42 = _6366;\n                        float _6380 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _6380;\n                        int2 param_43 = _6240 + int2(1, 1);\n                        int2 param_44 = _6229;\n                        float param_45 = _6145;\n                        float param_46 = _6151;\n                        float param_47 = _6244;\n                        float param_48 = _6380;\n                        float _6394 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _6394;\n                    }\n                    if ((_1277_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _6413 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_6229.x, 0), 0));\n                        float _6417;\n                        if (_6243)\n                        {\n                            _6417 = _6413.y;\n                        }\n                        else\n                        {\n                            float _6425;\n                            if (_6132 < 2.5f)\n                            {\n                                _6425 = _6413.z;\n                            }\n                            else\n                            {\n                                _6425 = _6413.w;\n                            }\n                            _6417 = _6425;\n                        }\n                        if (_6417 < 16777214.0f)\n                        {\n                            float param_49 = _6417;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6444 = !traced;\n    bool _6451;\n    if (!_6444)\n    {\n        _6451 = _1277_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6451 = _6444;\n    }\n    if (_6451)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6464 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6464;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8595 = _1277_fa_ct_a.x < 0.5f;\n    bool _8602;\n    if (!_8595)\n    {\n        _8602 = _3088_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8602 = _8595;\n    }\n    if (_8602)\n    {\n        return 1.0f;\n    }\n    int param = (int(_3088_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8615 = fa_light_texel(param);\n    float _8616 = _8615.y;\n    float len = _8616;\n    if (_8616 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8626 = _1277_fa_stereo_px.x > 0.0f;\n    bool _8634;\n    if (_8626)\n    {\n        _8634 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _8634 = _8626;\n    }\n    float4 _8635;\n    if (_8634)\n    {\n        _8635 = _1277_fa_camera_pos_r;\n    }\n    else\n    {\n        _8635 = _1277_fa_camera_pos;\n    }\n    float _8646 = length(world - _8635.xyz);\n    float _8655 = 1.0f - smoothstep(0.5f * _1277_fa_ct_b.x, _1277_fa_ct_b.x, _8646);\n    if (_8655 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8661 = len;\n    float _8664 = min(_8661, 0.89999997615814208984375f * dist);\n    len = _8664;\n    float _8669 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8646);\n    float _8674 = _8669 + (0.5f * _8664);\n    float3 _8680 = world + (gn * _8669);\n    float _8682 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8743;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8697 = (float(k) + _8682) * 0.083333335816860198974609375f;\n        float3 _8705 = _8680 + (l * (_8697 * len));\n        float4 _8711 = float4(_8705, 1.0f);\n        float _8716 = dot(_1277_fa_ct_vpw, _8711);\n        if (_8716 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8734 = float2(dot(_1277_fa_ct_vpx, _8711), dot(_1277_fa_ct_vpy, _8711)) / _8716.xx;\n        float _8738 = _8734.x * 0.5f;\n        float _8739 = _8738 + 0.5f;\n        if (_1277_fa_ct_a.y > 0.5f)\n        {\n            _8743 = (_8734.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8743 = 0.5f - (_8734.y * 0.5f);\n        }\n        bool _8759 = _8739 < 0.0f;\n        bool _8766;\n        if (!_8759)\n        {\n            _8766 = _8739 >= 1.0f;\n        }\n        else\n        {\n            _8766 = _8759;\n        }\n        bool _8773;\n        if (!_8766)\n        {\n            _8773 = _8743 < 0.0f;\n        }\n        else\n        {\n            _8773 = _8766;\n        }\n        bool _8780;\n        if (!_8773)\n        {\n            _8780 = _8743 >= 1.0f;\n        }\n        else\n        {\n            _8780 = _8773;\n        }\n        if (_8780)\n        {\n            break;\n        }\n        float4 _8804 = fa_screen_tex.Load(int3(clamp(int2(float2(_8739, _8743) * _1277_fa_ct_a.zw), int2(0, 0), int2(_1277_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8804.w < 0.5f)\n        {\n            continue;\n        }\n        float _8822 = (dot(_1277_fa_ct_fwd.xyz, _8705) + _1277_fa_ct_fwd.w) - _8804.x;\n        if ((_8822 > _8669) && (_8822 < _8674))\n        {\n            occ = max(occ, (1.0f - (_8697 * _8697)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8739, 0.5f - _8738), min(_8743, 1.0f - _8743))));\n        }\n    }\n    return 1.0f - (occ * _8655);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9520 = fa_baked_keep(param);\n    if (_9520 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _17118 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _17118;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9546 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _17120 = _9546.color;\n    float _17121 = _9546.attenuation;\n    float _17122 = _9546.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9550 = shadow_always || fa_light_is_area;\n    bool _9557;\n    if (!_9550)\n    {\n        _9557 = _3088_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9557 = _9550;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = dot(seen, _9546.direction) > 0.0f;\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    bool _9575;\n    if (!_9566)\n    {\n        _9575 = dot(coat, _9546.direction) > 0.0f;\n    }\n    else\n    {\n        _9575 = _9566;\n    }\n    bool _9582;\n    if (_9575)\n    {\n        _9582 = _9546.type == 0;\n    }\n    else\n    {\n        _9582 = _9575;\n    }\n    if (_9582 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9546.direction;\n        float _9593 = fa_shadow_factor(param_5, param_6);\n        _17122 = _9593;\n        _17120 = (_17120 * _9593) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9610;\n        if (_9575)\n        {\n            _9610 = _9546.type != 0;\n        }\n        else\n        {\n            _9610 = _9575;\n        }\n        bool _9616;\n        if (_9610)\n        {\n            _9616 = _17121 > 0.0f;\n        }\n        else\n        {\n            _9616 = _9610;\n        }\n        if (_9616)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9546.direction;\n            float _9635 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _17122 = _9635;\n            _17120 = (_17120 * _9635) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9654;\n    if (_9575)\n    {\n        _9654 = _1277_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9654 = _9575;\n    }\n    bool _9660;\n    if (_9654)\n    {\n        _9660 = _17121 > 0.0f;\n    }\n    else\n    {\n        _9660 = _9654;\n    }\n    if (_9660)\n    {\n        float _9667;\n        if (_9546.type == 0)\n        {\n            _9667 = 1000000000.0f;\n        }\n        else\n        {\n            _9667 = _9546._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9546.direction;\n        float param_18 = _9667;\n        float _9685 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _17122 *= _9685;\n        _17120 *= _9685;\n    }\n    float _9698 = _17121;\n    float _9699 = _9698 * _9520;\n    _17121 = _9699;\n    float3 _9703 = _17120;\n    float3 _9704 = _9703 * _9520;\n    _17120 = _9704;\n    LightSample _17137 = { _9546.direction, _9704, _9699, _17122, _9546._distance, _9546.type };\n    return _17137;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9775 = v - (n * dot(v, n));\n    float3 t = _9775;\n    float _9779 = dot(_9775, _9775);\n    float l2 = _9779;\n    if (_9779 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9789;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9789 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9789 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9789;\n        l2 = dot(_9789, _9789);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _10176;\n    if ((j == 0) || (j == 7))\n    {\n        _10176 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _10186;\n        if ((j == 3) || (j == 4))\n        {\n            _10186 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _10186 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _10176 = _10186;\n    }\n    float _10207;\n    if ((j == 1) || (j == 2))\n    {\n        _10207 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _10216;\n        if ((j == 5) || (j == 6))\n        {\n            _10216 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _10216 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _10207 = _10216;\n    }\n    return (pc + (ex * _10176)) + (ey * _10207);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9824 = dot(a, a);\n    float _9828 = dot(b, b);\n    if ((_9824 < 1.0000000195414813782625560981111e-24f) || (_9828 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9842 = a * rsqrt(_9824);\n    float3 _9847 = b * rsqrt(_9828);\n    float _9851 = dot(_9842, _9847);\n    float _9854 = abs(_9851);\n    float g = (((((((((((0.0416471660137176513671875f * _9854) - 0.1924748718738555908203125f) * _9854) + 0.4179156124591827392578125f) * _9854) - 0.616057217121124267578125f) * _9854) + 0.777722418308258056640625f) * _9854) - 0.999542415142059326171875f) * _9854) + 1.570791721343994140625f;\n    if (_9851 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9851 * _9851), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9842, _9847) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9911 = a.z > 0.0f;\n    bool _9915 = b.z > 0.0f;\n    if (_9911 && _9915)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9911 != _9915)\n        {\n            float3 _9950 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9950.z = 0.0f;\n            if (_9911)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9950;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9950;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9950;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9950;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9999 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _10025 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _10051 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _10077 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9999;\n    float3 param_1 = _10025;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _10025;\n    float3 param_7 = _10051;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _10051;\n    float3 param_13 = _10077;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _10077;\n    float3 param_19 = _9999;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _10245 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _10263;\n    for (int k = 0; k < (2 * _10245); k++)\n    {\n        bool _10260 = k >= _10245;\n        if (_10260)\n        {\n            _10263 = k - _10245;\n        }\n        else\n        {\n            _10263 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_10245 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10309 = 2 * _10263;\n            int param_4 = _10309 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10309 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10309 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _10346 = _10260.xxxx;\n        float4 param_16 = float4(_10346.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _10346.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _10346.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _10346.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _10357 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10260)\n        {\n            float2 _17475 = sum;\n            _17475.y = _17475.y + _10357;\n            sum = _17475;\n        }\n        else\n        {\n            float2 _17478 = sum;\n            _17478.x = _17478.x + _10357;\n            sum = _17478;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _10381 = fa_light_base(param);\n    int param_1 = _10381;\n    int param_2 = _10381 + 1;\n    int param_3 = _10381 + 2;\n    int param_4 = _10381 + 4;\n    float4 _10403 = fa_light_texel(param_4);\n    int param_5 = _10381 + 5;\n    float4 _10408 = fa_light_texel(param_5);\n    int param_6 = _10381 + 6;\n    float4 _10413 = fa_light_texel(param_6);\n    float _10414 = _10413.w;\n    float3 _10419 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10421 = _10414 < 1.5f;\n    bool _10428;\n    if (_10421)\n    {\n        _10428 = dot(normalize(fa_light_texel(param_3).xyz), _10419) >= 0.0f;\n    }\n    else\n    {\n        _10428 = _10421;\n    }\n    if (_10428)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10437 = (_10414 > 0.5f) && _10421;\n    float _10441 = _10437 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10444 = _10403.xyz;\n    float _10446 = _10403.w;\n    float3 _10452 = _10408.xyz;\n    float _10454 = _10408.w;\n    float3 up = _10452 * (_10454 * _10441);\n    float _10460;\n    if (_10437)\n    {\n        _10460 = (3.1415927410125732421875f * _10446) * _10446;\n    }\n    else\n    {\n        _10460 = (4.0f * _10446) * _10454;\n    }\n    if (_10414 > 1.5f)\n    {\n        float3 _10486 = cross(_10444, -_10419);\n        float3 perp = _10486;\n        float _10490 = dot(_10486, _10486);\n        float3 _10493;\n        if (_10490 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10493 = perp * rsqrt(_10490);\n        }\n        else\n        {\n            _10493 = _10452;\n        }\n        perp = _10493;\n        up = _10493 * _10454;\n    }\n    float _10514 = max(_10460, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10524 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10524;\n    float3 param_10 = n;\n    float3 param_11 = _10419;\n    float3 param_12 = _10524;\n    float3 param_13 = n;\n    float3 param_14 = _10444 * (_10446 * _10441);\n    float3 param_15 = _10524;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10555 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10555;\n    float2 param_21 = _10555 + float2(64.0f, 0.0f);\n    float4 _10565 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10414;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10577 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10577.x) + (((f0 * _10565.x) + ((f90.xxx - f0) * _10565.y)) * _10577.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_10419, _10419)) + _10514) / _10514) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _8206 = 1.0f / alpha;\n    return ((2.0f + _8206) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _8206)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _8241 = max(dot(L.nc, l), 0.0f);\n    float _8247 = max(dot(L.nc, h), 0.0f);\n    float _8256 = ((_8247 * _8247) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _8256) * _8256)) * (0.5f / max(lerp((2.0f * _8241) * L.coat_ndv, _8241 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _8241)) * _8241;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10614;\n    if (L.sheen_on)\n    {\n        _10614 = L.sheen_scale;\n    }\n    else\n    {\n        _10614 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10614);\n    float3 _10627 = normalize(l + v);\n    int param = li;\n    float3 _10638 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10647 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10627), 0.0f);\n        float param_3 = _10647;\n        float param_4 = ndv;\n        result += ((L.sheen * _10638) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10647)) * _10647) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10627;\n        float param_8 = max(dot(v, _10627), 0.0f);\n        result += (_10638 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _8109 = tdh / at;\n    float _8113 = bdh / ab;\n    float _8125 = ((_8109 * _8109) + (_8113 * _8113)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _8125) * _8125);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _8309 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _8313 = max(_8309 * 0.25f, 1.0f);\n    float _8335 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _8339 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _8335) * pow(sqrt(max(1.0f - (_8335 * _8335), 0.0f)), _8309)) * (_8309 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _8339) * pow(sqrt(max(1.0f - (_8339 * _8339), 0.0f)), _8313)) * (_8313 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _8386 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _8399 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8465 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8465) * _8465);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_8399 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _8386);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _8399;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_8399 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _8386, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _8386));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5765 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5772 = fa_screen_tex.Load(int3(_5765, 0));\n    float _5778 = abs(d - _5772.x);\n    if ((_5772.w > 0.5f) && (_5778 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5778;\n        fa_rt_many_px = _5765;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5795 = float4(world, 1.0f);\n    float2 _5814 = float2(dot(_1277_fa_ct_vpx, _5795), dot(_1277_fa_ct_vpy, _5795)) / max(dot(_1277_fa_ct_vpw, _5795), 9.9999997473787516355514526367188e-05f).xx;\n    float _5823;\n    if (_1277_fa_ct_a.y > 0.5f)\n    {\n        _5823 = (_5814.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5823 = 0.5f - (_5814.y * 0.5f);\n    }\n    int2 _5841 = int2(_1277_fa_ct_a.zw);\n    int2 _5852 = clamp(int2(float2((_5814.x * 0.5f) + 0.5f, _5823) * _1277_fa_ct_a.zw), int2(0, 0), _5841 - int2(1, 1));\n    float _5861 = dot(_1277_fa_ct_fwd.xyz, world) + _1277_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5852;\n    int2 param_1 = _5841;\n    float param_2 = _5861;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5861)))\n    {\n        int2 param_3 = _5852 + int2(-1, 0);\n        int2 param_4 = _5841;\n        float param_5 = _5861;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5852 + int2(1, 0);\n        int2 param_7 = _5841;\n        float param_8 = _5861;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5852 + int2(0, -1);\n        int2 param_10 = _5841;\n        float param_11 = _5861;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5852 + int2(0, 1);\n        int2 param_13 = _5841;\n        float param_14 = _5861;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5852 + int2(-1, -1);\n        int2 param_16 = _5841;\n        float param_17 = _5861;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5852 + int2(1, -1);\n        int2 param_19 = _5841;\n        float param_20 = _5861;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5852 + int2(-1, 1);\n        int2 param_22 = _5841;\n        float param_23 = _5861;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5852 + int2(1, 1);\n        int2 param_25 = _5841;\n        float param_26 = _5861;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5852 + int2(-2, 0);\n        int2 param_28 = _5841;\n        float param_29 = _5861;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5852 + int2(2, 0);\n        int2 param_31 = _5841;\n        float param_32 = _5861;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5852 + int2(0, -2);\n        int2 param_34 = _5841;\n        float param_35 = _5861;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5852 + int2(0, 2);\n        int2 param_37 = _5841;\n        float param_38 = _5861;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5852 + int2(-2, -2);\n        int2 param_40 = _5841;\n        float param_41 = _5861;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5852 + int2(2, -2);\n        int2 param_43 = _5841;\n        float param_44 = _5861;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5852 + int2(-2, 2);\n        int2 param_46 = _5841;\n        float param_47 = _5861;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5852 + int2(2, 2);\n        int2 param_49 = _5841;\n        float param_50 = _5861;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5852 + int2(-3, 0);\n        int2 param_52 = _5841;\n        float param_53 = _5861;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5852 + int2(3, 0);\n        int2 param_55 = _5841;\n        float param_56 = _5861;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5852 + int2(0, -3);\n        int2 param_58 = _5841;\n        float param_59 = _5861;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5852 + int2(0, 3);\n        int2 param_61 = _5841;\n        float param_62 = _5861;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _6075 = _5841.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _6075, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_6075, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _7374 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _7377 = _7374.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_7377 * _7377, exp2((-9.27999973297119140625f) * ndv)) * _7377) + _7374.y)) + _7374.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6809 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6816 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6823 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6829 = dot(bx.xyz, d);\n    float _6833 = dot(by.xyz, d);\n    float _6837 = dot(bz.xyz, d);\n    float _6843;\n    if (_6829 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6843 = (1.0f - _6809) / _6829;\n    }\n    else\n    {\n        float _6857;\n        if (_6829 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6857 = ((-1.0f) - _6809) / _6829;\n        }\n        else\n        {\n            _6857 = 1000000015047466219876688855040.0f;\n        }\n        _6843 = _6857;\n    }\n    float tx = _6843;\n    float _6874;\n    if (_6833 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6874 = (1.0f - _6816) / _6833;\n    }\n    else\n    {\n        float _6887;\n        if (_6833 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6887 = ((-1.0f) - _6816) / _6833;\n        }\n        else\n        {\n            _6887 = 1000000015047466219876688855040.0f;\n        }\n        _6874 = _6887;\n    }\n    float ty = _6874;\n    float _6903;\n    if (_6837 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6903 = (1.0f - _6823) / _6837;\n    }\n    else\n    {\n        float _6916;\n        if (_6837 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6916 = ((-1.0f) - _6823) / _6837;\n        }\n        else\n        {\n            _6916 = 1000000015047466219876688855040.0f;\n        }\n        _6903 = _6916;\n    }\n    float _6928 = tx;\n    float _6931 = (_6928 > 0.0f) ? _6928 : 1000000015047466219876688855040.0f;\n    tx = _6931;\n    float _6932 = ty;\n    float _6935 = (_6932 > 0.0f) ? _6932 : 1000000015047466219876688855040.0f;\n    ty = _6935;\n    float _6945 = min(_6931, min(_6935, (_6903 > 0.0f) ? _6903 : 1000000015047466219876688855040.0f));\n    if (_6945 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6961 = (fa_world_pos + (d * _6945)) - posw.xyz;\n    float3 _6966;\n    if (dot(_6961, _6961) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6966 = normalize(_6961);\n    }\n    else\n    {\n        _6966 = d;\n    }\n    return _6966;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6642;\n    if (lv == 0)\n    {\n        _6642 = 0.0f;\n    }\n    else\n    {\n        _6642 = res + 2.0f;\n    }\n    float _6652;\n    if (lv == 0)\n    {\n        _6652 = 0.0f;\n    }\n    else\n    {\n        _6652 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6642, _6652)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6698;\n    if (res > 64.5f)\n    {\n        _6698 = 5.0f;\n    }\n    else\n    {\n        _6698 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6713 = clamp(rough, 0.0f, 1.0f) * (_6698 - 1.0f);\n    int _6720 = int(min(floor(_6713), _6698 - 2.0f));\n    float _6725 = _6713 - float(_6720);\n    float3 param = d;\n    float2 _6729 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6720;\n    float2 param_4 = _6729;\n    float3 _6739 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6725 < 0.00200000009499490261077880859375f)\n    {\n        return _6739;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6720 + 1;\n    float2 param_8 = _6729;\n    return lerp(_6739, fa_probe_level(param_5, param_6, param_7, param_8), _6725.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6992 = (1.0f - _1277_fa_rpa_tile.w) - _1277_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6996 = _6992 > 0.0005000000237487256526947021484375f;\n    bool _7002;\n    if (_6996)\n    {\n        _7002 = _1277_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _7002 = _6996;\n    }\n    if (_7002)\n    {\n        float _7008 = rough * rough;\n        float _7037 = 0.60000002384185791015625f * _7008;\n        outc = lerp(lerp(_1277_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_1277_fa_env_horizon.xyz, _1277_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _7008)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _7037, 0.0500000007450580596923828125f + _7037, d.y).xxx), ((_1277_fa_env_sky.xyz + _1277_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_7008 * 0.60000002384185791015625f).xxx) * _6992;\n    }\n    float4 _7101;\n    float4 _7122;\n    float4 _7136;\n    float4 _7150;\n    float4 _7164;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _1277_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6992;\n        bool _7091;\n        if (_6996)\n        {\n            _7091 = _1277_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _7091 = _6996;\n        }\n        bool run = _7091;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7101 = _1277_fa_rpa_tile;\n            }\n            else\n            {\n                _7101 = _1277_fa_rpb_tile;\n            }\n            origin = _7101.xy;\n            res = _7101.z;\n            wgt = _7101.w;\n            run = _7101.w > 0.0f;\n            if (t == 1)\n            {\n                _7122 = _1277_fa_rpa_pos;\n            }\n            else\n            {\n                _7122 = _1277_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _7136 = _1277_fa_rpa_bx;\n            }\n            else\n            {\n                _7136 = _1277_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _7150 = _1277_fa_rpa_by;\n            }\n            else\n            {\n                _7150 = _1277_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _7164 = _1277_fa_rpa_bz;\n            }\n            else\n            {\n                _7164 = _1277_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _7122;\n                float4 param_2 = _7136;\n                float4 param_3 = _7150;\n                float4 param_4 = _7164;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7929 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7929, _7929) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7929), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7957;\n            if (L.aniso >= 0.0f)\n            {\n                _7957 = L.b;\n            }\n            else\n            {\n                _7957 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7957, v), _7957), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7988 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7988.x) + (L.f90.xxx * _7988.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _8058 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _8058.x) + _8058.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14576 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14576 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14576);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_1277_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_1277_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8925 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8929 = fa_xm_origin(param_1);\n    float2 _8935 = (uv * _8925) - 0.5f.xx;\n    float2 _8938 = frac(_8935);\n    float2 _8941 = floor(_8935);\n    float2 param_2 = _8925;\n    float2 param_3 = _8929;\n    float2 param_4 = _8941;\n    float2 param_5 = _8925;\n    float2 param_6 = _8929;\n    float2 param_7 = _8941 + float2(1.0f, 0.0f);\n    float2 param_8 = _8925;\n    float2 param_9 = _8929;\n    float2 param_10 = _8941 + float2(0.0f, 1.0f);\n    float2 param_11 = _8925;\n    float2 param_12 = _8929;\n    float2 param_13 = _8941 + 1.0f.xx;\n    float3 _8983 = _8938.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8983), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8983), _8938.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _9002 = max(_1277_fa_tr_b.w - 1.0f, 0.0f);\n    float _9006 = clamp(lod, 0.0f, _9002);\n    int _9010 = int(floor(_9006));\n    int param = _9010;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _9020 = float(_9010);\n    float _9021 = _9006 - _9020;\n    bool _9023 = _9021 > 0.001000000047497451305389404296875f;\n    bool _9030;\n    if (_9023)\n    {\n        _9030 = _9020 < _9002;\n    }\n    else\n    {\n        _9030 = _9023;\n    }\n    if (_9030)\n    {\n        int param_2 = _9010 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _9021.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _9056 = fa_env_brdf(param, param_1);\n    float3 _9080 = ((1.0f.xxx - clamp((f0 * _9056.x) + (f90.xxx * _9056.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _9080;\n    float _9086 = max(s.thickness, 0.0f);\n    bool _9091 = _9086 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _9091)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _9086);\n    }\n    bool _9116 = _1277_fa_tr_a.w > 1.5f;\n    bool _9122;\n    if (_9116)\n    {\n        _9122 = _1277_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _9122 = _9116;\n    }\n    bool _9129;\n    if (!_9122)\n    {\n        _9129 = _1277_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _9129 = _9122;\n    }\n    if (_9129)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _9144 = float4(fa_world_pos, 1.0f);\n    float _9149 = dot(_1277_fa_ct_vpw, _9144);\n    float2 uv0 = 0.5f.xx;\n    if (_9149 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _9167 = float2(dot(_1277_fa_ct_vpx, _9144), dot(_1277_fa_ct_vpy, _9144)) / _9149.xx;\n        float _9175;\n        if (_1277_fa_ct_a.y > 0.5f)\n        {\n            _9175 = (_9167.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _9175 = 0.5f - (_9167.y * 0.5f);\n        }\n        uv0 = float2((_9167.x * 0.5f) + 0.5f, _9175);\n    }\n    if (_1277_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _9196 = fa_xm_size(param_2);\n        float2 _9204 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _9196);\n        if (fa_screen_tex.Load(int3(int2(_9204), 0)).w > 0.5f)\n        {\n            int _9224 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9246 = abs(dx) > _9224;\n                    bool _9254;\n                    if (!_9246)\n                    {\n                        _9254 = abs(dy) > _9224;\n                    }\n                    else\n                    {\n                        _9254 = _9246;\n                    }\n                    if (_9254)\n                    {\n                        continue;\n                    }\n                    float4 _9275 = fa_screen_tex.Load(int3(int2(clamp(_9204 + float2(float(dx), float(dy)), 0.0f.xx, _9196 - 1.0f.xx)), 0));\n                    if (_9275.w > 0.5f)\n                    {\n                        acc += _9275.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _9080 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_9091)\n    {\n        float4 _9323 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _9086), 1.0f);\n        float _9328 = dot(_1277_fa_ct_vpw, _9323);\n        uv = 0.5f.xx;\n        if (_9328 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _9345 = float2(dot(_1277_fa_ct_vpx, _9323), dot(_1277_fa_ct_vpy, _9323)) / _9328.xx;\n            float _9353;\n            if (_1277_fa_ct_a.y > 0.5f)\n            {\n                _9353 = (_9345.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _9353 = 0.5f - (_9345.y * 0.5f);\n            }\n            uv = float2((_9345.x * 0.5f) + 0.5f, _9353);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_1277_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_3088_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_3088_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _5370 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _5373;\n            if (_5370 == 0)\n            {\n                _5373 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _5381;\n                if (_5370 == 1)\n                {\n                    _5381 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _5389;\n                    if (_5370 == 2)\n                    {\n                        _5389 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _5397;\n                        if (_5370 == 3)\n                        {\n                            _5397 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _5407 = (_5370 == 4).xxx;\n                            _5397 = float3(_5407.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _5407.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _5407.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _5389 = _5397;\n                    }\n                    _5381 = _5389;\n                }\n                _5373 = _5381;\n            }\n            paint = lerp(_5373, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5429 = int(_3088_fa_shadow_cfg.x + 0.5f);\n    float _5439 = dot(world - _3088_fa_shadow_eye.xyz, _3088_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5442 = _5429 > 0;\n    bool _5451;\n    if (_5442)\n    {\n        int param = _5429 - 1;\n        _5451 = _5439 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5451 = _5442;\n    }\n    if (_5451)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5455 = _5429 > 1;\n        bool _5462;\n        if (_5455)\n        {\n            _5462 = _5439 > _3088_fa_shadow_split.x;\n        }\n        else\n        {\n            _5462 = _5455;\n        }\n        if (_5462)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5466 = _5429 > 2;\n        bool _5473;\n        if (_5466)\n        {\n            _5473 = _5439 > _3088_fa_shadow_split.y;\n        }\n        else\n        {\n            _5473 = _5466;\n        }\n        if (_5473)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5477 = _5429 > 3;\n        bool _5484;\n        if (_5477)\n        {\n            _5484 = _5439 > _3088_fa_shadow_split.z;\n        }\n        else\n        {\n            _5484 = _5477;\n        }\n        if (_5484)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_1277_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14628 = int(fa_pv_info.x + 0.5f);\n    float3 _14632;\n    if (_14628 == 0)\n    {\n        _14632 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14639;\n        if (_14628 == 1)\n        {\n            _14639 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14649 = (_14628 == 2).xxx;\n            _14639 = float3(_14649.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14649.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14649.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14632 = _14639;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14632 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat4 fa_fog_slice(float4 g0, float4 g1, int k, float2 s)\n{\n    int _800 = int(g0.w);\n    float2 _814 = clamp((s * g0.xy) - 0.5f.xx, 0.0f.xx, g0.xy - 1.0f.xx);\n    int2 _817 = int2(_814);\n    int2 _828 = min((_817 + int2(1, 1)), (int2(g0.xy) - int2(1, 1)));\n    float2 _833 = _814 - float2(_817);\n    int2 _859 = int2((k - ((k / _800) * _800)) * int(g0.x), ((k / _800) * int(g0.y)) + int(g1.w));\n    float4 _890 = _833.x.xxxx;\n    return lerp(lerp(fa_screen_tex.Load(int3(_859 + _817, 0)), fa_screen_tex.Load(int3(_859 + int2(_828.x, _817.y), 0)), _890), lerp(fa_screen_tex.Load(int3(_859 + int2(_817.x, _828.y), 0)), fa_screen_tex.Load(int3(_859 + _828, 0)), _890), _833.y.xxxx);\n}\n\nfloat4 fa_fog_read(float4 g0, float4 g1, float2 s, float r)\n{\n    float _936 = clamp(r, 0.0f, g1.y);\n    float _941;\n    if (_936 < g1.x)\n    {\n        _941 = _936 / g1.x;\n    }\n    else\n    {\n        _941 = 1.0f + (((g0.z - 1.0f) * log(_936 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05f));\n    }\n    float _966 = g0.z - 1.0f;\n    int _968 = int(clamp(floor(_941), 0.0f, _966));\n    float _972;\n    if (_968 == 0)\n    {\n        _972 = 0.0f;\n    }\n    else\n    {\n        _972 = g1.x * exp((g1.z * float(_968 - 1)) / _966);\n    }\n    float _1010 = clamp((_936 - _972) / max((g1.x * exp((g1.z * float(_968)) / _966)) - _972, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n    float4 lo = 0.0f.xxxx;\n    if (_968 > 0)\n    {\n        float4 param = g0;\n        float4 param_1 = g1;\n        int param_2 = _968 - 1;\n        float2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    float4 param_4 = g0;\n    float4 param_5 = g1;\n    int param_6 = _968;\n    float2 param_7 = s;\n    float4 _1036 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _1039 = _1036.w;\n    float _1043 = max(_1039 - lo.w, 0.0f);\n    float _1047;\n    if (_1043 > 9.9999997473787516355514526367188e-05f)\n    {\n        float _1051 = -_1043;\n        _1047 = (1.0f - exp(_1051 * _1010)) / (1.0f - exp(_1051));\n    }\n    else\n    {\n        _1047 = _1010;\n    }\n    return float4(lerp(lo.xyz, _1036.xyz, _1047.xxx), exp(-lerp(lo.w, _1039, _1010)));\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _11169 = int2(frag) & int2(3, 3);\n    int _11172 = _11169.x;\n    int _11175 = _11169.y;\n    int _11176 = _11175 & 1;\n    int _11189 = _11175 >> 1;\n    return (float((4 * ((2 * ((_11172 & 1) ^ _11176)) + _11176)) + ((2 * ((_11172 >> 1) ^ _11189)) + _11189)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _11212 = _1277_fa_retro.z > 0.5f;\n    if (_11212)\n    {\n        float3 param = c;\n        float3 _11217 = fa_linear_to_srgb(param);\n        c = _11217;\n    }\n    float _11222 = exp2(_1277_fa_retro.x) - 1.0f;\n    float _11227;\n    if (_1277_fa_retro.y > 0.5f)\n    {\n        float _11237;\n        if (gl_FragCoord.x >= _1277_fa_stereo_px.x)\n        {\n            _11237 = _1277_fa_stereo_px.x;\n        }\n        else\n        {\n            _11237 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_11237, 0.0f);\n        _11227 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11227 = 0.5f;\n    }\n    c = floor((c * _11222) + _11227.xxx) / _11222.xxx;\n    if (_11212)\n    {\n        float3 param_2 = c;\n        float3 _11267 = fa_srgb_to_linear(param_2);\n        c = _11267;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16588 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16588 = -_16588;\n    }\n    float2 param = fa_uv;\n    float2 _15535 = fa_retro_uv(param);\n    bool _15542 = _1277_fa_stereo_px.x > 0.0f;\n    bool _15550;\n    if (_15542)\n    {\n        _15550 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n    }\n    else\n    {\n        _15550 = _15542;\n    }\n    float4 _15551;\n    if (_15550)\n    {\n        _15551 = _1277_fa_camera_pos_r;\n    }\n    else\n    {\n        _15551 = _1277_fa_camera_pos;\n    }\n    float3 _15563 = normalize(_15551.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16601 = { fa_world_pos, _16588, fa_world_tangent, _15535, fa_vertex_color, _15563, gl_FrontFacing };\n    SurfaceInput param_2 = _16601;\n    Surface _15571 = fa_standard_surface(param_2);\n    float3 _16619 = _15571.albedo;\n    float _16620 = _15571.alpha;\n    float3 _16621 = _15571.normal;\n    float _16622 = _15571.metallic;\n    float _16623 = _15571.roughness;\n    float _16624 = _15571.occlusion;\n    float3 _16625 = _15571.emission;\n    float _16626 = _15571.clearcoat;\n    float _16627 = _15571.clearcoat_roughness;\n    float3 _16628 = _15571.sheen_color;\n    float _16629 = _15571.sheen_roughness;\n    float _16630 = _15571.anisotropy;\n    float _16631 = _15571.anisotropy_rotation;\n    float _16632 = _15571.specular;\n    float _16633 = _15571.ior;\n    float3 _16634 = _15571.specular_color;\n    float _16635 = _15571.transmission;\n    float _16636 = _15571.thickness;\n    float3 _16637 = _15571.attenuation_color;\n    float _16638 = _15571.attenuation_distance;\n    float _16639 = _15571.hair;\n    float _16640 = _15571.hair_shift;\n    float _16641 = _15571.hair_secondary_shift;\n    float3 _16642 = _15571.hair_secondary_color;\n    float _16643 = _15571.hair_wrap;\n    float2 _16644 = _15571.hair_flow;\n    SurfaceInput _16609 = { fa_world_pos, _16588, fa_world_tangent, _15535, fa_vertex_color, _15563, gl_FrontFacing };\n    SurfaceInput param_3 = _16609;\n    Surface param_4 = _15571;\n    surface(param_3, param_4);\n    _16619 = param_4.albedo;\n    _16620 = param_4.alpha;\n    _16621 = param_4.normal;\n    _16622 = param_4.metallic;\n    _16623 = param_4.roughness;\n    _16624 = param_4.occlusion;\n    _16625 = param_4.emission;\n    _16626 = param_4.clearcoat;\n    _16627 = param_4.clearcoat_roughness;\n    _16628 = param_4.sheen_color;\n    _16629 = param_4.sheen_roughness;\n    _16630 = param_4.anisotropy;\n    _16631 = param_4.anisotropy_rotation;\n    _16632 = param_4.specular;\n    _16633 = param_4.ior;\n    _16634 = param_4.specular_color;\n    _16635 = param_4.transmission;\n    _16636 = param_4.thickness;\n    _16637 = param_4.attenuation_color;\n    _16638 = param_4.attenuation_distance;\n    _16639 = param_4.hair;\n    _16640 = param_4.hair_shift;\n    _16641 = param_4.hair_secondary_shift;\n    _16642 = param_4.hair_secondary_color;\n    _16643 = param_4.hair_wrap;\n    _16644 = param_4.hair_flow;\n    if (_1277_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16750 = { _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n        Surface param_6 = _16750;\n        fa_ground_blend(param_5, param_6);\n        _16619 = param_6.albedo;\n        _16620 = param_6.alpha;\n        _16621 = param_6.normal;\n        _16622 = param_6.metallic;\n        _16623 = param_6.roughness;\n        _16624 = param_6.occlusion;\n        _16625 = param_6.emission;\n        _16626 = param_6.clearcoat;\n        _16627 = param_6.clearcoat_roughness;\n        _16628 = param_6.sheen_color;\n        _16629 = param_6.sheen_roughness;\n        _16630 = param_6.anisotropy;\n        _16631 = param_6.anisotropy_rotation;\n        _16632 = param_6.specular;\n        _16633 = param_6.ior;\n        _16634 = param_6.specular_color;\n        _16635 = param_6.transmission;\n        _16636 = param_6.thickness;\n        _16637 = param_6.attenuation_color;\n        _16638 = param_6.attenuation_distance;\n        _16639 = param_6.hair;\n        _16640 = param_6.hair_shift;\n        _16641 = param_6.hair_secondary_shift;\n        _16642 = param_6.hair_secondary_color;\n        _16643 = param_6.hair_wrap;\n        _16644 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16588;\n    float3 param_9 = _16619;\n    float3 param_10 = _16621;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16619 = param_9;\n    _16621 = param_10;\n    if (_1277_fa_emissive.w < 0.5f)\n    {\n        Surface _16803 = { _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n        Surface param_11 = _16803;\n        float3 param_12 = _16588;\n        fa_apply_weather(param_11, param_12);\n        _16619 = param_11.albedo;\n        _16620 = param_11.alpha;\n        _16621 = param_11.normal;\n        _16622 = param_11.metallic;\n        _16623 = param_11.roughness;\n        _16624 = param_11.occlusion;\n        _16625 = param_11.emission;\n        _16626 = param_11.clearcoat;\n        _16627 = param_11.clearcoat_roughness;\n        _16628 = param_11.sheen_color;\n        _16629 = param_11.sheen_roughness;\n        _16630 = param_11.anisotropy;\n        _16631 = param_11.anisotropy_rotation;\n        _16632 = param_11.specular;\n        _16633 = param_11.ior;\n        _16634 = param_11.specular_color;\n        _16635 = param_11.transmission;\n        _16636 = param_11.thickness;\n        _16637 = param_11.attenuation_color;\n        _16638 = param_11.attenuation_distance;\n        _16639 = param_11.hair;\n        _16640 = param_11.hair_shift;\n        _16641 = param_11.hair_secondary_shift;\n        _16642 = param_11.hair_secondary_color;\n        _16643 = param_11.hair_wrap;\n        _16644 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_1277_fa_emissive.w > 0.5f)\n    {\n        result = _16619;\n    }\n    else\n    {\n        float3 _15635 = normalize(_16621);\n        bool _15641 = _1277_fa_pv.y > 0.5f;\n        bool _15647;\n        if (_15641)\n        {\n            _15647 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15647 = _15641;\n        }\n        if (_15647)\n        {\n            float3 param_13 = _15635;\n            float3 param_14 = _15563;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15658 = clamp(_16622, 0.0f, 1.0f);\n        float _15662 = clamp(_16623, 0.0500000007450580596923828125f, 1.0f);\n        float _15666 = _15662 * _15662;\n        float _15670 = _15666 * _15666;\n        float _15675 = max(dot(_15635, _15563), 9.9999997473787516355514526367188e-05f);\n        float _15681 = 1.0f - _15658;\n        float _15682 = clamp(_16635, 0.0f, 1.0f) * _15681;\n        float3 _15691 = (_16619 * _15681) * (1.0f - _15682);\n        float3 _15698 = lerp(0.039999999105930328369140625f.xxx, _16619, _15658.xxx);\n        float3 f0 = _15698;\n        SurfaceInput _16617 = { fa_world_pos, _16588, fa_world_tangent, _15535, fa_vertex_color, _15563, gl_FrontFacing };\n        SurfaceInput param_15 = _16617;\n        Surface _16856 = { _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n        Surface param_16 = _16856;\n        float3 param_17 = _15635;\n        float3 param_18 = _15563;\n        float param_19 = _15658;\n        float param_20 = _15662;\n        float3 param_21 = _15698;\n        FaLayers _15714 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15635;\n        float3 lit = (fa_indirect_diffuse(param_22) * _15691) * _16624;\n        if (_15714.on)\n        {\n            lit *= _15714.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_1277_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15812;\n        float _15883;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15755 = fa_cl_light(param_23);\n            int param_24 = _15755;\n            if (fa_baked_keep(param_24) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15769 = (_1277_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15776;\n            if (_15769)\n            {\n                int param_25 = _15755;\n                _15776 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15776 = _15769;\n            }\n            if (_15776)\n            {\n                continue;\n            }\n            float3 sgn = _16588;\n            bool _15785 = _1277_fa_leaf_a.x > 0.0f;\n            bool _15792;\n            if (_15785)\n            {\n                int param_26 = _15755;\n                _15792 = fa_light_type(param_26) < 2.5f;\n            }\n            else\n            {\n                _15792 = _15785;\n            }\n            if (_15792)\n            {\n                int param_27 = _15755;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = _16588;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15811;\n            if (_15714.on)\n            {\n                _15811 = _15714.coat > 0.0f;\n            }\n            else\n            {\n                _15811 = _15714.on;\n            }\n            if (_15811)\n            {\n                _15812 = _15714.nc;\n            }\n            else\n            {\n                _15812 = _15635;\n            }\n            bool _15832;\n            if (!_15785)\n            {\n                _15832 = _15714.on && _15714.hair_on;\n            }\n            else\n            {\n                _15832 = _15785;\n            }\n            int param_30 = _15755;\n            float3 param_31 = fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15635;\n            float3 param_34 = _15812;\n            bool param_35 = _15832;\n            LightSample _15847 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15854 = dot(_15635, _15847.direction);\n            float _15855 = max(_15854, 0.0f);\n            float _15861 = _15847.attenuation * _15847.shadow;\n            float3 _15866 = normalize(_15847.direction + _15563);\n            float _15871 = max(dot(_15635, _15866), 0.0f);\n            float _15876 = max(dot(_15563, _15866), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15714.on)\n                {\n                    _15883 = _15714.f90;\n                }\n                else\n                {\n                    _15883 = 1.0f;\n                }\n                int param_36 = _15755;\n                float3 param_37 = fa_world_pos;\n                float3 param_38 = _15635;\n                float3 param_39 = _15563;\n                float3 param_40 = _15691;\n                float3 param_41 = f0;\n                float param_42 = _15883;\n                float param_43 = _15662;\n                float param_44 = _15675;\n                float param_45 = _15861;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15714.on)\n                {\n                    FaLayers param_46 = _15714;\n                    float3 param_47 = area;\n                    int param_48 = _15755;\n                    float3 param_49 = _15635;\n                    float3 param_50 = _15563;\n                    float3 param_51 = _15847.direction;\n                    float param_52 = _15675;\n                    float param_53 = _15861;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15714.on)\n                {\n                    FaLayers param_54 = _15714;\n                    float3 param_55 = _15691;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15635;\n                    float3 param_58 = _15563;\n                    float3 param_59 = _15847.direction;\n                    float3 param_60 = _15866;\n                    float param_61 = _15855;\n                    float param_62 = _15675;\n                    float param_63 = _15871;\n                    float param_64 = _15876;\n                    float param_65 = _15666;\n                    float param_66 = _15670;\n                    int param_67 = _15755;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15861));\n                }\n                else\n                {\n                    float _15987 = ((_15871 * _15871) * (_15670 - 1.0f)) + 1.0f;\n                    int param_68 = _15755;\n                    lit += (((_15691 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15876, 5.0f))) * (((_15670 / ((3.1415927410125732421875f * _15987) * _15987)) * (0.5f / max(lerp((2.0f * _15855) * _15675, _15855 + _15675, _15666), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15855))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15855 * _15861));\n                }\n            }\n            if (_15785 && (!fa_light_is_area))\n            {\n                float _16055 = clamp(-_15854, 0.0f, 1.0f);\n                if (_16055 > 0.0f)\n                {\n                    int param_69 = _15755;\n                    lit += (((_15691 * _1277_fa_leaf_b.xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15861 * _16055) * pow(clamp(dot(_15563, -_15847.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _1277_fa_leaf_a.y)) * _1277_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_1277_fa_gi_px.z > 0.5f)\n        {\n            float3 param_70 = fa_world_pos;\n            float3 param_71 = _15691;\n            float3 param_72 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _16106 = fa_rt_many(param_70, param_71, param_72);\n            lit += _16106;\n        }\n        FaLayers param_73 = _15714;\n        float3 param_74 = _15635;\n        float3 param_75 = _15563;\n        float3 param_76 = f0;\n        float param_77 = _15662;\n        float param_78 = _16624;\n        float3 param_79 = _15635;\n        float param_80 = _15662;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15682 > 0.0f)\n        {\n            float _16138;\n            if (_15714.on)\n            {\n                _16138 = _15714.f90;\n            }\n            else\n            {\n                _16138 = 1.0f;\n            }\n            float _16146;\n            if (_15714.on)\n            {\n                _16146 = _15714.base_scale;\n            }\n            else\n            {\n                _16146 = 1.0f;\n            }\n            Surface _16883 = { _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644 };\n            Surface param_81 = _16883;\n            float3 param_82 = _15635;\n            float3 param_83 = _15563;\n            float param_84 = _15662;\n            float3 param_85 = f0;\n            float param_86 = _16138;\n            float param_87 = _16146;\n            float param_88 = _15682;\n            float param_89 = fa_tr_blend;\n            float3 _16170 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _16170;\n            fa_fog_behind += _16170;\n            fa_fog_behind_k = _15682 * dot(clamp(_16619, 0.0f.xxx, 1.0f.xxx), 0.3333333432674407958984375f.xxx);\n        }\n        result = lit;\n    }\n    float3 _16187 = result;\n    float3 _16188 = _16187 + _16625;\n    result = _16188;\n    float3 param_90 = _16188;\n    float3 param_91 = fa_world_pos;\n    float3 _16194 = fa_shadow_debug(param_90, param_91);\n    result = _16194;\n    float3 param_92 = _16194;\n    result = fa_pv_debug(param_92);\n    bool _16200 = _1277_fa_fog.w > 0.0f;\n    bool _16207;\n    if (!_16200)\n    {\n        _16207 = _1277_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _16207 = _16200;\n    }\n    if (_16207)\n    {\n        bool _16223;\n        if (_15542)\n        {\n            _16223 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n        }\n        else\n        {\n            _16223 = _15542;\n        }\n        float4 _16224;\n        if (_16223)\n        {\n            _16224 = _1277_fa_camera_pos_r;\n        }\n        else\n        {\n            _16224 = _1277_fa_camera_pos;\n        }\n        float3 _16234 = fa_world_pos - _16224.xyz;\n        float _16240 = dot(_16234, _1277_fa_fog_c.xyz);\n        bool _16244 = _1277_fa_fog_c.w > 0.5f;\n        float _16245;\n        if (_16244)\n        {\n            _16245 = _16240;\n        }\n        else\n        {\n            _16245 = length(_16234);\n        }\n        float _16257 = _16245 - _1277_fa_fog_b.x;\n        if (_16257 > 0.0f)\n        {\n            float _16266 = _1277_fa_fog.w * _16257;\n            float tau = _16266 * _16266;\n            if (_1277_fa_fog_b.y > 0.0f)\n            {\n                float _16282;\n                if (_16244)\n                {\n                    _16282 = fa_world_pos.y - (_1277_fa_fog_c.y * _16240);\n                }\n                else\n                {\n                    bool _16302;\n                    if (_15542)\n                    {\n                        _16302 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _16302 = _15542;\n                    }\n                    float4 _16303;\n                    if (_16302)\n                    {\n                        _16303 = _1277_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _16303 = _1277_fa_camera_pos;\n                    }\n                    _16282 = _16303.y;\n                }\n                float _16322 = lerp(_16282, fa_world_pos.y, clamp(_1277_fa_fog_b.x / _16245, 0.0f, 1.0f));\n                float _16326 = fa_world_pos.y - _16322;\n                float _16331 = _16322 - _1277_fa_fog_b.z;\n                float _16336 = fa_world_pos.y - _1277_fa_fog_b.z;\n                bool _16339 = _16331 <= 0.0f;\n                bool _16340 = !_16339;\n                bool _16346;\n                if (_16340)\n                {\n                    _16346 = _1277_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16346 = _16339;\n                }\n                float _16347;\n                if (_16346)\n                {\n                    _16347 = _1277_fa_fog_b.y;\n                }\n                else\n                {\n                    _16347 = _1277_fa_fog_b.y * exp(-min(_1277_fa_fog_b.w * _16331, 80.0f));\n                }\n                bool _16374;\n                if (_16340)\n                {\n                    _16374 = _1277_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16374 = _16339;\n                }\n                float _16375;\n                if (_16374)\n                {\n                    _16375 = _1277_fa_fog_b.y * _16331;\n                }\n                else\n                {\n                    _16375 = (_1277_fa_fog_b.y * (1.0f - exp(-min(_1277_fa_fog_b.w * _16331, 80.0f)))) / _1277_fa_fog_b.w;\n                }\n                bool _16400 = _16336 <= 0.0f;\n                bool _16407;\n                if (!_16400)\n                {\n                    _16407 = _1277_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16407 = _16400;\n                }\n                float _16408;\n                if (_16407)\n                {\n                    _16408 = _1277_fa_fog_b.y * _16336;\n                }\n                else\n                {\n                    _16408 = (_1277_fa_fog_b.y * (1.0f - exp(-min(_1277_fa_fog_b.w * _16336, 80.0f)))) / _1277_fa_fog_b.w;\n                }\n                float _16435;\n                if (abs(_16326) < 0.001000000047497451305389404296875f)\n                {\n                    _16435 = _16347;\n                }\n                else\n                {\n                    _16435 = (_16408 - _16375) / _16326;\n                }\n                tau += (_16257 * max(_16435, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_1277_fa_retro.w > 0.5f)\n            {\n                f = clamp((_16245 - _1277_fa_retro_b.x) / max(_1277_fa_retro_b.y - _1277_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _1277_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _16488 = 1.0f - fa_tr_blend;\n        result /= _16488.xxx;\n        _16620 *= _16488;\n    }\n    if (_1277_fa_fg0.x > 0.0f)\n    {\n        bool _16529;\n        if (_15542)\n        {\n            _16529 = gl_FragCoord.x >= _1277_fa_stereo_px.x;\n        }\n        else\n        {\n            _16529 = _15542;\n        }\n        float4 _16530;\n        if (_16529)\n        {\n            _16530 = _1277_fa_camera_pos_r;\n        }\n        else\n        {\n            _16530 = _1277_fa_camera_pos;\n        }\n        float4 param_93 = _1277_fa_fg0;\n        float4 param_94 = _1277_fa_fg1;\n        float2 param_95 = (gl_FragCoord.xy - _1277_fa_fg_rect.xy) * _1277_fa_fg_rect.zw;\n        float param_96 = length(fa_world_pos - _16530.xyz);\n        float4 _16550 = fa_fog_read(param_93, param_94, param_95, param_96);\n        result = (((result - fa_fog_behind) * _16550.w) + (_16550.xyz * clamp(1.0f - fa_fog_behind_k, 0.0f, 1.0f))) + fa_fog_behind;\n    }\n    if (_1277_fa_retro.x > 0.0f)\n    {\n        float3 param_97 = result;\n        float3 _16573 = fa_retro_depth(param_97);\n        result = _16573;\n    }\n    fa_frag_color = float4(result, _16620);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _102_fa_view_proj : packoffset(c0);\n    row_major float4x4 _102_fa_light_vp : packoffset(c4);\n    float4 _102_fa_uv_scale : packoffset(c8);\n    float4 _102_fa_time : packoffset(c9);\n    float4 _102_fa_lm_so : packoffset(c10);\n    float4 _102_fa_retro : packoffset(c11);\n    float4 _102_fa_weather : packoffset(c12);\n    float4 _102_fa_weather2 : packoffset(c13);\n    float4 _102_fa_wind_a : packoffset(c14);\n    float4 _102_fa_wind_b : packoffset(c15);\n    row_major float4x4 _102_fa_view_proj_r : packoffset(c16);\n    float4 _102_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _247_lift : packoffset(c0);\n    float _247_fa_pad0 : packoffset(c0.y);\n    float _247_fa_pad1 : packoffset(c0.z);\n    float _247_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _412_fa_skin_info : packoffset(c0);\n    float4 _412_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _209 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_209 >> 16) & 255), float((_209 >> 8) & 255), float(_209 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _398;\n    if (h <= (-3))\n    {\n        _398 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _398 = h;\n    }\n    return _398;\n}\n\nint fa_morph_header()\n{\n    int param = int(_412_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _421 = fa_morph_header();\n    if (_421 < 0)\n    {\n        return;\n    }\n    int param = _421;\n    float4 _430 = fa_pal_texel(param);\n    int _436 = min(int(_430.x), 64);\n    int _440 = int(_430.y);\n    int _445 = max(int(_430.z), 1);\n    int _449 = int(_430.w);\n    int _452 = _449 & 1;\n    int _453 = 1 + _452;\n    int _457 = _453 + ((_449 >> 1) & 1);\n    if (gl_VertexIndex >= _440)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _496;\n    for (int i = 0; i < _436; i++)\n    {\n        int param_1 = (_421 + 1) + (i >> 1);\n        float4 _491 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _496 = _491.xy;\n        }\n        else\n        {\n            _496 = _491.zw;\n        }\n        int _514 = ((int(_496.x) * _440) + gl_VertexIndex) * _457;\n        int param_2 = _514;\n        int param_3 = _445;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _496.y);\n        if (shading)\n        {\n            if (_452 != 0)\n            {\n                int param_4 = _514 + 1;\n                int param_5 = _445;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _496.y);\n            }\n            if ((_449 & 2) != 0)\n            {\n                int param_6 = _514 + _453;\n                int param_7 = _445;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _496.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _573 = tangent;\n    float3 _575 = _573.xyz + dt;\n    tangent.x = _575.x;\n    tangent.y = _575.y;\n    tangent.z = _575.z;\n    bool _589;\n    if (shading)\n    {\n        _589 = int(_412_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _589 = shading;\n    }\n    if (_589)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_449 & 2) != 0)\n        {\n            float4 _605 = tangent;\n            float4 _607 = tangent;\n            float4 _612 = tangent;\n            float3 _614 = _612.xyz * rsqrt(max(dot(_605.xyz, _607.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _614.x;\n            tangent.y = _614.y;\n            tangent.z = _614.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _282 = cross(model[1].xyz, model[2].xyz);\n    float _286 = (dot(model[0].xyz, _282) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _831 = { mul(float4(position, 1.0f), model).xyz, (((_282 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _286, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _286), texcoord0 * _102_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _831;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _247_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _110 = _102_fa_stereo.x > 0.5f;\n    bool _120;\n    if (_110)\n    {\n        _120 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _120 = _110;\n    }\n    float4x4 _122;\n    if (_120)\n    {\n        _122 = _102_fa_view_proj_r;\n    }\n    else\n    {\n        _122 = _102_fa_view_proj;\n    }\n    return _122;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _139 = _102_fa_retro.x > 0.0f;\n    bool _146;\n    if (_139)\n    {\n        _146 = p.w > 0.0f;\n    }\n    else\n    {\n        _146 = _139;\n    }\n    if (_146)\n    {\n        float2 _159 = float2(_102_fa_retro.x * _102_fa_retro.y, _102_fa_retro.x) * 0.5f;\n        float4 _160 = p;\n        float _163 = p.w;\n        float _174 = p.w;\n        float2 _175 = (floor(((_160.xy / _163.xx) * _159) + 0.5f.xx) / _159) * _174;\n        p.x = _175.x;\n        p.y = _175.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _187;\n    if (_102_fa_retro.z > 0.5f)\n    {\n        _187 = uv * p.w;\n    }\n    else\n    {\n        _187 = uv;\n    }\n    return _187;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _646 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _835 = _646.uv;\n    VertexData param_6 = _646;\n    vertex(param_6);\n    _835 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _675 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _675;\n    float4 param_7 = _675;\n    float4 _678 = fa_retro_snap(param_7);\n    clip = _678;\n    float2 param_8 = _835;\n    float4 param_9 = _678;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_102_fa_stereo.x > 0.5f)\n    {\n        float _697 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _865 = clip;\n        inside = _865.w + (_697 * _865.x);\n        _865.x = (0.5f * _865.x) + ((0.5f * _697) * _865.w);\n        clip = _865;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_216",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_383",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _118_fa_view_proj : packoffset(c0);\n    row_major float4x4 _118_fa_light_vp : packoffset(c4);\n    float4 _118_fa_uv_scale : packoffset(c8);\n    float4 _118_fa_time : packoffset(c9);\n    float4 _118_fa_lm_so : packoffset(c10);\n    float4 _118_fa_retro : packoffset(c11);\n    float4 _118_fa_weather : packoffset(c12);\n    float4 _118_fa_weather2 : packoffset(c13);\n    float4 _118_fa_wind_a : packoffset(c14);\n    float4 _118_fa_wind_b : packoffset(c15);\n    row_major float4x4 _118_fa_view_proj_r : packoffset(c16);\n    float4 _118_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _262_lift : packoffset(c0);\n    float _262_fa_pad0 : packoffset(c0.y);\n    float _262_fa_pad1 : packoffset(c0.z);\n    float _262_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _428_fa_skin_info : packoffset(c0);\n    float4 _428_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _224 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_224 >> 16) & 255), float((_224 >> 8) & 255), float(_224 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _660;\n    if (h <= (-3))\n    {\n        _660 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _660 = h;\n    }\n    return _660;\n}\n\nint fa_morph_header()\n{\n    int param = int(_428_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _680 = fa_morph_header();\n    if (_680 < 0)\n    {\n        return;\n    }\n    int param = _680;\n    float4 _689 = fa_pal_texel(param);\n    int _695 = min(int(_689.x), 64);\n    int _699 = int(_689.y);\n    int _704 = max(int(_689.z), 1);\n    int _708 = int(_689.w);\n    int _711 = _708 & 1;\n    int _712 = 1 + _711;\n    int _716 = _712 + ((_708 >> 1) & 1);\n    if (gl_VertexIndex >= _699)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _755;\n    for (int i = 0; i < _695; i++)\n    {\n        int param_1 = (_680 + 1) + (i >> 1);\n        float4 _750 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _755 = _750.xy;\n        }\n        else\n        {\n            _755 = _750.zw;\n        }\n        int _773 = ((int(_755.x) * _699) + gl_VertexIndex) * _716;\n        int param_2 = _773;\n        int param_3 = _704;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _755.y);\n        if (shading)\n        {\n            if (_711 != 0)\n            {\n                int param_4 = _773 + 1;\n                int param_5 = _704;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _755.y);\n            }\n            if ((_708 & 2) != 0)\n            {\n                int param_6 = _773 + _712;\n                int param_7 = _704;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _755.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _832 = tangent;\n    float3 _834 = _832.xyz + dt;\n    tangent.x = _834.x;\n    tangent.y = _834.y;\n    tangent.z = _834.z;\n    bool _848;\n    if (shading)\n    {\n        _848 = int(_428_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _848 = shading;\n    }\n    if (_848)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_708 & 2) != 0)\n        {\n            float4 _864 = tangent;\n            float4 _866 = tangent;\n            float4 _871 = tangent;\n            float3 _873 = _871.xyz * rsqrt(max(dot(_864.xyz, _866.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _873.x;\n            tangent.y = _873.y;\n            tangent.z = _873.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _394 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _394) & 65535u);\n    return float((weights[i >> 1] >> _394) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_428_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _441 = int(_428_fa_skin_layout.x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = asfloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0f) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0f)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0f))\n        {\n            float4 _574 = total.xxxx;\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _297 = cross(model[1].xyz, model[2].xyz);\n    float _301 = (dot(model[0].xyz, _297) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1103 = { mul(float4(position, 1.0f), model).xyz, (((_297 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _301, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _301), texcoord0 * _118_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1103;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _262_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _125 = _118_fa_stereo.x > 0.5f;\n    bool _135;\n    if (_125)\n    {\n        _135 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _135 = _125;\n    }\n    float4x4 _137;\n    if (_135)\n    {\n        _137 = _118_fa_view_proj_r;\n    }\n    else\n    {\n        _137 = _118_fa_view_proj;\n    }\n    return _137;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _154 = _118_fa_retro.x > 0.0f;\n    bool _161;\n    if (_154)\n    {\n        _161 = p.w > 0.0f;\n    }\n    else\n    {\n        _161 = _154;\n    }\n    if (_161)\n    {\n        float2 _174 = float2(_118_fa_retro.x * _118_fa_retro.y, _118_fa_retro.x) * 0.5f;\n        float4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        float2 _190 = (floor(((_175.xy / _178.xx) * _174) + 0.5f.xx) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _202;\n    if (_118_fa_retro.z > 0.5f)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _905 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _1107 = _905.uv;\n    VertexData param_6 = _905;\n    vertex(param_6);\n    _1107 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _934 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _934;\n    float4 param_7 = _934;\n    float4 _937 = fa_retro_snap(param_7);\n    clip = _937;\n    float2 param_8 = _1107;\n    float4 param_9 = _937;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_118_fa_stereo.x > 0.5f)\n    {\n        float _956 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _1149 = clip;\n        inside = _1149.w + (_956 * _1149.x);\n        _1149.x = (0.5f * _1149.x) + ((0.5f * _956) * _1149.w);\n        clip = _1149;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _993 = int(fa_inst_m0.w);\n    fa_anim_header = _993;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _993;\n    float4x4 _1073 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1073, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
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
            "inst_name": "_231",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_399",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_3088",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _669_fa_camera_pos : packoffset(c0);\n    float4 _669_fa_ambient : packoffset(c1);\n    float4 _669_fa_base_color : packoffset(c2);\n    float4 _669_fa_emissive : packoffset(c3);\n    float4 _669_fa_model_emissive : packoffset(c4);\n    float4 _669_fa_pbr : packoffset(c5);\n    float4 _669_fa_maps : packoffset(c6);\n    float4 _669_fa_fog : packoffset(c7);\n    float4 _669_fa_fog_b : packoffset(c8);\n    float4 _669_fa_fog_c : packoffset(c9);\n    float4 _669_fa_counts : packoffset(c10);\n    float4 _669_fa_env_sky : packoffset(c11);\n    float4 _669_fa_env_horizon : packoffset(c12);\n    float4 _669_fa_time : packoffset(c13);\n    float4 _669_fa_cl_vpx : packoffset(c14);\n    float4 _669_fa_cl_vpy : packoffset(c15);\n    float4 _669_fa_cl_vpw : packoffset(c16);\n    float4 _669_fa_cl_fwd : packoffset(c17);\n    float4 _669_fa_cl_grid : packoffset(c18);\n    float4 _669_fa_cl_info : packoffset(c19);\n    float4 _669_fa_layers_a : packoffset(c20);\n    float4 _669_fa_layers_b : packoffset(c21);\n    float4 _669_fa_layers_c : packoffset(c22);\n    float4 _669_fa_layers_d : packoffset(c23);\n    float4 _669_fa_ct_a : packoffset(c24);\n    float4 _669_fa_ct_b : packoffset(c25);\n    float4 _669_fa_ct_vpx : packoffset(c26);\n    float4 _669_fa_ct_vpy : packoffset(c27);\n    float4 _669_fa_ct_vpw : packoffset(c28);\n    float4 _669_fa_ct_fwd : packoffset(c29);\n    float4 _669_fa_tr_a : packoffset(c30);\n    float4 _669_fa_tr_b : packoffset(c31);\n    float4 _669_fa_probe_sh[9] : packoffset(c32);\n    float4 _669_fa_atlas : packoffset(c41);\n    float4 _669_fa_rpa_tile : packoffset(c42);\n    float4 _669_fa_rpa_pos : packoffset(c43);\n    float4 _669_fa_rpa_bx : packoffset(c44);\n    float4 _669_fa_rpa_by : packoffset(c45);\n    float4 _669_fa_rpa_bz : packoffset(c46);\n    float4 _669_fa_rpb_tile : packoffset(c47);\n    float4 _669_fa_rpb_pos : packoffset(c48);\n    float4 _669_fa_rpb_bx : packoffset(c49);\n    float4 _669_fa_rpb_by : packoffset(c50);\n    float4 _669_fa_rpb_bz : packoffset(c51);\n    float4 _669_fa_gi : packoffset(c52);\n    float4 _669_fa_gi_px : packoffset(c53);\n    float4 _669_fa_pv : packoffset(c54);\n    float4 _669_fa_retro : packoffset(c55);\n    float4 _669_fa_retro_b : packoffset(c56);\n    float4 _669_fa_layers_e : packoffset(c57);\n    float4 _669_fa_layers_f : packoffset(c58);\n    float4 _669_fa_leaf_a : packoffset(c59);\n    float4 _669_fa_leaf_b : packoffset(c60);\n    float4 _669_fa_weather : packoffset(c61);\n    float4 _669_fa_weather2 : packoffset(c62);\n    float4 _669_fa_vt[5] : packoffset(c63);\n    float4 _669_fa_weather3 : packoffset(c68);\n    float4 _669_fa_weather4 : packoffset(c69);\n    float4 _669_fa_camera_pos_r : packoffset(c70);\n    float4 _669_fa_stereo_px : packoffset(c71);\n    float4 _669_fa_fg0 : packoffset(c72);\n    float4 _669_fa_fg1 : packoffset(c73);\n    float4 _669_fa_fg_rect : packoffset(c74);\n};\n\nTexture2D<float4> height : register(t5);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float3 fa_fog_behind;\nstatic float fa_fog_behind_k;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _675;\n    if (_669_fa_retro_b.z > 0.5f)\n    {\n        _675 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _675 = uv;\n    }\n    return _675;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _219;\n    if (info.x < 0.0f)\n    {\n        _219 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _219 = info.x;\n    }\n    int _230 = int(_219);\n    int param = _230 + (level >> 1);\n    float4 _237 = fa_vt_texel(param);\n    float2 _242;\n    if ((level & 1) == 0)\n    {\n        _242 = _237.xy;\n    }\n    else\n    {\n        _242 = _237.zw;\n    }\n    float2 _261 = max(floor(info.yz * exp2(-float(level))), 1.0f.xx);\n    float2 _264 = frac(uv);\n    float2 _279 = min(floor((_264 * _261) * 0.0078125f.xx), ceil(_261 * 0.0078125f.xx) - 1.0f.xx);\n    int _295 = (int(_242.x) + (int(_279.y) * int(_242.y))) + int(_279.x);\n    int param_1 = (_230 + 8) + (_295 >> 2);\n    float4 _304 = fa_vt_texel(param_1);\n    int _307 = _295 & 3;\n    float _311;\n    if (_307 == 0)\n    {\n        _311 = _304.x;\n    }\n    else\n    {\n        float _319;\n        if (_307 == 1)\n        {\n            _319 = _304.y;\n        }\n        else\n        {\n            float _327;\n            if (_307 == 2)\n            {\n                _327 = _304.z;\n            }\n            else\n            {\n                _327 = _304.w;\n            }\n            _319 = _327;\n        }\n        _311 = _319;\n    }\n    float _341 = max(_311 - 1.0f, 0.0f);\n    float _346 = floor(_341 * 0.000244140625f);\n    float _351 = _341 - (_346 * 4096.0f);\n    float _356 = floor(_351 * 0.015625f);\n    float2 _372 = max(floor(info.yz * exp2(-_346)), 1.0f.xx);\n    return float4((((float2(_351 - (_356 * 64.0f), _356) * 136.0f) + 4.0f.xx) + clamp((_264 * _372) - (min(floor(_279 * exp2(float(level) - _346)), ceil(_372 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _372 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _429 = dx * info.yz;\n    float2 _434 = dy * info.yz;\n    float _438 = dot(_429, _429);\n    float _442 = dot(_434, _434);\n    float _464 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _474 = clamp((0.5f * log2(max(max(min(_438, _442), max(_438, _442) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _464);\n    float _477 = floor(_474);\n    weight = _474 - _477;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_477);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_477 + 1.0f, _464));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _504 = dx * tap.zw;\n    float2 _509 = dy * tap.zw;\n    float _517 = max(length(_504), length(_509)) * side;\n    float _521;\n    if (_517 > 4.0f)\n    {\n        _521 = 4.0f / _517;\n    }\n    else\n    {\n        _521 = 1.0f;\n    }\n    return float4(_504 * _521, _509 * _521);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _563 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _569 = min(_563, 128.0f.xx - _563);\n    float3 _584 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _594 = (min(_569.x, _569.y) < 2.0f).xxx;\n    return float4(float3(_594.x ? 0.0f.xxx.x : _584.x, _594.y ? 0.0f.xxx.y : _584.y, _594.z ? 0.0f.xxx.z : _584.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _651 = fa_linear_to_srgb(param);\n        c = _651;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _659 = fa_srgb_to_linear(param_1);\n            c = _659;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    float3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    float3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    float3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _702 = ddx(i.uv);\n    float2 _706 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_669_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _669_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _702;\n        float2 param_3 = _706;\n        float param_4 = _669_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _702;\n        float2 param_9 = _706;\n        float4 param_10 = param_5;\n        float param_11 = _669_fa_vt[0].w;\n        float4 _748 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _702;\n        float2 param_13 = _706;\n        float4 param_14 = param_6;\n        float param_15 = _669_fa_vt[0].w;\n        float4 _759 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _748.xy, _748.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _759.xy, _759.zw), param_7.xxxx);\n        if (_669_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _669_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _669_fa_env_horizon.w);\n    }\n    float param_19 = _669_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _818 = fa_tex_fix(param_21, param_22);\n    float4 _1929 = base_t;\n    _1929.x = _818.x;\n    _1929.y = _818.y;\n    _1929.z = _818.z;\n    base_t = _1929;\n    float4 _833 = (_1929 * _669_fa_base_color) * i.vertex_color;\n    float3 _1861 = i.world_normal;\n    float2 _1884 = 0.0f.xx;\n    if (_669_fa_maps.z > 0.5f)\n    {\n        float2 _855 = ddx(i.uv);\n        float2 _859 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_669_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _669_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _855;\n            float2 param_26 = _859;\n            float param_27 = _669_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _855;\n            float2 param_32 = _859;\n            float4 param_33 = param_28;\n            float param_34 = _669_fa_vt[1].w;\n            float4 _898 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _855;\n            float2 param_36 = _859;\n            float4 param_37 = param_29;\n            float param_38 = _669_fa_vt[1].w;\n            float4 _909 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _898.xy, _898.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _909.xy, _909.zw), param_30.xxxx);\n            if (_669_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _669_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _669_fa_env_horizon.w);\n        }\n        float param_42 = _669_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _968 = fa_tex_fix(param_44, param_45);\n        float3 m = (_968 * 2.0f) - 1.0f.xxx;\n        bool _975 = _669_fa_layers_f.w > 0.5f;\n        bool _982;\n        if (_975)\n        {\n            _982 = _669_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _982 = _975;\n        }\n        if (_982)\n        {\n            _1884 = m.xy;\n        }\n        else\n        {\n            float3 _991 = m;\n            float2 _993 = _991.xy * _669_fa_maps.x;\n            float3 _1938 = _991;\n            _1938.x = _993.x;\n            _1938.y = _993.y;\n            m = _1938;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1938;\n            _1861 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1007 = ddx(i.uv);\n    float2 _1011 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_669_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _669_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1007;\n        float2 param_51 = _1011;\n        float param_52 = _669_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1007;\n        float2 param_57 = _1011;\n        float4 param_58 = param_53;\n        float param_59 = _669_fa_vt[2].w;\n        float4 _1050 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1007;\n        float2 param_61 = _1011;\n        float4 param_62 = param_54;\n        float param_63 = _669_fa_vt[2].w;\n        float4 _1061 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1050.xy, _1050.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1061.xy, _1061.zw), param_55.xxxx);\n        if (_669_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _669_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _669_fa_env_horizon.w);\n    }\n    float param_67 = _669_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1119 = fa_tex_fix(param_69, param_70);\n    float4 _1942 = mrt;\n    _1942.x = _1119.x;\n    _1942.y = _1119.y;\n    _1942.z = _1119.z;\n    mrt = _1942;\n    float2 _1145 = ddx(i.uv);\n    float2 _1149 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_669_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _669_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1145;\n        float2 param_74 = _1149;\n        float param_75 = _669_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1145;\n        float2 param_80 = _1149;\n        float4 param_81 = param_76;\n        float param_82 = _669_fa_vt[3].w;\n        float4 _1188 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1145;\n        float2 param_84 = _1149;\n        float4 param_85 = param_77;\n        float param_86 = _669_fa_vt[3].w;\n        float4 _1199 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1188.xy, _1188.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1199.xy, _1199.zw), param_78.xxxx);\n        if (_669_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _669_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _669_fa_env_horizon.w);\n    }\n    float param_90 = _669_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1259 = fa_tex_fix(param_92, param_93);\n    float2 _1271 = ddx(i.uv);\n    float2 _1275 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_669_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _669_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1271;\n        float2 param_97 = _1275;\n        float param_98 = _669_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1271;\n        float2 param_103 = _1275;\n        float4 param_104 = param_99;\n        float param_105 = _669_fa_vt[4].w;\n        float4 _1314 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1271;\n        float2 param_107 = _1275;\n        float4 param_108 = param_100;\n        float param_109 = _669_fa_vt[4].w;\n        float4 _1325 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1314.xy, _1314.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1325.xy, _1325.zw), param_101.xxxx);\n        if (_669_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _669_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _669_fa_env_horizon.w);\n    }\n    if (_669_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _669_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1395 = fa_tex_fix(param_115, param_116);\n    float _1866 = _669_fa_layers_a.x;\n    float _1867 = _669_fa_layers_a.y;\n    float _1870 = _669_fa_layers_a.z;\n    float _1869 = _669_fa_layers_b.w;\n    float _1872 = _669_fa_layers_c.x;\n    if (_669_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_669_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1866 *= _1259.y;\n            _1867 *= _1259.z;\n            _1869 *= occ_t.w;\n        }\n        if (_669_fa_layers_c.z > 1.5f)\n        {\n            _1870 *= mrt.x;\n            _1872 *= mrt.w;\n        }\n    }\n    Surface _1911 = { _833.xyz, _833.w, _1861, clamp(_669_fa_pbr.x * _1119.z, 0.0f, 1.0f), clamp(_669_fa_pbr.y * _1119.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_669_fa_maps.y * (_1259.x - 1.0f)), _669_fa_emissive.xyz + (_669_fa_model_emissive.xyz * _1395), _1866, _1867, _669_fa_layers_b.xyz, _1869, _1870, _669_fa_layers_a.w, _1872, _669_fa_layers_c.y, _669_fa_layers_d.xyz, _669_fa_tr_a.x, _669_fa_tr_a.y, _669_fa_tr_b.xyz, _669_fa_tr_a.z, _669_fa_layers_e.x, _669_fa_layers_e.y, _669_fa_layers_e.z, _669_fa_layers_f.xyz, _669_fa_layers_e.w, _1884 };\n    return _1911;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nvoid frag_main()\n{\n    fa_fog_behind = 0.0f.xxx;\n    fa_fog_behind_k = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1732 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1732 = -_1732;\n    }\n    float2 param = fa_uv;\n    float2 _1563 = fa_retro_uv(param);\n    bool _1571 = _669_fa_stereo_px.x > 0.0f;\n    bool _1579;\n    if (_1571)\n    {\n        _1579 = gl_FragCoord.x >= _669_fa_stereo_px.x;\n    }\n    else\n    {\n        _1579 = _1571;\n    }\n    float4 _1580;\n    if (_1579)\n    {\n        _1580 = _669_fa_camera_pos_r;\n    }\n    else\n    {\n        _1580 = _669_fa_camera_pos;\n    }\n    float3 _1593 = normalize(_1580.xyz - fa_world_pos);\n    SurfaceInput _1745 = { fa_world_pos, _1732, fa_world_tangent, _1563, fa_vertex_color, _1593, gl_FrontFacing };\n    SurfaceInput param_1 = _1745;\n    SurfaceInput _1753 = { fa_world_pos, _1732, fa_world_tangent, _1563, fa_vertex_color, _1593, gl_FrontFacing };\n    SurfaceInput param_2 = _1753;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1608 = normalize(param_3.normal);\n    float3 _1623 = normalize(float3(dot(fa_pre_r0, _1608), dot(fa_pre_r1, _1608), dot(fa_pre_r2, _1608)));\n    float _1635 = _1623.z;\n    float2 e = _1623.xy / ((abs(_1623.x) + abs(_1623.y)) + abs(_1635)).xx;\n    if (_1635 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1678 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1685;\n    if (_1678)\n    {\n        _1685 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1685 = _1678;\n    }\n    if (_1685)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _124_fa_view_proj : packoffset(c0);\n    row_major float4x4 _124_fa_light_vp : packoffset(c4);\n    float4 _124_fa_uv_scale : packoffset(c8);\n    float4 _124_fa_time : packoffset(c9);\n    float4 _124_fa_lm_so : packoffset(c10);\n    float4 _124_fa_retro : packoffset(c11);\n    float4 _124_fa_weather : packoffset(c12);\n    float4 _124_fa_weather2 : packoffset(c13);\n    float4 _124_fa_wind_a : packoffset(c14);\n    float4 _124_fa_wind_b : packoffset(c15);\n    row_major float4x4 _124_fa_view_proj_r : packoffset(c16);\n    float4 _124_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _273_lift : packoffset(c0);\n    float _273_fa_pad0 : packoffset(c0.y);\n    float _273_fa_pad1 : packoffset(c0.z);\n    float _273_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _437_fa_skin_info : packoffset(c0);\n    float4 _437_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _874_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _874_fa_vel_prev_vp : packoffset(c4);\n    float4 _874_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _230 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_230 >> 16) & 255), float((_230 >> 8) & 255), float(_230 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _423;\n    if (h <= (-3))\n    {\n        _423 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _423 = h;\n    }\n    return _423;\n}\n\nint fa_morph_header()\n{\n    int param = int(_437_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _446 = fa_morph_header();\n    if (_446 < 0)\n    {\n        return;\n    }\n    int param = _446;\n    float4 _455 = fa_pal_texel(param);\n    int _461 = min(int(_455.x), 64);\n    int _465 = int(_455.y);\n    int _470 = max(int(_455.z), 1);\n    int _474 = int(_455.w);\n    int _477 = _474 & 1;\n    int _478 = 1 + _477;\n    int _482 = _478 + ((_474 >> 1) & 1);\n    if (gl_VertexIndex >= _465)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _521;\n    for (int i = 0; i < _461; i++)\n    {\n        int param_1 = (_446 + 1) + (i >> 1);\n        float4 _516 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _521 = _516.xy;\n        }\n        else\n        {\n            _521 = _516.zw;\n        }\n        int _539 = ((int(_521.x) * _465) + gl_VertexIndex) * _482;\n        int param_2 = _539;\n        int param_3 = _470;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _521.y);\n        if (shading)\n        {\n            if (_477 != 0)\n            {\n                int param_4 = _539 + 1;\n                int param_5 = _470;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _521.y);\n            }\n            if ((_474 & 2) != 0)\n            {\n                int param_6 = _539 + _478;\n                int param_7 = _470;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _521.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _598 = tangent;\n    float3 _600 = _598.xyz + dt;\n    tangent.x = _600.x;\n    tangent.y = _600.y;\n    tangent.z = _600.z;\n    bool _614;\n    if (shading)\n    {\n        _614 = int(_437_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _614 = shading;\n    }\n    if (_614)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_474 & 2) != 0)\n        {\n            float4 _630 = tangent;\n            float4 _632 = tangent;\n            float4 _637 = tangent;\n            float3 _639 = _637.xyz * rsqrt(max(dot(_630.xyz, _632.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _639.x;\n            tangent.y = _639.y;\n            tangent.z = _639.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat4 fa_time_now()\n{\n    return _124_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _308 = cross(model[1].xyz, model[2].xyz);\n    float _312 = (dot(model[0].xyz, _308) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1166 = { mul(float4(position, 1.0f), model).xyz, (((_308 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _312, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _312), texcoord0 * _124_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1166;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _273_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _132 = _124_fa_stereo.x > 0.5f;\n    bool _142;\n    if (_132)\n    {\n        _142 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _142 = _132;\n    }\n    float4x4 _144;\n    if (_142)\n    {\n        _144 = _124_fa_view_proj_r;\n    }\n    else\n    {\n        _144 = _124_fa_view_proj;\n    }\n    return _144;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _160 = _124_fa_retro.x > 0.0f;\n    bool _167;\n    if (_160)\n    {\n        _167 = p.w > 0.0f;\n    }\n    else\n    {\n        _167 = _160;\n    }\n    if (_167)\n    {\n        float2 _180 = float2(_124_fa_retro.x * _124_fa_retro.y, _124_fa_retro.x) * 0.5f;\n        float4 _181 = p;\n        float _184 = p.w;\n        float _195 = p.w;\n        float2 _196 = (floor(((_181.xy / _184.xx) * _180) + 0.5f.xx) / _180) * _195;\n        p.x = _196.x;\n        p.y = _196.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _208;\n    if (_124_fa_retro.z > 0.5f)\n    {\n        _208 = uv * p.w;\n    }\n    else\n    {\n        _208 = uv;\n    }\n    return _208;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _666 = fa_pal_texel(param);\n    int _671 = min(int(_666.x), 64);\n    int _675 = int(_666.y);\n    int _680 = max(int(_666.z), 1);\n    int _684 = int(_666.w);\n    int _692 = (1 + (_684 & 1)) + ((_684 >> 1) & 1);\n    if (gl_VertexIndex >= _675)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _723;\n    for (int i = 0; i < _671; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _718 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _723 = _718.xy;\n        }\n        else\n        {\n            _723 = _718.zw;\n        }\n        int param_2 = ((int(_723.x) * _675) + gl_VertexIndex) * _692;\n        int param_3 = _680;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _723.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _759 = int(_437_fa_skin_info.z);\n    int hp = _759;\n    int _762;\n    if (_759 == (-2))\n    {\n        _762 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _762 = fa_morph_at(param);\n    }\n    hp = _762;\n    if (_762 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return mul(fa_morph_prev_shift(), fa_rows_to_mat4(param, param_1, param_2));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _878;\n    if (has_prev)\n    {\n        _878 = _874_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _878 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _893 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1167 = _893.world_pos;\n    float2 _1170 = _893.uv;\n    VertexData param_6 = _893;\n    vertex(param_6);\n    _1167 = param_6.world_pos;\n    _1170 = param_6.uv;\n    float4 _907 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _925 = mul(_907, fa_view_proj_eye());\n    float4 clip = _925;\n    float4 param_7 = _925;\n    float4 _931 = fa_retro_snap(param_7);\n    clip = _931;\n    float2 param_8 = _1170;\n    float4 param_9 = _931;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1167, 1.0f), _124_fa_light_vp).z;\n    fa_pre_r0 = float3(_124_fa_light_vp[0].x, _124_fa_light_vp[1].x, _124_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_124_fa_light_vp[0].y, _124_fa_light_vp[1].y, _124_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_124_fa_light_vp[0].z, _124_fa_light_vp[1].z, _124_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_878)\n    {\n        fa_vtime.x = _874_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_907, _874_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _874_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_243",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_409",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_847",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _148_fa_view_proj : packoffset(c0);\n    row_major float4x4 _148_fa_light_vp : packoffset(c4);\n    float4 _148_fa_uv_scale : packoffset(c8);\n    float4 _148_fa_time : packoffset(c9);\n    float4 _148_fa_lm_so : packoffset(c10);\n    float4 _148_fa_retro : packoffset(c11);\n    float4 _148_fa_weather : packoffset(c12);\n    float4 _148_fa_weather2 : packoffset(c13);\n    float4 _148_fa_wind_a : packoffset(c14);\n    float4 _148_fa_wind_b : packoffset(c15);\n    row_major float4x4 _148_fa_view_proj_r : packoffset(c16);\n    float4 _148_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _296_lift : packoffset(c0);\n    float _296_fa_pad0 : packoffset(c0.y);\n    float _296_fa_pad1 : packoffset(c0.z);\n    float _296_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _461_fa_skin_info : packoffset(c0);\n    float4 _461_fa_skin_layout : packoffset(c1);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _1352_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _1352_fa_vel_prev_vp : packoffset(c4);\n    float4 _1352_fa_vel_on : packoffset(c8);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t2);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_prev_pal_tex : register(t1);\nTexture2D<float4> fa_morph_tex : register(t3);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m0;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float4 fa_inst_m3;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint4 fa_joints : TEXCOORD9;\n    uint4 fa_weights : TEXCOORD10;\n    float4 fa_prev_r0 : TEXCOORD11;\n    float4 fa_prev_r1 : TEXCOORD12;\n    float4 fa_prev_r2 : TEXCOORD13;\n    uint gl_VertexIndex : SV_VertexID;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _253 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_253 >> 16) & 255), float((_253 >> 8) & 255), float(_253 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _909;\n    if (h <= (-3))\n    {\n        _909 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _909 = h;\n    }\n    return _909;\n}\n\nint fa_morph_header()\n{\n    int param = int(_461_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _929 = fa_morph_header();\n    if (_929 < 0)\n    {\n        return;\n    }\n    int param = _929;\n    float4 _938 = fa_pal_texel(param);\n    int _944 = min(int(_938.x), 64);\n    int _948 = int(_938.y);\n    int _953 = max(int(_938.z), 1);\n    int _957 = int(_938.w);\n    int _960 = _957 & 1;\n    int _961 = 1 + _960;\n    int _965 = _961 + ((_957 >> 1) & 1);\n    if (gl_VertexIndex >= _948)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _1004;\n    for (int i = 0; i < _944; i++)\n    {\n        int param_1 = (_929 + 1) + (i >> 1);\n        float4 _999 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1004 = _999.xy;\n        }\n        else\n        {\n            _1004 = _999.zw;\n        }\n        int _1022 = ((int(_1004.x) * _948) + gl_VertexIndex) * _965;\n        int param_2 = _1022;\n        int param_3 = _953;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1004.y);\n        if (shading)\n        {\n            if (_960 != 0)\n            {\n                int param_4 = _1022 + 1;\n                int param_5 = _953;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1004.y);\n            }\n            if ((_957 & 2) != 0)\n            {\n                int param_6 = _1022 + _961;\n                int param_7 = _953;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1004.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _1081 = tangent;\n    float3 _1083 = _1081.xyz + dt;\n    tangent.x = _1083.x;\n    tangent.y = _1083.y;\n    tangent.z = _1083.z;\n    bool _1097;\n    if (shading)\n    {\n        _1097 = int(_461_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _1097 = shading;\n    }\n    if (_1097)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_957 & 2) != 0)\n        {\n            float4 _1113 = tangent;\n            float4 _1115 = tangent;\n            float4 _1120 = tangent;\n            float3 _1122 = _1120.xyz * rsqrt(max(dot(_1113.xyz, _1115.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _1122.x;\n            tangent.y = _1122.y;\n            tangent.z = _1122.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _427 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _427) & 65535u);\n    return float((weights[i >> 1] >> _427) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_461_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _473 = int(_461_fa_skin_layout.x);\n    if (_473 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _490 = asfloat(weights[i]);\n            int _503 = base + ((int(joints[i]) + ((_490 < 0.0f) ? 256 : 0)) * 3);\n            float _506 = abs(_490);\n            int param = _503;\n            r0 += (fa_pal_texel(param) * _506);\n            int param_1 = _503 + 1;\n            r1 += (fa_pal_texel(param_1) * _506);\n            int param_2 = _503 + 2;\n            r2 += (fa_pal_texel(param_2) * _506);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _473)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _557 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_557 == 0.0f)\n            {\n                break;\n            }\n            int _568 = base + (param_6 * 3);\n            total += _557;\n            int param_7 = _568;\n            r0 += (fa_pal_texel(param_7) * _557);\n            int param_8 = _568 + 1;\n            r1 += (fa_pal_texel(param_8) * _557);\n            int param_9 = _568 + 2;\n            r2 += (fa_pal_texel(param_9) * _557);\n        }\n        if ((_473 < 8) && (total > 0.0f))\n        {\n            float4 _606 = total.xxxx;\n            r0 /= _606;\n            r1 /= _606;\n            r2 /= _606;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_time_now()\n{\n    return _148_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _331 = cross(model[1].xyz, model[2].xyz);\n    float _335 = (dot(model[0].xyz, _331) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _1668 = { mul(float4(position, 1.0f), model).xyz, (((_331 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _335, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _335), texcoord0 * _148_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _1668;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _296_lift);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _155 = _148_fa_stereo.x > 0.5f;\n    bool _165;\n    if (_155)\n    {\n        _165 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _165 = _155;\n    }\n    float4x4 _167;\n    if (_165)\n    {\n        _167 = _148_fa_view_proj_r;\n    }\n    else\n    {\n        _167 = _148_fa_view_proj;\n    }\n    return _167;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _183 = _148_fa_retro.x > 0.0f;\n    bool _190;\n    if (_183)\n    {\n        _190 = p.w > 0.0f;\n    }\n    else\n    {\n        _190 = _183;\n    }\n    if (_190)\n    {\n        float2 _203 = float2(_148_fa_retro.x * _148_fa_retro.y, _148_fa_retro.x) * 0.5f;\n        float4 _204 = p;\n        float _207 = p.w;\n        float _218 = p.w;\n        float2 _219 = (floor(((_204.xy / _207.xx) * _203) + 0.5f.xx) / _203) * _218;\n        p.x = _219.x;\n        p.y = _219.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _231;\n    if (_148_fa_retro.z > 0.5f)\n    {\n        _231 = uv * p.w;\n    }\n    else\n    {\n        _231 = uv;\n    }\n    return _231;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4 fa_prev_pal_texel(int t)\n{\n    return fa_prev_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4x4 fa_prev_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    base += int(_461_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _691 = int(_461_fa_skin_layout.x);\n    if (_691 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _708 = asfloat(weights[i]);\n            int _720 = base + ((int(joints[i]) + ((_708 < 0.0f) ? 256 : 0)) * 3);\n            float _723 = abs(_708);\n            int param = _720;\n            r0 += (fa_prev_pal_texel(param) * _723);\n            int param_1 = _720 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _723);\n            int param_2 = _720 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _723);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _691)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _774 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_774 == 0.0f)\n            {\n                break;\n            }\n            int _785 = base + (param_6 * 3);\n            total += _774;\n            int param_7 = _785;\n            r0 += (fa_prev_pal_texel(param_7) * _774);\n            int param_8 = _785 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _774);\n            int param_9 = _785 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _774);\n        }\n        if ((_691 < 8) && (total > 0.0f))\n        {\n            float4 _823 = total.xxxx;\n            r0 /= _823;\n            r1 /= _823;\n            r2 /= _823;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int param = h;\n    float4 _1149 = fa_pal_texel(param);\n    int _1154 = min(int(_1149.x), 64);\n    int _1158 = int(_1149.y);\n    int _1163 = max(int(_1149.z), 1);\n    int _1167 = int(_1149.w);\n    int _1175 = (1 + (_1167 & 1)) + ((_1167 >> 1) & 1);\n    if (gl_VertexIndex >= _1158)\n    {\n        return 0.0f.xxx;\n    }\n    float3 dp = 0.0f.xxx;\n    float2 _1206;\n    for (int i = 0; i < _1154; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        float4 _1201 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1206 = _1201.xy;\n        }\n        else\n        {\n            _1206 = _1201.zw;\n        }\n        int param_2 = ((int(_1206.x) * _1158) + gl_VertexIndex) * _1175;\n        int param_3 = _1163;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1206.y);\n    }\n    return dp;\n}\n\nfloat4x4 fa_morph_prev_shift()\n{\n    int _1242 = int(_461_fa_skin_info.z);\n    int hp = _1242;\n    int _1245;\n    if (_1242 == (-2))\n    {\n        _1245 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1245 = fa_morph_at(param);\n    }\n    hp = _1245;\n    if (_1245 < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    float4x4 _1549 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return mul(fa_morph_prev_shift(), mul(_1549, fa_rows_to_mat4(param, param_1, param_2)));\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _1356;\n    if (has_prev)\n    {\n        _1356 = _1352_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _1356 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _1371 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _1669 = _1371.world_pos;\n    float2 _1672 = _1371.uv;\n    VertexData param_6 = _1371;\n    vertex(param_6);\n    _1669 = param_6.world_pos;\n    _1672 = param_6.uv;\n    float4 _1385 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _1403 = mul(_1385, fa_view_proj_eye());\n    float4 clip = _1403;\n    float4 param_7 = _1403;\n    float4 _1409 = fa_retro_snap(param_7);\n    clip = _1409;\n    float2 param_8 = _1672;\n    float4 param_9 = _1409;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_1669, 1.0f), _148_fa_light_vp).z;\n    fa_pre_r0 = float3(_148_fa_light_vp[0].x, _148_fa_light_vp[1].x, _148_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_148_fa_light_vp[0].y, _148_fa_light_vp[1].y, _148_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_148_fa_light_vp[0].z, _148_fa_light_vp[1].z, _148_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_1356)\n    {\n        fa_vtime.x = _1352_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_1385, _1352_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _1352_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1558 = int(fa_inst_m0.w);\n    fa_anim_header = _1558;\n    fa_inst_begin();\n    float3 p = fa_position;\n    float3 n = fa_normal;\n    float4 t = fa_tangent;\n    float3 param = fa_position;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uint4 param_3 = fa_joints;\n    uint4 param_4 = fa_weights;\n    int param_5 = _1558;\n    float4x4 _1634 = fa_skin_matrix(param_3, param_4, param_5);\n    float4x4 param_6 = mul(_1634, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = p;\n    float3 param_8 = n;\n    float4 param_9 = t;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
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
            "inst_name": "_266",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_433",
            "hlsl_register_b_n": 3
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_1325",
            "hlsl_register_b_n": 2
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_669",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float",
              "hlsl_register_t_n": 6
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
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0
          },
          {
            "slot": 10,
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _131_lift : packoffset(c0);\n    float _131_fa_pad0 : packoffset(c0.y);\n    float _131_fa_pad1 : packoffset(c0.z);\n    float _131_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _225_fa_view_proj : packoffset(c0);\n    row_major float4x4 _225_fa_light_vp : packoffset(c4);\n    float4 _225_fa_uv_scale : packoffset(c8);\n    float4 _225_fa_time : packoffset(c9);\n    float4 _225_fa_lm_so : packoffset(c10);\n    float4 _225_fa_retro : packoffset(c11);\n    float4 _225_fa_weather : packoffset(c12);\n    float4 _225_fa_weather2 : packoffset(c13);\n    float4 _225_fa_wind_a : packoffset(c14);\n    float4 _225_fa_wind_b : packoffset(c15);\n    row_major float4x4 _225_fa_view_proj_r : packoffset(c16);\n    float4 _225_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _306_fa_skin_info : packoffset(c0);\n    float4 _306_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    float3 fa_normal : TEXCOORD5;\n    float2 fa_texcoord0 : TEXCOORD6;\n    float4 fa_tangent : TEXCOORD7;\n    float4 fa_color : TEXCOORD8;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _90 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_90 >> 16) & 255), float((_90 >> 8) & 255), float(_90 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _292;\n    if (h <= (-3))\n    {\n        _292 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _292 = h;\n    }\n    return _292;\n}\n\nint fa_morph_header()\n{\n    int param = int(_306_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _315 = fa_morph_header();\n    if (_315 < 0)\n    {\n        return;\n    }\n    int param = _315;\n    float4 _324 = fa_pal_texel(param);\n    int _330 = min(int(_324.x), 64);\n    int _334 = int(_324.y);\n    int _339 = max(int(_324.z), 1);\n    int _343 = int(_324.w);\n    int _346 = _343 & 1;\n    int _347 = 1 + _346;\n    int _351 = _347 + ((_343 >> 1) & 1);\n    if (gl_VertexIndex >= _334)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _391;\n    for (int i = 0; i < _330; i++)\n    {\n        int param_1 = (_315 + 1) + (i >> 1);\n        float4 _386 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _391 = _386.xy;\n        }\n        else\n        {\n            _391 = _386.zw;\n        }\n        int _409 = ((int(_391.x) * _334) + gl_VertexIndex) * _351;\n        int param_2 = _409;\n        int param_3 = _339;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _391.y);\n        if (shading)\n        {\n            if (_346 != 0)\n            {\n                int param_4 = _409 + 1;\n                int param_5 = _339;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _391.y);\n            }\n            if ((_343 & 2) != 0)\n            {\n                int param_6 = _409 + _347;\n                int param_7 = _339;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _391.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _468 = tangent;\n    float3 _470 = _468.xyz + dt;\n    tangent.x = _470.x;\n    tangent.y = _470.y;\n    tangent.z = _470.z;\n    bool _484;\n    if (shading)\n    {\n        _484 = int(_306_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _484 = shading;\n    }\n    if (_484)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_343 & 2) != 0)\n        {\n            float4 _500 = tangent;\n            float4 _502 = tangent;\n            float4 _507 = tangent;\n            float3 _509 = _507.xyz * rsqrt(max(dot(_500.xyz, _502.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _509.x;\n            tangent.y = _509.y;\n            tangent.z = _509.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _173 = (dot(model[0].xyz, _169) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _682 = { mul(float4(position, 1.0f), model).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _173, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _173), texcoord0 * _225_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _682;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _131_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param = p;\n    float3 param_1 = fa_normal;\n    float4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    float4x4 param_3 = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_4 = param;\n    float3 param_5 = param_1;\n    float4 param_6 = param_2;\n    float2 param_7 = fa_texcoord0;\n    float4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mul(float4(param_9.world_pos, 1.0f), _225_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_131",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_225",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _146_lift : packoffset(c0);\n    float _146_fa_pad0 : packoffset(c0.y);\n    float _146_fa_pad1 : packoffset(c0.z);\n    float _146_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _240_fa_view_proj : packoffset(c0);\n    row_major float4x4 _240_fa_light_vp : packoffset(c4);\n    float4 _240_fa_uv_scale : packoffset(c8);\n    float4 _240_fa_time : packoffset(c9);\n    float4 _240_fa_lm_so : packoffset(c10);\n    float4 _240_fa_retro : packoffset(c11);\n    float4 _240_fa_weather : packoffset(c12);\n    float4 _240_fa_weather2 : packoffset(c13);\n    float4 _240_fa_wind_a : packoffset(c14);\n    float4 _240_fa_wind_b : packoffset(c15);\n    row_major float4x4 _240_fa_view_proj_r : packoffset(c16);\n    float4 _240_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_skin : register(b3)\n{\n    float4 _322_fa_skin_info : packoffset(c0);\n    float4 _322_fa_skin_layout : packoffset(c1);\n};\n\nTexture2D<float4> fa_vs_height : register(t0);\nSamplerState fa_vs_height_smp : register(s6);\nTexture2D<float4> fa_pal_tex : register(t1);\nSamplerState fa_pal_smp : register(s11);\nTexture2D<float4> fa_morph_tex : register(t2);\n\nstatic float4 gl_Position;\nstatic int gl_VertexIndex;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic uint4 fa_joints;\nstatic uint4 fa_weights;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float4 fa_inst_m0 : TEXCOORD1;\n    float4 fa_inst_m1 : TEXCOORD2;\n    float4 fa_inst_m2 : TEXCOORD3;\n    float4 fa_inst_m3 : TEXCOORD4;\n    uint4 fa_joints : TEXCOORD5;\n    uint4 fa_weights : TEXCOORD6;\n    float3 fa_normal : TEXCOORD7;\n    float2 fa_texcoord0 : TEXCOORD8;\n    float4 fa_tangent : TEXCOORD9;\n    float4 fa_color : TEXCOORD10;\n    uint gl_VertexIndex : SV_VertexID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic int fa_anim_header;\nstatic int fa_anim_prev;\n\nfloat4 fa_pal_texel(int t)\n{\n    return fa_pal_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat fa_skin_wide(uint4 joints, uint4 weights, int i, out int joint)\n{\n    uint _288 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _288) & 65535u);\n    return float((weights[i >> 1] >> _288) & 65535u) * 1.525902189314365386962890625e-05f;\n}\n\nfloat4x4 fa_skin_matrix(uint4 joints, uint4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return float4x4(float4(1.0f, 0.0f, 0.0f, 0.0f), float4(0.0f, 1.0f, 0.0f, 0.0f), float4(0.0f, 0.0f, 1.0f, 0.0f), float4(0.0f, 0.0f, 0.0f, 1.0f));\n    }\n    base += int(_322_fa_skin_info.x);\n    float4 r0 = 0.0f.xxxx;\n    float4 r1 = 0.0f.xxxx;\n    float4 r2 = 0.0f.xxxx;\n    int _335 = int(_322_fa_skin_layout.x);\n    if (_335 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _352 = asfloat(weights[i]);\n            int _365 = base + ((int(joints[i]) + ((_352 < 0.0f) ? 256 : 0)) * 3);\n            float _368 = abs(_352);\n            int param = _365;\n            r0 += (fa_pal_texel(param) * _368);\n            int param_1 = _365 + 1;\n            r1 += (fa_pal_texel(param_1) * _368);\n            int param_2 = _365 + 2;\n            r2 += (fa_pal_texel(param_2) * _368);\n        }\n    }\n    else\n    {\n        float total = 0.0f;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _335)\n            {\n                break;\n            }\n            uint4 param_3 = joints;\n            uint4 param_4 = weights;\n            int param_5 = i_1;\n            float _419 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_419 == 0.0f)\n            {\n                break;\n            }\n            int _430 = base + (param_6 * 3);\n            total += _419;\n            int param_7 = _430;\n            r0 += (fa_pal_texel(param_7) * _419);\n            int param_8 = _430 + 1;\n            r1 += (fa_pal_texel(param_8) * _419);\n            int param_9 = _430 + 2;\n            r2 += (fa_pal_texel(param_9) * _419);\n        }\n        if ((_335 < 8) && (total > 0.0f))\n        {\n            float4 _468 = total.xxxx;\n            r0 /= _468;\n            r1 /= _468;\n            r2 /= _468;\n        }\n    }\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _106 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_106 >> 16) & 255), float((_106 >> 8) & 255), float(_106 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _554;\n    if (h <= (-3))\n    {\n        _554 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _554 = h;\n    }\n    return _554;\n}\n\nint fa_morph_header()\n{\n    int param = int(_322_fa_skin_info.y);\n    return fa_morph_at(param);\n}\n\nfloat4 fa_morph_texel(int t, int width)\n{\n    return fa_morph_tex.Load(int3(int2(t % width, t / width), 0));\n}\n\nvoid fa_morph_blend(inout float3 position, inout float3 normal, inout float4 tangent, bool shading)\n{\n    int _574 = fa_morph_header();\n    if (_574 < 0)\n    {\n        return;\n    }\n    int param = _574;\n    float4 _583 = fa_pal_texel(param);\n    int _589 = min(int(_583.x), 64);\n    int _593 = int(_583.y);\n    int _598 = max(int(_583.z), 1);\n    int _602 = int(_583.w);\n    int _605 = _602 & 1;\n    int _606 = 1 + _605;\n    int _610 = _606 + ((_602 >> 1) & 1);\n    if (gl_VertexIndex >= _593)\n    {\n        return;\n    }\n    float3 dp = 0.0f.xxx;\n    float3 dn = 0.0f.xxx;\n    float3 dt = 0.0f.xxx;\n    float2 _650;\n    for (int i = 0; i < _589; i++)\n    {\n        int param_1 = (_574 + 1) + (i >> 1);\n        float4 _645 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _650 = _645.xy;\n        }\n        else\n        {\n            _650 = _645.zw;\n        }\n        int _668 = ((int(_650.x) * _593) + gl_VertexIndex) * _610;\n        int param_2 = _668;\n        int param_3 = _598;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _650.y);\n        if (shading)\n        {\n            if (_605 != 0)\n            {\n                int param_4 = _668 + 1;\n                int param_5 = _598;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _650.y);\n            }\n            if ((_602 & 2) != 0)\n            {\n                int param_6 = _668 + _606;\n                int param_7 = _598;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _650.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    float4 _727 = tangent;\n    float3 _729 = _727.xyz + dt;\n    tangent.x = _729.x;\n    tangent.y = _729.y;\n    tangent.z = _729.z;\n    bool _743;\n    if (shading)\n    {\n        _743 = int(_322_fa_skin_info.y) == (-2);\n    }\n    else\n    {\n        _743 = shading;\n    }\n    if (_743)\n    {\n        normal *= rsqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21f));\n        if ((_602 & 2) != 0)\n        {\n            float4 _759 = tangent;\n            float4 _761 = tangent;\n            float4 _766 = tangent;\n            float3 _768 = _766.xyz * rsqrt(max(dot(_759.xyz, _761.xyz), 9.9999996826552253889678874634872e-21f));\n            tangent.x = _768.x;\n            tangent.y = _768.y;\n            tangent.z = _768.z;\n        }\n    }\n}\n\nvoid fa_morph(inout float3 position, inout float3 normal, inout float4 tangent)\n{\n    float3 param = position;\n    float3 param_1 = normal;\n    float4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _184 = cross(model[1].xyz, model[2].xyz);\n    float _188 = (dot(model[0].xyz, _184) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _954 = { mul(float4(position, 1.0f), model).xyz, (((_184 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _188, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _188), texcoord0 * _240_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _954;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (fa_vs_height.SampleLevel(fa_vs_height_smp, v.uv, 0.0f).x * _146_lift);\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _797 = int(fa_inst_m0.w);\n    fa_anim_header = _797;\n    uint4 param = fa_joints;\n    uint4 param_1 = fa_weights;\n    int param_2 = _797;\n    float4x4 _857 = fa_skin_matrix(param, param_1, param_2);\n    float3 p = fa_position;\n    fa_inst_begin();\n    float3 param_3 = p;\n    float3 param_4 = fa_normal;\n    float4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    float4x4 param_6 = mul(_857, float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f)));\n    float3 param_7 = param_3;\n    float3 param_8 = param_4;\n    float4 param_9 = param_5;\n    float2 param_10 = fa_texcoord0;\n    float4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mul(float4(param_12.world_pos, 1.0f), _240_fa_light_vp);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_VertexIndex = int(stage_input.gl_VertexIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_joints = stage_input.fa_joints;\n    fa_weights = stage_input.fa_weights;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    return stage_output;\n}\n",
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
            "inst_name": "_146",
            "hlsl_register_b_n": 4
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_240",
            "hlsl_register_b_n": 0
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_322",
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
