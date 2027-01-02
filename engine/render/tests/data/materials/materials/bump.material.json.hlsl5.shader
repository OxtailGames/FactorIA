{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _7064[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _970_fa_camera_pos : packoffset(c0);\n    float4 _970_fa_ambient : packoffset(c1);\n    float4 _970_fa_base_color : packoffset(c2);\n    float4 _970_fa_emissive : packoffset(c3);\n    float4 _970_fa_model_emissive : packoffset(c4);\n    float4 _970_fa_pbr : packoffset(c5);\n    float4 _970_fa_maps : packoffset(c6);\n    float4 _970_fa_fog : packoffset(c7);\n    float4 _970_fa_fog_b : packoffset(c8);\n    float4 _970_fa_fog_c : packoffset(c9);\n    float4 _970_fa_counts : packoffset(c10);\n    float4 _970_fa_env_sky : packoffset(c11);\n    float4 _970_fa_env_horizon : packoffset(c12);\n    float4 _970_fa_time : packoffset(c13);\n    float4 _970_fa_cl_vpx : packoffset(c14);\n    float4 _970_fa_cl_vpy : packoffset(c15);\n    float4 _970_fa_cl_vpw : packoffset(c16);\n    float4 _970_fa_cl_fwd : packoffset(c17);\n    float4 _970_fa_cl_grid : packoffset(c18);\n    float4 _970_fa_cl_info : packoffset(c19);\n    float4 _970_fa_layers_a : packoffset(c20);\n    float4 _970_fa_layers_b : packoffset(c21);\n    float4 _970_fa_layers_c : packoffset(c22);\n    float4 _970_fa_layers_d : packoffset(c23);\n    float4 _970_fa_ct_a : packoffset(c24);\n    float4 _970_fa_ct_b : packoffset(c25);\n    float4 _970_fa_ct_vpx : packoffset(c26);\n    float4 _970_fa_ct_vpy : packoffset(c27);\n    float4 _970_fa_ct_vpw : packoffset(c28);\n    float4 _970_fa_ct_fwd : packoffset(c29);\n    float4 _970_fa_tr_a : packoffset(c30);\n    float4 _970_fa_tr_b : packoffset(c31);\n    float4 _970_fa_probe_sh[9] : packoffset(c32);\n    float4 _970_fa_atlas : packoffset(c41);\n    float4 _970_fa_rpa_tile : packoffset(c42);\n    float4 _970_fa_rpa_pos : packoffset(c43);\n    float4 _970_fa_rpa_bx : packoffset(c44);\n    float4 _970_fa_rpa_by : packoffset(c45);\n    float4 _970_fa_rpa_bz : packoffset(c46);\n    float4 _970_fa_rpb_tile : packoffset(c47);\n    float4 _970_fa_rpb_pos : packoffset(c48);\n    float4 _970_fa_rpb_bx : packoffset(c49);\n    float4 _970_fa_rpb_by : packoffset(c50);\n    float4 _970_fa_rpb_bz : packoffset(c51);\n    float4 _970_fa_gi : packoffset(c52);\n    float4 _970_fa_gi_px : packoffset(c53);\n    float4 _970_fa_pv : packoffset(c54);\n    float4 _970_fa_retro : packoffset(c55);\n    float4 _970_fa_retro_b : packoffset(c56);\n    float4 _970_fa_layers_e : packoffset(c57);\n    float4 _970_fa_layers_f : packoffset(c58);\n    float4 _970_fa_leaf_a : packoffset(c59);\n    float4 _970_fa_leaf_b : packoffset(c60);\n    float4 _970_fa_weather : packoffset(c61);\n    float4 _970_fa_weather2 : packoffset(c62);\n    float4 _970_fa_vt[5] : packoffset(c63);\n    float4 _970_fa_weather3 : packoffset(c68);\n    float4 _970_fa_weather4 : packoffset(c69);\n    float4 _970_fa_camera_pos_r : packoffset(c70);\n    float4 _970_fa_stereo_px : packoffset(c71);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2666_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2666_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2666_fa_shadow_info[4] : packoffset(c20);\n    float4 _2666_fa_shadow_split : packoffset(c24);\n    float4 _2666_fa_shadow_cfg : packoffset(c25);\n    float4 _2666_fa_shadow_bias : packoffset(c26);\n    float4 _2666_fa_shadow_eye : packoffset(c27);\n    float4 _2666_fa_shadow_fwd : packoffset(c28);\n    float4 _2666_fa_shadow_lcfg : packoffset(c29);\n    float4 _2666_fa_vsm_win[12] : packoffset(c30);\n    float4 _2666_fa_vsm_ax : packoffset(c42);\n    float4 _2666_fa_vsm_ay : packoffset(c43);\n    float4 _2666_fa_vsm_az : packoffset(c44);\n    float4 _2666_fa_vsm_sel : packoffset(c45);\n    float4 _2666_fa_vsm_atlas : packoffset(c46);\n};\n\nTexture2D<float4> fa_light_tex : register(t8);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t9);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t11);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t12);\nTexture2D<float4> fa_probe_atlas : register(t7);\nTexture2D<float4> height : register(t6);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t10);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_shadow_rmax;\nstatic float fa_shadow_want;\nstatic int fa_vsm_level;\nstatic float fa_vsm_fresh;\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _10765;\n    if (_970_fa_retro_b.z > 0.5f)\n    {\n        _10765 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10765 = uv;\n    }\n    return _10765;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1928 = _970_fa_cl_info.x < 0.0f;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = _970_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    bool _1943;\n    if (!_1935)\n    {\n        _1943 = _970_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1943 = _1935;\n    }\n    bool _1950;\n    if (!_1943)\n    {\n        _1950 = _970_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1950 = _1943;\n    }\n    bool _1957;\n    if (!_1950)\n    {\n        _1957 = _970_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1957 = _1950;\n    }\n    if (_1957)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1967 = float4(world_pos, 1.0f);\n    float _1973 = dot(_970_fa_cl_vpw, _1967);\n    if (!(_1973 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1995 = float2(dot(_970_fa_cl_vpx, _1967), dot(_970_fa_cl_vpy, _1967)) / _1973.xx;\n    int _1999 = int(_970_fa_cl_grid.x);\n    int _2003 = int(_970_fa_cl_grid.y);\n    int param = (int(_970_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_970_fa_cl_fwd.xyz, world_pos) + _970_fa_cl_fwd.w, _970_fa_cl_grid.w) / _970_fa_cl_grid.w) * _970_fa_cl_grid.z)), 0, int(_970_fa_cl_info.y) - 1) * _2003) + clamp(int(floor(((_1995.y * 0.5f) + 0.5f) * _970_fa_cl_grid.y)), 0, _2003 - 1)) * _1999)) + clamp(int(floor(((_1995.x * 0.5f) + 0.5f) * _970_fa_cl_grid.x)), 0, _1999 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _2079 = fa_cluster_texel(param);\n    return int2(int(_2079.x), int(_2079.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _9068 = dot(_970_fa_ct_fwd.xyz, world_pos) + _970_fa_ct_fwd.w;\n    float _9071 = fwidth(_9068);\n    bool _9074 = _970_fa_ct_b.y > 0.5f;\n    bool _9081;\n    if (!_9074)\n    {\n        _9081 = _970_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _9081 = _9074;\n    }\n    if (_9081)\n    {\n        fa_rt_slope = min(1.5f * _9071, 0.100000001490116119384765625f * _9068);\n    }\n    fa_cl_ndir = int(_970_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _9096 = fa_cluster_lookup(param);\n    fa_cl_slot = _9096.x;\n    fa_cl_local = _9096.y;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _10334;\n    if (info.x < 0.0f)\n    {\n        _10334 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _10334 = info.x;\n    }\n    int _10345 = int(_10334);\n    int param = _10345 + (level >> 1);\n    float4 _10352 = fa_vt_texel(param);\n    float2 _10357;\n    if ((level & 1) == 0)\n    {\n        _10357 = _10352.xy;\n    }\n    else\n    {\n        _10357 = _10352.zw;\n    }\n    float2 _10376 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _10379 = frac(uv);\n    float2 _10393 = min(floor((_10379 * _10376) * 0.0078125f.xx), ceil(_10376 * 0.0078125f.xx) - 1.0f.xx);\n    int _10409 = (int(_10357.x) + (int(_10393.y) * int(_10357.y))) + int(_10393.x);\n    int param_1 = (_10345 + 8) + (_10409 >> 2);\n    float4 _10417 = fa_vt_texel(param_1);\n    int _10420 = _10409 & 3;\n    float _10424;\n    if (_10420 == 0)\n    {\n        _10424 = _10417.x;\n    }\n    else\n    {\n        float _10432;\n        if (_10420 == 1)\n        {\n            _10432 = _10417.y;\n        }\n        else\n        {\n            float _10440;\n            if (_10420 == 2)\n            {\n                _10440 = _10417.z;\n            }\n            else\n            {\n                _10440 = _10417.w;\n            }\n            _10432 = _10440;\n        }\n        _10424 = _10432;\n    }\n    float _10454 = max(_10424 - 1.0f, 0.0f);\n    float _10459 = floor(_10454 * 0.000244140625f);\n    float _10464 = _10454 - (_10459 * 4096.0f);\n    float _10468 = floor(_10464 * 0.015625f);\n    int _10478 = int(_10459);\n    float2 _10489 = float2(max((int2(info.yz + 0.5f.xx) >> _10478.xx), int2(1, 1)));\n    return float4((((float2(_10464 - (_10468 * 64.0f), _10468) * 136.0f) + 4.0f.xx) + clamp((_10379 * _10489) - (min(float2(int2(_10393 + 0.5f.xx) >> max((_10478 - level), 0).xx), ceil(_10489 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _10489 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _10545 = dx * info.yz;\n    float2 _10550 = dy * info.yz;\n    float _10554 = dot(_10545, _10545);\n    float _10558 = dot(_10550, _10550);\n    float _10579 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _10588 = clamp((0.5f * log2(max(max(min(_10554, _10558), max(_10554, _10558) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _10579);\n    float _10591 = floor(_10588);\n    weight = _10588 - _10591;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_10591);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_10591 + 1.0f, _10579));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _10618 = dx * tap.zw;\n    float2 _10623 = dy * tap.zw;\n    float _10631 = max(length(_10618), length(_10623)) * side;\n    float _10635;\n    if (_10631 > 4.0f)\n    {\n        _10635 = 4.0f / _10631;\n    }\n    else\n    {\n        _10635 = 1.0f;\n    }\n    return float4(_10618 * _10635, _10623 * _10635);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _10677 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _10683 = min(_10677, 128.0f.xx - _10677);\n    float3 _10696 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _10704 = (min(_10683.x, _10683.y) < 2.0f).xxx;\n    return float4(float3(_10704.x ? 0.0f.xxx.x : _10696.x, _10704.y ? 0.0f.xxx.y : _10696.y, _10704.z ? 0.0f.xxx.z : _10696.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _10749 = fa_linear_to_srgb(param);\n        c = _10749;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _10757 = fa_srgb_to_linear(param_1);\n            c = _10757;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _777;\n    if (i.front_facing)\n    {\n        _777 = i.world_normal;\n    }\n    else\n    {\n        _777 = -i.world_normal;\n    }\n    float3 _801 = normalize(i.world_tangent.xyz - (_777 * dot(_777, i.world_tangent.xyz)));\n    float3 _828 = normalize(((_801 * m.x) + ((cross(_777, _801) * i.world_tangent.w) * m.y)) + (_777 * m.z));\n    float3 _831;\n    if (i.front_facing)\n    {\n        _831 = _828;\n    }\n    else\n    {\n        _831 = -_828;\n    }\n    return _831;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _10894 = ddx(i.uv);\n    float2 _10898 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_970_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _970_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _10894;\n        float2 param_3 = _10898;\n        float param_4 = _970_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _10894;\n        float2 param_9 = _10898;\n        float4 param_10 = param_5;\n        float param_11 = _970_fa_vt[0].w;\n        float4 _10938 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _10894;\n        float2 param_13 = _10898;\n        float4 param_14 = param_6;\n        float param_15 = _970_fa_vt[0].w;\n        float4 _10949 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _10938.xy, _10938.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _10949.xy, _10949.zw), param_7.xxxx);\n        if (_970_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _970_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_19 = _970_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _11008 = fa_tex_fix(param_21, param_22);\n    float4 _17039 = base_t;\n    _17039.x = _11008.x;\n    _17039.y = _11008.y;\n    _17039.z = _11008.z;\n    base_t = _17039;\n    float4 _11022 = (_17039 * _970_fa_base_color) * i.vertex_color;\n    float3 _16687 = i.world_normal;\n    float2 _16710 = 0.0f.xx;\n    if (_970_fa_maps.z > 0.5f)\n    {\n        float2 _11042 = ddx(i.uv);\n        float2 _11046 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_970_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _970_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _11042;\n            float2 param_26 = _11046;\n            float param_27 = _970_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _11042;\n            float2 param_32 = _11046;\n            float4 param_33 = param_28;\n            float param_34 = _970_fa_vt[1].w;\n            float4 _11085 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _11042;\n            float2 param_36 = _11046;\n            float4 param_37 = param_29;\n            float param_38 = _970_fa_vt[1].w;\n            float4 _11096 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _11085.xy, _11085.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _11096.xy, _11096.zw), param_30.xxxx);\n            if (_970_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _970_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n        }\n        float param_42 = _970_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _11155 = fa_tex_fix(param_44, param_45);\n        float3 m = (_11155 * 2.0f) - 1.0f.xxx;\n        bool _11162 = _970_fa_layers_f.w > 0.5f;\n        bool _11169;\n        if (_11162)\n        {\n            _11169 = _970_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _11169 = _11162;\n        }\n        if (_11169)\n        {\n            _16710 = m.xy;\n        }\n        else\n        {\n            float3 _11178 = m;\n            float2 _11180 = _11178.xy * _970_fa_maps.x;\n            float3 _17048 = _11178;\n            _17048.x = _11180.x;\n            _17048.y = _11180.y;\n            m = _17048;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _17048;\n            _16687 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _11194 = ddx(i.uv);\n    float2 _11198 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_970_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _970_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _11194;\n        float2 param_51 = _11198;\n        float param_52 = _970_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _11194;\n        float2 param_57 = _11198;\n        float4 param_58 = param_53;\n        float param_59 = _970_fa_vt[2].w;\n        float4 _11237 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _11194;\n        float2 param_61 = _11198;\n        float4 param_62 = param_54;\n        float param_63 = _970_fa_vt[2].w;\n        float4 _11248 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _11237.xy, _11237.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _11248.xy, _11248.zw), param_55.xxxx);\n        if (_970_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _970_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_67 = _970_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _11306 = fa_tex_fix(param_69, param_70);\n    float4 _17052 = mrt;\n    _17052.x = _11306.x;\n    _17052.y = _11306.y;\n    _17052.z = _11306.z;\n    mrt = _17052;\n    float2 _11330 = ddx(i.uv);\n    float2 _11334 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_970_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _970_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _11330;\n        float2 param_74 = _11334;\n        float param_75 = _970_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _11330;\n        float2 param_80 = _11334;\n        float4 param_81 = param_76;\n        float param_82 = _970_fa_vt[3].w;\n        float4 _11373 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _11330;\n        float2 param_84 = _11334;\n        float4 param_85 = param_77;\n        float param_86 = _970_fa_vt[3].w;\n        float4 _11384 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _11373.xy, _11373.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _11384.xy, _11384.zw), param_78.xxxx);\n        if (_970_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _970_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    float param_90 = _970_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _11443 = fa_tex_fix(param_92, param_93);\n    float2 _11455 = ddx(i.uv);\n    float2 _11459 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_970_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _970_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _11455;\n        float2 param_97 = _11459;\n        float param_98 = _970_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _11455;\n        float2 param_103 = _11459;\n        float4 param_104 = param_99;\n        float param_105 = _970_fa_vt[4].w;\n        float4 _11498 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _11455;\n        float2 param_107 = _11459;\n        float4 param_108 = param_100;\n        float param_109 = _970_fa_vt[4].w;\n        float4 _11509 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _11498.xy, _11498.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _11509.xy, _11509.zw), param_101.xxxx);\n        if (_970_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _970_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _970_fa_env_horizon.w);\n    }\n    if (_970_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _970_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _11579 = fa_tex_fix(param_115, param_116);\n    float _16692 = _970_fa_layers_a.x;\n    float _16693 = _970_fa_layers_a.y;\n    float _16696 = _970_fa_layers_a.z;\n    float _16695 = _970_fa_layers_b.w;\n    float _16698 = _970_fa_layers_c.x;\n    if (_970_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_970_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _16692 *= _11443.y;\n            _16693 *= _11443.z;\n            _16695 *= occ_t.w;\n        }\n        if (_970_fa_layers_c.z > 1.5f)\n        {\n            _16696 *= mrt.x;\n            _16698 *= mrt.w;\n        }\n    }\n    Surface _16737 = { _11022.xyz, _11022.w, _16687, clamp(_970_fa_pbr.x * _11306.z, 0.0f, 1.0f), clamp(_970_fa_pbr.y * _11306.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_970_fa_maps.y * (_11443.x - 1.0f)), _970_fa_emissive.xyz + (_970_fa_model_emissive.xyz * _11579), _16692, _16693, _970_fa_layers_b.xyz, _16695, _16696, _970_fa_layers_a.w, _16698, _970_fa_layers_c.y, _970_fa_layers_d.xyz, _970_fa_tr_a.x, _970_fa_tr_a.y, _970_fa_tr_b.xyz, _970_fa_tr_a.z, _970_fa_layers_e.x, _970_fa_layers_e.y, _970_fa_layers_e.z, _970_fa_layers_f.xyz, _970_fa_layers_e.w, _16710 };\n    return _16737;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nfloat4 fa_ground_page(float4 g0, int base_levels, float2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    float4 _14473 = fa_light_texel(param);\n    float2 _14478;\n    if ((level & 1) == 0)\n    {\n        _14478 = _14473.xy;\n    }\n    else\n    {\n        _14478 = _14473.zw;\n    }\n    float2 _14497 = float2(max((int2(g0.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _14511 = min(floor((uv * _14497) * 0.0078125f.xx), ceil(_14497 * 0.0078125f.xx) - 1.0f.xx);\n    int _14527 = (int(_14478.x) + (int(_14511.y) * int(_14478.y))) + int(_14511.x);\n    int param_1 = (base_levels + 8) + (_14527 >> 2);\n    float4 _14535 = fa_light_texel(param_1);\n    int _14538 = _14527 & 3;\n    float _14542;\n    if (_14538 == 0)\n    {\n        _14542 = _14535.x;\n    }\n    else\n    {\n        float _14550;\n        if (_14538 == 1)\n        {\n            _14550 = _14535.y;\n        }\n        else\n        {\n            float _14558;\n            if (_14538 == 2)\n            {\n                _14558 = _14535.z;\n            }\n            else\n            {\n                _14558 = _14535.w;\n            }\n            _14550 = _14558;\n        }\n        _14542 = _14550;\n    }\n    float _14572 = max(_14542 - 1.0f, 0.0f);\n    float _14576 = floor(_14572 * 0.000244140625f);\n    float _14581 = _14572 - (_14576 * 4096.0f);\n    float _14585 = floor(_14581 * 0.015625f);\n    int _14595 = int(_14576);\n    float2 _14606 = float2(max((int2(g0.yz + 0.5f.xx) >> _14595.xx), int2(1, 1)));\n    return float4(((float2(_14581 - (_14585 * 64.0f), _14585) * 136.0f) + 4.0f.xx) + clamp((uv * _14606) - (min(float2(int2(_14511 + 0.5f.xx) >> max((_14595 - level), 0).xx), ceil(_14606 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.0f).xx, 131.0f.xx), _14606);\n}\n\nvoid fa_ground_blend(float3 world, inout Surface s)\n{\n    int _14656 = int(_970_fa_retro_b.w + 0.5f);\n    int param = _14656 - 1;\n    float4 _14661 = fa_light_texel(param);\n    int param_1 = _14656;\n    float4 _14666 = fa_light_texel(param_1);\n    int param_2 = _14656 + 1;\n    float4 _14671 = fa_light_texel(param_2);\n    int param_3 = _14656 + 2;\n    float4 _14676 = fa_light_texel(param_3);\n    int param_4 = _14656 + 3;\n    float4 _14681 = fa_light_texel(param_4);\n    int param_5 = _14656 + 4;\n    float4 _14686 = fa_light_texel(param_5);\n    float4 _14692 = float4(world, 1.0f);\n    float _14699 = dot(_14666, _14692);\n    float3 _14706 = ddx(world);\n    float3 _14709 = ddy(world);\n    float2 _14714 = _14681.xy;\n    float2 _14717 = (float3(dot(_14661, _14692), _14699, dot(_14671, _14692)).xz * _14714) + 0.5f.xx;\n    bool _14721 = any(bool2(_14717.x < 0.0f.xx.x, _14717.y < 0.0f.xx.y));\n    bool _14728;\n    if (!_14721)\n    {\n        _14728 = any(bool2(_14717.x > 1.0f.xx.x, _14717.y > 1.0f.xx.y));\n    }\n    else\n    {\n        _14728 = _14721;\n    }\n    if (_14728)\n    {\n        return;\n    }\n    float3 _14734 = _14661.xyz;\n    float3 _14738 = _14671.xyz;\n    float2 _14746 = _14676.yz;\n    float2 _14747 = (float2(dot(_14734, _14706), dot(_14738, _14706)) * _14714) * _14746;\n    float2 _14763 = (float2(dot(_14734, _14709), dot(_14738, _14709)) * _14714) * _14746;\n    float _14767 = dot(_14747, _14747);\n    float _14771 = dot(_14763, _14763);\n    float4 param_6 = _14676;\n    int param_7 = int(_14676.x + 0.5f);\n    float2 param_8 = _14717;\n    int param_9 = int(clamp((0.5f * log2(max(max(min(_14767, _14771), max(_14767, _14771) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + 0.5f, 0.0f, _14681.z - 1.0f));\n    float4 _14804 = fa_ground_page(param_6, param_7, param_8, param_9);\n    float2 _14809 = _14804.xy - 0.5f.xx;\n    float2 _14812 = floor(_14809);\n    int2 _14813 = int2(_14812);\n    float2 _14824 = _14809 - _14812;\n    float4 _14831 = fa_emissive_tex.Load(int3(_14813, 0));\n    float4 _14839 = fa_emissive_tex.Load(int3(_14813 + int2(1, 0), 0));\n    float4 _14847 = fa_emissive_tex.Load(int3(_14813 + int2(0, 1), 0));\n    float4 _14855 = fa_emissive_tex.Load(int3(_14813 + int2(1, 1), 0));\n    int2 _14862 = _14813 + int2(int(_14676.w + 0.5f), 0);\n    float4 _14864 = fa_emissive_tex.Load(int3(_14862, 0));\n    float4 _14874 = fa_emissive_tex.Load(int3(_14862 + int2(1, 0), 0));\n    float4 _14884 = fa_emissive_tex.Load(int3(_14862 + int2(0, 1), 0));\n    float4 _14894 = fa_emissive_tex.Load(int3(_14862 + int2(1, 1), 0));\n    float _14905 = ((_14831.w * 65280.0f) + (_14864.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14914 = ((_14839.w * 65280.0f) + (_14874.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14923 = ((_14847.w * 65280.0f) + (_14884.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14932 = ((_14855.w * 65280.0f) + (_14894.w * 255.0f)) * 1.525902189314365386962890625e-05f;\n    float _14939 = _14824.x;\n    float _14947 = _14824.y;\n    float _14950 = _14686.y;\n    float _14965 = 1.0f - smoothstep(0.0f, _970_fa_leaf_b.w, (_14699 - (_14686.x + (lerp(lerp(_14905, _14914, _14939), lerp(_14923, _14932, _14939), _14947) * _14950))) * _14686.z);\n    if (_14965 <= 0.0f)\n    {\n        return;\n    }\n    float4 _14976 = _14939.xxxx;\n    float4 _14986 = _14947.xxxx;\n    float4 _14987 = lerp(lerp(_14831, _14839, _14976), lerp(_14847, _14855, _14976), _14986);\n    float4 _15004 = lerp(lerp(_14864, _14874, _14976), lerp(_14884, _14894, _14976), _14986);\n    float2 _15014 = 1.0f.xx / max(_14714 * _14804.zw, 9.9999999747524270787835121154785e-07f.xx);\n    float2 _15052 = (_15004.xy * 2.0f) - 1.0f.xx;\n    float3 _15072 = (normalize(float3(-((lerp(_14914 - _14905, _14932 - _14923, _14947) * _14950) / _15014.x), 1.0f, -((lerp(_14923 - _14905, _14932 - _14914, _14939) * _14950) / _15014.y))) * sqrt(max(1.0f - dot(_15052, _15052), 0.0f))) + float3(_15052.x, 0.0f, _15052.y);\n    float3 _15097;\n    if (_14681.w > 0.5f)\n    {\n        float3 param_10 = _14987.xyz;\n        float param_11 = 1.0f;\n        float3 _15104 = fa_tex_fix(param_10, param_11);\n        _15097 = _15104;\n    }\n    else\n    {\n        _15097 = _14987.xyz;\n    }\n    float3 _15110 = _14965.xxx;\n    s.albedo = lerp(s.albedo, _15097, _15110);\n    s.normal = normalize(lerp(s.normal, normalize(((_14734 * _15072.x) + (_14666.xyz * _15072.y)) + (_14738 * _15072.z)), _15110));\n    s.roughness = lerp(s.roughness, _15004.z, _14965);\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _2159 = rect.zw - rect.xy;\n    float2 _2163 = _2159 * atlas;\n    float2 _2167 = ddx * _2163;\n    float2 _2171 = ddy * _2163;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _2159), clamp(0.5f * log2(max(max(dot(_2167, _2167), dot(_2171, _2171)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _2204 = _970_fa_counts.y < 0.5f;\n    bool _2211;\n    if (!_2204)\n    {\n        _2211 = _970_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _2211 = _2204;\n    }\n    if (_2211)\n    {\n        return;\n    }\n    float3 _2217 = ddx(world_pos);\n    float3 _2220 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _2224 = fa_cluster_texel(param);\n    int _2228 = int(_2224.w);\n    if (_2228 < 1)\n    {\n        return;\n    }\n    int _2238 = int(_970_fa_counts.y + 0.5f);\n    int param_1 = _2238;\n    float4 _2242 = fa_light_texel(param_1);\n    float2 _2245 = _2242.yz;\n    int _2249 = int(_2242.w);\n    int param_2 = _2238 + 1;\n    float4 _2254 = fa_light_texel(param_2);\n    float _2255 = _2254.x;\n    int _2261 = int(_970_fa_counts.w + 0.5f) - 1;\n    int _2265 = int(_2224.z);\n    float3 _2530;\n    for (int k = 0; k < _2228; k++)\n    {\n        int _2278 = _2265 + k;\n        int param_3 = _2249 + (_2278 >> 2);\n        int _2295 = (_2238 + 2) + (int(fa_light_texel(param_3)[_2278 & 3]) * 7);\n        int param_4 = _2295 + 6;\n        float4 _2300 = fa_light_texel(param_4);\n        if (((int(_2300.w + 0.5f) >> _2261) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2295;\n        float4 _2315 = fa_light_texel(param_5);\n        int param_6 = _2295 + 1;\n        float4 _2320 = fa_light_texel(param_6);\n        int param_7 = _2295 + 2;\n        float4 _2325 = fa_light_texel(param_7);\n        float3 _2328 = _2315.xyz;\n        float _2333 = dot(_2328, world_pos) + _2315.w;\n        float3 _2335 = _2320.xyz;\n        float _2340 = dot(_2335, world_pos) + _2320.w;\n        float3 _2342 = _2325.xyz;\n        float _2347 = dot(_2342, world_pos) + _2325.w;\n        bool _2352 = abs(_2333) > 0.5f;\n        bool _2360;\n        if (!_2352)\n        {\n            _2360 = abs(_2340) > 0.5f;\n        }\n        else\n        {\n            _2360 = _2352;\n        }\n        bool _2368;\n        if (!_2360)\n        {\n            _2368 = abs(_2347) > 0.5f;\n        }\n        else\n        {\n            _2368 = _2360;\n        }\n        if (_2368)\n        {\n            continue;\n        }\n        float _2383 = clamp(dot(geo_normal, normalize(_2342)) * _2300.z, 0.0f, 1.0f);\n        if (_2383 <= 0.0f)\n        {\n            continue;\n        }\n        float _2403 = (clamp((0.5f - abs(_2347)) * 10.0f, 0.0f, 1.0f) * _2383) * _2300.x;\n        float2 _2411 = float2(_2333 + 0.5f, 0.5f - _2340);\n        float2 _2421 = float2(dot(_2328, _2217), dot(_2335, _2217));\n        float2 _2431 = float2(dot(_2328, _2220), dot(_2335, _2220));\n        int param_8 = _2295 + 5;\n        float4 _2436 = fa_light_texel(param_8);\n        int param_9 = _2295 + 3;\n        float4 _2441 = fa_light_texel(param_9);\n        int param_10 = _2295 + 4;\n        float4 _2446 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2436.xyz;\n        bool _2456 = _2441.z > _2441.x;\n        if (_2456)\n        {\n            float4 param_11 = _2441;\n            float2 param_12 = _2411;\n            float2 param_13 = _2245;\n            float2 param_14 = _2421;\n            float2 param_15 = _2431;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2255 > 0.5f) && (_2255 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2482 = fa_dc_to_linear(param_16);\n                float4 _16788 = tx;\n                _16788.x = _2482.x;\n                _16788.y = _2482.y;\n                _16788.z = _2482.z;\n                tx = _16788;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2403 * tex_a) * _2436.w, 0.0f, 1.0f).xxx);\n        if (_2446.z > _2446.x)\n        {\n            float4 param_17 = _2446;\n            float2 param_18 = _2411;\n            float2 param_19 = _2245;\n            float2 param_20 = _2421;\n            float2 param_21 = _2431;\n            float4 _2526 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2255 > 1.5f)\n            {\n                float3 param_22 = _2526.xyz;\n                float3 _2536 = fa_dc_to_srgb(param_22);\n                _2530 = _2536;\n            }\n            else\n            {\n                _2530 = _2526.xyz;\n            }\n            float3 _2545 = (_2530 * 2.0f) - 1.0f.xxx;\n            float2 _2550 = _2545.xy * _2300.y;\n            float3 _2572 = (normalize(_2328) * _2550.x) + (normalize(_2335) * _2550.y);\n            float3 _2575 = normalize(normal);\n            normal = normalize(lerp(_2575, normalize((_2575 * max(_2545.z, 0.0500000007450580596923828125f)) + (_2572 - (_2575 * dot(_2575, _2572)))), clamp(_2403 * (_2456 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _11908 = ix < org.x;\n    bool _11917;\n    if (!_11908)\n    {\n        _11917 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11917 = _11908;\n    }\n    bool _11925;\n    if (!_11917)\n    {\n        _11925 = iz < org.y;\n    }\n    else\n    {\n        _11925 = _11917;\n    }\n    bool _11934;\n    if (!_11925)\n    {\n        _11934 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11934 = _11925;\n    }\n    if (_11934)\n    {\n        return 0.0f;\n    }\n    int _11944 = ((ix & 31) * 32) + (iz & 31);\n    int _11949 = base + (_11944 >> 2);\n    float4 _11960 = fa_light_tex.Load(int3(int2(_11949 & 1023, _11949 >> 10), 0));\n    int _11963 = _11944 & 3;\n    float _11967;\n    if (_11963 == 0)\n    {\n        _11967 = _11960.x;\n    }\n    else\n    {\n        float _11975;\n        if (_11963 == 1)\n        {\n            _11975 = _11960.y;\n        }\n        else\n        {\n            float _11983;\n            if (_11963 == 2)\n            {\n                _11983 = _11960.z;\n            }\n            else\n            {\n                _11983 = _11960.w;\n            }\n            _11975 = _11983;\n        }\n        _11967 = _11975;\n    }\n    return float(y < (_11967 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_970_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _12013 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _12018 = _12013.xz - 0.5f.xx;\n    float2 _12021 = floor(_12018);\n    float2 _12025 = _12018 - _12021;\n    int _12029 = int(_12021.x);\n    int _12033 = int(_12021.y);\n    int _12037 = int(_970_fa_weather3.x);\n    int2 _12045 = int2(int(_970_fa_weather3.y), int(_970_fa_weather3.z));\n    int param = _12029;\n    int param_1 = _12033;\n    float _12053 = _12013.y;\n    float param_2 = _12053;\n    int param_3 = _12037;\n    int2 param_4 = _12045;\n    int _12061 = _12029 + 1;\n    int param_5 = _12061;\n    int param_6 = _12033;\n    float param_7 = _12053;\n    int param_8 = _12037;\n    int2 param_9 = _12045;\n    int _12075 = _12033 + 1;\n    int param_10 = _12029;\n    int param_11 = _12075;\n    float param_12 = _12053;\n    int param_13 = _12037;\n    int2 param_14 = _12045;\n    int param_15 = _12061;\n    int param_16 = _12075;\n    float param_17 = _12053;\n    int param_18 = _12037;\n    int2 param_19 = _12045;\n    float _12105 = _12025.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12105), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12105), _12025.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _970_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _11695 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _11705 = _11695 + dot(_11695, _11695.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_11705.x + _11705.y) * _11705.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _11719 = floor(p);\n    float2 _11722 = frac(p);\n    float2 _11730 = (_11722 * _11722) * (3.0f.xx - (_11722 * 2.0f));\n    float2 _11735 = mod(_11719, period.xx);\n    float2 _11742 = mod(_11719 + 1.0f.xx, period.xx);\n    float2 param = _11735;\n    float2 param_1 = float2(_11742.x, _11735.y);\n    float _11754 = _11730.x;\n    float2 param_2 = float2(_11735.x, _11742.y);\n    float2 param_3 = _11742;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _11754), lerp(fa_hash21(param_2), fa_hash21(param_3), _11754), _11730.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _11797 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_11797 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _11805 = xz * 3.0f;\n    float2 _11811 = mod(floor(_11805), 3840.0f.xx);\n    float2 param = _11811 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _11829 = frac(_11805) - 0.5f.xx;\n    float2 param_1 = _11811 + 3.0f.xx;\n    float2 param_2 = _11811 + 29.0f.xx;\n    float2 _11847 = _11829 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _11811 + 17.0f.xx;\n    float _11859 = frac((_970_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _11862 = length(_11847);\n    float _11867 = _11862 - (_11859 * 0.3499999940395355224609375f);\n    return (_11847 / max(_11862, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_11867 * 70.0f) * (((1.0f - _11859) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_11867)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_11829.x), abs(_11829.y))))) * _11797);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _12121 = clamp(_970_fa_weather.x, 0.0f, 1.0f);\n    float wet = _12121;\n    float _12125 = clamp(_970_fa_weather.y, 0.0f, 1.0f);\n    float snow = _12125;\n    float _12129 = clamp(_970_fa_weather.w, 0.0f, 1.0f);\n    float pud = _12129;\n    if (((_12121 <= 0.0f) && (_12125 <= 0.0f)) && (_12129 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _12147 = 1.0f - fa_shelter(param);\n    float _12149 = wet;\n    float _12150 = _12149 * _12147;\n    wet = _12150;\n    float _12152 = snow;\n    float _12153 = _12152 * _12147;\n    snow = _12153;\n    float _12155 = pud;\n    float _12156 = _12155 * _12147;\n    pud = _12156;\n    if (((_12150 <= 0.0f) && (_12153 <= 0.0f)) && (_12156 <= 0.0f))\n    {\n        return;\n    }\n    float3 _12171 = s.normal;\n    float _12175 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_12171).y);\n    float _12178 = s.metallic;\n    float _12180 = 1.0f - clamp(_12178, 0.0f, 1.0f);\n    float _12184 = 1.0f - _12175;\n    float _12185 = wet * _12184;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _12185) * _12180));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _12185);\n    float _12208 = (0.300000011920928955078125f * _12185) * _12180;\n    if (_12208 > s.clearcoat)\n    {\n        s.clearcoat = _12208;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _12221;\n    if (pud > 0.0f)\n    {\n        _12221 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _12221 = 0.0f;\n    }\n    if (_12221 > 0.0f)\n    {\n        float2 _12239 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _12239 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_12239 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _12272 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _12221) * _12184;\n        if (_12272 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _12272.xxx);\n            float _12287 = clamp(_970_fa_weather2.x, 0.0f, 1.0f);\n            if (_12287 > 0.0f)\n            {\n                float2 param_5 = _12239;\n                float param_6 = _12287;\n                float param_7 = fa_footprint;\n                float2 _12299 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_12299.x, 0.0f, _12299.y) * _12272);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _12272));\n            s.metallic *= (1.0f - _12272);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _12272);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _12272);\n            s.clearcoat = max(s.clearcoat, _12272);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_970_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_12175 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _12184;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _12175);\n    s.clearcoat *= _12184;\n}\n\nint fa_pv_find(int base, float3 rel, float3 dims, int rootLevel)\n{\n    float _13001 = float(3 << rootLevel);\n    float span = _13001;\n    float3 _13007 = floor(rel / _13001.xxx);\n    bool _13010 = any(bool3(_13007.x < 0.0f.xxx.x, _13007.y < 0.0f.xxx.y, _13007.z < 0.0f.xxx.z));\n    bool _13018;\n    if (!_13010)\n    {\n        _13018 = any(bool3(_13007.x >= dims.x, _13007.y >= dims.y, _13007.z >= dims.z));\n    }\n    else\n    {\n        _13018 = _13010;\n    }\n    if (_13018)\n    {\n        return 0;\n    }\n    int _13038 = int((_13007.x + (dims.x * (_13007.y + (dims.y * _13007.z)))) + 0.5f);\n    int param = base + (_13038 / 4);\n    int code = int(fa_light_texel(param)[_13038 & 3]);\n    float3 org = _13007 * span;\n    int _13056 = rootLevel + 2;\n    for (int k = 0; (k < _13056) && (code > 0); k++)\n    {\n        float _13069 = span;\n        float _13070 = _13069 * 0.5f;\n        span = _13070;\n        float3 _13072 = org;\n        float3 _13077 = step(_13072 + _13070.xxx, rel);\n        org = _13072 + (_13077 * _13070);\n        int _13095 = int(((_13077.x + (2.0f * _13077.y)) + (4.0f * _13077.z)) + 0.5f);\n        int param_1 = (base + code) + (_13095 / 4);\n        code = int(fa_light_texel(param_1)[_13095 & 3]);\n    }\n    int _13112;\n    if (code < 0)\n    {\n        _13112 = -code;\n    }\n    else\n    {\n        _13112 = 0;\n    }\n    return _13112;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _6209_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _6209_dummy_parameter)));\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _6170 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _6173 = _6170.x;\n    float _6175 = _6170.z;\n    float2 e = float2(_6173, _6175);\n    if (_6170.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_6175)) * ((_6173 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_6173)) * ((_6175 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat4 fa_pv_volume(int region, int vol, float3 n, float3 v, out float spacing, out float3 info)\n{\n    spacing = 0.0f;\n    info = 0.0f.xxx;\n    int param = region + (5 * vol);\n    float4 _13127 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    float4 _13135 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    float4 _13143 = fa_light_texel(param_2);\n    float _13147 = max(_13127.w, 9.9999997473787516355514526367188e-05f);\n    float3 _13155 = (fa_world_pos - _13127.xyz) / _13147.xxx;\n    int _13162 = region + int(_13143.x + 0.5f);\n    int param_3 = _13162;\n    float3 param_4 = _13155;\n    float3 param_5 = _13135.xyz;\n    int param_6 = int(_13135.w + 0.5f);\n    int _13176 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13176 == 0)\n    {\n        return 0.0f.xxxx;\n    }\n    float3 _13190 = _13155 + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * 0.20000000298023223876953125f);\n    int _13194 = _13162 + _13176;\n    int param_7 = _13194;\n    float4 _13196 = fa_light_texel(param_7);\n    bool _13200 = _13196.x < 0.0f;\n    int _13203;\n    if (_13200)\n    {\n        _13203 = min(int(_13196.y + 0.5f), 8);\n    }\n    else\n    {\n        _13203 = 1;\n    }\n    float _13217 = 0.3257350027561187744140625f * n.y;\n    float _13221 = 0.3257350027561187744140625f * n.z;\n    float _13225 = 0.3257350027561187744140625f * n.x;\n    float _13232 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _13239 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _13248 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _13255 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _13268 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float weights = 0.0f;\n    float pulls = 0.0f;\n    float reach = 0.0f;\n    float strongest = 0.0f;\n    int _13278 = 8 + int(_13143.w);\n    int _13290;\n    float _13446;\n    float _13459;\n    float _13473;\n    for (int i = 0; i < _13203; i++)\n    {\n        if (_13200)\n        {\n            int param_8 = (_13194 + 1) + (i / 4);\n            _13290 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13290 = _13176;\n        }\n        float4 brick = _13196;\n        if (_13200)\n        {\n            int param_9 = _13162 + _13290;\n            brick = fa_light_texel(param_9);\n        }\n        int _13323 = int(brick.x + 0.5f);\n        int _13326 = _13323 & 15;\n        float _13330 = float(1 << _13326);\n        bool _13333 = !_13200;\n        bool _13339;\n        if (_13333)\n        {\n            _13339 = (_13323 & 16) != 0;\n        }\n        else\n        {\n            _13339 = _13333;\n        }\n        bool _13343 = (_13323 & 32) != 0;\n        float3 spot = _13155;\n        float within = 1.0f;\n        float pull = 1.0f;\n        if (_13200)\n        {\n            float3 _13352 = spot;\n            float3 _13361 = clamp(_13352, brick.yzw, brick.yzw + (3.0f * _13330).xxx);\n            float _13368 = 1.0f - (length(_13352 - _13361) / _13330);\n            within = _13368;\n            spot = _13361;\n            if (!(_13368 > 0.0f))\n            {\n                continue;\n            }\n            float _13378 = 1.0f - within;\n            pull = within / max(_13378 * _13378, 1.0000000133514319600180897396058e-10f);\n        }\n        else\n        {\n            spacing = _13147 * _13330;\n            info.x = float(_13326);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        float3 _13405 = (spot - brick.yzw) / _13330.xxx;\n        float3 _13408 = floor(_13405);\n        float3 _13409 = clamp(_13408, 0.0f.xxx, 2.0f.xxx);\n        float3 _13414 = clamp(_13405 - _13409, 0.0f.xxx, 1.0f.xxx);\n        float3 here = 0.0f.xxx;\n        float total = 0.0f;\n        float present = 0.0f;\n        float4 blocks = (-1.0f).xxxx;\n        for (int k = 0; k < _13278; k++)\n        {\n            float _13432 = float(k & 1);\n            float _13436 = float((k >> 1) & 1);\n            float _13440 = float((k >> 2) & 1);\n            if (_13432 > 0.5f)\n            {\n                _13446 = _13414.x;\n            }\n            else\n            {\n                _13446 = 1.0f - _13414.x;\n            }\n            if (_13436 > 0.5f)\n            {\n                _13459 = _13414.y;\n            }\n            else\n            {\n                _13459 = 1.0f - _13414.y;\n            }\n            if (_13440 > 0.5f)\n            {\n                _13473 = _13414.z;\n            }\n            else\n            {\n                _13473 = 1.0f - _13414.z;\n            }\n            float w = (_13446 * _13459) * _13473;\n            float3 _13487 = _13409 + float3(_13432, _13436, _13440);\n            int _13500 = int(((_13487.x + (4.0f * _13487.y)) + (16.0f * _13487.z)) + 0.5f);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13162 + _13290) + 1) + (_13500 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13520 = int(blocks[_13500 & 3]);\n            if (_13520 >= 0)\n            {\n                present += 0.125f;\n            }\n            if ((!(w > 0.0f)) || (_13520 < 0))\n            {\n                continue;\n            }\n            float2 _13547 = float2(float(_13520 % 102) * 10.0f, 1024.0f + (float(_13520 / 102) * 11.0f));\n            float3 moved = 0.0f.xxx;\n            if (!_13343)\n            {\n                float2 param_11 = _13547 + float2(9.5f, 10.5f);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            float3 _13570 = ((_13190 - (brick.yzw + (_13487 * _13330))) * _13147) - moved;\n            float _13573 = length(_13570);\n            if (_13573 > 9.9999997473787516355514526367188e-05f)\n            {\n                float3 _13582 = _13570 / _13573.xxx;\n                float _13589 = max(9.9999997473787516355514526367188e-05f, (1.0f - dot(_13582, n)) * 0.5f);\n                w *= (_13589 * _13589);\n                if (!_13339)\n                {\n                    float3 param_12 = _13582;\n                    float2 param_13 = (_13547 + 1.0f.xx) + (((fa_oct_encode(param_12) * 0.5f) + 0.5f.xx) * 8.0f);\n                    float4 _13610 = fa_gi_fetch(param_13);\n                    float _13617 = min(_13573 / _13143.y, 1.0f);\n                    float _13620 = _13610.x;\n                    if (_13617 > _13620)\n                    {\n                        float _13633 = max(_13610.y - (_13620 * _13620), 0.0f);\n                        float _13638 = _13617 - _13620;\n                        float _13647 = _13633 / max(_13633 + (_13638 * _13638), 9.9999999600419720025001879548654e-13f);\n                        w *= ((_13647 * _13647) * _13647);\n                    }\n                }\n            }\n            if (!(w > 0.0f))\n            {\n                continue;\n            }\n            float2 param_14 = _13547 + float2(0.5f, 10.5f);\n            float4 _13667 = fa_gi_fetch(param_14);\n            float2 param_15 = _13547 + float2(1.5f, 10.5f);\n            float4 _13672 = fa_gi_fetch(param_15);\n            float2 param_16 = _13547 + float2(2.5f, 10.5f);\n            float4 _13677 = fa_gi_fetch(param_16);\n            float2 param_17 = _13547 + float2(3.5f, 10.5f);\n            float4 _13682 = fa_gi_fetch(param_17);\n            float2 param_18 = _13547 + float2(4.5f, 10.5f);\n            float4 _13687 = fa_gi_fetch(param_18);\n            float2 param_19 = _13547 + float2(5.5f, 10.5f);\n            float4 _13692 = fa_gi_fetch(param_19);\n            float2 param_20 = _13547 + float2(6.5f, 10.5f);\n            here += ((((((((((_13667.xyz * 0.2820948064327239990234375f) + (float3(_13667.w, _13672.xy) * _13217)) + (float3(_13672.zw, _13677.x) * _13221)) + (_13677.yzw * _13225)) + (_13682.xyz * _13232)) + (float3(_13682.w, _13687.xy) * _13239)) + (float3(_13687.zw, _13692.x) * _13248)) + (_13692.yzw * _13255)) + (fa_gi_fetch(param_20).xyz * _13268)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06f))\n        {\n            continue;\n        }\n        float _13783 = pull * smoothstep(0.0f, 0.0199999995529651641845703125f, total);\n        if (!(_13783 > 0.0f))\n        {\n            continue;\n        }\n        acc += (here * (_13783 / total));\n        weights += _13783;\n        if (_13333 || (_13783 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13408, 1.0f.xxx), 2.0f);\n        }\n        if (_13200 && (_13783 > strongest))\n        {\n            strongest = _13783;\n            spacing = _13147 * _13330;\n            info.x = float(_13326);\n        }\n    }\n    if (!(weights > 0.0f))\n    {\n        return 0.0f.xxxx;\n    }\n    return float4(max(acc / weights.xxx, 0.0f.xxx) * _13143.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout float4 slot, inout float slotSpacing, inout float4 one, inout float spacing, inout bool moving)\n{\n    bool _13857 = !moving;\n    bool _13864;\n    if (_13857)\n    {\n        _13864 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13864 = _13857;\n    }\n    if (_13864)\n    {\n        return;\n    }\n    float4 _13869 = slot;\n    float _13871 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13869;\n    spacing = _13871;\n    moving = true;\n}\n\nvoid fa_pv_over(float4 layer, inout float3 acc, inout float left)\n{\n    float _13880 = left * layer.w;\n    bool _13883 = !(left > 0.001000000047497451305389404296875f);\n    bool _13890;\n    if (!_13883)\n    {\n        _13890 = !(_13880 > 0.0f);\n    }\n    else\n    {\n        _13890 = _13883;\n    }\n    if (_13890)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13880);\n    left -= _13880;\n}\n\nvoid fa_pv_apply(float3 n, float3 v)\n{\n    int _13908 = int(_970_fa_pv.x + 0.5f);\n    int _13913 = int(_970_fa_pv.y + 0.5f);\n    float4 f0 = 0.0f.xxxx;\n    float4 f1 = 0.0f.xxxx;\n    float4 f2 = 0.0f.xxxx;\n    float4 f3 = 0.0f.xxxx;\n    float4 f4 = 0.0f.xxxx;\n    float4 f5 = 0.0f.xxxx;\n    float4 f6 = 0.0f.xxxx;\n    float4 f7 = 0.0f.xxxx;\n    float s0 = 1000000015047466219876688855040.0f;\n    float s1 = 1000000015047466219876688855040.0f;\n    float s2 = 1000000015047466219876688855040.0f;\n    float s3 = 1000000015047466219876688855040.0f;\n    float s4 = 1000000015047466219876688855040.0f;\n    float s5 = 1000000015047466219876688855040.0f;\n    float s6 = 1000000015047466219876688855040.0f;\n    float s7 = 1000000015047466219876688855040.0f;\n    float param_4;\n    float3 param_5;\n    for (int i = 0; (i < _13913) && (i < 8); i++)\n    {\n        int param = _13908;\n        int param_1 = i;\n        float3 param_2 = n;\n        float3 param_3 = v;\n        float4 _13955 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        float4 one = _13955;\n        if (!(_13955.w > 0.0f))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13913 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        float4 param_6 = f0;\n        float param_7 = s0;\n        float4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        float4 param_11 = f1;\n        float param_12 = s1;\n        float4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        float4 param_16 = f2;\n        float param_17 = s2;\n        float4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        float4 param_21 = f3;\n        float param_22 = s3;\n        float4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        float4 param_26 = f4;\n        float param_27 = s4;\n        float4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        float4 param_31 = f5;\n        float param_32 = s5;\n        float4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        float4 param_36 = f6;\n        float param_37 = s6;\n        float4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        float4 param_41 = f7;\n        float param_42 = s7;\n        float4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    float4 param_46 = f0;\n    float3 param_47 = 0.0f.xxx;\n    float param_48 = 1.0f;\n    fa_pv_over(param_46, param_47, param_48);\n    float4 param_49 = f1;\n    float3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    float4 param_52 = f2;\n    float3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    float4 param_55 = f3;\n    float3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    float4 param_58 = f4;\n    float3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    float4 param_61 = f5;\n    float3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    float4 param_64 = f6;\n    float3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    float4 param_67 = f7;\n    float3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0f - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6990 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _6998 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _7001 = int(_6990);\n    int _7004 = int(_6998);\n    float _7014 = _6998 - float(_7004);\n    int _7068 = (_7001 * 9) + _7004;\n    int _7088 = ((_7001 + 1) * 9) + _7004;\n    return lerp(lerp(_7064[_7068], _7064[_7068 + 1], _7014), lerp(_7064[_7088], _7064[_7088 + 1], _7014), _6990 - float(_7001));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _16596 = false;\n    float _16597 = 1.0f;\n    float _16598 = 1.0f;\n    float _16599 = 1.0f;\n    float _16600 = 0.0f;\n    float _16601 = 0.0f;\n    float _16602 = 0.0f;\n    float _16603 = 0.0f;\n    float _16605 = 1.0f;\n    bool _16606 = false;\n    float3 _16607 = 0.0f.xxx;\n    float _16608 = 1.0f;\n    float _16609 = 1.0f;\n    float _16610 = 1.0f;\n    float _16611 = 0.0f;\n    float _16612 = 0.0f;\n    float3 _16613 = float3(1.0f, 0.0f, 0.0f);\n    float3 _16614 = float3(0.0f, 0.0f, 1.0f);\n    float _16615 = 1.0f;\n    float _16616 = 1.0f;\n    bool _16617 = false;\n    float _16618 = 0.0f;\n    float3 _16619 = float3(1.0f, 0.0f, 0.0f);\n    float _16620 = 0.0f;\n    float _16621 = 0.0f;\n    float3 _16622 = 1.0f.xxx;\n    float _16623 = 0.0f;\n    float _7147 = clamp(s.specular, 0.0f, 1.0f);\n    float _7151 = clamp(s.ior, 1.0f, 3.0f);\n    bool _7156 = (_7147 != 1.0f) || (_7151 != 1.5f);\n    bool _7164;\n    if (!_7156)\n    {\n        _7164 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _7164 = _7156;\n    }\n    if (_7164)\n    {\n        float _7172 = (_7151 - 1.0f) / (_7151 + 1.0f);\n        f0 = lerp(min((_7172 * _7172).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _7147, s.albedo, metallic.xxx);\n        _16597 = lerp(_7147, 1.0f, metallic);\n        _16596 = true;\n    }\n    float _7199 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_7199 > 0.0f)\n    {\n        float _7207 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _16600 = _7199;\n        _16601 = _7207;\n        float _7214 = _7207 * _7207;\n        _16602 = _7214;\n        _16603 = _7214 * _7214;\n        float _7226 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _16605 = _7226;\n        _16598 = 1.0f - (_7199 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _7226, 0.0f, 1.0f), 5.0f))));\n        _16596 = true;\n    }\n    float3 _7245 = max(s.sheen_color, 0.0f.xxx);\n    float _7254 = max(_7245.x, max(_7245.y, _7245.z));\n    if (_7254 > 0.0f)\n    {\n        float _7262 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _16606 = true;\n        _16607 = _7245;\n        _16608 = _7262;\n        _16609 = _7262 * _7262;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _7262;\n        float _7279 = fa_sheen_albedo(param, param_1);\n        _16611 = _7279;\n        _16610 = 1.0f - min(_7254 * _7279, 1.0f);\n        _16596 = true;\n    }\n    _16599 = _16598 * _16610;\n    float _7298 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_7298 != 0.0f)\n    {\n        float3 _7313 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _7313;\n        if (dot(_7313, _7313) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7325 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_7325.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7325.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7325.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7329 = t;\n        float3 _7330 = normalize(_7329);\n        t = _7330;\n        float3 _7355 = normalize((_7330 * cos(s.anisotropy_rotation)) + ((cross(n, _7330) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _16613 = _7355;\n        _16614 = cross(n, _7355);\n        float _7365 = roughness * roughness;\n        float _7371 = lerp(_7365, 1.0f, _7298 * _7298);\n        bool _7373 = _7298 > 0.0f;\n        _16615 = _7373 ? _7371 : _7365;\n        _16616 = _7373 ? _7365 : _7371;\n        _16612 = _7298;\n        _16596 = true;\n    }\n    float _7390 = clamp(s.hair, 0.0f, 1.0f);\n    if (_7390 > 0.0f)\n    {\n        float3 _7405 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _7405;\n        if (dot(_7405, _7405) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _7416 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_7416.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _7416.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _7416.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _7420 = t_1;\n        float3 _7421 = normalize(_7420);\n        t_1 = _7421;\n        float3 _7430 = cross(n, _7421) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _16619 = normalize((t_1 * s.hair_flow.x) + (_7430 * s.hair_flow.y));\n        }\n        else\n        {\n            _16619 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7430 * sin(s.anisotropy_rotation)));\n        }\n        _16617 = true;\n        _16618 = _7390;\n        _16620 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _16621 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _16622 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _16623 = clamp(s.hair_wrap, 0.0f, 1.0f) * _7390;\n        _16596 = true;\n    }\n    FaLayers _16652 = { _16596, _16597, _16598, _16599, _16600, _16601, _16602, _16603, i.world_normal, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623 };\n    return _16652;\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_970_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _6150 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _6150;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_970_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _6802 = (1.0f - _970_fa_rpa_tile.w) - _970_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _6807 = _970_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_6802 > 0.0005000000237487256526947021484375f)\n    {\n        if (_6807)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _970_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6802;\n            }\n        }\n        else\n        {\n            amb = _970_fa_ambient.xyz * _6802;\n        }\n    }\n    bool _6857 = _970_fa_rpa_tile.w > 0.0f;\n    if (_6857)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _970_fa_rpa_tile.xy;\n            float param_4 = _970_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _970_fa_rpa_tile.w);\n        }\n    }\n    bool _6888 = _970_fa_rpb_tile.w > 0.0f;\n    if (_6888)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _970_fa_rpb_tile.xy;\n            float param_7 = _970_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _970_fa_rpb_tile.w);\n        }\n    }\n    if ((_6807 || _6857) || _6888)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _12387 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _12392 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _12397 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _12402 = fa_light_texel(param_3);\n    bool _12405 = _12402.z < 0.5f;\n    bool _12413;\n    if (!_12405)\n    {\n        _12413 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _12413 = _12405;\n    }\n    if (_12413)\n    {\n        return 0.0f.xxx;\n    }\n    float _12420 = max(_12387.w, 9.9999997473787516355514526367188e-05f);\n    float3 _12423 = _12392.xyz;\n    float3 _12427 = _12387.xyz;\n    float3 _12431 = (fa_world_pos - _12427) / _12420.xxx;\n    float3 _12440 = min(_12431 + 0.5f.xxx, (_12423 - 0.5f.xxx) - _12431);\n    float _12449 = min(_12440.x, min(_12440.y, _12440.z));\n    if (!(_12449 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _12464 = _12423 - 1.0f.xxx;\n    float3 _12465 = clamp(_12431, 0.0f.xxx, _12464);\n    float3 _12473 = min(floor(_12465), max(_12423 - 2.0f.xxx, 0.0f.xxx));\n    float3 _12477 = _12465 - _12473;\n    float3 _12488 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _12420));\n    int _12493 = int(_12397.y + 0.5f);\n    float _12498 = 0.3257350027561187744140625f * n.y;\n    float _12502 = 0.3257350027561187744140625f * n.z;\n    float _12506 = 0.3257350027561187744140625f * n.x;\n    float _12513 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _12520 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _12529 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _12536 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _12549 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _12556 = 8 + int(_12402.w);\n    float _12583;\n    float _12596;\n    float _12610;\n    for (int k = 0; k < _12556; k++)\n    {\n        float _12569 = float(k & 1);\n        float _12573 = float((k >> 1) & 1);\n        float _12577 = float((k >> 2) & 1);\n        if (_12569 > 0.5f)\n        {\n            _12583 = _12477.x;\n        }\n        else\n        {\n            _12583 = 1.0f - _12477.x;\n        }\n        if (_12573 > 0.5f)\n        {\n            _12596 = _12477.y;\n        }\n        else\n        {\n            _12596 = 1.0f - _12477.y;\n        }\n        if (_12577 > 0.5f)\n        {\n            _12610 = _12477.z;\n        }\n        else\n        {\n            _12610 = 1.0f - _12477.z;\n        }\n        float _12620 = (_12583 * _12596) * _12610;\n        if (!(_12620 > 0.0f))\n        {\n            continue;\n        }\n        float3 _12633 = min(_12473 + float3(_12569, _12573, _12577), _12464);\n        int _12653 = int(((_12397.x + _12633.x) + (_12392.x * (_12633.y + (_12392.y * _12633.z)))) + 0.5f);\n        float2 _12667 = float2(float(_12653 % _12493) * 10.0f, 1024.0f + (float(_12653 / _12493) * 11.0f));\n        float2 param_4 = _12667 + float2(9.5f, 10.5f);\n        float4 _12675 = fa_gi_fetch(param_4);\n        bool _12678 = _12675.y < 0.5f;\n        bool _12687;\n        if (!_12678)\n        {\n            _12687 = _12675.x > _12402.y;\n        }\n        else\n        {\n            _12687 = _12678;\n        }\n        if (_12687)\n        {\n            continue;\n        }\n        float3 _12699 = _12488 - (_12427 + (_12633 * _12420));\n        float _12702 = length(_12699);\n        float3 _12708 = _12699 / max(_12702, 9.9999997473787516355514526367188e-05f).xxx;\n        float _12718 = max(9.9999997473787516355514526367188e-05f, (dot(-_12708, n) + 1.0f) * 0.5f);\n        float w = _12620 * (_12718 * _12718);\n        float3 param_5 = _12708;\n        float2 param_6 = (_12667 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _12737 = fa_gi_fetch(param_6);\n        float _12744 = _12702 / max(_12397.z, 9.9999997473787516355514526367188e-05f);\n        float _12747 = _12737.x;\n        if (_12744 > _12747)\n        {\n            float _12760 = max(_12737.y - (_12747 * _12747), 0.0f);\n            float _12765 = _12744 - _12747;\n            float _12774 = _12760 / max(_12760 + (_12765 * _12765), 9.9999999600419720025001879548654e-13f);\n            w *= ((_12774 * _12774) * _12774);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _12667 + float2(0.5f, 10.5f);\n        float2 param_8 = _12667 + float2(1.5f, 10.5f);\n        float2 param_9 = _12667 + float2(2.5f, 10.5f);\n        float2 param_10 = _12667 + float2(3.5f, 10.5f);\n        float2 param_11 = _12667 + float2(4.5f, 10.5f);\n        float2 param_12 = _12667 + float2(5.5f, 10.5f);\n        float2 param_13 = _12667 + float2(6.5f, 10.5f);\n        float2 param_14 = _12667 + float2(7.5f, 10.5f);\n        float2 param_15 = _12667 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _12498)) + (fa_gi_fetch(param_9).xyz * _12502)) + (fa_gi_fetch(param_10).xyz * _12506)) + (fa_gi_fetch(param_11).xyz * _12513)) + (fa_gi_fetch(param_12).xyz * _12520)) + (fa_gi_fetch(param_13).xyz * _12529)) + (fa_gi_fetch(param_14).xyz * _12536)) + (fa_gi_fetch(param_15).xyz * _12549)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_12449 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _12898;\n    if (_970_fa_gi.z > 0.5f)\n    {\n        _12898 = _12402.x;\n    }\n    else\n    {\n        _12898 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_12397.w * _12898);\n}\n\nfloat3 fa_gi_light(float3 n, inout float3 acc, inout float left)\n{\n    bool _12918 = _970_fa_stereo_px.x > 0.0f;\n    bool _12926;\n    if (_12918)\n    {\n        _12926 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _12926 = _12918;\n    }\n    float4 _12927;\n    if (_12926)\n    {\n        _12927 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _12927 = _970_fa_camera_pos;\n    }\n    float3 _12939 = normalize(_12927.xyz - fa_world_pos);\n    int _12944 = int(_970_fa_gi.x + 0.5f);\n    int _12949 = int(_970_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _12949) && (k < 8); k++)\n    {\n        int param = _12944 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _12939;\n        float3 _12974 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12979 = param_3 * left;\n        acc += (_12974 * _12979);\n        left -= _12979;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = fa_pv_light;\n    float _14292 = 1.0f - fa_pv_cover;\n    float left = _14292;\n    if ((_970_fa_gi.y > 0.5f) && (_14292 > 0.0f))\n    {\n        float3 param = n;\n        float3 param_1 = gi;\n        float param_2 = left;\n        float3 _14307 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14307;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_970_fa_gi_px.x > 0.5f)\n    {\n        float4 _14348 = float4(fa_world_pos, 1.0f);\n        float2 _14367 = float2(dot(_970_fa_ct_vpx, _14348), dot(_970_fa_ct_vpy, _14348)) / max(dot(_970_fa_ct_vpw, _14348), 9.9999997473787516355514526367188e-05f).xx;\n        float _14376;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _14376 = (_14367.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _14376 = 0.5f - (_14367.y * 0.5f);\n        }\n        return fa_pv_light + (fa_lightmap.Load(int3(clamp(int2(float2((_14367.x * 0.5f) + 0.5f, _14376) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1)), 0)).xyz * (1.0f - fa_pv_cover));\n    }\n    if (_970_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _970_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return fa_pv_light + (lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_970_fa_probe_sh[0].w, 0.0f, 1.0f).xxx) * (1.0f - fa_pv_cover));\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_970_fa_cl_info.x) + int(_970_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_970_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8998;\n    if (fa_lm.z > 0.5f)\n    {\n        _8998 = 0.0f;\n    }\n    else\n    {\n        _8998 = (1.0f - clamp(_970_fa_probe_sh[0].w, 0.0f, 1.0f)) * (1.0f - fa_pv_cover);\n    }\n    bool _9014 = _970_fa_gi_px.y > 0.5f;\n    if ((_8998 >= 1.0f) && (!_9014))\n    {\n        return 1.0f;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    float4 _9029 = fa_light_texel(param_1);\n    bool _9044;\n    if (_9014)\n    {\n        _9044 = (int(_9029.y + 0.5f) & (int(_970_fa_gi_px.y + 0.5f) - 1)) == 0;\n    }\n    else\n    {\n        _9044 = _9014;\n    }\n    if (_9044)\n    {\n        return 0.0f;\n    }\n    bool _9049 = _8998 < 1.0f;\n    bool _9055;\n    if (_9049)\n    {\n        _9055 = _9029.w > 0.5f;\n    }\n    else\n    {\n        _9055 = _9049;\n    }\n    return _9055 ? _8998 : 1.0f;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _9317 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _9323;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _9323 = normalize(_9317);\n    }\n    else\n    {\n        _9323 = normalize(_9317 - world_pos);\n    }\n    float3 _9338;\n    if (dot(gn, _9323) < 0.0f)\n    {\n        _9338 = -gn;\n    }\n    else\n    {\n        _9338 = gn;\n    }\n    return _9338;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _1038_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _1038_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _1157 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _1170 = (c - (ru * hx)) - p;\n        float3 _1176 = ru * (2.0f * hx);\n        float _1182 = max(dot(_1176, _1176), 9.9999999392252902907785028219223e-09f);\n        float _1186 = dot(_1170, _1176);\n        float t = clamp((-_1186) / _1182, 0.0f, 1.0f);\n        if (_1157)\n        {\n            float _1201 = dot(r, _1176);\n            float _1207 = _1182 - (_1201 * _1201);\n            if (abs(_1207) > (9.9999997473787516355514526367188e-06f * _1182))\n            {\n                t = clamp(((dot(r, _1170) * _1201) - _1186) / _1207, 0.0f, 1.0f);\n            }\n        }\n        return (p + _1170) + (_1176 * t);\n    }\n    float3 q = p;\n    float _1239 = dot(r, axis);\n    bool _1247;\n    if (_1157)\n    {\n        _1247 = abs(_1239) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1247 = _1157;\n    }\n    if (_1247)\n    {\n        float _1257 = dot(c - p, axis) / _1239;\n        if (_1257 > 0.0f)\n        {\n            q = p + (r * _1257);\n        }\n    }\n    float3 _1270 = q - c;\n    float2 xy = float2(dot(_1270, ru), dot(_1270, uu));\n    if (shape > 0.5f)\n    {\n        float _1285 = length(xy);\n        if (_1285 > hx)\n        {\n            xy *= (hx / _1285);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _843 = abs(d);\n    float _845 = _843.x;\n    float _847 = _843.y;\n    bool _848 = _845 >= _847;\n    bool _856;\n    if (_848)\n    {\n        _856 = _845 >= _843.z;\n    }\n    else\n    {\n        _856 = _848;\n    }\n    int _857;\n    if (_856)\n    {\n        _857 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _870;\n        if (_847 >= _843.z)\n        {\n            _870 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _870 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _857 = _870;\n    }\n    return _857;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _1076 = dot(d, right);\n    float _1080 = dot(d, up);\n    float _1091;\n    if (((_1076 * _1076) + (_1080 * _1080)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _1091 = atan2(_1080, _1076) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _1091 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_1091 - floor(_1091)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1323 = fa_light_base(param);\n    bool _1327 = _970_fa_ambient.w > 4.5f;\n    int param_1 = _1323;\n    float4 _1331 = fa_light_texel(param_1);\n    int param_2 = _1323 + 1;\n    float4 _1336 = fa_light_texel(param_2);\n    float _1339 = _1336.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1349 = _1327 && (_1339 > 2.5f);\n    fa_light_is_area = _1349;\n    bool _1351 = _1339 < 0.5f;\n    float3 l;\n    if (_1351)\n    {\n        l = normalize(_1331.xyz);\n        if (_1327)\n        {\n            int param_3 = _1323 + 6;\n            float4 _1365 = fa_light_texel(param_3);\n            if (_1365.z > 0.5f)\n            {\n                int param_4 = _1323 + 4;\n                float4 _1375 = fa_light_texel(param_4);\n                int param_5 = _1323 + 5;\n                float4 _1380 = fa_light_texel(param_5);\n                float2 param_6 = _1365.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1375.xyz) * _1375.w, (-dot(world_pos, _1380.xyz)) * _1380.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1410 = _1331.xyz;\n        float3 _1412 = _1410 - world_pos;\n        float3 to_light = _1412;\n        float _1415 = length(_1412);\n        float reach = _1415;\n        bool front = true;\n        if (_1349)\n        {\n            int param_8 = _1323 + 7;\n            reach = max(_1415 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1323 + 4;\n            float4 _1439 = fa_light_texel(param_9);\n            int param_10 = _1323 + 5;\n            float4 _1444 = fa_light_texel(param_10);\n            int param_11 = _1323 + 6;\n            float4 _1449 = fa_light_texel(param_11);\n            float _1450 = _1449.w;\n            int param_12 = _1323 + 2;\n            float3 _1457 = normalize(fa_light_texel(param_12).xyz);\n            bool _1459 = _1450 > 1.5f;\n            bool _1467;\n            if (!_1459)\n            {\n                _1467 = dot(_1457, to_light) < 0.0f;\n            }\n            else\n            {\n                _1467 = _1459;\n            }\n            front = _1467;\n            float3 r = 0.0f.xxx;\n            bool _1473 = _970_fa_stereo_px.x > 0.0f;\n            bool _1484;\n            if (_1473)\n            {\n                _1484 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n            }\n            else\n            {\n                _1484 = _1473;\n            }\n            float4 _1485;\n            if (_1484)\n            {\n                _1485 = _970_fa_camera_pos_r;\n            }\n            else\n            {\n                _1485 = _970_fa_camera_pos;\n            }\n            float3 _1498 = _1485.xyz - world_pos;\n            bool _1502 = dot(n, n) > 0.5f;\n            bool _1510;\n            if (_1502)\n            {\n                _1510 = dot(_1498, _1498) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1510 = _1502;\n            }\n            if (_1510)\n            {\n                r = reflect(-normalize(_1498), normalize(n));\n            }\n            float3 param_13 = _1410;\n            float3 param_14 = _1457;\n            float3 param_15 = _1439.xyz;\n            float3 param_16 = _1444.xyz;\n            float param_17 = _1439.w;\n            float param_18 = _1444.w;\n            float param_19 = _1450;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1546 = length(to_light);\n        dist = _1546;\n        l = to_light / max(_1546, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1560 = reach / max(_1331.w, 0.001000000047497451305389404296875f);\n        float _1566 = clamp(1.0f - (_1560 * _1560), 0.0f, 1.0f);\n        float _1568;\n        if (front)\n        {\n            _1568 = _1566 * _1566;\n        }\n        else\n        {\n            _1568 = 0.0f;\n        }\n        atten = _1568;\n        bool _1579 = _1339 < 2.5f;\n        if ((_1339 > 1.5f) && _1579)\n        {\n            int param_22 = _1323 + 2;\n            float4 _1587 = fa_light_texel(param_22);\n            float _1597 = _1587.w;\n            int param_23 = _1323 + 3;\n            float4 _1602 = fa_light_texel(param_23);\n            float _1603 = _1602.x;\n            float cos_inner = _1603;\n            if (_1603 > 1.5f)\n            {\n                cos_inner = lerp(_1597, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1597, cos_inner, dot(-l, normalize(_1587.xyz)));\n        }\n        if (_1327 && (_1339 < 1.5f))\n        {\n            int param_24 = _1323 + 6;\n            float4 _1627 = fa_light_texel(param_24);\n            if (_1627.z > 0.5f)\n            {\n                float3 _1635 = -to_light;\n                int param_25 = _1323 + 4;\n                int param_26 = _1323 + 5;\n                float3 _1649 = fa_light_texel(param_25).xyz;\n                float3 _1653 = fa_light_texel(param_26).xyz;\n                float3 _1662 = float3(dot(_1635, _1649), dot(_1635, _1653), dot(_1635, cross(_1649, _1653)));\n                float3 param_27 = _1662;\n                int _1666 = fa_cube_face(param_27);\n                int param_28 = _1666;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1693 = float2(dot(_1662, cross(param_29, param_30)), dot(_1662, param_30)) / max(dot(_1662, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1697 = _1666 / 3;\n                float2 param_31 = _1627.xy + (float2(float(_1666 - (_1697 * 3)), float(_1697)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1693.x), 0.5f - (0.5f * _1693.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1323 + 7;\n            float4 _1727 = fa_light_texel(param_33);\n            if (_1727.z > 0.5f)\n            {\n                int param_34 = _1323 + 2;\n                int param_35 = _1323 + 4;\n                int param_36 = _1323 + 5;\n                float2 param_37 = _1727.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1327 && _1579)\n            {\n                int param_42 = _1323 + 6;\n                float4 _1774 = fa_light_texel(param_42);\n                int param_43 = _1323 + 7;\n                float4 _1779 = fa_light_texel(param_43);\n                bool _1782 = _1774.z > 0.5f;\n                bool _1789;\n                if (!_1782)\n                {\n                    _1789 = _1779.z > 0.5f;\n                }\n                else\n                {\n                    _1789 = _1782;\n                }\n                if (_1789)\n                {\n                    int param_44 = _1323 + 2;\n                    float4 _1796 = fa_light_texel(param_44);\n                    float3 _1800 = normalize(_1796.xyz);\n                    int param_45 = _1323 + 4;\n                    float4 _1805 = fa_light_texel(param_45);\n                    int param_46 = _1323 + 5;\n                    float4 _1810 = fa_light_texel(param_46);\n                    if (_1782)\n                    {\n                        float3 _1818 = -to_light;\n                        float _1825 = _1796.w;\n                        float _1841 = 0.5f / max(dot(_1818, _1800) * (sqrt(max(1.0f - (_1825 * _1825), 0.0f)) / max(_1825, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1774.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1818, _1805.xyz) * _1841), 0.5f - (dot(_1818, _1810.xyz) * _1841));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1779.z > 0.5f)\n                    {\n                        float2 param_49 = _1779.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1800;\n                        float3 param_52 = _1805.xyz;\n                        float3 param_53 = _1810.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _16584 = _1336.xyz * atten;\n    if (_1327)\n    {\n        _16584 *= fa_light_tint;\n    }\n    int _1910;\n    if (_1351)\n    {\n        _1910 = 0;\n    }\n    else\n    {\n        _1910 = ((_1339 > 1.5f) && (_1339 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _16595 = { l, _16584, atten, 1.0f, dist, _1910 };\n    return _16595;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2654;\n    if (i == 0)\n    {\n        _2654 = _2666_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2672;\n        if (i == 1)\n        {\n            _2672 = _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2680;\n            if (i == 2)\n            {\n                _2680 = _2666_fa_shadow_split.z;\n            }\n            else\n            {\n                _2680 = _2666_fa_shadow_split.w;\n            }\n            _2672 = _2680;\n        }\n        _2654 = _2672;\n    }\n    return _2654;\n}\n\nfloat4 fa_vsm_texel(int i)\n{\n    int param = (int(_2666_fa_shadow_lcfg.y + 0.5f) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    float4 _3122 = fa_vsm_texel(param);\n    int _3125 = entry & 3;\n    float _3128;\n    if (_3125 == 0)\n    {\n        _3128 = _3122.x;\n    }\n    else\n    {\n        float _3136;\n        if (_3125 == 1)\n        {\n            _3136 = _3122.y;\n        }\n        else\n        {\n            float _3144;\n            if (_3125 == 2)\n            {\n                _3144 = _3122.z;\n            }\n            else\n            {\n                _3144 = _3122.w;\n            }\n            _3136 = _3144;\n        }\n        _3128 = _3136;\n    }\n    return _3128;\n}\n\nfloat4 fa_vsm_ancestor(int level, int got, float2 page)\n{\n    float _3171 = 0.125f * exp2(float(level));\n    float _3177 = exp2(float(got - level));\n    float _3200 = _3171 * _3177;\n    return float4(_2666_fa_vsm_win[got].xy + (floor((page + floor(((_2666_fa_vsm_win[level].xy - _2666_fa_vsm_win[got].xy) / _3171.xx) + 0.5f.xx)) / _3177.xx) * _3200), _3200, 0.0f);\n}\n\nfloat4 fa_vsm_page_at(int level, float2 at)\n{\n    float _3219 = 0.125f * exp2(float(level));\n    float2 _3228 = floor((at - _2666_fa_vsm_win[level].xy) / _3219.xx);\n    float _3230 = _3228.x;\n    bool _3231 = _3230 < 0.0f;\n    bool _3238;\n    if (!_3231)\n    {\n        _3238 = _3228.y < 0.0f;\n    }\n    else\n    {\n        _3238 = _3231;\n    }\n    bool _3245;\n    if (!_3238)\n    {\n        _3245 = _3230 >= 64.0f;\n    }\n    else\n    {\n        _3245 = _3238;\n    }\n    bool _3252;\n    if (!_3245)\n    {\n        _3252 = _3228.y >= 64.0f;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -2.0f);\n    }\n    int2 _3268 = (int2(_2666_fa_vsm_win[level].zw + 0.5f.xx) + int2(_3228)) & int2(63, 63);\n    int param = level;\n    int param_1 = (_3268.y * 64) + _3268.x;\n    float _3280 = fa_vsm_entry(param, param_1);\n    if (_3280 < 0.5f)\n    {\n        return float4(0.0f, 0.0f, 1.0f, -1.0f);\n    }\n    int _3292 = (int(_3280 + 0.5f) >> 14) & 15;\n    if (_3292 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3292;\n        float2 param_4 = _3228;\n        return float4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3280);\n    }\n    return float4(_2666_fa_vsm_win[level].xy + (_3228 * _3219), _3219, _3280);\n}\n\nint fa_vsm_lookup(float4 found, float4 a, float4 b, out float2 uv, out float4 rect, out float4 z)\n{\n    int _3329 = int(found.w + 0.5f);\n    int _3337 = (_3329 & 16383) - 1;\n    int _3343 = int(_2666_fa_vsm_az.w + 0.5f);\n    float _3347 = found.z * 0.0078125f;\n    float _3352;\n    if (_2666_fa_shadow_bias.y > 0.0f)\n    {\n        _3352 = _2666_fa_shadow_bias.y;\n    }\n    else\n    {\n        _3352 = found.z * 0.01171875f;\n    }\n    float _3365 = _3352 * b.z;\n    int _3391 = _3337 / _3343;\n    float2 _3402 = float2(float(_3337 - (_3391 * _3343)), float(_3391)) * 136.0f;\n    uv = ((_3402 + 4.0f.xx) + clamp((((a.xy + (a.zw * _3365)) - found.xy) / found.z.xx) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2666_fa_vsm_atlas.xy;\n    rect = float4((_3402 + 0.5f.xx) / _2666_fa_vsm_atlas.xy, (_3402 + 135.5f.xx) / _2666_fa_vsm_atlas.xy);\n    float _3436 = max(_2666_fa_vsm_atlas.z, 0.001000000047497451305389404296875f);\n    float _3441;\n    if (_2666_fa_shadow_bias.x > 0.0f)\n    {\n        _3441 = _2666_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3441 = found.z * 0.01171875f;\n    }\n    z = float4(clamp(((b.x + (b.y * _3365)) - _2666_fa_vsm_ax.w) * _2666_fa_vsm_ay.w, 0.0f, 1.0f) - ((_3441 * (1.0f + (0.5f * b.w))) / _3436), _3347, _3436, ((_3347 * min(b.w, 3.0f)) * 0.5f) / _3436);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return (_3329 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, float3 world, float3 n, float3 l, out float2 uv, inout float4 rect, out float4 z)\n{\n    float _2969 = max(_2666_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2974 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2980 = sqrt(1.0f - (_2974 * _2974));\n    float _2988 = min(_2980 / max(_2974, 0.20000000298023223876953125f), 4.0f);\n    float _2993;\n    if (_2666_fa_shadow_bias.y > 0.0f)\n    {\n        _2993 = _2666_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2993 = 1.5f * _2666_fa_shadow_info[ci].x;\n    }\n    float4 _3018 = mul(float4(world + (n * (_2993 * _2980)), 1.0f), _2666_fa_shadow_mat[ci]);\n    rect = _2666_fa_shadow_rect[ci];\n    uv = _3018.xy;\n    z = 0.0f.xxxx;\n    float _3026 = _3018.x;\n    bool _3029 = _3026 < rect.x;\n    bool _3038;\n    if (!_3029)\n    {\n        _3038 = _3026 > rect.z;\n    }\n    else\n    {\n        _3038 = _3029;\n    }\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3018.y < rect.y;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3018.y > rect.w;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3063;\n    if (!_3056)\n    {\n        _3063 = _3018.z > 1.0f;\n    }\n    else\n    {\n        _3063 = _3056;\n    }\n    if (_3063)\n    {\n        return false;\n    }\n    float _3072;\n    if (_2666_fa_shadow_bias.x > 0.0f)\n    {\n        _3072 = _2666_fa_shadow_bias.x;\n    }\n    else\n    {\n        _3072 = 1.5f * _2666_fa_shadow_info[ci].x;\n    }\n    z = float4(_3018.z - ((_3072 * (1.0f + (0.5f * _2988))) / _2969), _2666_fa_shadow_info[ci].x, _2969, ((_2666_fa_shadow_info[ci].x * min(_2988, 3.0f)) * 0.5f) / _2969);\n    return true;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2713 = fa_shadow_depth(param, param_1);\n    float _2717;\n    if (conv.x < 0.5f)\n    {\n        _2717 = _2713;\n    }\n    else\n    {\n        _2717 = (conv.y * conv.z) / (conv.z - (_2713 * (conv.z - conv.y)));\n    }\n    return _2717;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2615;\n    if (gl_FragCoord.x >= _970_fa_stereo_px.x)\n    {\n        _2615 = _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _2615 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2615, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2763 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2769 = float2(cos(_2763), sin(_2763));\n    float2 dir = _2769;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2778;\n        if (k < 0.0f)\n        {\n            _2778 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2778 = k;\n        }\n        float _2800 = clamp((_2778 * reach) / texel_m, min(3.0f, fa_shadow_rmax), min(12.0f, fa_shadow_rmax));\n        fa_shadow_want = 0.0f;\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2818 = sqrt((float(i) + 0.5f) * 0.0625f) * _2800;\n            float2 param_3 = uv + (dir * (_2666_fa_shadow_bias.zw * _2818));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2832 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2832 < (zr - (_2818 * plane)))\n            {\n                sum += _2832;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2860 = sum / cnt;\n        float _2870;\n        if (k < 0.0f)\n        {\n            _2870 = (-k) / max(_2860, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2870 = k;\n        }\n        fa_shadow_want = ((max(zr - _2860, 0.0f) * unit) * _2870) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0f;\n        }\n        radius = clamp(fa_shadow_want, 1.5f, fa_shadow_rmax);\n        dir = _2769;\n    }\n    float lit = 0.0f;\n    int _2904 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2904; i_1++)\n    {\n        float _2923 = sqrt((float(i_1) + 0.5f) / float(_2904)) * radius;\n        float2 param_7 = uv + (dir * (_2666_fa_shadow_bias.zw * _2923));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2923 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2904);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_970_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _4425 = int(_2666_fa_shadow_cfg.x + 0.5f);\n    if (_4425 < 1)\n    {\n        return 1.0f;\n    }\n    bool _4434 = _2666_fa_shadow_lcfg.y > 0.5f;\n    float _4444 = dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz);\n    float _4447;\n    if (_4434)\n    {\n        _4447 = _2666_fa_shadow_split.x;\n    }\n    else\n    {\n        int param = _4425 - 1;\n        _4447 = fa_shadow_split_at(param);\n    }\n    if (_4444 > _4447)\n    {\n        return 1.0f;\n    }\n    int _4469 = int(_2666_fa_shadow_cfg.z + 0.5f);\n    float t = 0.0f;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4434)\n    {\n        int _4486 = int(_2666_fa_vsm_sel.w + 0.5f);\n        float _4501 = log2(max(((_2666_fa_vsm_sel.x * _4444) + _2666_fa_vsm_sel.y) * 1024.0f, 9.9999999747524270787835121154785e-07f)) + _2666_fa_vsm_sel.z;\n        int _4506 = clamp(int(floor(_4501)), 0, _4486);\n        own = _4506;\n        if (((_2666_fa_shadow_cfg.y > 0.0f) && (_4501 > 0.0f)) && (_4506 < _4486))\n        {\n            t = clamp((frac(_4501) - (1.0f - _2666_fa_shadow_cfg.y)) / _2666_fa_shadow_cfg.y, 0.0f, 1.0f);\n        }\n        bool _4531 = (_4469 == 2) && (own < _4486);\n        wide = _4531;\n        int _4533;\n        if (_4531)\n        {\n            _4533 = min((own + 2), _4486);\n        }\n        else\n        {\n            _4533 = own;\n        }\n        m = _4533;\n        end = _4486 + 1;\n        tries = _4486 + 3;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        bool _4549 = _4425 > 1;\n        bool _4556;\n        if (_4549)\n        {\n            _4556 = _4444 > _2666_fa_shadow_split.x;\n        }\n        else\n        {\n            _4556 = _4549;\n        }\n        if (_4556)\n        {\n            m = 1;\n        }\n        bool _4560 = _4425 > 2;\n        bool _4567;\n        if (_4560)\n        {\n            _4567 = _4444 > _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            _4567 = _4560;\n        }\n        if (_4567)\n        {\n            m = 2;\n        }\n        bool _4571 = _4425 > 3;\n        bool _4578;\n        if (_4571)\n        {\n            _4578 = _4444 > _2666_fa_shadow_split.z;\n        }\n        else\n        {\n            _4578 = _4571;\n        }\n        if (_4578)\n        {\n            m = 3;\n        }\n        int _4582 = min(_4425, 4);\n        end = _4582;\n        tries = _4582;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    int found = -1;\n    float found_fresh = 0.0f;\n    float4 pa = 0.0f.xxxx;\n    float4 pb = 0.0f.xxxx;\n    if (_4434)\n    {\n        pa = float4(dot(world, _2666_fa_vsm_ax.xyz), dot(world, _2666_fa_vsm_ay.xyz), dot(n, _2666_fa_vsm_ax.xyz), dot(n, _2666_fa_vsm_ay.xyz));\n        float _4618 = clamp(dot(n, l), 0.0f, 1.0f);\n        float _4624 = sqrt(1.0f - (_4618 * _4618));\n        pb = float4(dot(world, _2666_fa_vsm_az.xyz), dot(n, _2666_fa_vsm_az.xyz), _4624, min(_4624 / max(_4618, 0.20000000298023223876953125f), 4.0f));\n    }\n    float2 param_6;\n    float4 param_7;\n    float4 param_8;\n    float2 param_13;\n    float4 param_14;\n    float4 param_15;\n    float _4717;\n    int _4788;\n    float _4816;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        float2 uv = 0.0f.xx;\n        float4 rect = 0.0f.xxxx;\n        float4 z = 0.0f.xxxx;\n        bool has = false;\n        bool none = false;\n        if (_4434)\n        {\n            int param_1 = m;\n            float2 param_2 = pa.xy;\n            float4 _4671 = fa_vsm_page_at(param_1, param_2);\n            float _4673 = _4671.w;\n            bool _4674 = _4673 >= 0.0f;\n            has = _4674;\n            none = (_4673 > (-1.5f)) && (!_4674);\n            if (_4674)\n            {\n                float4 param_3 = _4671;\n                float4 param_4 = pa;\n                float4 param_5 = pb;\n                int _4694 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4694;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            float3 param_10 = world;\n            float3 param_11 = n;\n            float3 param_12 = l;\n            bool _4710 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4710;\n        }\n        float v = -1.0f;\n        if (wide)\n        {\n            _4717 = 3.5f * exp2(float(own - m));\n        }\n        else\n        {\n            _4717 = -1.0f;\n        }\n        if (has)\n        {\n            float2 param_16 = uv;\n            float4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25f;\n            float param_22 = z.w;\n            float3 param_23 = 0.0f.xxx;\n            int param_24 = _4469;\n            float param_25 = _2666_fa_shadow_cfg.w;\n            float param_26 = _4717;\n            float _4759 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4759;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0f) && (v < 1.0f)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0f;\n            break;\n        }\n        if (s >= 0.0f)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0f)\n        {\n            if (none)\n            {\n                _4788 = end;\n            }\n            else\n            {\n                _4788 = m + 1;\n            }\n            m = _4788;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4434)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0f;\n            }\n        }\n        else\n        {\n            if (_2666_fa_shadow_cfg.y > 0.0f)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4816 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4816 = _2666_fa_shadow_fwd.w;\n                }\n                int param_28 = m;\n                float _4835 = _2666_fa_shadow_cfg.y * max(fa_shadow_split_at(param_28) - _4816, 9.9999997473787516355514526367188e-05f);\n                int param_29 = m;\n                t = clamp((_4444 - (fa_shadow_split_at(param_29) - _4835)) / _4835, 0.0f, 1.0f);\n            }\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0f;\n    if (_4434)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (_4434)\n    {\n        if (s2 >= 0.0f)\n        {\n            s = lerp(s, s2, t);\n        }\n        float _4884 = max(_2666_fa_shadow_cfg.y, 0.0199999995529651641845703125f) * _2666_fa_shadow_split.x;\n        return lerp(s, 1.0f, clamp((_4444 - (_2666_fa_shadow_split.x - _4884)) / _4884, 0.0f, 1.0f));\n    }\n    if (t > 0.0f)\n    {\n        float _4905;\n        if ((found + 1) < _4425)\n        {\n            _4905 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _4905 = 1.0f;\n        }\n        s = lerp(s, _4905, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5095 = _970_fa_ct_b.y > 0.5f;\n    bool _5101;\n    if (_5095)\n    {\n        _5101 = _970_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5101 = _5095;\n    }\n    if (_5101)\n    {\n        float _5115 = dot(_970_fa_ct_fwd.xyz, fa_world_pos) + _970_fa_ct_fwd.w;\n        float4 _5123 = float4(fa_world_pos, 1.0f);\n        float _5129 = dot(_970_fa_ct_vpw, _5123);\n        if (_5129 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _5148 = float2(dot(_970_fa_ct_vpx, _5123), dot(_970_fa_ct_vpy, _5123)) / _5129.xx;\n            float _5153 = (_5148.x * 0.5f) + 0.5f;\n            float _5157;\n            if (_970_fa_ct_a.y > 0.5f)\n            {\n                _5157 = (_5148.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _5157 = 0.5f - (_5148.y * 0.5f);\n            }\n            bool _5173 = _5153 >= 0.0f;\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5153 < 1.0f;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5157 >= 0.0f;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5157 < 1.0f;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            if (_5191)\n            {\n                int2 _5207 = clamp(int2(float2(_5153, _5157) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1));\n                float4 _5215 = fa_screen_tex.Load(int3(_5207, 0));\n                bool _5218 = _5215.w > 0.5f;\n                bool _5234;\n                if (_5218)\n                {\n                    _5234 = abs(_5115 - _5215.x) <= (((0.00200000009499490261077880859375f * _5115) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _5234 = _5218;\n                }\n                if (_5234)\n                {\n                    rt_hit = true;\n                    rt_vis = _5215.y;\n                    if (_970_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _5254 = fa_screen_tex.Load(int3(_5207 + int2(int(_970_fa_ct_a.z), 0), 0));\n                        float _5255 = _5254.x;\n                        if (_5255 < 16777214.0f)\n                        {\n                            float param = _5255;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _5268 = _970_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _5268)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        float _5281 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5281;\n    }\n    if (rt_hit)\n    {\n        float _5286;\n        if (_5268)\n        {\n            _5286 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5286 = rt_vis;\n        }\n        return _5286;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _5304 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5311 = fa_screen_tex.Load(int3(_5304, 0));\n    bool _5314 = _5311.w > 0.5f;\n    bool _5324;\n    if (_5314)\n    {\n        _5324 = abs(d - _5311.x) <= tol;\n    }\n    else\n    {\n        _5324 = _5314;\n    }\n    if (_5324)\n    {\n        best = min(best, mod(floor(_5311.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _5304;\n    }\n    return best;\n}\n\nfloat3 fa_vsm_face_coords(int face, float3 v)\n{\n    if (face == 0)\n    {\n        return float3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return float3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return float3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return float3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return float3(-v.x, v.y, v.z);\n    }\n    return float3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, float4 face, float3 q, float3 dq, float4 biases, out float2 uv, out float4 rect, out float4 z)\n{\n    uv = 0.0f.xx;\n    rect = 0.0f.xxxx;\n    z = 0.0f.xxxx;\n    int _3500 = int(face.y + 0.5f);\n    int _3511 = 32 >> _3500;\n    int _3514 = 32 >> ((want < _3500) ? _3500 : want);\n    int n = _3514;\n    float2 _3526 = (q.xy / ((2.0f * face.z) * q.z).xx) + 0.5f.xx;\n    int2 _3538 = int2(clamp(floor(_3526 * float(_3514)), 0.0f.xx, float(_3514 - 1).xx));\n    int2 page = _3538;\n    int _3556 = (((((_3511 * _3511) - (_3514 * _3514)) * 4) / 3) + (_3538.y * _3514)) + _3538.x;\n    int param = int(face.x + 0.5f) + (_3556 >> 2);\n    float4 _3566 = fa_light_texel(param);\n    int _3569 = _3556 & 3;\n    float _3573;\n    if (_3569 == 0)\n    {\n        _3573 = _3566.x;\n    }\n    else\n    {\n        float _3581;\n        if (_3569 == 1)\n        {\n            _3581 = _3566.y;\n        }\n        else\n        {\n            float _3589;\n            if (_3569 == 2)\n            {\n                _3589 = _3566.z;\n            }\n            else\n            {\n                _3589 = _3566.w;\n            }\n            _3581 = _3589;\n        }\n        _3573 = _3581;\n    }\n    if (_3573 < 0.5f)\n    {\n        return -1;\n    }\n    int _3608 = int(_3573 + 0.5f);\n    int _3612 = (_3608 >> 14) & 15;\n    int _3614 = 32 >> _3612;\n    n = _3614;\n    float _3617 = float(_3614);\n    page = int2(clamp(floor(_3526 * _3617), 0.0f.xx, float(_3614 - 1).xx));\n    int _3629 = (_3608 & 16383) - 1;\n    int _3634 = int(_2666_fa_vsm_az.w + 0.5f);\n    float _3645 = ((2.0f * face.z) * q.z) / (_3617 * 128.0f);\n    float _3650;\n    if (biases.y > 0.0f)\n    {\n        _3650 = biases.y;\n    }\n    else\n    {\n        _3650 = 1.5f * _3645;\n    }\n    float3 _3664 = q + (dq * _3650);\n    float _3672 = _3664.z;\n    int _3692 = _3629 / _3634;\n    float2 _3702 = float2(float(_3629 - (_3692 * _3634)), float(_3692)) * 136.0f;\n    uv = ((_3702 + 4.0f.xx) + clamp(((((_3664.xy / ((2.0f * face.z) * max(_3672, 9.9999997473787516355514526367188e-05f)).xx) + 0.5f.xx) * float(n)) - float2(page)) * 128.0f, (-4.0f).xx, 132.0f.xx)) / _2666_fa_vsm_atlas.xy;\n    rect = float4((_3702 + 0.5f.xx) / _2666_fa_vsm_atlas.xy, (_3702 + 135.5f.xx) / _2666_fa_vsm_atlas.xy);\n    float _3732;\n    if (biases.x > 0.0f)\n    {\n        _3732 = biases.x;\n    }\n    else\n    {\n        _3732 = 1.5f * _3645;\n    }\n    z = float4(_3672 - (_3732 * (1.0f + (0.5f * biases.z))), _3645, (_3645 * min(biases.z, 3.0f)) * 0.5f, 0.0f);\n    fa_vsm_fresh = float(_3608 >> 18);\n    return _3612;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _3766 = _970_fa_pbr.z < 0.5f;\n    bool _3773;\n    if (!_3766)\n    {\n        _3773 = _2666_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _3773 = _3766;\n    }\n    if (_3773)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _3786 = fa_light_texel(param);\n    float _3787 = _3786.x;\n    if (_3787 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _3796 = int(_3787 + 0.5f);\n    int param_1 = _3796;\n    float4 _3800 = fa_light_texel(param_1);\n    int param_2 = _3796 + 1;\n    float4 _3805 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _3808 = _3800.y;\n    if (_3808 > 0.0f)\n    {\n        float _3825 = 1.0f - smoothstep(0.75f * _3808, _3808, length(world - _2666_fa_shadow_eye.xyz));\n        fade = _3825;\n        if (_3825 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    float _3833 = _3800.x;\n    bool _3834 = _3833 > 2.5f;\n    int face = 0;\n    bool _3838 = _3833 > 3.5f;\n    bool _3850;\n    if (!_3838)\n    {\n        bool _3843 = !_3834;\n        bool _3849;\n        if (_3843)\n        {\n            _3849 = _3833 > 1.5f;\n        }\n        else\n        {\n            _3849 = _3843;\n        }\n        _3850 = _3849;\n    }\n    else\n    {\n        _3850 = _3838;\n    }\n    if (_3850)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3864 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3870 = sqrt(1.0f - (_3864 * _3864));\n    int _3875 = int(_3800.z + 0.5f);\n    float2 uv = 0.0f.xx;\n    float4 rect = 0.0f.xxxx;\n    float4 z = 0.0f.xxxx;\n    float2 planes = 0.0f.xx;\n    float4 page_face = 0.0f.xxxx;\n    float4 biases = 0.0f.xxxx;\n    float3 q = 0.0f.xxx;\n    float3 dq = 0.0f.xxx;\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3834)\n    {\n        int param_4 = _3796 + 2;\n        float4 _3894 = fa_light_texel(param_4);\n        int param_5 = (_3796 + 3) + face;\n        float4 _3901 = fa_light_texel(param_5);\n        if (_3901.y < (-0.5f))\n        {\n            return 1.0f;\n        }\n        float3 _3912 = world - lpos;\n        float3 axis;\n        if (_3838)\n        {\n            int param_6 = face;\n            float3 param_7 = _3912;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            float3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3870;\n            int param_10 = face;\n            float3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3796 + 4;\n            float3 _3942 = fa_light_texel(param_12).xyz;\n            int param_13 = _3796 + 5;\n            float3 _3948 = fa_light_texel(param_13).xyz;\n            int param_14 = _3796 + 6;\n            float3 _3954 = fa_light_texel(param_14).xyz;\n            q = float3(dot(_3912, _3942), dot(_3912, _3948), dot(_3912, _3954));\n            float3 _3974 = float3(dot(n, _3942), dot(n, _3948), dot(n, _3954));\n            axis = _3974;\n            dq = _3974 * _3870;\n        }\n        planes = _3894.xy;\n        bool _3984 = q.z < _3894.x;\n        bool _3993;\n        if (!_3984)\n        {\n            _3993 = q.z > planes.y;\n        }\n        else\n        {\n            _3993 = _3984;\n        }\n        bool _4006;\n        if (!_3993)\n        {\n            _4006 = abs(q.x) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4006 = _3993;\n        }\n        bool _4019;\n        if (!_4006)\n        {\n            _4019 = abs(q.y) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4019 = _4006;\n        }\n        if (_4019)\n        {\n            return 1.0f;\n        }\n        float _4026 = clamp(axis.z, -1.0f, 1.0f);\n        biases = float4(_3805.xy, min(sqrt(1.0f - (_4026 * _4026)) / max(abs(dot(n, _3912)) / max(q.z, 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f), 0.0f);\n        page_face = float4(_3901.xy, _3894.w, 0.0f);\n        int _4099 = clamp(int(floor(log2(max(max((_2666_fa_vsm_sel.x * dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz)) + _2666_fa_vsm_sel.y, 0.0f) / max(_3894.z * q.z, 9.999999717180685365747194737196e-10f), 9.9999999747524270787835121154785e-07f)) + _3805.z)), int(_3901.z + 0.5f), 5);\n        own = _4099;\n        bool _4104 = (_3875 == 2) && (_4099 < 5);\n        wide = _4104;\n        tries = _4104 ? 2 : 1;\n        fa_shadow_rmax = 3.5f;\n    }\n    else\n    {\n        int _4113 = (_3796 + 2) + (face * 6);\n        int param_15 = _4113;\n        int param_16 = _4113 + 1;\n        int param_17 = _4113 + 3;\n        float4 _4127 = fa_light_texel(param_17);\n        int param_18 = _4113 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4113 + 5;\n        float4 _4136 = fa_light_texel(param_19);\n        float _4148 = _4136.x * max(dot(_4127, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n        float _4165 = clamp(dot(n, _4127.xyz), -1.0f, 1.0f);\n        float _4184 = min(sqrt(1.0f - (_4165 * _4165)) / max(abs(dot(n, world - lpos)) / max(dot(_4127, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n        float _4187 = _3805.y;\n        float _4189;\n        if (_4187 > 0.0f)\n        {\n            _4189 = _4187;\n        }\n        else\n        {\n            _4189 = 1.5f * _4148;\n        }\n        float4 _4209 = float4(world + (n * (_4189 * _3870)), 1.0f);\n        float _4213 = dot(_4127, _4209);\n        if (_4213 < _4136.y)\n        {\n            return 1.0f;\n        }\n        float2 _4230 = float2(dot(fa_light_texel(param_15), _4209), dot(fa_light_texel(param_16), _4209)) / _4213.xx;\n        uv = _4230;\n        bool _4235 = _4230.x < rect.x;\n        bool _4244;\n        if (!_4235)\n        {\n            _4244 = uv.x > rect.z;\n        }\n        else\n        {\n            _4244 = _4235;\n        }\n        bool _4253;\n        if (!_4244)\n        {\n            _4253 = uv.y < rect.y;\n        }\n        else\n        {\n            _4253 = _4244;\n        }\n        bool _4262;\n        if (!_4253)\n        {\n            _4262 = uv.y > rect.w;\n        }\n        else\n        {\n            _4262 = _4253;\n        }\n        if (_4262)\n        {\n            return 1.0f;\n        }\n        float _4268 = _3805.x;\n        float _4270;\n        if (_4268 > 0.0f)\n        {\n            _4270 = _4268;\n        }\n        else\n        {\n            _4270 = 1.5f * _4148;\n        }\n        z = float4(_4213 - (_4270 * (1.0f + (0.5f * _4184))), _4148, (_4148 * min(_4184, 3.0f)) * 0.5f, 0.0f);\n        planes = _4136.yz;\n    }\n    float s = -1.0f;\n    int _4310;\n    float2 param_25;\n    float4 param_26;\n    float4 param_27;\n    float _4342;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3834)\n        {\n            if (wide)\n            {\n                _4310 = min((own + 2), 5);\n            }\n            else\n            {\n                _4310 = own;\n            }\n            int param_20 = _4310;\n            float4 param_21 = page_face;\n            float3 param_22 = q;\n            float3 param_23 = dq;\n            float4 param_24 = biases;\n            int _4331 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4331;\n            if (_4331 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4342 = 3.5f * exp2(float(own - got));\n        }\n        else\n        {\n            _4342 = -1.0f;\n        }\n        float2 param_28 = uv;\n        float4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0f;\n        float param_33 = planes.y * 0.25f;\n        float param_34 = z.z;\n        float3 param_35 = float3(1.0f, planes);\n        int param_36 = _3875;\n        float param_37 = _3800.w;\n        float param_38 = _4342;\n        float _4385 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4385 < 1.0f))\n            {\n                continue;\n            }\n        }\n        s = _4385;\n        if (_3834)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0f;\n    float _4405;\n    if (s < 0.0f)\n    {\n        _4405 = 1.0f;\n    }\n    else\n    {\n        _4405 = lerp(1.0f, s, fade);\n    }\n    return _4405;\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _5687 = _970_fa_ct_b.w > 0.5f;\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = _970_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = _2666_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    if (_5699)\n    {\n        int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _5711 = fa_light_texel(param);\n        float _5712 = _5711.z;\n        if (_5712 > 0.5f)\n        {\n            traced = true;\n            float _5725 = dot(_970_fa_ct_fwd.xyz, world) + _970_fa_ct_fwd.w;\n            float _5730 = fa_rt_slope;\n            float _5731 = ((0.00200000009499490261077880859375f * _5725) + 0.00999999977648258209228515625f) + _5730;\n            float4 _5737 = float4(world, 1.0f);\n            float _5742 = dot(_970_fa_ct_vpw, _5737);\n            if (_5742 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _5759 = float2(dot(_970_fa_ct_vpx, _5737), dot(_970_fa_ct_vpy, _5737)) / _5742.xx;\n                float _5764 = (_5759.x * 0.5f) + 0.5f;\n                float _5768;\n                if (_970_fa_ct_a.y > 0.5f)\n                {\n                    _5768 = (_5759.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _5768 = 0.5f - (_5759.y * 0.5f);\n                }\n                bool _5784 = _5764 >= 0.0f;\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5764 < 1.0f;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5768 >= 0.0f;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5768 < 1.0f;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                if (_5802)\n                {\n                    int2 _5809 = int2(_970_fa_ct_a.zw);\n                    int2 _5820 = clamp(int2(float2(_5764, _5768) * _970_fa_ct_a.zw), int2(0, 0), _5809 - int2(1, 1));\n                    bool _5823 = _5712 < 1.5f;\n                    float _5824;\n                    if (_5823)\n                    {\n                        _5824 = 1.0f;\n                    }\n                    else\n                    {\n                        _5824 = (_5712 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _5838 = fa_screen_tex.Load(int3(_5820, 0));\n                    bool _5841 = _5838.w > 0.5f;\n                    bool _5851;\n                    if (_5841)\n                    {\n                        _5851 = abs(_5725 - _5838.x) <= _5731;\n                    }\n                    else\n                    {\n                        _5851 = _5841;\n                    }\n                    if (_5851)\n                    {\n                        best = mod(floor(_5838.z / _5824), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _5820;\n                    }\n                    else\n                    {\n                        int2 param_1 = _5820 + int2(-1, -1);\n                        int2 param_2 = _5809;\n                        float param_3 = _5725;\n                        float param_4 = _5731;\n                        float param_5 = _5824;\n                        float param_6 = best;\n                        float _5876 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5876;\n                        int2 param_7 = _5820 + int2(0, -1);\n                        int2 param_8 = _5809;\n                        float param_9 = _5725;\n                        float param_10 = _5731;\n                        float param_11 = _5824;\n                        float param_12 = _5876;\n                        float _5890 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5890;\n                        int2 param_13 = _5820 + int2(1, -1);\n                        int2 param_14 = _5809;\n                        float param_15 = _5725;\n                        float param_16 = _5731;\n                        float param_17 = _5824;\n                        float param_18 = _5890;\n                        float _5904 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5904;\n                        int2 param_19 = _5820 + int2(-1, 0);\n                        int2 param_20 = _5809;\n                        float param_21 = _5725;\n                        float param_22 = _5731;\n                        float param_23 = _5824;\n                        float param_24 = _5904;\n                        float _5918 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5918;\n                        int2 param_25 = _5820 + int2(1, 0);\n                        int2 param_26 = _5809;\n                        float param_27 = _5725;\n                        float param_28 = _5731;\n                        float param_29 = _5824;\n                        float param_30 = _5918;\n                        float _5932 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5932;\n                        int2 param_31 = _5820 + int2(-1, 1);\n                        int2 param_32 = _5809;\n                        float param_33 = _5725;\n                        float param_34 = _5731;\n                        float param_35 = _5824;\n                        float param_36 = _5932;\n                        float _5946 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5946;\n                        int2 param_37 = _5820 + int2(0, 1);\n                        int2 param_38 = _5809;\n                        float param_39 = _5725;\n                        float param_40 = _5731;\n                        float param_41 = _5824;\n                        float param_42 = _5946;\n                        float _5960 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5960;\n                        int2 param_43 = _5820 + int2(1, 1);\n                        int2 param_44 = _5809;\n                        float param_45 = _5725;\n                        float param_46 = _5731;\n                        float param_47 = _5824;\n                        float param_48 = _5960;\n                        float _5974 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5974;\n                    }\n                    if ((_970_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _5993 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_5809.x, 0), 0));\n                        float _5997;\n                        if (_5823)\n                        {\n                            _5997 = _5993.y;\n                        }\n                        else\n                        {\n                            float _6005;\n                            if (_5712 < 2.5f)\n                            {\n                                _6005 = _5993.z;\n                            }\n                            else\n                            {\n                                _6005 = _5993.w;\n                            }\n                            _5997 = _6005;\n                        }\n                        if (_5997 < 16777214.0f)\n                        {\n                            float param_49 = _5997;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _6024 = !traced;\n    bool _6031;\n    if (!_6024)\n    {\n        _6031 = _970_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _6031 = _6024;\n    }\n    if (_6031)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        float _6044 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6044;\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _8175 = _970_fa_ct_a.x < 0.5f;\n    bool _8182;\n    if (!_8175)\n    {\n        _8182 = _2666_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _8182 = _8175;\n    }\n    if (_8182)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2666_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _8195 = fa_light_texel(param);\n    float _8196 = _8195.y;\n    float len = _8196;\n    if (_8196 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _8206 = _970_fa_stereo_px.x > 0.0f;\n    bool _8214;\n    if (_8206)\n    {\n        _8214 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _8214 = _8206;\n    }\n    float4 _8215;\n    if (_8214)\n    {\n        _8215 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _8215 = _970_fa_camera_pos;\n    }\n    float _8226 = length(world - _8215.xyz);\n    float _8235 = 1.0f - smoothstep(0.5f * _970_fa_ct_b.x, _970_fa_ct_b.x, _8226);\n    if (_8235 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _8241 = len;\n    float _8244 = min(_8241, 0.89999997615814208984375f * dist);\n    len = _8244;\n    float _8249 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _8226);\n    float _8254 = _8249 + (0.5f * _8244);\n    float3 _8260 = world + (gn * _8249);\n    float _8262 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _8323;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8277 = (float(k) + _8262) * 0.083333335816860198974609375f;\n        float3 _8285 = _8260 + (l * (_8277 * len));\n        float4 _8291 = float4(_8285, 1.0f);\n        float _8296 = dot(_970_fa_ct_vpw, _8291);\n        if (_8296 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _8314 = float2(dot(_970_fa_ct_vpx, _8291), dot(_970_fa_ct_vpy, _8291)) / _8296.xx;\n        float _8318 = _8314.x * 0.5f;\n        float _8319 = _8318 + 0.5f;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _8323 = (_8314.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8323 = 0.5f - (_8314.y * 0.5f);\n        }\n        bool _8339 = _8319 < 0.0f;\n        bool _8346;\n        if (!_8339)\n        {\n            _8346 = _8319 >= 1.0f;\n        }\n        else\n        {\n            _8346 = _8339;\n        }\n        bool _8353;\n        if (!_8346)\n        {\n            _8353 = _8323 < 0.0f;\n        }\n        else\n        {\n            _8353 = _8346;\n        }\n        bool _8360;\n        if (!_8353)\n        {\n            _8360 = _8323 >= 1.0f;\n        }\n        else\n        {\n            _8360 = _8353;\n        }\n        if (_8360)\n        {\n            break;\n        }\n        float4 _8384 = fa_screen_tex.Load(int3(clamp(int2(float2(_8319, _8323) * _970_fa_ct_a.zw), int2(0, 0), int2(_970_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_8384.w < 0.5f)\n        {\n            continue;\n        }\n        float _8402 = (dot(_970_fa_ct_fwd.xyz, _8285) + _970_fa_ct_fwd.w) - _8384.x;\n        if ((_8402 > _8249) && (_8402 < _8254))\n        {\n            occ = max(occ, (1.0f - (_8277 * _8277)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_8319, 0.5f - _8318), min(_8323, 1.0f - _8323))));\n        }\n    }\n    return 1.0f - (occ * _8235);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn, float3 seen, float3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9122 = fa_baked_keep(param);\n    if (_9122 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _16665 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _16665;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _9148 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _16667 = _9148.color;\n    float _16668 = _9148.attenuation;\n    float _16669 = _9148.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _9152 = shadow_always || fa_light_is_area;\n    bool _9159;\n    if (!_9152)\n    {\n        _9159 = _2666_fa_shadow_eye.w > 0.5f;\n    }\n    else\n    {\n        _9159 = _9152;\n    }\n    bool _9168;\n    if (!_9159)\n    {\n        _9168 = dot(seen, _9148.direction) > 0.0f;\n    }\n    else\n    {\n        _9168 = _9159;\n    }\n    bool _9177;\n    if (!_9168)\n    {\n        _9177 = dot(coat, _9148.direction) > 0.0f;\n    }\n    else\n    {\n        _9177 = _9168;\n    }\n    bool _9184;\n    if (_9177)\n    {\n        _9184 = _9148.type == 0;\n    }\n    else\n    {\n        _9184 = _9177;\n    }\n    if (_9184 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _9148.direction;\n        float _9195 = fa_shadow_factor(param_5, param_6);\n        _16669 = _9195;\n        _16667 = (_16667 * _9195) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9212;\n        if (_9177)\n        {\n            _9212 = _9148.type != 0;\n        }\n        else\n        {\n            _9212 = _9177;\n        }\n        bool _9218;\n        if (_9212)\n        {\n            _9218 = _16668 > 0.0f;\n        }\n        else\n        {\n            _9218 = _9212;\n        }\n        if (_9218)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _9148.direction;\n            float _9237 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16669 = _9237;\n            _16667 = (_16667 * _9237) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9256;\n    if (_9177)\n    {\n        _9256 = _970_fa_ct_a.x > 0.5f;\n    }\n    else\n    {\n        _9256 = _9177;\n    }\n    bool _9262;\n    if (_9256)\n    {\n        _9262 = _16668 > 0.0f;\n    }\n    else\n    {\n        _9262 = _9256;\n    }\n    if (_9262)\n    {\n        float _9269;\n        if (_9148.type == 0)\n        {\n            _9269 = 1000000000.0f;\n        }\n        else\n        {\n            _9269 = _9148._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _9148.direction;\n        float param_18 = _9269;\n        float _9287 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16669 *= _9287;\n        _16667 *= _9287;\n    }\n    float _9300 = _16668;\n    float _9301 = _9300 * _9122;\n    _16668 = _9301;\n    float3 _9305 = _16667;\n    float3 _9306 = _9305 * _9122;\n    _16667 = _9306;\n    LightSample _16684 = { _9148.direction, _9306, _9301, _16669, _9148._distance, _9148.type };\n    return _16684;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _9377 = v - (n * dot(v, n));\n    float3 t = _9377;\n    float _9381 = dot(_9377, _9377);\n    float l2 = _9381;\n    if (_9381 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _9391;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _9391 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _9391 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _9391;\n        l2 = dot(_9391, _9391);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _9778;\n    if ((j == 0) || (j == 7))\n    {\n        _9778 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9788;\n        if ((j == 3) || (j == 4))\n        {\n            _9788 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9788 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9778 = _9788;\n    }\n    float _9809;\n    if ((j == 1) || (j == 2))\n    {\n        _9809 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _9818;\n        if ((j == 5) || (j == 6))\n        {\n            _9818 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _9818 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _9809 = _9818;\n    }\n    return (pc + (ex * _9778)) + (ey * _9809);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _9426 = dot(a, a);\n    float _9430 = dot(b, b);\n    if ((_9426 < 1.0000000195414813782625560981111e-24f) || (_9430 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9444 = a * rsqrt(_9426);\n    float3 _9449 = b * rsqrt(_9430);\n    float _9453 = dot(_9444, _9449);\n    float _9456 = abs(_9453);\n    float g = (((((((((((0.0416471660137176513671875f * _9456) - 0.1924748718738555908203125f) * _9456) + 0.4179156124591827392578125f) * _9456) - 0.616057217121124267578125f) * _9456) + 0.777722418308258056640625f) * _9456) - 0.999542415142059326171875f) * _9456) + 1.570791721343994140625f;\n    if (_9453 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_9453 * _9453), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_9444, _9449) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _9513 = a.z > 0.0f;\n    bool _9517 = b.z > 0.0f;\n    if (_9513 && _9517)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9513 != _9517)\n        {\n            float3 _9552 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9552.z = 0.0f;\n            if (_9513)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _9552;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9552;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _9552;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9552;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _9601 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _9627 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _9653 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _9679 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _9601;\n    float3 param_1 = _9627;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _9627;\n    float3 param_7 = _9653;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _9653;\n    float3 param_13 = _9679;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _9679;\n    float3 param_19 = _9601;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _9847 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _9865;\n    for (int k = 0; k < (2 * _9847); k++)\n    {\n        bool _9862 = k >= _9847;\n        if (_9862)\n        {\n            _9865 = k - _9847;\n        }\n        else\n        {\n            _9865 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_9847 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9911 = 2 * _9865;\n            int param_4 = _9911 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9911 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9911 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _9948 = _9862.xxxx;\n        float4 param_16 = float4(_9948.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _9948.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _9948.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _9948.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _9959 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9862)\n        {\n            float2 _17005 = sum;\n            _17005.y = _17005.y + _9959;\n            sum = _17005;\n        }\n        else\n        {\n            float2 _17008 = sum;\n            _17008.x = _17008.x + _9959;\n            sum = _17008;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9983 = fa_light_base(param);\n    int param_1 = _9983;\n    int param_2 = _9983 + 1;\n    int param_3 = _9983 + 2;\n    int param_4 = _9983 + 4;\n    float4 _10005 = fa_light_texel(param_4);\n    int param_5 = _9983 + 5;\n    float4 _10010 = fa_light_texel(param_5);\n    int param_6 = _9983 + 6;\n    float4 _10015 = fa_light_texel(param_6);\n    float _10016 = _10015.w;\n    float3 _10021 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10023 = _10016 < 1.5f;\n    bool _10030;\n    if (_10023)\n    {\n        _10030 = dot(normalize(fa_light_texel(param_3).xyz), _10021) >= 0.0f;\n    }\n    else\n    {\n        _10030 = _10023;\n    }\n    if (_10030)\n    {\n        return 0.0f.xxx;\n    }\n    bool _10039 = (_10016 > 0.5f) && _10023;\n    float _10043 = _10039 ? 1.0539000034332275390625f : 1.0f;\n    float3 _10046 = _10005.xyz;\n    float _10048 = _10005.w;\n    float3 _10054 = _10010.xyz;\n    float _10056 = _10010.w;\n    float3 up = _10054 * (_10056 * _10043);\n    float _10062;\n    if (_10039)\n    {\n        _10062 = (3.1415927410125732421875f * _10048) * _10048;\n    }\n    else\n    {\n        _10062 = (4.0f * _10048) * _10056;\n    }\n    if (_10016 > 1.5f)\n    {\n        float3 _10088 = cross(_10046, -_10021);\n        float3 perp = _10088;\n        float _10092 = dot(_10088, _10088);\n        float3 _10095;\n        if (_10092 > 1.0000000133514319600180897396058e-10f)\n        {\n            _10095 = perp * rsqrt(_10092);\n        }\n        else\n        {\n            _10095 = _10054;\n        }\n        perp = _10095;\n        up = _10095 * _10056;\n    }\n    float _10116 = max(_10062, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _10126 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _10126;\n    float3 param_10 = n;\n    float3 param_11 = _10021;\n    float3 param_12 = _10126;\n    float3 param_13 = n;\n    float3 param_14 = _10046 * (_10048 * _10043);\n    float3 param_15 = _10126;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _10157 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _10157;\n    float2 param_21 = _10157 + float2(64.0f, 0.0f);\n    float4 _10167 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10016;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _10179 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10179.x) + (((f0 * _10167.x) + ((f90.xxx - f0) * _10167.y)) * _10179.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_10021, _10021)) + _10116) / _10116) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7786 = 1.0f / alpha;\n    return ((2.0f + _7786) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _7786)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _7821 = max(dot(L.nc, l), 0.0f);\n    float _7827 = max(dot(L.nc, h), 0.0f);\n    float _7836 = ((_7827 * _7827) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _7836) * _7836)) * (0.5f / max(lerp((2.0f * _7821) * L.coat_ndv, _7821 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _7821)) * _7821;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _10216;\n    if (L.sheen_on)\n    {\n        _10216 = L.sheen_scale;\n    }\n    else\n    {\n        _10216 = 1.0f;\n    }\n    float3 result = base * (L.keep * _10216);\n    float3 _10229 = normalize(l + v);\n    int param = li;\n    float3 _10240 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10249 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10229), 0.0f);\n        float param_3 = _10249;\n        float param_4 = ndv;\n        result += ((L.sheen * _10240) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _10249)) * _10249) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _10229;\n        float param_8 = max(dot(v, _10229), 0.0f);\n        result += (_10240 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7689 = tdh / at;\n    float _7693 = bdh / ab;\n    float _7705 = ((_7689 * _7689) + (_7693 * _7693)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _7705) * _7705);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _7889 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _7893 = max(_7889 * 0.25f, 1.0f);\n    float _7915 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7919 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _7915) * pow(sqrt(max(1.0f - (_7915 * _7915), 0.0f)), _7889)) * (_7889 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _7919) * pow(sqrt(max(1.0f - (_7919 * _7919), 0.0f)), _7893)) * (_7893 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7966 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _7979 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8045 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _8045) * _8045);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_7979 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7966);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _7979;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_7979 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _7966, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _7966));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _5345 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _5352 = fa_screen_tex.Load(int3(_5345, 0));\n    float _5358 = abs(d - _5352.x);\n    if ((_5352.w > 0.5f) && (_5358 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5358;\n        fa_rt_many_px = _5345;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _5375 = float4(world, 1.0f);\n    float2 _5394 = float2(dot(_970_fa_ct_vpx, _5375), dot(_970_fa_ct_vpy, _5375)) / max(dot(_970_fa_ct_vpw, _5375), 9.9999997473787516355514526367188e-05f).xx;\n    float _5403;\n    if (_970_fa_ct_a.y > 0.5f)\n    {\n        _5403 = (_5394.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _5403 = 0.5f - (_5394.y * 0.5f);\n    }\n    int2 _5421 = int2(_970_fa_ct_a.zw);\n    int2 _5432 = clamp(int2(float2((_5394.x * 0.5f) + 0.5f, _5403) * _970_fa_ct_a.zw), int2(0, 0), _5421 - int2(1, 1));\n    float _5441 = dot(_970_fa_ct_fwd.xyz, world) + _970_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _5432;\n    int2 param_1 = _5421;\n    float param_2 = _5441;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _5441)))\n    {\n        int2 param_3 = _5432 + int2(-1, 0);\n        int2 param_4 = _5421;\n        float param_5 = _5441;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _5432 + int2(1, 0);\n        int2 param_7 = _5421;\n        float param_8 = _5441;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _5432 + int2(0, -1);\n        int2 param_10 = _5421;\n        float param_11 = _5441;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _5432 + int2(0, 1);\n        int2 param_13 = _5421;\n        float param_14 = _5441;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _5432 + int2(-1, -1);\n        int2 param_16 = _5421;\n        float param_17 = _5441;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _5432 + int2(1, -1);\n        int2 param_19 = _5421;\n        float param_20 = _5441;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _5432 + int2(-1, 1);\n        int2 param_22 = _5421;\n        float param_23 = _5441;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _5432 + int2(1, 1);\n        int2 param_25 = _5421;\n        float param_26 = _5441;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        int2 param_27 = _5432 + int2(-2, 0);\n        int2 param_28 = _5421;\n        float param_29 = _5441;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        int2 param_30 = _5432 + int2(2, 0);\n        int2 param_31 = _5421;\n        float param_32 = _5441;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        int2 param_33 = _5432 + int2(0, -2);\n        int2 param_34 = _5421;\n        float param_35 = _5441;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        int2 param_36 = _5432 + int2(0, 2);\n        int2 param_37 = _5421;\n        float param_38 = _5441;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        int2 param_39 = _5432 + int2(-2, -2);\n        int2 param_40 = _5421;\n        float param_41 = _5441;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        int2 param_42 = _5432 + int2(2, -2);\n        int2 param_43 = _5421;\n        float param_44 = _5441;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        int2 param_45 = _5432 + int2(-2, 2);\n        int2 param_46 = _5421;\n        float param_47 = _5441;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        int2 param_48 = _5432 + int2(2, 2);\n        int2 param_49 = _5421;\n        float param_50 = _5441;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        int2 param_51 = _5432 + int2(-3, 0);\n        int2 param_52 = _5421;\n        float param_53 = _5441;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        int2 param_54 = _5432 + int2(3, 0);\n        int2 param_55 = _5421;\n        float param_56 = _5441;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        int2 param_57 = _5432 + int2(0, -3);\n        int2 param_58 = _5421;\n        float param_59 = _5441;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        int2 param_60 = _5432 + int2(0, 3);\n        int2 param_61 = _5421;\n        float param_62 = _5441;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _5655 = _5421.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _5655, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_5655, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _6954 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _6957 = _6954.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_6957 * _6957, exp2((-9.27999973297119140625f) * ndv)) * _6957) + _6954.y)) + _6954.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _6389 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6396 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6403 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6409 = dot(bx.xyz, d);\n    float _6413 = dot(by.xyz, d);\n    float _6417 = dot(bz.xyz, d);\n    float _6423;\n    if (_6409 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6423 = (1.0f - _6389) / _6409;\n    }\n    else\n    {\n        float _6437;\n        if (_6409 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6437 = ((-1.0f) - _6389) / _6409;\n        }\n        else\n        {\n            _6437 = 1000000015047466219876688855040.0f;\n        }\n        _6423 = _6437;\n    }\n    float tx = _6423;\n    float _6454;\n    if (_6413 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6454 = (1.0f - _6396) / _6413;\n    }\n    else\n    {\n        float _6467;\n        if (_6413 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6467 = ((-1.0f) - _6396) / _6413;\n        }\n        else\n        {\n            _6467 = 1000000015047466219876688855040.0f;\n        }\n        _6454 = _6467;\n    }\n    float ty = _6454;\n    float _6483;\n    if (_6417 > 9.9999999747524270787835121154785e-07f)\n    {\n        _6483 = (1.0f - _6403) / _6417;\n    }\n    else\n    {\n        float _6496;\n        if (_6417 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _6496 = ((-1.0f) - _6403) / _6417;\n        }\n        else\n        {\n            _6496 = 1000000015047466219876688855040.0f;\n        }\n        _6483 = _6496;\n    }\n    float _6508 = tx;\n    float _6511 = (_6508 > 0.0f) ? _6508 : 1000000015047466219876688855040.0f;\n    tx = _6511;\n    float _6512 = ty;\n    float _6515 = (_6512 > 0.0f) ? _6512 : 1000000015047466219876688855040.0f;\n    ty = _6515;\n    float _6525 = min(_6511, min(_6515, (_6483 > 0.0f) ? _6483 : 1000000015047466219876688855040.0f));\n    if (_6525 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _6541 = (fa_world_pos + (d * _6525)) - posw.xyz;\n    float3 _6546;\n    if (dot(_6541, _6541) > 1.0000000133514319600180897396058e-10f)\n    {\n        _6546 = normalize(_6541);\n    }\n    else\n    {\n        _6546 = d;\n    }\n    return _6546;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _6222;\n    if (lv == 0)\n    {\n        _6222 = 0.0f;\n    }\n    else\n    {\n        _6222 = res + 2.0f;\n    }\n    float _6232;\n    if (lv == 0)\n    {\n        _6232 = 0.0f;\n    }\n    else\n    {\n        _6232 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_6222, _6232)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _6278;\n    if (res > 64.5f)\n    {\n        _6278 = 5.0f;\n    }\n    else\n    {\n        _6278 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _6293 = clamp(rough, 0.0f, 1.0f) * (_6278 - 1.0f);\n    int _6300 = int(min(floor(_6293), _6278 - 2.0f));\n    float _6305 = _6293 - float(_6300);\n    float3 param = d;\n    float2 _6309 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6300;\n    float2 param_4 = _6309;\n    float3 _6319 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6305 < 0.00200000009499490261077880859375f)\n    {\n        return _6319;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6300 + 1;\n    float2 param_8 = _6309;\n    return lerp(_6319, fa_probe_level(param_5, param_6, param_7, param_8), _6305.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _6572 = (1.0f - _970_fa_rpa_tile.w) - _970_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _6576 = _6572 > 0.0005000000237487256526947021484375f;\n    bool _6582;\n    if (_6576)\n    {\n        _6582 = _970_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _6582 = _6576;\n    }\n    if (_6582)\n    {\n        float _6588 = rough * rough;\n        float _6617 = 0.60000002384185791015625f * _6588;\n        outc = lerp(lerp(_970_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_970_fa_env_horizon.xyz, _970_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _6588)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _6617, 0.0500000007450580596923828125f + _6617, d.y).xxx), ((_970_fa_env_sky.xyz + _970_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_6588 * 0.60000002384185791015625f).xxx) * _6572;\n    }\n    float4 _6681;\n    float4 _6702;\n    float4 _6716;\n    float4 _6730;\n    float4 _6744;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _970_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _6572;\n        bool _6671;\n        if (_6576)\n        {\n            _6671 = _970_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _6671 = _6576;\n        }\n        bool run = _6671;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6681 = _970_fa_rpa_tile;\n            }\n            else\n            {\n                _6681 = _970_fa_rpb_tile;\n            }\n            origin = _6681.xy;\n            res = _6681.z;\n            wgt = _6681.w;\n            run = _6681.w > 0.0f;\n            if (t == 1)\n            {\n                _6702 = _970_fa_rpa_pos;\n            }\n            else\n            {\n                _6702 = _970_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _6716 = _970_fa_rpa_bx;\n            }\n            else\n            {\n                _6716 = _970_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _6730 = _970_fa_rpa_by;\n            }\n            else\n            {\n                _6730 = _970_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _6744 = _970_fa_rpa_bz;\n            }\n            else\n            {\n                _6744 = _970_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _6702;\n                float4 param_2 = _6716;\n                float4 param_3 = _6730;\n                float4 param_4 = _6744;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _7509 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7509, _7509) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_7509), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _7537;\n            if (L.aniso >= 0.0f)\n            {\n                _7537 = L.b;\n            }\n            else\n            {\n                _7537 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_7537, v), _7537), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7568 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _7568.x) + (L.f90.xxx * _7568.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _7638 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _7638.x) + _7638.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(float3 n, float roughness)\n{\n    float _14189 = fa_pv_cover * smoothstep(0.20000000298023223876953125f, 0.699999988079071044921875f, roughness);\n    if (!(_14189 > 0.0f))\n    {\n        return 1.0f;\n    }\n    float3 param = n;\n    return lerp(1.0f, clamp((dot(fa_pv_light, float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)) / fa_pv_cover) / max(dot(fa_ambient_light(param), float3(0.2125999927520751953125f, 0.715200006961822509765625f, 0.072200000286102294921875f)), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f), _14189);\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_970_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_970_fa_ct_a.z, y);\n}\n\nfloat4 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0));\n}\n\nfloat4 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _8504 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _8508 = fa_xm_origin(param_1);\n    float2 _8514 = (uv * _8504) - 0.5f.xx;\n    float2 _8517 = frac(_8514);\n    float2 _8520 = floor(_8514);\n    float2 param_2 = _8504;\n    float2 param_3 = _8508;\n    float2 param_4 = _8520;\n    float2 param_5 = _8504;\n    float2 param_6 = _8508;\n    float2 param_7 = _8520 + float2(1.0f, 0.0f);\n    float2 param_8 = _8504;\n    float2 param_9 = _8508;\n    float2 param_10 = _8520 + float2(0.0f, 1.0f);\n    float2 param_11 = _8504;\n    float2 param_12 = _8508;\n    float2 param_13 = _8520 + 1.0f.xx;\n    float4 _8562 = _8517.x.xxxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8562), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8562), _8517.y.xxxx);\n}\n\nfloat4 fa_xm_sample(float2 uv, float lod)\n{\n    float _8581 = max(_970_fa_tr_b.w - 1.0f, 0.0f);\n    float _8585 = clamp(lod, 0.0f, _8581);\n    int _8589 = int(floor(_8585));\n    int param = _8589;\n    float2 param_1 = uv;\n    float4 c = fa_xm_level(param, param_1);\n    float _8599 = float(_8589);\n    float _8600 = _8585 - _8599;\n    bool _8602 = _8600 > 0.001000000047497451305389404296875f;\n    bool _8609;\n    if (_8602)\n    {\n        _8609 = _8599 < _8581;\n    }\n    else\n    {\n        _8609 = _8602;\n    }\n    if (_8609)\n    {\n        int param_2 = _8589 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _8600.xxxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _8635 = fa_env_brdf(param, param_1);\n    float3 _8659 = ((1.0f.xxx - clamp((f0 * _8635.x) + (f90.xxx * _8635.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _8659;\n    float _8665 = max(s.thickness, 0.0f);\n    bool _8670 = _8665 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _8670)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _8665);\n    }\n    bool _8695 = _970_fa_tr_a.w > 1.5f;\n    bool _8701;\n    if (_8695)\n    {\n        _8701 = _970_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _8701 = _8695;\n    }\n    bool _8708;\n    if (!_8701)\n    {\n        _8708 = _970_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _8708 = _8701;\n    }\n    if (_8708)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _8723 = float4(fa_world_pos, 1.0f);\n    float _8728 = dot(_970_fa_ct_vpw, _8723);\n    float2 uv0 = 0.5f.xx;\n    if (_8728 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _8746 = float2(dot(_970_fa_ct_vpx, _8723), dot(_970_fa_ct_vpy, _8723)) / _8728.xx;\n        float _8754;\n        if (_970_fa_ct_a.y > 0.5f)\n        {\n            _8754 = (_8746.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _8754 = 0.5f - (_8746.y * 0.5f);\n        }\n        uv0 = float2((_8746.x * 0.5f) + 0.5f, _8754);\n    }\n    if (_970_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _8775 = fa_xm_size(param_2);\n        float2 _8783 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _8775);\n        if (fa_screen_tex.Load(int3(int2(_8783), 0)).w > 0.5f)\n        {\n            int _8803 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8825 = abs(dx) > _8803;\n                    bool _8833;\n                    if (!_8825)\n                    {\n                        _8833 = abs(dy) > _8803;\n                    }\n                    else\n                    {\n                        _8833 = _8825;\n                    }\n                    if (_8833)\n                    {\n                        continue;\n                    }\n                    float4 _8854 = fa_screen_tex.Load(int3(int2(clamp(_8783 + float2(float(dx), float(dy)), 0.0f.xx, _8775 - 1.0f.xx)), 0));\n                    if (_8854.w > 0.5f)\n                    {\n                        acc += _8854.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _8659 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_8670)\n    {\n        float4 _8902 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _8665), 1.0f);\n        float _8907 = dot(_970_fa_ct_vpw, _8902);\n        uv = 0.5f.xx;\n        if (_8907 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _8924 = float2(dot(_970_fa_ct_vpx, _8902), dot(_970_fa_ct_vpy, _8902)) / _8907.xx;\n            float _8932;\n            if (_970_fa_ct_a.y > 0.5f)\n            {\n                _8932 = (_8924.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _8932 = 0.5f - (_8924.y * 0.5f);\n            }\n            uv = float2((_8924.x * 0.5f) + 0.5f, _8932);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_970_fa_tr_b.w - 1.0f, 0.0f);\n    float4 _8966 = fa_xm_sample(param_3, param_4);\n    bool _8970 = _970_fa_tr_a.w > 1.10000002384185791015625f;\n    bool _8976;\n    if (_8970)\n    {\n        _8976 = _970_fa_tr_a.w < 1.5f;\n    }\n    else\n    {\n        _8976 = _8970;\n    }\n    if (_8976)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx) * (1.0f - clamp(_8966.w, 0.0f, 1.0f)), 0.0f, 0.980000019073486328125f);\n    }\n    return through * _8966.xyz;\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2666_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    if ((_2666_fa_shadow_lcfg.y > 0.5f) || (fa_vsm_level >= 0))\n    {\n        float3 paint = 0.3499999940395355224609375f.xxx;\n        if (fa_vsm_level >= 0)\n        {\n            int _4949 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            float3 _4952;\n            if (_4949 == 0)\n            {\n                _4952 = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n            }\n            else\n            {\n                float3 _4960;\n                if (_4949 == 1)\n                {\n                    _4960 = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n                }\n                else\n                {\n                    float3 _4968;\n                    if (_4949 == 2)\n                    {\n                        _4968 = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n                    }\n                    else\n                    {\n                        float3 _4976;\n                        if (_4949 == 3)\n                        {\n                            _4976 = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n                        }\n                        else\n                        {\n                            bool3 _4986 = (_4949 == 4).xxx;\n                            _4976 = float3(_4986.x ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).x : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).x, _4986.y ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).y : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).y, _4986.z ? float3(0.89999997615814208984375f, 0.20000000298023223876953125f, 0.89999997615814208984375f).z : float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.89999997615814208984375f).z);\n                        }\n                        _4968 = _4976;\n                    }\n                    _4960 = _4968;\n                }\n                _4952 = _4960;\n            }\n            paint = lerp(_4952, 1.0f.xxx, (0.699999988079071044921875f * fa_vsm_fresh).xxx);\n        }\n        return lerp(color, paint, 0.550000011920928955078125f.xxx);\n    }\n    int _5008 = int(_2666_fa_shadow_cfg.x + 0.5f);\n    float _5018 = dot(world - _2666_fa_shadow_eye.xyz, _2666_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _5021 = _5008 > 0;\n    bool _5030;\n    if (_5021)\n    {\n        int param = _5008 - 1;\n        _5030 = _5018 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5030 = _5021;\n    }\n    if (_5030)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _5034 = _5008 > 1;\n        bool _5041;\n        if (_5034)\n        {\n            _5041 = _5018 > _2666_fa_shadow_split.x;\n        }\n        else\n        {\n            _5041 = _5034;\n        }\n        if (_5041)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _5045 = _5008 > 2;\n        bool _5052;\n        if (_5045)\n        {\n            _5052 = _5018 > _2666_fa_shadow_split.y;\n        }\n        else\n        {\n            _5052 = _5045;\n        }\n        if (_5052)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _5056 = _5008 > 3;\n        bool _5063;\n        if (_5056)\n        {\n            _5063 = _5018 > _2666_fa_shadow_split.z;\n        }\n        else\n        {\n            _5063 = _5056;\n        }\n        if (_5063)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat3 fa_pv_debug(float3 color)\n{\n    if (_970_fa_pv.z < 0.5f)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0f))\n    {\n        return color * 0.20000000298023223876953125f;\n    }\n    int _14241 = int(fa_pv_info.x + 0.5f);\n    float3 _14245;\n    if (_14241 == 0)\n    {\n        _14245 = float3(0.100000001490116119384765625f, 0.800000011920928955078125f, 0.20000000298023223876953125f);\n    }\n    else\n    {\n        float3 _14252;\n        if (_14241 == 1)\n        {\n            _14252 = float3(0.89999997615814208984375f, 0.800000011920928955078125f, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            bool3 _14262 = (_14241 == 2).xxx;\n            _14252 = float3(_14262.x ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).x : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).x, _14262.y ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).y : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).y, _14262.z ? float3(0.949999988079071044921875f, 0.449999988079071044921875f, 0.100000001490116119384765625f).z : float3(0.89999997615814208984375f, 0.119999997317790985107421875f, 0.100000001490116119384765625f).z);\n        }\n        _14245 = _14252;\n    }\n    return lerp(color * 0.20000000298023223876953125f, lerp(float3(0.89999997615814208984375f, 0.100000001490116119384765625f, 0.89999997615814208984375f), _14245 * (0.75f + (0.25f * fa_pv_info.z)), fa_pv_info.y.xxx), (0.25f + (0.60000002384185791015625f * fa_pv_cover)).xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _10781 = int2(frag) & int2(3, 3);\n    int _10784 = _10781.x;\n    int _10787 = _10781.y;\n    int _10788 = _10787 & 1;\n    int _10801 = _10787 >> 1;\n    return (float((4 * ((2 * ((_10784 & 1) ^ _10788)) + _10788)) + ((2 * ((_10784 >> 1) ^ _10801)) + _10801)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _10824 = _970_fa_retro.z > 0.5f;\n    if (_10824)\n    {\n        float3 param = c;\n        float3 _10829 = fa_linear_to_srgb(param);\n        c = _10829;\n    }\n    float _10834 = exp2(_970_fa_retro.x) - 1.0f;\n    float _10839;\n    if (_970_fa_retro.y > 0.5f)\n    {\n        float _10849;\n        if (gl_FragCoord.x >= _970_fa_stereo_px.x)\n        {\n            _10849 = _970_fa_stereo_px.x;\n        }\n        else\n        {\n            _10849 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_10849, 0.0f);\n        _10839 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10839 = 0.5f;\n    }\n    c = floor((c * _10834) + _10839.xxx) / _10834.xxx;\n    if (_10824)\n    {\n        float3 param_2 = c;\n        float3 _10879 = fa_srgb_to_linear(param_2);\n        c = _10879;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_shadow_rmax = 16.0f;\n    fa_shadow_want = 0.0f;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0f;\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _16135 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16135 = -_16135;\n    }\n    float2 param = fa_uv;\n    float2 _15157 = fa_retro_uv(param);\n    bool _15164 = _970_fa_stereo_px.x > 0.0f;\n    bool _15172;\n    if (_15164)\n    {\n        _15172 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n    }\n    else\n    {\n        _15172 = _15164;\n    }\n    float4 _15173;\n    if (_15172)\n    {\n        _15173 = _970_fa_camera_pos_r;\n    }\n    else\n    {\n        _15173 = _970_fa_camera_pos;\n    }\n    float3 _15185 = normalize(_15173.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _16148 = { fa_world_pos, _16135, fa_world_tangent, _15157, fa_vertex_color, _15185, gl_FrontFacing };\n    SurfaceInput param_2 = _16148;\n    Surface _15193 = fa_standard_surface(param_2);\n    float3 _16166 = _15193.albedo;\n    float _16167 = _15193.alpha;\n    float3 _16168 = _15193.normal;\n    float _16169 = _15193.metallic;\n    float _16170 = _15193.roughness;\n    float _16171 = _15193.occlusion;\n    float3 _16172 = _15193.emission;\n    float _16173 = _15193.clearcoat;\n    float _16174 = _15193.clearcoat_roughness;\n    float3 _16175 = _15193.sheen_color;\n    float _16176 = _15193.sheen_roughness;\n    float _16177 = _15193.anisotropy;\n    float _16178 = _15193.anisotropy_rotation;\n    float _16179 = _15193.specular;\n    float _16180 = _15193.ior;\n    float3 _16181 = _15193.specular_color;\n    float _16182 = _15193.transmission;\n    float _16183 = _15193.thickness;\n    float3 _16184 = _15193.attenuation_color;\n    float _16185 = _15193.attenuation_distance;\n    float _16186 = _15193.hair;\n    float _16187 = _15193.hair_shift;\n    float _16188 = _15193.hair_secondary_shift;\n    float3 _16189 = _15193.hair_secondary_color;\n    float _16190 = _15193.hair_wrap;\n    float2 _16191 = _15193.hair_flow;\n    SurfaceInput _16156 = { fa_world_pos, _16135, fa_world_tangent, _15157, fa_vertex_color, _15185, gl_FrontFacing };\n    SurfaceInput param_3 = _16156;\n    Surface param_4 = _15193;\n    surface(param_3, param_4);\n    _16166 = param_4.albedo;\n    _16167 = param_4.alpha;\n    _16168 = param_4.normal;\n    _16169 = param_4.metallic;\n    _16170 = param_4.roughness;\n    _16171 = param_4.occlusion;\n    _16172 = param_4.emission;\n    _16173 = param_4.clearcoat;\n    _16174 = param_4.clearcoat_roughness;\n    _16175 = param_4.sheen_color;\n    _16176 = param_4.sheen_roughness;\n    _16177 = param_4.anisotropy;\n    _16178 = param_4.anisotropy_rotation;\n    _16179 = param_4.specular;\n    _16180 = param_4.ior;\n    _16181 = param_4.specular_color;\n    _16182 = param_4.transmission;\n    _16183 = param_4.thickness;\n    _16184 = param_4.attenuation_color;\n    _16185 = param_4.attenuation_distance;\n    _16186 = param_4.hair;\n    _16187 = param_4.hair_shift;\n    _16188 = param_4.hair_secondary_shift;\n    _16189 = param_4.hair_secondary_color;\n    _16190 = param_4.hair_wrap;\n    _16191 = param_4.hair_flow;\n    if (_970_fa_retro_b.w > 0.0f)\n    {\n        float3 param_5 = fa_world_pos;\n        Surface _16297 = { _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n        Surface param_6 = _16297;\n        fa_ground_blend(param_5, param_6);\n        _16166 = param_6.albedo;\n        _16167 = param_6.alpha;\n        _16168 = param_6.normal;\n        _16169 = param_6.metallic;\n        _16170 = param_6.roughness;\n        _16171 = param_6.occlusion;\n        _16172 = param_6.emission;\n        _16173 = param_6.clearcoat;\n        _16174 = param_6.clearcoat_roughness;\n        _16175 = param_6.sheen_color;\n        _16176 = param_6.sheen_roughness;\n        _16177 = param_6.anisotropy;\n        _16178 = param_6.anisotropy_rotation;\n        _16179 = param_6.specular;\n        _16180 = param_6.ior;\n        _16181 = param_6.specular_color;\n        _16182 = param_6.transmission;\n        _16183 = param_6.thickness;\n        _16184 = param_6.attenuation_color;\n        _16185 = param_6.attenuation_distance;\n        _16186 = param_6.hair;\n        _16187 = param_6.hair_shift;\n        _16188 = param_6.hair_secondary_shift;\n        _16189 = param_6.hair_secondary_color;\n        _16190 = param_6.hair_wrap;\n        _16191 = param_6.hair_flow;\n    }\n    float3 param_7 = fa_world_pos;\n    float3 param_8 = _16135;\n    float3 param_9 = _16166;\n    float3 param_10 = _16168;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16166 = param_9;\n    _16168 = param_10;\n    if (_970_fa_emissive.w < 0.5f)\n    {\n        Surface _16350 = { _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n        Surface param_11 = _16350;\n        float3 param_12 = _16135;\n        fa_apply_weather(param_11, param_12);\n        _16166 = param_11.albedo;\n        _16167 = param_11.alpha;\n        _16168 = param_11.normal;\n        _16169 = param_11.metallic;\n        _16170 = param_11.roughness;\n        _16171 = param_11.occlusion;\n        _16172 = param_11.emission;\n        _16173 = param_11.clearcoat;\n        _16174 = param_11.clearcoat_roughness;\n        _16175 = param_11.sheen_color;\n        _16176 = param_11.sheen_roughness;\n        _16177 = param_11.anisotropy;\n        _16178 = param_11.anisotropy_rotation;\n        _16179 = param_11.specular;\n        _16180 = param_11.ior;\n        _16181 = param_11.specular_color;\n        _16182 = param_11.transmission;\n        _16183 = param_11.thickness;\n        _16184 = param_11.attenuation_color;\n        _16185 = param_11.attenuation_distance;\n        _16186 = param_11.hair;\n        _16187 = param_11.hair_shift;\n        _16188 = param_11.hair_secondary_shift;\n        _16189 = param_11.hair_secondary_color;\n        _16190 = param_11.hair_wrap;\n        _16191 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_970_fa_emissive.w > 0.5f)\n    {\n        result = _16166;\n    }\n    else\n    {\n        float3 _15257 = normalize(_16168);\n        bool _15263 = _970_fa_pv.y > 0.5f;\n        bool _15269;\n        if (_15263)\n        {\n            _15269 = fa_lm.z <= 0.5f;\n        }\n        else\n        {\n            _15269 = _15263;\n        }\n        if (_15269)\n        {\n            float3 param_13 = _15257;\n            float3 param_14 = _15185;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15280 = clamp(_16169, 0.0f, 1.0f);\n        float _15284 = clamp(_16170, 0.0500000007450580596923828125f, 1.0f);\n        float _15288 = _15284 * _15284;\n        float _15292 = _15288 * _15288;\n        float _15297 = max(dot(_15257, _15185), 9.9999997473787516355514526367188e-05f);\n        float _15303 = 1.0f - _15280;\n        float _15304 = clamp(_16182, 0.0f, 1.0f) * _15303;\n        float3 _15313 = (_16166 * _15303) * (1.0f - _15304);\n        float3 _15320 = lerp(0.039999999105930328369140625f.xxx, _16166, _15280.xxx);\n        float3 f0 = _15320;\n        SurfaceInput _16164 = { fa_world_pos, _16135, fa_world_tangent, _15157, fa_vertex_color, _15185, gl_FrontFacing };\n        SurfaceInput param_15 = _16164;\n        Surface _16403 = { _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n        Surface param_16 = _16403;\n        float3 param_17 = _15257;\n        float3 param_18 = _15185;\n        float param_19 = _15280;\n        float param_20 = _15284;\n        float3 param_21 = _15320;\n        FaLayers _15336 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        float3 param_22 = _15257;\n        float3 lit = (fa_indirect_diffuse(param_22) * _15313) * _16171;\n        if (_15336.on)\n        {\n            lit *= _15336.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_970_fa_gi_px.z > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float3 _15434;\n        float _15505;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15377 = fa_cl_light(param_23);\n            int param_24 = _15377;\n            if (fa_baked_keep(param_24) <= 0.0f)\n            {\n                continue;\n            }\n            bool _15391 = (_970_fa_gi_px.z > 0.5f) && (ln >= fa_cl_ndir);\n            bool _15398;\n            if (_15391)\n            {\n                int param_25 = _15377;\n                _15398 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15398 = _15391;\n            }\n            if (_15398)\n            {\n                continue;\n            }\n            float3 sgn = _16135;\n            bool _15407 = _970_fa_leaf_a.x > 0.0f;\n            bool _15414;\n            if (_15407)\n            {\n                int param_26 = _15377;\n                _15414 = fa_light_type(param_26) < 2.5f;\n            }\n            else\n            {\n                _15414 = _15407;\n            }\n            if (_15414)\n            {\n                int param_27 = _15377;\n                float3 param_28 = fa_world_pos;\n                float3 param_29 = _16135;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15433;\n            if (_15336.on)\n            {\n                _15433 = _15336.coat > 0.0f;\n            }\n            else\n            {\n                _15433 = _15336.on;\n            }\n            if (_15433)\n            {\n                _15434 = _15336.nc;\n            }\n            else\n            {\n                _15434 = _15257;\n            }\n            bool _15454;\n            if (!_15407)\n            {\n                _15454 = _15336.on && _15336.hair_on;\n            }\n            else\n            {\n                _15454 = _15407;\n            }\n            int param_30 = _15377;\n            float3 param_31 = fa_world_pos;\n            float3 param_32 = sgn;\n            float3 param_33 = _15257;\n            float3 param_34 = _15434;\n            bool param_35 = _15454;\n            LightSample _15469 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15476 = dot(_15257, _15469.direction);\n            float _15477 = max(_15476, 0.0f);\n            float _15483 = _15469.attenuation * _15469.shadow;\n            float3 _15488 = normalize(_15469.direction + _15185);\n            float _15493 = max(dot(_15257, _15488), 0.0f);\n            float _15498 = max(dot(_15185, _15488), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_15336.on)\n                {\n                    _15505 = _15336.f90;\n                }\n                else\n                {\n                    _15505 = 1.0f;\n                }\n                int param_36 = _15377;\n                float3 param_37 = fa_world_pos;\n                float3 param_38 = _15257;\n                float3 param_39 = _15185;\n                float3 param_40 = _15313;\n                float3 param_41 = f0;\n                float param_42 = _15505;\n                float param_43 = _15284;\n                float param_44 = _15297;\n                float param_45 = _15483;\n                float3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15336.on)\n                {\n                    FaLayers param_46 = _15336;\n                    float3 param_47 = area;\n                    int param_48 = _15377;\n                    float3 param_49 = _15257;\n                    float3 param_50 = _15185;\n                    float3 param_51 = _15469.direction;\n                    float param_52 = _15297;\n                    float param_53 = _15483;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15336.on)\n                {\n                    FaLayers param_54 = _15336;\n                    float3 param_55 = _15313;\n                    float3 param_56 = f0;\n                    float3 param_57 = _15257;\n                    float3 param_58 = _15185;\n                    float3 param_59 = _15469.direction;\n                    float3 param_60 = _15488;\n                    float param_61 = _15477;\n                    float param_62 = _15297;\n                    float param_63 = _15493;\n                    float param_64 = _15498;\n                    float param_65 = _15288;\n                    float param_66 = _15292;\n                    int param_67 = _15377;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15483));\n                }\n                else\n                {\n                    float _15609 = ((_15493 * _15493) * (_15292 - 1.0f)) + 1.0f;\n                    int param_68 = _15377;\n                    lit += (((_15313 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _15498, 5.0f))) * (((_15292 / ((3.1415927410125732421875f * _15609) * _15609)) * (0.5f / max(lerp((2.0f * _15477) * _15297, _15477 + _15297, _15288), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _15477))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15477 * _15483));\n                }\n            }\n            if (_15407 && (!fa_light_is_area))\n            {\n                float _15677 = clamp(-_15476, 0.0f, 1.0f);\n                if (_15677 > 0.0f)\n                {\n                    int param_69 = _15377;\n                    lit += (((_15313 * _970_fa_leaf_b.xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15483 * _15677) * pow(clamp(dot(_15185, -_15469.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _970_fa_leaf_a.y)) * _970_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_970_fa_gi_px.z > 0.5f)\n        {\n            float3 param_70 = fa_world_pos;\n            float3 param_71 = _15313;\n            float3 param_72 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _15728 = fa_rt_many(param_70, param_71, param_72);\n            lit += _15728;\n        }\n        FaLayers param_73 = _15336;\n        float3 param_74 = _15257;\n        float3 param_75 = _15185;\n        float3 param_76 = f0;\n        float param_77 = _15284;\n        float param_78 = _16171;\n        float3 param_79 = _15257;\n        float param_80 = _15284;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15304 > 0.0f)\n        {\n            float _15759;\n            if (_15336.on)\n            {\n                _15759 = _15336.f90;\n            }\n            else\n            {\n                _15759 = 1.0f;\n            }\n            float _15767;\n            if (_15336.on)\n            {\n                _15767 = _15336.base_scale;\n            }\n            else\n            {\n                _15767 = 1.0f;\n            }\n            Surface _16430 = { _16166, _16167, _16168, _16169, _16170, _16171, _16172, _16173, _16174, _16175, _16176, _16177, _16178, _16179, _16180, _16181, _16182, _16183, _16184, _16185, _16186, _16187, _16188, _16189, _16190, _16191 };\n            Surface param_81 = _16430;\n            float3 param_82 = _15257;\n            float3 param_83 = _15185;\n            float param_84 = _15284;\n            float3 param_85 = f0;\n            float param_86 = _15759;\n            float param_87 = _15767;\n            float param_88 = _15304;\n            float param_89 = fa_tr_blend;\n            float3 _15791 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _15791;\n        }\n        result = lit;\n    }\n    float3 _15798 = result;\n    float3 _15799 = _15798 + _16172;\n    result = _15799;\n    float3 param_90 = _15799;\n    float3 param_91 = fa_world_pos;\n    float3 _15805 = fa_shadow_debug(param_90, param_91);\n    result = _15805;\n    float3 param_92 = _15805;\n    result = fa_pv_debug(param_92);\n    bool _15811 = _970_fa_fog.w > 0.0f;\n    bool _15818;\n    if (!_15811)\n    {\n        _15818 = _970_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _15818 = _15811;\n    }\n    if (_15818)\n    {\n        bool _15834;\n        if (_15164)\n        {\n            _15834 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n        }\n        else\n        {\n            _15834 = _15164;\n        }\n        float4 _15835;\n        if (_15834)\n        {\n            _15835 = _970_fa_camera_pos_r;\n        }\n        else\n        {\n            _15835 = _970_fa_camera_pos;\n        }\n        float3 _15845 = fa_world_pos - _15835.xyz;\n        float _15851 = dot(_15845, _970_fa_fog_c.xyz);\n        bool _15855 = _970_fa_fog_c.w > 0.5f;\n        float _15856;\n        if (_15855)\n        {\n            _15856 = _15851;\n        }\n        else\n        {\n            _15856 = length(_15845);\n        }\n        float _15868 = _15856 - _970_fa_fog_b.x;\n        if (_15868 > 0.0f)\n        {\n            float _15877 = _970_fa_fog.w * _15868;\n            float tau = _15877 * _15877;\n            if (_970_fa_fog_b.y > 0.0f)\n            {\n                float _15893;\n                if (_15855)\n                {\n                    _15893 = fa_world_pos.y - (_970_fa_fog_c.y * _15851);\n                }\n                else\n                {\n                    bool _15913;\n                    if (_15164)\n                    {\n                        _15913 = gl_FragCoord.x >= _970_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _15913 = _15164;\n                    }\n                    float4 _15914;\n                    if (_15913)\n                    {\n                        _15914 = _970_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _15914 = _970_fa_camera_pos;\n                    }\n                    _15893 = _15914.y;\n                }\n                float _15933 = lerp(_15893, fa_world_pos.y, clamp(_970_fa_fog_b.x / _15856, 0.0f, 1.0f));\n                float _15937 = fa_world_pos.y - _15933;\n                float _15942 = _15933 - _970_fa_fog_b.z;\n                float _15947 = fa_world_pos.y - _970_fa_fog_b.z;\n                bool _15950 = _15942 <= 0.0f;\n                bool _15951 = !_15950;\n                bool _15957;\n                if (_15951)\n                {\n                    _15957 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15957 = _15950;\n                }\n                float _15958;\n                if (_15957)\n                {\n                    _15958 = _970_fa_fog_b.y;\n                }\n                else\n                {\n                    _15958 = _970_fa_fog_b.y * exp(-min(_970_fa_fog_b.w * _15942, 80.0f));\n                }\n                bool _15985;\n                if (_15951)\n                {\n                    _15985 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _15985 = _15950;\n                }\n                float _15986;\n                if (_15985)\n                {\n                    _15986 = _970_fa_fog_b.y * _15942;\n                }\n                else\n                {\n                    _15986 = (_970_fa_fog_b.y * (1.0f - exp(-min(_970_fa_fog_b.w * _15942, 80.0f)))) / _970_fa_fog_b.w;\n                }\n                bool _16011 = _15947 <= 0.0f;\n                bool _16018;\n                if (!_16011)\n                {\n                    _16018 = _970_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _16018 = _16011;\n                }\n                float _16019;\n                if (_16018)\n                {\n                    _16019 = _970_fa_fog_b.y * _15947;\n                }\n                else\n                {\n                    _16019 = (_970_fa_fog_b.y * (1.0f - exp(-min(_970_fa_fog_b.w * _15947, 80.0f)))) / _970_fa_fog_b.w;\n                }\n                float _16046;\n                if (abs(_15937) < 0.001000000047497451305389404296875f)\n                {\n                    _16046 = _15958;\n                }\n                else\n                {\n                    _16046 = (_16019 - _15986) / _15937;\n                }\n                tau += (_15868 * max(_16046, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_970_fa_retro.w > 0.5f)\n            {\n                f = clamp((_15856 - _970_fa_retro_b.x) / max(_970_fa_retro_b.y - _970_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _970_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    float _16094 = fa_tr_blend;\n    float _16097 = max(_16094, min(fa_water_see, 0.980000019073486328125f));\n    fa_tr_blend = _16097;\n    if (_16097 > 0.0f)\n    {\n        float _16103 = 1.0f - fa_tr_blend;\n        result /= _16103.xxx;\n        _16167 *= _16103;\n    }\n    if (_970_fa_retro.x > 0.0f)\n    {\n        float3 param_93 = result;\n        float3 _16120 = fa_retro_depth(param_93);\n        result = _16120;\n    }\n    fa_frag_color = float4(result, _16167);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _677_fa_camera_pos : packoffset(c0);\n    float4 _677_fa_ambient : packoffset(c1);\n    float4 _677_fa_base_color : packoffset(c2);\n    float4 _677_fa_emissive : packoffset(c3);\n    float4 _677_fa_model_emissive : packoffset(c4);\n    float4 _677_fa_pbr : packoffset(c5);\n    float4 _677_fa_maps : packoffset(c6);\n    float4 _677_fa_fog : packoffset(c7);\n    float4 _677_fa_fog_b : packoffset(c8);\n    float4 _677_fa_fog_c : packoffset(c9);\n    float4 _677_fa_counts : packoffset(c10);\n    float4 _677_fa_env_sky : packoffset(c11);\n    float4 _677_fa_env_horizon : packoffset(c12);\n    float4 _677_fa_time : packoffset(c13);\n    float4 _677_fa_cl_vpx : packoffset(c14);\n    float4 _677_fa_cl_vpy : packoffset(c15);\n    float4 _677_fa_cl_vpw : packoffset(c16);\n    float4 _677_fa_cl_fwd : packoffset(c17);\n    float4 _677_fa_cl_grid : packoffset(c18);\n    float4 _677_fa_cl_info : packoffset(c19);\n    float4 _677_fa_layers_a : packoffset(c20);\n    float4 _677_fa_layers_b : packoffset(c21);\n    float4 _677_fa_layers_c : packoffset(c22);\n    float4 _677_fa_layers_d : packoffset(c23);\n    float4 _677_fa_ct_a : packoffset(c24);\n    float4 _677_fa_ct_b : packoffset(c25);\n    float4 _677_fa_ct_vpx : packoffset(c26);\n    float4 _677_fa_ct_vpy : packoffset(c27);\n    float4 _677_fa_ct_vpw : packoffset(c28);\n    float4 _677_fa_ct_fwd : packoffset(c29);\n    float4 _677_fa_tr_a : packoffset(c30);\n    float4 _677_fa_tr_b : packoffset(c31);\n    float4 _677_fa_probe_sh[9] : packoffset(c32);\n    float4 _677_fa_atlas : packoffset(c41);\n    float4 _677_fa_rpa_tile : packoffset(c42);\n    float4 _677_fa_rpa_pos : packoffset(c43);\n    float4 _677_fa_rpa_bx : packoffset(c44);\n    float4 _677_fa_rpa_by : packoffset(c45);\n    float4 _677_fa_rpa_bz : packoffset(c46);\n    float4 _677_fa_rpb_tile : packoffset(c47);\n    float4 _677_fa_rpb_pos : packoffset(c48);\n    float4 _677_fa_rpb_bx : packoffset(c49);\n    float4 _677_fa_rpb_by : packoffset(c50);\n    float4 _677_fa_rpb_bz : packoffset(c51);\n    float4 _677_fa_gi : packoffset(c52);\n    float4 _677_fa_gi_px : packoffset(c53);\n    float4 _677_fa_pv : packoffset(c54);\n    float4 _677_fa_retro : packoffset(c55);\n    float4 _677_fa_retro_b : packoffset(c56);\n    float4 _677_fa_layers_e : packoffset(c57);\n    float4 _677_fa_layers_f : packoffset(c58);\n    float4 _677_fa_leaf_a : packoffset(c59);\n    float4 _677_fa_leaf_b : packoffset(c60);\n    float4 _677_fa_weather : packoffset(c61);\n    float4 _677_fa_weather2 : packoffset(c62);\n    float4 _677_fa_vt[5] : packoffset(c63);\n    float4 _677_fa_weather3 : packoffset(c68);\n    float4 _677_fa_weather4 : packoffset(c69);\n    float4 _677_fa_camera_pos_r : packoffset(c70);\n    float4 _677_fa_stereo_px : packoffset(c71);\n};\n\nTexture2D<float4> height : register(t5);\nSamplerState height_smp : register(s2);\nTexture2D<float4> fa_light_tex : register(t6);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_water_see;\nstatic float3 fa_pv_light;\nstatic float fa_pv_cover;\nstatic float3 fa_pv_info;\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _683;\n    if (_677_fa_retro_b.z > 0.5f)\n    {\n        _683 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _683 = uv;\n    }\n    return _683;\n}\n\nfloat4 fa_vt_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_vt_page(float4 info, float2 uv, int level)\n{\n    float _218;\n    if (info.x < 0.0f)\n    {\n        _218 = (-1.0f) - info.x;\n    }\n    else\n    {\n        _218 = info.x;\n    }\n    int _229 = int(_218);\n    int param = _229 + (level >> 1);\n    float4 _236 = fa_vt_texel(param);\n    float2 _241;\n    if ((level & 1) == 0)\n    {\n        _241 = _236.xy;\n    }\n    else\n    {\n        _241 = _236.zw;\n    }\n    float2 _261 = float2(max((int2(info.yz + 0.5f.xx) >> level.xx), int2(1, 1)));\n    float2 _264 = frac(uv);\n    float2 _279 = min(floor((_264 * _261) * 0.0078125f.xx), ceil(_261 * 0.0078125f.xx) - 1.0f.xx);\n    int _295 = (int(_241.x) + (int(_279.y) * int(_241.y))) + int(_279.x);\n    int param_1 = (_229 + 8) + (_295 >> 2);\n    float4 _304 = fa_vt_texel(param_1);\n    int _307 = _295 & 3;\n    float _311;\n    if (_307 == 0)\n    {\n        _311 = _304.x;\n    }\n    else\n    {\n        float _319;\n        if (_307 == 1)\n        {\n            _319 = _304.y;\n        }\n        else\n        {\n            float _327;\n            if (_307 == 2)\n            {\n                _327 = _304.z;\n            }\n            else\n            {\n                _327 = _304.w;\n            }\n            _319 = _327;\n        }\n        _311 = _319;\n    }\n    float _341 = max(_311 - 1.0f, 0.0f);\n    float _346 = floor(_341 * 0.000244140625f);\n    float _351 = _341 - (_346 * 4096.0f);\n    float _356 = floor(_351 * 0.015625f);\n    int _366 = int(_346);\n    float2 _377 = float2(max((int2(info.yz + 0.5f.xx) >> _366.xx), int2(1, 1)));\n    return float4((((float2(_351 - (_356 * 64.0f), _356) * 136.0f) + 4.0f.xx) + clamp((_264 * _377) - (min(float2(int2(_279 + 0.5f.xx) >> max((_366 - level), 0).xx), ceil(_377 * 0.0078125f.xx) - 1.0f.xx) * 128.0f), (-3.5f).xx, 131.5f.xx)) / info.w.xx, _377 / info.w.xx);\n}\n\nvoid fa_vt_taps(float4 info, float2 uv, float2 dx, float2 dy, float bias, out float4 fine, out float4 coarse, out float weight)\n{\n    float2 _437 = dx * info.yz;\n    float2 _442 = dy * info.yz;\n    float _446 = dot(_437, _437);\n    float _450 = dot(_442, _442);\n    float _472 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375f)) + 1.0f, 0.0f);\n    float _482 = clamp((0.5f * log2(max(max(min(_446, _450), max(_446, _450) * 0.0625f), 9.9999999392252902907785028219223e-09f))) + bias, 0.0f, _472);\n    float _485 = floor(_482);\n    weight = _482 - _485;\n    float4 param = info;\n    float2 param_1 = uv;\n    int param_2 = int(_485);\n    fine = fa_vt_page(param, param_1, param_2);\n    float4 param_3 = info;\n    float2 param_4 = uv;\n    int param_5 = int(min(_485 + 1.0f, _472));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nfloat4 fa_vt_grad(float2 dx, float2 dy, float4 tap, float side)\n{\n    float2 _512 = dx * tap.zw;\n    float2 _517 = dy * tap.zw;\n    float _525 = max(length(_512), length(_517)) * side;\n    float _529;\n    if (_525 > 4.0f)\n    {\n        _529 = 4.0f / _525;\n    }\n    else\n    {\n        _529 = 1.0f;\n    }\n    return float4(_512 * _529, _517 * _529);\n}\n\nfloat4 fa_vt_tint(float4 info, float4 tap, float alpha)\n{\n    float2 _571 = mod((tap.xy * info.w) - 4.0f.xx, 136.0f.xx);\n    float2 _577 = min(_571, 128.0f.xx - _571);\n    float3 _592 = 0.5f.xxx + (cos((float3(0.0f, 0.3300000131130218505859375f, 0.670000016689300537109375f) + (floor(log2(info.y / max(tap.z * info.w, 1.0f)) + 0.5f) * 0.189999997615814208984375f).xxx) * 6.283185482025146484375f) * 0.5f);\n    bool3 _602 = (min(_577.x, _577.y) < 2.0f).xxx;\n    return float4(float3(_602.x ? 0.0f.xxx.x : _592.x, _602.y ? 0.0f.xxx.y : _592.y, _602.z ? 0.0f.xxx.z : _592.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _659 = fa_linear_to_srgb(param);\n        c = _659;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _667 = fa_srgb_to_linear(param_1);\n            c = _667;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    float3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    float3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    float3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float2 _710 = ddx(i.uv);\n    float2 _714 = ddy(i.uv);\n    float4 base_t;\n    [branch]\n    if (_677_fa_vt[0].z > 0.5f)\n    {\n        float4 param = _677_fa_vt[0];\n        float2 param_1 = i.uv;\n        float2 param_2 = _710;\n        float2 param_3 = _714;\n        float param_4 = _677_fa_env_horizon.w;\n        float4 param_5;\n        float4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        float2 param_8 = _710;\n        float2 param_9 = _714;\n        float4 param_10 = param_5;\n        float param_11 = _677_fa_vt[0].w;\n        float4 _756 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        float2 param_12 = _710;\n        float2 param_13 = _714;\n        float4 param_14 = param_6;\n        float param_15 = _677_fa_vt[0].w;\n        float4 _767 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = lerp(fa_tex.SampleGrad(fa_smp, param_5.xy, _756.xy, _756.zw), fa_tex.SampleGrad(fa_smp, param_6.xy, _767.xy, _767.zw), param_7.xxxx);\n        if (_677_fa_vt[0].x < 0.0f)\n        {\n            float4 param_16 = _677_fa_vt[0];\n            float4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = fa_tex.SampleBias(fa_smp, i.uv, _677_fa_env_horizon.w);\n    }\n    float param_19 = _677_fa_maps.w;\n    float param_20 = 1.0f;\n    float3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    float3 _826 = fa_tex_fix(param_21, param_22);\n    float4 _1937 = base_t;\n    _1937.x = _826.x;\n    _1937.y = _826.y;\n    _1937.z = _826.z;\n    base_t = _1937;\n    float4 _841 = (_1937 * _677_fa_base_color) * i.vertex_color;\n    float3 _1869 = i.world_normal;\n    float2 _1892 = 0.0f.xx;\n    if (_677_fa_maps.z > 0.5f)\n    {\n        float2 _863 = ddx(i.uv);\n        float2 _867 = ddy(i.uv);\n        float4 normal_t;\n        [branch]\n        if (_677_fa_vt[1].z > 0.5f)\n        {\n            float4 param_23 = _677_fa_vt[1];\n            float2 param_24 = i.uv;\n            float2 param_25 = _863;\n            float2 param_26 = _867;\n            float param_27 = _677_fa_env_horizon.w;\n            float4 param_28;\n            float4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            float2 param_31 = _863;\n            float2 param_32 = _867;\n            float4 param_33 = param_28;\n            float param_34 = _677_fa_vt[1].w;\n            float4 _906 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            float2 param_35 = _863;\n            float2 param_36 = _867;\n            float4 param_37 = param_29;\n            float param_38 = _677_fa_vt[1].w;\n            float4 _917 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = lerp(fa_normal_tex.SampleGrad(fa_smp, param_28.xy, _906.xy, _906.zw), fa_normal_tex.SampleGrad(fa_smp, param_29.xy, _917.xy, _917.zw), param_30.xxxx);\n            if (_677_fa_vt[1].x < 0.0f)\n            {\n                float4 param_39 = _677_fa_vt[1];\n                float4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = fa_normal_tex.SampleBias(fa_smp, i.uv, _677_fa_env_horizon.w);\n        }\n        float param_42 = _677_fa_maps.w;\n        float param_43 = 16.0f;\n        float3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        float3 _976 = fa_tex_fix(param_44, param_45);\n        float3 m = (_976 * 2.0f) - 1.0f.xxx;\n        bool _983 = _677_fa_layers_f.w > 0.5f;\n        bool _990;\n        if (_983)\n        {\n            _990 = _677_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _990 = _983;\n        }\n        if (_990)\n        {\n            _1892 = m.xy;\n        }\n        else\n        {\n            float3 _999 = m;\n            float2 _1001 = _999.xy * _677_fa_maps.x;\n            float3 _1946 = _999;\n            _1946.x = _1001.x;\n            _1946.y = _1001.y;\n            m = _1946;\n            SurfaceInput param_46 = i;\n            float3 param_47 = _1946;\n            _1869 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    float2 _1015 = ddx(i.uv);\n    float2 _1019 = ddy(i.uv);\n    float4 mrt;\n    [branch]\n    if (_677_fa_vt[2].z > 0.5f)\n    {\n        float4 param_48 = _677_fa_vt[2];\n        float2 param_49 = i.uv;\n        float2 param_50 = _1015;\n        float2 param_51 = _1019;\n        float param_52 = _677_fa_env_horizon.w;\n        float4 param_53;\n        float4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        float2 param_56 = _1015;\n        float2 param_57 = _1019;\n        float4 param_58 = param_53;\n        float param_59 = _677_fa_vt[2].w;\n        float4 _1058 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        float2 param_60 = _1015;\n        float2 param_61 = _1019;\n        float4 param_62 = param_54;\n        float param_63 = _677_fa_vt[2].w;\n        float4 _1069 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = lerp(fa_mr_tex.SampleGrad(fa_smp, param_53.xy, _1058.xy, _1058.zw), fa_mr_tex.SampleGrad(fa_smp, param_54.xy, _1069.xy, _1069.zw), param_55.xxxx);\n        if (_677_fa_vt[2].x < 0.0f)\n        {\n            float4 param_64 = _677_fa_vt[2];\n            float4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _677_fa_env_horizon.w);\n    }\n    float param_67 = _677_fa_maps.w;\n    float param_68 = 64.0f;\n    float3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    float3 _1127 = fa_tex_fix(param_69, param_70);\n    float4 _1950 = mrt;\n    _1950.x = _1127.x;\n    _1950.y = _1127.y;\n    _1950.z = _1127.z;\n    mrt = _1950;\n    float2 _1153 = ddx(i.uv);\n    float2 _1157 = ddy(i.uv);\n    float4 occ_t;\n    [branch]\n    if (_677_fa_vt[3].z > 0.5f)\n    {\n        float4 param_71 = _677_fa_vt[3];\n        float2 param_72 = i.uv;\n        float2 param_73 = _1153;\n        float2 param_74 = _1157;\n        float param_75 = _677_fa_env_horizon.w;\n        float4 param_76;\n        float4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        float2 param_79 = _1153;\n        float2 param_80 = _1157;\n        float4 param_81 = param_76;\n        float param_82 = _677_fa_vt[3].w;\n        float4 _1196 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        float2 param_83 = _1153;\n        float2 param_84 = _1157;\n        float4 param_85 = param_77;\n        float param_86 = _677_fa_vt[3].w;\n        float4 _1207 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = lerp(fa_occlusion_tex.SampleGrad(fa_smp, param_76.xy, _1196.xy, _1196.zw), fa_occlusion_tex.SampleGrad(fa_smp, param_77.xy, _1207.xy, _1207.zw), param_78.xxxx);\n        if (_677_fa_vt[3].x < 0.0f)\n        {\n            float4 param_87 = _677_fa_vt[3];\n            float4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _677_fa_env_horizon.w);\n    }\n    float param_90 = _677_fa_maps.w;\n    float param_91 = 256.0f;\n    float3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    float3 _1267 = fa_tex_fix(param_92, param_93);\n    float2 _1279 = ddx(i.uv);\n    float2 _1283 = ddy(i.uv);\n    float4 emissive_t;\n    [branch]\n    if (_677_fa_vt[4].z > 0.5f)\n    {\n        float4 param_94 = _677_fa_vt[4];\n        float2 param_95 = i.uv;\n        float2 param_96 = _1279;\n        float2 param_97 = _1283;\n        float param_98 = _677_fa_env_horizon.w;\n        float4 param_99;\n        float4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        float2 param_102 = _1279;\n        float2 param_103 = _1283;\n        float4 param_104 = param_99;\n        float param_105 = _677_fa_vt[4].w;\n        float4 _1322 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        float2 param_106 = _1279;\n        float2 param_107 = _1283;\n        float4 param_108 = param_100;\n        float param_109 = _677_fa_vt[4].w;\n        float4 _1333 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = lerp(fa_emissive_tex.SampleGrad(fa_smp, param_99.xy, _1322.xy, _1322.zw), fa_emissive_tex.SampleGrad(fa_smp, param_100.xy, _1333.xy, _1333.zw), param_101.xxxx);\n        if (_677_fa_vt[4].x < 0.0f)\n        {\n            float4 param_110 = _677_fa_vt[4];\n            float4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = fa_emissive_tex.SampleBias(fa_smp, i.uv, _677_fa_env_horizon.w);\n    }\n    if (_677_fa_retro_b.w > 0.0f)\n    {\n        emissive_t = 1.0f.xxxx;\n    }\n    float param_113 = _677_fa_maps.w;\n    float param_114 = 4.0f;\n    float3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    float3 _1403 = fa_tex_fix(param_115, param_116);\n    float _1874 = _677_fa_layers_a.x;\n    float _1875 = _677_fa_layers_a.y;\n    float _1878 = _677_fa_layers_a.z;\n    float _1877 = _677_fa_layers_b.w;\n    float _1880 = _677_fa_layers_c.x;\n    if (_677_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_677_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _1874 *= _1267.y;\n            _1875 *= _1267.z;\n            _1877 *= occ_t.w;\n        }\n        if (_677_fa_layers_c.z > 1.5f)\n        {\n            _1878 *= mrt.x;\n            _1880 *= mrt.w;\n        }\n    }\n    Surface _1919 = { _841.xyz, _841.w, _1869, clamp(_677_fa_pbr.x * _1127.z, 0.0f, 1.0f), clamp(_677_fa_pbr.y * _1127.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_677_fa_maps.y * (_1267.x - 1.0f)), _677_fa_emissive.xyz + (_677_fa_model_emissive.xyz * _1403), _1874, _1875, _677_fa_layers_b.xyz, _1877, _1878, _677_fa_layers_a.w, _1880, _677_fa_layers_c.y, _677_fa_layers_d.xyz, _677_fa_tr_a.x, _677_fa_tr_a.y, _677_fa_tr_b.xyz, _677_fa_tr_a.z, _677_fa_layers_e.x, _677_fa_layers_e.y, _677_fa_layers_e.z, _677_fa_layers_f.xyz, _677_fa_layers_e.w, _1892 };\n    return _1919;\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= lerp(0.5f, 1.0f, height.Sample(height_smp, i.uv).x);\n}\n\nvoid frag_main()\n{\n    fa_water_see = 0.0f;\n    fa_pv_light = 0.0f.xxx;\n    fa_pv_cover = 0.0f;\n    fa_pv_info = 0.0f.xxx;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _1740 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1740 = -_1740;\n    }\n    float2 param = fa_uv;\n    float2 _1571 = fa_retro_uv(param);\n    bool _1579 = _677_fa_stereo_px.x > 0.0f;\n    bool _1587;\n    if (_1579)\n    {\n        _1587 = gl_FragCoord.x >= _677_fa_stereo_px.x;\n    }\n    else\n    {\n        _1587 = _1579;\n    }\n    float4 _1588;\n    if (_1587)\n    {\n        _1588 = _677_fa_camera_pos_r;\n    }\n    else\n    {\n        _1588 = _677_fa_camera_pos;\n    }\n    float3 _1601 = normalize(_1588.xyz - fa_world_pos);\n    SurfaceInput _1753 = { fa_world_pos, _1740, fa_world_tangent, _1571, fa_vertex_color, _1601, gl_FrontFacing };\n    SurfaceInput param_1 = _1753;\n    SurfaceInput _1761 = { fa_world_pos, _1740, fa_world_tangent, _1571, fa_vertex_color, _1601, gl_FrontFacing };\n    SurfaceInput param_2 = _1761;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _1616 = normalize(param_3.normal);\n    float3 _1631 = normalize(float3(dot(fa_pre_r0, _1616), dot(fa_pre_r1, _1616), dot(fa_pre_r2, _1616)));\n    float _1643 = _1631.z;\n    float2 e = _1631.xy / ((abs(_1631.x) + abs(_1631.y)) + abs(_1643)).xx;\n    if (_1643 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _1686 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _1693;\n    if (_1686)\n    {\n        _1693 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _1693 = _1686;\n    }\n    if (_1693)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_677",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_677",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_677",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_677",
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
