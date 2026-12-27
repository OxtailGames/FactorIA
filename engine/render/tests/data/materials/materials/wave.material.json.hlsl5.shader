{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "63db66cfe57b492c0bf0870334b6f25602d52114be882351142736c01e755dbd",
  "slang": "hlsl5",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _67_fa_view_proj : packoffset(c0);\n    row_major float4x4 _67_fa_light_vp : packoffset(c4);\n    float4 _67_fa_uv_scale : packoffset(c8);\n    float4 _67_fa_time : packoffset(c9);\n    float4 _67_fa_lm_so : packoffset(c10);\n    float4 _67_fa_retro : packoffset(c11);\n    float4 _67_fa_weather : packoffset(c12);\n    float4 _67_fa_weather2 : packoffset(c13);\n    float4 _67_fa_wind_a : packoffset(c14);\n    float4 _67_fa_wind_b : packoffset(c15);\n    row_major float4x4 _67_fa_view_proj_r : packoffset(c16);\n    float4 _67_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _202_speed : packoffset(c0);\n    float _202_fa_pad0 : packoffset(c0.y);\n    float _202_fa_pad1 : packoffset(c0.z);\n    float _202_fa_pad2 : packoffset(c0.w);\n};\n\n\nstatic float4 gl_Position;\nstatic float gl_ClipDistance[1];\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float4 fa_inst_m2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\nstatic float3 fa_lm;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_Position : SV_Position;\n    float gl_ClipDistance0 : SV_ClipDistance0;\n};\n\nstatic float3 fa_inst_tint;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _492 = { mul(float4(position, 1.0f), model).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * _67_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _492;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (_67_fa_time.x * _202_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _76 = _67_fa_stereo.x > 0.5f;\n    bool _86;\n    if (_76)\n    {\n        _86 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _86 = _76;\n    }\n    float4x4 _88;\n    if (_86)\n    {\n        _88 = _67_fa_view_proj_r;\n    }\n    else\n    {\n        _88 = _67_fa_view_proj;\n    }\n    return _88;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _105 = _67_fa_retro.x > 0.0f;\n    bool _112;\n    if (_105)\n    {\n        _112 = p.w > 0.0f;\n    }\n    else\n    {\n        _112 = _105;\n    }\n    if (_112)\n    {\n        float2 _125 = float2(_67_fa_retro.x * _67_fa_retro.y, _67_fa_retro.x) * 0.5f;\n        float4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        float2 _141 = (floor(((_126.xy / _129.xx) * _125) + 0.5f.xx) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _153;\n    if (_67_fa_retro.z > 0.5f)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _325 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float2 _496 = _325.uv;\n    VertexData param_6 = _325;\n    vertex(param_6);\n    _496 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _354 = mul(float4(param_6.world_pos, 1.0f), fa_view_proj_eye());\n    float4 clip = _354;\n    float4 param_7 = _354;\n    float4 _357 = fa_retro_snap(param_7);\n    clip = _357;\n    float2 param_8 = _496;\n    float4 param_9 = _357;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    float inside = 1.0f;\n    if (_67_fa_stereo.x > 0.5f)\n    {\n        float _376 = ((gl_InstanceIndex & 1) != 0) ? 1.0f : (-1.0f);\n        float4 _518 = clip;\n        inside = _518.w + (_376 * _518.x);\n        _518.x = (0.5f * _518.x) + ((0.5f * _376) * _518.w);\n        clip = _518;\n    }\n    gl_ClipDistance[0] = inside;\n    gl_Position = clip;\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = 0.0f.xxx;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.gl_ClipDistance0.x = gl_ClipDistance[0];\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_lm = fa_lm;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    float3 direction;\n    float3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    float3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    float3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    float3 t;\n    float3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    float3 ht;\n    float hair_shift;\n    float hair_shift2;\n    float3 hair_color2;\n    float hair_wrap;\n};\n\nstatic const float _5427[63] = { 1.0f, 1.0f, 1.0f, 0.4790000021457672119140625f, 0.11699999868869781494140625f, 0.01200000010430812835693359375f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.578000009059906005859375f, 0.19300000369548797607421875f, 0.0350000001490116119384765625f, 0.0030000000260770320892333984375f, 0.0f, 0.0f, 1.0f, 1.0f, 1.0f, 0.6740000247955322265625f, 0.3459999859333038330078125f, 0.1319999992847442626953125f, 0.032999999821186065673828125f, 0.0040000001899898052215576171875f, 0.0f, 0.971000015735626220703125f, 0.954999983310699462890625f, 0.828999996185302734375f, 0.63999998569488525390625f, 0.42599999904632568359375f, 0.24500000476837158203125f, 0.115000002086162567138671875f, 0.037000000476837158203125f, 0.0030000000260770320892333984375f, 0.7469999790191650390625f, 0.737999975681304931640625f, 0.670000016689300537109375f, 0.563000023365020751953125f, 0.4309999942779541015625f, 0.3039999902248382568359375f, 0.1940000057220458984375f, 0.1019999980926513671875f, 0.0309999994933605194091796875f, 0.614000022411346435546875f, 0.609000027179718017578125f, 0.566999971866607666015625f, 0.499000012874603271484375f, 0.412000000476837158203125f, 0.32400000095367431640625f, 0.240999996662139892578125f, 0.162000000476837158203125f, 0.087999999523162841796875f, 0.538999974727630615234375f, 0.535000026226043701171875f, 0.505999982357025146484375f, 0.4569999873638153076171875f, 0.393999993801116943359375f, 0.328999996185302734375f, 0.2660000026226043701171875f, 0.203999996185302734375f, 0.14200000464916229248046875f };\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _741_fa_camera_pos : packoffset(c0);\n    float4 _741_fa_ambient : packoffset(c1);\n    float4 _741_fa_base_color : packoffset(c2);\n    float4 _741_fa_emissive : packoffset(c3);\n    float4 _741_fa_model_emissive : packoffset(c4);\n    float4 _741_fa_pbr : packoffset(c5);\n    float4 _741_fa_maps : packoffset(c6);\n    float4 _741_fa_fog : packoffset(c7);\n    float4 _741_fa_fog_b : packoffset(c8);\n    float4 _741_fa_fog_c : packoffset(c9);\n    float4 _741_fa_counts : packoffset(c10);\n    float4 _741_fa_env_sky : packoffset(c11);\n    float4 _741_fa_env_horizon : packoffset(c12);\n    float4 _741_fa_time : packoffset(c13);\n    float4 _741_fa_cl_vpx : packoffset(c14);\n    float4 _741_fa_cl_vpy : packoffset(c15);\n    float4 _741_fa_cl_vpw : packoffset(c16);\n    float4 _741_fa_cl_fwd : packoffset(c17);\n    float4 _741_fa_cl_grid : packoffset(c18);\n    float4 _741_fa_cl_info : packoffset(c19);\n    float4 _741_fa_layers_a : packoffset(c20);\n    float4 _741_fa_layers_b : packoffset(c21);\n    float4 _741_fa_layers_c : packoffset(c22);\n    float4 _741_fa_layers_d : packoffset(c23);\n    float4 _741_fa_ct_a : packoffset(c24);\n    float4 _741_fa_ct_b : packoffset(c25);\n    float4 _741_fa_ct_vpx : packoffset(c26);\n    float4 _741_fa_ct_vpy : packoffset(c27);\n    float4 _741_fa_ct_vpw : packoffset(c28);\n    float4 _741_fa_ct_fwd : packoffset(c29);\n    float4 _741_fa_tr_a : packoffset(c30);\n    float4 _741_fa_tr_b : packoffset(c31);\n    float4 _741_fa_probe_sh[9] : packoffset(c32);\n    float4 _741_fa_atlas : packoffset(c41);\n    float4 _741_fa_rpa_tile : packoffset(c42);\n    float4 _741_fa_rpa_pos : packoffset(c43);\n    float4 _741_fa_rpa_bx : packoffset(c44);\n    float4 _741_fa_rpa_by : packoffset(c45);\n    float4 _741_fa_rpa_bz : packoffset(c46);\n    float4 _741_fa_rpb_tile : packoffset(c47);\n    float4 _741_fa_rpb_pos : packoffset(c48);\n    float4 _741_fa_rpb_bx : packoffset(c49);\n    float4 _741_fa_rpb_by : packoffset(c50);\n    float4 _741_fa_rpb_bz : packoffset(c51);\n    float4 _741_fa_gi : packoffset(c52);\n    float4 _741_fa_gi_px : packoffset(c53);\n    float4 _741_fa_retro : packoffset(c54);\n    float4 _741_fa_retro_b : packoffset(c55);\n    float4 _741_fa_layers_e : packoffset(c56);\n    float4 _741_fa_layers_f : packoffset(c57);\n    float4 _741_fa_leaf_a : packoffset(c58);\n    float4 _741_fa_leaf_b : packoffset(c59);\n    float4 _741_fa_weather : packoffset(c60);\n    float4 _741_fa_weather2 : packoffset(c61);\n    float4 _741_fa_weather3 : packoffset(c62);\n    float4 _741_fa_weather4 : packoffset(c63);\n    float4 _741_fa_camera_pos_r : packoffset(c64);\n    float4 _741_fa_stereo_px : packoffset(c65);\n};\n\ncbuffer fa_shadows : register(b7)\n{\n    row_major float4x4 _2435_fa_shadow_mat[4] : packoffset(c0);\n    float4 _2435_fa_shadow_rect[4] : packoffset(c16);\n    float4 _2435_fa_shadow_info[4] : packoffset(c20);\n    float4 _2435_fa_shadow_split : packoffset(c24);\n    float4 _2435_fa_shadow_cfg : packoffset(c25);\n    float4 _2435_fa_shadow_bias : packoffset(c26);\n    float4 _2435_fa_shadow_eye : packoffset(c27);\n    float4 _2435_fa_shadow_fwd : packoffset(c28);\n    float4 _2435_fa_shadow_lcfg : packoffset(c29);\n};\n\nTexture2D<float4> fa_light_tex : register(t7);\nSamplerState fa_shadow_smp : register(s1);\nTexture2D<float4> fa_light_atlas : register(t8);\nSamplerState fa_env_smp : register(s10);\nTexture2D<float4> fa_decal_tex : register(t10);\nTexture2D<float4> fa_shadow_tex : register(t1);\nTexture2D<float4> fa_screen_tex : register(t11);\nTexture2D<float4> fa_probe_atlas : register(t6);\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t2);\nTexture2D<float4> fa_mr_tex : register(t3);\nTexture2D<float4> fa_occlusion_tex : register(t4);\nTexture2D<float4> fa_emissive_tex : register(t5);\nTexture2D<float4> fa_lightmap : register(t9);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_lm;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float4 fa_frag_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float3 fa_lm : TEXCOORD5;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n};\n\nstatic float fa_rt_slope;\nstatic float3 fa_rt_tint;\nstatic int2 fa_rt_tap_px;\nstatic int2 fa_rt_many_px;\nstatic float fa_rt_many_err;\nstatic float fa_footprint;\nstatic float3 fa_light_tint;\nstatic bool fa_light_is_area;\nstatic int fa_cl_ndir;\nstatic int fa_cl_slot;\nstatic int fa_cl_local;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nuint2 spvTextureSize(Texture2D<float4> Tex, uint Level, out uint Param)\n{\n    uint2 ret;\n    Tex.GetDimensions(Level, ret.x, ret.y, Param);\n    return ret;\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _8620;\n    if (_741_fa_retro_b.z > 0.5f)\n    {\n        _8620 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8620 = uv;\n    }\n    return _8620;\n}\n\nfloat4 fa_light_texel(int t)\n{\n    return fa_light_tex.Load(int3(int2(t & 1023, t >> 10), 0));\n}\n\nfloat4 fa_cluster_texel(float3 world_pos)\n{\n    bool _1699 = _741_fa_cl_info.x < 0.0f;\n    bool _1706;\n    if (!_1699)\n    {\n        _1706 = _741_fa_cl_info.w < 1.0f;\n    }\n    else\n    {\n        _1706 = _1699;\n    }\n    bool _1714;\n    if (!_1706)\n    {\n        _1714 = _741_fa_cl_grid.x < 1.0f;\n    }\n    else\n    {\n        _1714 = _1706;\n    }\n    bool _1721;\n    if (!_1714)\n    {\n        _1721 = _741_fa_cl_grid.y < 1.0f;\n    }\n    else\n    {\n        _1721 = _1714;\n    }\n    bool _1728;\n    if (!_1721)\n    {\n        _1728 = _741_fa_cl_info.y < 1.0f;\n    }\n    else\n    {\n        _1728 = _1721;\n    }\n    if (_1728)\n    {\n        return 0.0f.xxxx;\n    }\n    float4 _1738 = float4(world_pos, 1.0f);\n    float _1744 = dot(_741_fa_cl_vpw, _1738);\n    if (!(_1744 > 9.9999999747524270787835121154785e-07f))\n    {\n        return 0.0f.xxxx;\n    }\n    float2 _1766 = float2(dot(_741_fa_cl_vpx, _1738), dot(_741_fa_cl_vpy, _1738)) / _1744.xx;\n    int _1770 = int(_741_fa_cl_grid.x);\n    int _1774 = int(_741_fa_cl_grid.y);\n    int param = (int(_741_fa_cl_info.x) + (((clamp(int(floor(log2(max(dot(_741_fa_cl_fwd.xyz, world_pos) + _741_fa_cl_fwd.w, _741_fa_cl_grid.w) / _741_fa_cl_grid.w) * _741_fa_cl_grid.z)), 0, int(_741_fa_cl_info.y) - 1) * _1774) + clamp(int(floor(((_1766.y * 0.5f) + 0.5f) * _741_fa_cl_grid.y)), 0, _1774 - 1)) * _1770)) + clamp(int(floor(((_1766.x * 0.5f) + 0.5f) * _741_fa_cl_grid.x)), 0, _1770 - 1);\n    return fa_light_texel(param);\n}\n\nint2 fa_cluster_lookup(float3 world_pos)\n{\n    float3 param = world_pos;\n    float4 _1850 = fa_cluster_texel(param);\n    return int2(int(_1850.x), int(_1850.y));\n}\n\nvoid fa_cluster_begin(float3 world_pos)\n{\n    float _7373 = dot(_741_fa_ct_fwd.xyz, world_pos) + _741_fa_ct_fwd.w;\n    float _7376 = fwidth(_7373);\n    bool _7379 = _741_fa_ct_b.y > 0.5f;\n    bool _7386;\n    if (!_7379)\n    {\n        _7386 = _741_fa_ct_b.w > 0.5f;\n    }\n    else\n    {\n        _7386 = _7379;\n    }\n    if (_7386)\n    {\n        fa_rt_slope = min(1.5f * _7376, 0.100000001490116119384765625f * _7373);\n    }\n    fa_cl_ndir = int(_741_fa_cl_info.z);\n    float3 param = world_pos;\n    int2 _7401 = fa_cluster_lookup(param);\n    fa_cl_slot = _7401.x;\n    fa_cl_local = _7401.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _8604 = fa_linear_to_srgb(param);\n        c = _8604;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _8612 = fa_srgb_to_linear(param_1);\n            c = _8612;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _625;\n    if (i.front_facing)\n    {\n        _625 = i.world_normal;\n    }\n    else\n    {\n        _625 = -i.world_normal;\n    }\n    float3 _649 = normalize(i.world_tangent.xyz - (_625 * dot(_625, i.world_tangent.xyz)));\n    float3 _676 = normalize(((_649 * m.x) + ((cross(_625, _649) * i.world_tangent.w) * m.y)) + (_625 * m.z));\n    float3 _679;\n    if (i.front_facing)\n    {\n        _679 = _676;\n    }\n    else\n    {\n        _679 = -_676;\n    }\n    return _679;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w);\n    float param = _741_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _8766 = fa_tex_fix(param_2, param_3);\n    float4 _12237 = base_t;\n    _12237.x = _8766.x;\n    _12237.y = _8766.y;\n    _12237.z = _8766.z;\n    base_t = _12237;\n    float4 _8780 = (_12237 * _741_fa_base_color) * i.vertex_color;\n    float3 _11952 = i.world_normal;\n    float2 _11975 = 0.0f.xx;\n    if (_741_fa_maps.z > 0.5f)\n    {\n        float param_4 = _741_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _8815 = fa_tex_fix(param_6, param_7);\n        float3 m = (_8815 * 2.0f) - 1.0f.xxx;\n        bool _8822 = _741_fa_layers_f.w > 0.5f;\n        bool _8829;\n        if (_8822)\n        {\n            _8829 = _741_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _8829 = _8822;\n        }\n        if (_8829)\n        {\n            _11975 = m.xy;\n        }\n        else\n        {\n            float3 _8838 = m;\n            float2 _8840 = _8838.xy * _741_fa_maps.x;\n            float3 _12245 = _8838;\n            _12245.x = _8840.x;\n            _12245.y = _8840.y;\n            m = _12245;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _12245;\n            _11952 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w);\n    float param_10 = _741_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _8870 = fa_tex_fix(param_12, param_13);\n    float4 _12248 = mrt;\n    _12248.x = _8870.x;\n    _12248.y = _8870.y;\n    _12248.z = _8870.z;\n    mrt = _12248;\n    float4 _8900 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w);\n    float param_14 = _741_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _8900.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _8911 = fa_tex_fix(param_16, param_17);\n    float param_18 = _741_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _741_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _8943 = fa_tex_fix(param_20, param_21);\n    float _11957 = _741_fa_layers_a.x;\n    float _11958 = _741_fa_layers_a.y;\n    float _11961 = _741_fa_layers_a.z;\n    float _11960 = _741_fa_layers_b.w;\n    float _11963 = _741_fa_layers_c.x;\n    if (_741_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_741_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _11957 *= _8911.y;\n            _11958 *= _8911.z;\n            _11960 *= _8900.w;\n        }\n        if (_741_fa_layers_c.z > 1.5f)\n        {\n            _11961 *= mrt.x;\n            _11963 *= mrt.w;\n        }\n    }\n    Surface _12002 = { _8780.xyz, _8780.w, _11952, clamp(_741_fa_pbr.x * _8870.z, 0.0f, 1.0f), clamp(_741_fa_pbr.y * _8870.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_741_fa_maps.y * (_8911.x - 1.0f)), _741_fa_emissive.xyz + (_741_fa_model_emissive.xyz * _8943), _11957, _11958, _741_fa_layers_b.xyz, _11960, _11961, _741_fa_layers_a.w, _11963, _741_fa_layers_c.y, _741_fa_layers_d.xyz, _741_fa_tr_a.x, _741_fa_tr_a.y, _741_fa_tr_b.xyz, _741_fa_tr_a.z, _741_fa_layers_e.x, _741_fa_layers_e.y, _741_fa_layers_e.z, _741_fa_layers_f.xyz, _741_fa_layers_e.w, _11975 };\n    return _12002;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nfloat4 fa_decal_tile(float4 rect, float2 uv, float2 atlas, float2 ddx, float2 ddy)\n{\n    float2 _1930 = rect.zw - rect.xy;\n    float2 _1934 = _1930 * atlas;\n    float2 _1938 = ddx * _1934;\n    float2 _1942 = ddy * _1934;\n    return fa_decal_tex.SampleLevel(fa_env_smp, rect.xy + (clamp(uv, 0.0f.xx, 1.0f.xx) * _1930), clamp(0.5f * log2(max(max(dot(_1938, _1938), dot(_1942, _1942)), 9.9999999392252902907785028219223e-09f)), 0.0f, 3.0f));\n}\n\nfloat3 fa_dc_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_dc_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nvoid fa_apply_decals(float3 world_pos, float3 geo_normal, inout float3 albedo, inout float3 normal)\n{\n    bool _1975 = _741_fa_counts.y < 0.5f;\n    bool _1982;\n    if (!_1975)\n    {\n        _1982 = _741_fa_counts.w < 0.5f;\n    }\n    else\n    {\n        _1982 = _1975;\n    }\n    if (_1982)\n    {\n        return;\n    }\n    float3 _1988 = ddx(world_pos);\n    float3 _1991 = ddy(world_pos);\n    float3 param = world_pos;\n    float4 _1995 = fa_cluster_texel(param);\n    int _1999 = int(_1995.w);\n    if (_1999 < 1)\n    {\n        return;\n    }\n    int _2009 = int(_741_fa_counts.y + 0.5f);\n    int param_1 = _2009;\n    float4 _2013 = fa_light_texel(param_1);\n    float2 _2016 = _2013.yz;\n    int _2020 = int(_2013.w);\n    int param_2 = _2009 + 1;\n    float4 _2025 = fa_light_texel(param_2);\n    float _2026 = _2025.x;\n    int _2032 = int(_741_fa_counts.w + 0.5f) - 1;\n    int _2036 = int(_1995.z);\n    float3 _2301;\n    for (int k = 0; k < _1999; k++)\n    {\n        int _2049 = _2036 + k;\n        int param_3 = _2020 + (_2049 >> 2);\n        int _2066 = (_2009 + 2) + (int(fa_light_texel(param_3)[_2049 & 3]) * 7);\n        int param_4 = _2066 + 6;\n        float4 _2071 = fa_light_texel(param_4);\n        if (((int(_2071.w + 0.5f) >> _2032) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2066;\n        float4 _2086 = fa_light_texel(param_5);\n        int param_6 = _2066 + 1;\n        float4 _2091 = fa_light_texel(param_6);\n        int param_7 = _2066 + 2;\n        float4 _2096 = fa_light_texel(param_7);\n        float3 _2099 = _2086.xyz;\n        float _2104 = dot(_2099, world_pos) + _2086.w;\n        float3 _2106 = _2091.xyz;\n        float _2111 = dot(_2106, world_pos) + _2091.w;\n        float3 _2113 = _2096.xyz;\n        float _2118 = dot(_2113, world_pos) + _2096.w;\n        bool _2123 = abs(_2104) > 0.5f;\n        bool _2131;\n        if (!_2123)\n        {\n            _2131 = abs(_2111) > 0.5f;\n        }\n        else\n        {\n            _2131 = _2123;\n        }\n        bool _2139;\n        if (!_2131)\n        {\n            _2139 = abs(_2118) > 0.5f;\n        }\n        else\n        {\n            _2139 = _2131;\n        }\n        if (_2139)\n        {\n            continue;\n        }\n        float _2154 = clamp(dot(geo_normal, normalize(_2113)) * _2071.z, 0.0f, 1.0f);\n        if (_2154 <= 0.0f)\n        {\n            continue;\n        }\n        float _2174 = (clamp((0.5f - abs(_2118)) * 10.0f, 0.0f, 1.0f) * _2154) * _2071.x;\n        float2 _2182 = float2(_2104 + 0.5f, 0.5f - _2111);\n        float2 _2192 = float2(dot(_2099, _1988), dot(_2106, _1988));\n        float2 _2202 = float2(dot(_2099, _1991), dot(_2106, _1991));\n        int param_8 = _2066 + 5;\n        float4 _2207 = fa_light_texel(param_8);\n        int param_9 = _2066 + 3;\n        float4 _2212 = fa_light_texel(param_9);\n        int param_10 = _2066 + 4;\n        float4 _2217 = fa_light_texel(param_10);\n        float tex_a = 1.0f;\n        float3 col = _2207.xyz;\n        bool _2227 = _2212.z > _2212.x;\n        if (_2227)\n        {\n            float4 param_11 = _2212;\n            float2 param_12 = _2182;\n            float2 param_13 = _2016;\n            float2 param_14 = _2192;\n            float2 param_15 = _2202;\n            float4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2026 > 0.5f) && (_2026 < 1.5f))\n            {\n                float3 param_16 = tx.xyz;\n                float3 _2253 = fa_dc_to_linear(param_16);\n                float4 _12053 = tx;\n                _12053.x = _2253.x;\n                _12053.y = _2253.y;\n                _12053.z = _2253.z;\n                tx = _12053;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = lerp(albedo, col, clamp((_2174 * tex_a) * _2207.w, 0.0f, 1.0f).xxx);\n        if (_2217.z > _2217.x)\n        {\n            float4 param_17 = _2217;\n            float2 param_18 = _2182;\n            float2 param_19 = _2016;\n            float2 param_20 = _2192;\n            float2 param_21 = _2202;\n            float4 _2297 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2026 > 1.5f)\n            {\n                float3 param_22 = _2297.xyz;\n                float3 _2307 = fa_dc_to_srgb(param_22);\n                _2301 = _2307;\n            }\n            else\n            {\n                _2301 = _2297.xyz;\n            }\n            float3 _2316 = (_2301 * 2.0f) - 1.0f.xxx;\n            float2 _2321 = _2316.xy * _2071.y;\n            float3 _2343 = (normalize(_2099) * _2321.x) + (normalize(_2106) * _2321.y);\n            float3 _2346 = normalize(normal);\n            normal = normalize(lerp(_2346, normalize((_2346 * max(_2316.z, 0.0500000007450580596923828125f)) + (_2343 - (_2346 * dot(_2346, _2343)))), clamp(_2174 * (_2227 ? tex_a : 1.0f), 0.0f, 1.0f).xxx));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, int2 org)\n{\n    bool _9272 = ix < org.x;\n    bool _9281;\n    if (!_9272)\n    {\n        _9281 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9281 = _9272;\n    }\n    bool _9289;\n    if (!_9281)\n    {\n        _9289 = iz < org.y;\n    }\n    else\n    {\n        _9289 = _9281;\n    }\n    bool _9298;\n    if (!_9289)\n    {\n        _9298 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9298 = _9289;\n    }\n    if (_9298)\n    {\n        return 0.0f;\n    }\n    int _9308 = ((ix & 31) * 32) + (iz & 31);\n    int _9313 = base + (_9308 >> 2);\n    float4 _9324 = fa_light_tex.Load(int3(int2(_9313 & 1023, _9313 >> 10), 0));\n    int _9327 = _9308 & 3;\n    float _9331;\n    if (_9327 == 0)\n    {\n        _9331 = _9324.x;\n    }\n    else\n    {\n        float _9339;\n        if (_9327 == 1)\n        {\n            _9339 = _9324.y;\n        }\n        else\n        {\n            float _9347;\n            if (_9327 == 2)\n            {\n                _9347 = _9324.z;\n            }\n            else\n            {\n                _9347 = _9324.w;\n            }\n            _9339 = _9347;\n        }\n        _9331 = _9339;\n    }\n    return float(y < (_9331 - 0.0500000007450580596923828125f));\n}\n\nfloat fa_shelter(float3 geo_n)\n{\n    if (_741_fa_weather3.x < 0.0f)\n    {\n        return 0.0f;\n    }\n    float3 _9377 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125f);\n    float2 _9382 = _9377.xz - 0.5f.xx;\n    float2 _9385 = floor(_9382);\n    float2 _9389 = _9382 - _9385;\n    int _9393 = int(_9385.x);\n    int _9397 = int(_9385.y);\n    int _9401 = int(_741_fa_weather3.x);\n    int2 _9409 = int2(int(_741_fa_weather3.y), int(_741_fa_weather3.z));\n    int param = _9393;\n    int param_1 = _9397;\n    float _9417 = _9377.y;\n    float param_2 = _9417;\n    int param_3 = _9401;\n    int2 param_4 = _9409;\n    int _9425 = _9393 + 1;\n    int param_5 = _9425;\n    int param_6 = _9397;\n    float param_7 = _9417;\n    int param_8 = _9401;\n    int2 param_9 = _9409;\n    int _9439 = _9397 + 1;\n    int param_10 = _9393;\n    int param_11 = _9439;\n    float param_12 = _9417;\n    int param_13 = _9401;\n    int2 param_14 = _9409;\n    int param_15 = _9425;\n    int param_16 = _9439;\n    float param_17 = _9417;\n    int param_18 = _9401;\n    int2 param_19 = _9409;\n    float _9469 = _9389.x;\n    return smoothstep(0.25f, 0.75f, lerp(lerp(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9469), lerp(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9469), _9389.y));\n}\n\nfloat2 fa_weather_origin()\n{\n    return _741_fa_weather4.xy;\n}\n\nfloat fa_hash21(float2 p)\n{\n    float3 _9059 = frac(p.xyx * 0.103100001811981201171875f);\n    float3 _9069 = _9059 + dot(_9059, _9059.yzx + 33.3300018310546875f.xxx).xxx;\n    return frac((_9069.x + _9069.y) * _9069.z);\n}\n\nfloat fa_vnoise(float2 p, float period)\n{\n    float2 _9083 = floor(p);\n    float2 _9086 = frac(p);\n    float2 _9094 = (_9086 * _9086) * (3.0f.xx - (_9086 * 2.0f));\n    float2 _9099 = mod(_9083, period.xx);\n    float2 _9106 = mod(_9083 + 1.0f.xx, period.xx);\n    float2 param = _9099;\n    float2 param_1 = float2(_9106.x, _9099.y);\n    float _9118 = _9094.x;\n    float2 param_2 = float2(_9099.x, _9106.y);\n    float2 param_3 = _9106;\n    return lerp(lerp(fa_hash21(param), fa_hash21(param_1), _9118), lerp(fa_hash21(param_2), fa_hash21(param_3), _9118), _9094.y);\n}\n\nfloat2 fa_ripples(float2 xz, float rain, float footprint)\n{\n    float _9161 = 1.0f - smoothstep(0.022500000894069671630859375f, 0.04500000178813934326171875f, footprint * 3.0f);\n    if (_9161 <= 0.0f)\n    {\n        return 0.0f.xx;\n    }\n    float2 _9169 = xz * 3.0f;\n    float2 _9175 = mod(floor(_9169), 3840.0f.xx);\n    float2 param = _9175 + 71.0f.xx;\n    if (fa_hash21(param) > (0.300000011920928955078125f + (0.699999988079071044921875f * rain)))\n    {\n        return 0.0f.xx;\n    }\n    float2 _9193 = frac(_9169) - 0.5f.xx;\n    float2 param_1 = _9175 + 3.0f.xx;\n    float2 param_2 = _9175 + 29.0f.xx;\n    float2 _9211 = _9193 - ((float2(fa_hash21(param_1), fa_hash21(param_2)) - 0.5f.xx) * 0.300000011920928955078125f);\n    float2 param_3 = _9175 + 17.0f.xx;\n    float _9223 = frac((_741_fa_time.x * 0.75f) + fa_hash21(param_3));\n    float _9226 = length(_9211);\n    float _9231 = _9226 - (_9223 * 0.3499999940395355224609375f);\n    return (_9211 / max(_9226, 9.9999997473787516355514526367188e-05f).xx) * ((sin(_9231 * 70.0f) * (((1.0f - _9223) * (1.0f - smoothstep(0.0f, 0.14000000059604644775390625f, abs(_9231)))) * smoothstep(0.0f, 0.1500000059604644775390625f, 0.5f - max(abs(_9193.x), abs(_9193.y))))) * _9161);\n}\n\nvoid fa_apply_weather(inout Surface s, float3 geo_n)\n{\n    float _9485 = clamp(_741_fa_weather.x, 0.0f, 1.0f);\n    float wet = _9485;\n    float _9489 = clamp(_741_fa_weather.y, 0.0f, 1.0f);\n    float snow = _9489;\n    float _9493 = clamp(_741_fa_weather.w, 0.0f, 1.0f);\n    float pud = _9493;\n    if (((_9485 <= 0.0f) && (_9489 <= 0.0f)) && (_9493 <= 0.0f))\n    {\n        return;\n    }\n    float3 param = geo_n;\n    float _9511 = 1.0f - fa_shelter(param);\n    float _9513 = wet;\n    float _9514 = _9513 * _9511;\n    wet = _9514;\n    float _9516 = snow;\n    float _9517 = _9516 * _9511;\n    snow = _9517;\n    float _9519 = pud;\n    float _9520 = _9519 * _9511;\n    pud = _9520;\n    if (((_9514 <= 0.0f) && (_9517 <= 0.0f)) && (_9520 <= 0.0f))\n    {\n        return;\n    }\n    float3 _9535 = s.normal;\n    float _9539 = snow * smoothstep(0.3499999940395355224609375f, 0.75f, normalize(_9535).y);\n    float _9542 = s.metallic;\n    float _9544 = 1.0f - clamp(_9542, 0.0f, 1.0f);\n    float _9548 = 1.0f - _9539;\n    float _9549 = wet * _9548;\n    s.albedo *= (1.0f - ((0.4000000059604644775390625f * _9549) * _9544));\n    s.roughness = lerp(s.roughness, min(s.roughness, 0.25f), _9549);\n    float _9572 = (0.300000011920928955078125f * _9549) * _9544;\n    if (_9572 > s.clearcoat)\n    {\n        s.clearcoat = _9572;\n        s.clearcoat_roughness = 0.100000001490116119384765625f;\n    }\n    float _9585;\n    if (pud > 0.0f)\n    {\n        _9585 = smoothstep(0.930000007152557373046875f, 0.98500001430511474609375f, geo_n.y);\n    }\n    else\n    {\n        _9585 = 0.0f;\n    }\n    if (_9585 > 0.0f)\n    {\n        float2 _9603 = fa_world_pos.xz + fa_weather_origin();\n        float2 param_1 = _9603 * 0.4000000059604644775390625f;\n        float param_2 = 512.0f;\n        float2 param_3 = (_9603 * 1.2999999523162841796875f) + 7.099999904632568359375f.xx;\n        float param_4 = 1664.0f;\n        float _9636 = (smoothstep(0.0f, 0.07999999821186065673828125f, (pud * 0.5f) - smoothstep(0.25f, 0.75f, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375f) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375f))) * _9585) * _9548;\n        if (_9636 > 0.0f)\n        {\n            float3 n = lerp(s.normal, float3(0.0f, 1.0f, 0.0f), _9636.xxx);\n            float _9651 = clamp(_741_fa_weather2.x, 0.0f, 1.0f);\n            if (_9651 > 0.0f)\n            {\n                float2 param_5 = _9603;\n                float param_6 = _9651;\n                float param_7 = fa_footprint;\n                float2 _9663 = fa_ripples(param_5, param_6, param_7);\n                n += (float3(_9663.x, 0.0f, _9663.y) * _9636);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0f - (0.449999988079071044921875f * _9636));\n            s.metallic *= (1.0f - _9636);\n            s.roughness = lerp(s.roughness, 0.0199999995529651641845703125f, _9636);\n            s.clearcoat_roughness = lerp(s.clearcoat_roughness, 0.02999999932944774627685546875f, _9636);\n            s.clearcoat = max(s.clearcoat, _9636);\n        }\n    }\n    s.albedo = lerp(s.albedo, ((_741_fa_retro.z > 0.5f) ? 0.85000002384185791015625f : 0.920000016689300537109375f).xxx, (_9539 * 0.949999988079071044921875f).xxx);\n    s.metallic *= _9548;\n    s.roughness = lerp(s.roughness, 0.89999997615814208984375f, _9539);\n    s.clearcoat *= _9548;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5353 = min(sqrt(max(rough - 0.100000001490116119384765625f, 0.0f) * 1.111111164093017578125f) * 6.0f, 5.999000072479248046875f);\n    float _5361 = min(sqrt(clamp(ndv, 0.0f, 1.0f)) * 8.0f, 7.999000072479248046875f);\n    int _5364 = int(_5353);\n    int _5367 = int(_5361);\n    float _5377 = _5361 - float(_5367);\n    int _5431 = (_5364 * 9) + _5367;\n    int _5451 = ((_5364 + 1) * 9) + _5367;\n    return lerp(lerp(_5427[_5431], _5427[_5431 + 1], _5377), lerp(_5427[_5451], _5427[_5451 + 1], _5377), _5353 - float(_5364));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, float3 n, float3 v, float metallic, float roughness, inout float3 f0)\n{\n    bool _11861 = false;\n    float _11862 = 1.0f;\n    float _11863 = 1.0f;\n    float _11864 = 1.0f;\n    float _11865 = 0.0f;\n    float _11866 = 0.0f;\n    float _11867 = 0.0f;\n    float _11868 = 0.0f;\n    float _11870 = 1.0f;\n    bool _11871 = false;\n    float3 _11872 = 0.0f.xxx;\n    float _11873 = 1.0f;\n    float _11874 = 1.0f;\n    float _11875 = 1.0f;\n    float _11876 = 0.0f;\n    float _11877 = 0.0f;\n    float3 _11878 = float3(1.0f, 0.0f, 0.0f);\n    float3 _11879 = float3(0.0f, 0.0f, 1.0f);\n    float _11880 = 1.0f;\n    float _11881 = 1.0f;\n    bool _11882 = false;\n    float _11883 = 0.0f;\n    float3 _11884 = float3(1.0f, 0.0f, 0.0f);\n    float _11885 = 0.0f;\n    float _11886 = 0.0f;\n    float3 _11887 = 1.0f.xxx;\n    float _11888 = 0.0f;\n    float _5511 = clamp(s.specular, 0.0f, 1.0f);\n    float _5515 = clamp(s.ior, 1.0f, 3.0f);\n    bool _5520 = (_5511 != 1.0f) || (_5515 != 1.5f);\n    bool _5529;\n    if (!_5520)\n    {\n        _5529 = any(bool3(s.specular_color.x != 1.0f.xxx.x, s.specular_color.y != 1.0f.xxx.y, s.specular_color.z != 1.0f.xxx.z));\n    }\n    else\n    {\n        _5529 = _5520;\n    }\n    if (_5529)\n    {\n        float _5537 = (_5515 - 1.0f) / (_5515 + 1.0f);\n        f0 = lerp(min((_5537 * _5537).xxx * max(s.specular_color, 0.0f.xxx), 1.0f.xxx) * _5511, s.albedo, metallic.xxx);\n        _11862 = lerp(_5511, 1.0f, metallic);\n        _11861 = true;\n    }\n    float _5564 = clamp(s.clearcoat, 0.0f, 1.0f);\n    if (_5564 > 0.0f)\n    {\n        float _5572 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125f, 1.0f);\n        _11865 = _5564;\n        _11866 = _5572;\n        float _5579 = _5572 * _5572;\n        _11867 = _5579;\n        _11868 = _5579 * _5579;\n        float _5591 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05f);\n        _11870 = _5591;\n        _11863 = 1.0f - (_5564 * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - _5591, 0.0f, 1.0f), 5.0f))));\n        _11861 = true;\n    }\n    float3 _5610 = max(s.sheen_color, 0.0f.xxx);\n    float _5619 = max(_5610.x, max(_5610.y, _5610.z));\n    if (_5619 > 0.0f)\n    {\n        float _5627 = clamp(s.sheen_roughness, 0.100000001490116119384765625f, 1.0f);\n        _11871 = true;\n        _11872 = _5610;\n        _11873 = _5627;\n        _11874 = _5627 * _5627;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n        float param_1 = _5627;\n        float _5644 = fa_sheen_albedo(param, param_1);\n        _11876 = _5644;\n        _11875 = 1.0f - min(_5619 * _5644, 1.0f);\n        _11861 = true;\n    }\n    _11864 = _11863 * _11875;\n    float _5663 = clamp(s.anisotropy, -1.0f, 1.0f);\n    if (_5663 != 0.0f)\n    {\n        float3 _5678 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t = _5678;\n        if (dot(_5678, _5678) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5690 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t = cross(float3(_5690.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5690.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5690.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5694 = t;\n        float3 _5695 = normalize(_5694);\n        t = _5695;\n        float3 _5720 = normalize((_5695 * cos(s.anisotropy_rotation)) + ((cross(n, _5695) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f)) * sin(s.anisotropy_rotation)));\n        _11878 = _5720;\n        _11879 = cross(n, _5720);\n        float _5730 = roughness * roughness;\n        float _5736 = lerp(_5730, 1.0f, _5663 * _5663);\n        bool _5738 = _5663 > 0.0f;\n        _11880 = _5738 ? _5736 : _5730;\n        _11881 = _5738 ? _5730 : _5736;\n        _11877 = _5663;\n        _11861 = true;\n    }\n    float _5755 = clamp(s.hair, 0.0f, 1.0f);\n    if (_5755 > 0.0f)\n    {\n        float3 _5770 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        float3 t_1 = _5770;\n        if (dot(_5770, _5770) < 9.9999999392252902907785028219223e-09f)\n        {\n            bool3 _5781 = (abs(n.y) < 0.9900000095367431640625f).xxx;\n            t_1 = cross(float3(_5781.x ? float3(0.0f, 1.0f, 0.0f).x : float3(1.0f, 0.0f, 0.0f).x, _5781.y ? float3(0.0f, 1.0f, 0.0f).y : float3(1.0f, 0.0f, 0.0f).y, _5781.z ? float3(0.0f, 1.0f, 0.0f).z : float3(1.0f, 0.0f, 0.0f).z), n);\n        }\n        float3 _5785 = t_1;\n        float3 _5786 = normalize(_5785);\n        t_1 = _5786;\n        float3 _5795 = cross(n, _5786) * ((i.world_tangent.w < 0.0f) ? (-1.0f) : 1.0f);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07f)\n        {\n            _11884 = normalize((t_1 * s.hair_flow.x) + (_5795 * s.hair_flow.y));\n        }\n        else\n        {\n            _11884 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5795 * sin(s.anisotropy_rotation)));\n        }\n        _11882 = true;\n        _11883 = _5755;\n        _11885 = clamp(s.hair_shift, -1.0f, 1.0f);\n        _11886 = clamp(s.hair_secondary_shift, -1.0f, 1.0f);\n        _11887 = clamp(s.hair_secondary_color, 0.0f.xxx, 4.0f.xxx);\n        _11888 = clamp(s.hair_wrap, 0.0f, 1.0f) * _5755;\n        _11861 = true;\n    }\n    FaLayers _11917 = { _11861, _11862, _11863, _11864, _11865, _11866, _11867, _11868, i.world_normal, _11870, _11871, _11872, _11873, _11874, _11875, _11876, _11877, _11878, _11879, _11880, _11881, _11882, _11883, _11884, _11885, _11886, _11887, _11888 };\n    return _11917;\n}\n\nfloat2 fa_atlas_size()\n{\n    uint _4567_dummy_parameter;\n    return float2(int2(spvTextureSize(fa_probe_atlas, uint(0), _4567_dummy_parameter)));\n}\n\nfloat3 fa_probe_sh_coef(float2 origin, float res, int k)\n{\n    float3 v = fa_probe_atlas.SampleLevel(fa_env_smp, (origin + float2(float(k) + 0.5f, res + 2.5f)) / fa_atlas_size(), 0.0f).xyz;\n    if (_741_fa_atlas.y > 0.5f)\n    {\n        v = ((v * 255.0f) - 128.0f.xxx) * 0.03149606287479400634765625f;\n    }\n    return v;\n}\n\nfloat3 fa_sh_eval(float3 c[9], float3 n)\n{\n    float3 _4508 = max((((c[0] * 0.2820948064327239990234375f) + (((c[1] * (0.3257350027561187744140625f * n.y)) + (c[2] * (0.3257350027561187744140625f * n.z))) + (c[3] * (0.3257350027561187744140625f * n.x)))) + (((c[4] * ((0.2731371223926544189453125f * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125f * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f))))) + ((c[7] * ((0.2731371223926544189453125f * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y))))), 0.0f.xxx);\n    return _4508;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0f + (3.0f * clamp(_741_fa_weather.z, 0.0f, 1.0f));\n}\n\nfloat3 fa_ambient_light(float3 n)\n{\n    float _5164 = (1.0f - _741_fa_rpa_tile.w) - _741_fa_rpb_tile.w;\n    float3 amb = 0.0f.xxx;\n    bool _5169 = _741_fa_env_sky.w > 0.5f;\n    float3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = 0.0f.xxx;\n    }\n    if (_5164 > 0.0005000000237487256526947021484375f)\n    {\n        if (_5169)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                float2 param = _741_fa_atlas.zw;\n                float param_1 = 128.0f;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5164;\n            }\n        }\n        else\n        {\n            amb = _741_fa_ambient.xyz * _5164;\n        }\n    }\n    bool _5220 = _741_fa_rpa_tile.w > 0.0f;\n    if (_5220)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            float2 param_3 = _741_fa_rpa_tile.xy;\n            float param_4 = _741_fa_rpa_tile.z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * _741_fa_rpa_tile.w);\n        }\n    }\n    bool _5251 = _741_fa_rpb_tile.w > 0.0f;\n    if (_5251)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            float2 param_6 = _741_fa_rpb_tile.xy;\n            float param_7 = _741_fa_rpb_tile.z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * _741_fa_rpb_tile.w);\n        }\n    }\n    if ((_5169 || _5220) || _5251)\n    {\n        float3 param_9[9] = c;\n        float3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nfloat4 fa_gi_fetch(float2 texel)\n{\n    return fa_probe_atlas.SampleLevel(fa_env_smp, texel / fa_atlas_size(), 0.0f);\n}\n\nfloat2 fa_oct_encode(float3 d)\n{\n    float3 _4528 = d / max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13f).xxx;\n    float _4531 = _4528.x;\n    float _4533 = _4528.z;\n    float2 e = float2(_4531, _4533);\n    if (_4528.y < 0.0f)\n    {\n        e = float2((1.0f - abs(_4533)) * ((_4531 < 0.0f) ? (-1.0f) : 1.0f), (1.0f - abs(_4531)) * ((_4533 < 0.0f) ? (-1.0f) : 1.0f));\n    }\n    return e;\n}\n\nfloat3 fa_gi_grid(int rec, float3 n, float3 v, out float cover)\n{\n    cover = 0.0f;\n    int param = rec;\n    float4 _9752 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    float4 _9757 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    float4 _9762 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    float4 _9767 = fa_light_texel(param_3);\n    bool _9770 = _9767.z < 0.5f;\n    bool _9778;\n    if (!_9770)\n    {\n        _9778 = fa_atlas_size().y < 1155.0f;\n    }\n    else\n    {\n        _9778 = _9770;\n    }\n    if (_9778)\n    {\n        return 0.0f.xxx;\n    }\n    float _9785 = max(_9752.w, 9.9999997473787516355514526367188e-05f);\n    float3 _9788 = _9757.xyz;\n    float3 _9792 = _9752.xyz;\n    float3 _9796 = (fa_world_pos - _9792) / _9785.xxx;\n    float3 _9805 = min(_9796 + 0.5f.xxx, (_9788 - 0.5f.xxx) - _9796);\n    float _9814 = min(_9805.x, min(_9805.y, _9805.z));\n    if (!(_9814 > 0.0f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _9829 = _9788 - 1.0f.xxx;\n    float3 _9830 = clamp(_9796, 0.0f.xxx, _9829);\n    float3 _9838 = min(floor(_9830), max(_9788 - 2.0f.xxx, 0.0f.xxx));\n    float3 _9842 = _9830 - _9838;\n    float3 _9853 = fa_world_pos + (((n * 0.800000011920928955078125f) + (v * 0.20000000298023223876953125f)) * (0.20000000298023223876953125f * _9785));\n    int _9858 = int(_9762.y + 0.5f);\n    float _9863 = 0.3257350027561187744140625f * n.y;\n    float _9867 = 0.3257350027561187744140625f * n.z;\n    float _9871 = 0.3257350027561187744140625f * n.x;\n    float _9878 = (0.2731371223926544189453125f * n.x) * n.y;\n    float _9885 = (0.2731371223926544189453125f * n.y) * n.z;\n    float _9894 = 0.078847892582416534423828125f * (((3.0f * n.z) * n.z) - 1.0f);\n    float _9901 = (0.2731371223926544189453125f * n.x) * n.z;\n    float _9914 = 0.13656856119632720947265625f * ((n.x * n.x) - (n.y * n.y));\n    float3 acc = 0.0f.xxx;\n    float wsum = 0.0f;\n    int _9921 = 8 + int(_9767.w);\n    float _9948;\n    float _9961;\n    float _9975;\n    for (int k = 0; k < _9921; k++)\n    {\n        float _9934 = float(k & 1);\n        float _9938 = float((k >> 1) & 1);\n        float _9942 = float((k >> 2) & 1);\n        if (_9934 > 0.5f)\n        {\n            _9948 = _9842.x;\n        }\n        else\n        {\n            _9948 = 1.0f - _9842.x;\n        }\n        if (_9938 > 0.5f)\n        {\n            _9961 = _9842.y;\n        }\n        else\n        {\n            _9961 = 1.0f - _9842.y;\n        }\n        if (_9942 > 0.5f)\n        {\n            _9975 = _9842.z;\n        }\n        else\n        {\n            _9975 = 1.0f - _9842.z;\n        }\n        float _9985 = (_9948 * _9961) * _9975;\n        if (!(_9985 > 0.0f))\n        {\n            continue;\n        }\n        float3 _9998 = min(_9838 + float3(_9934, _9938, _9942), _9829);\n        int _10018 = int(((_9762.x + _9998.x) + (_9757.x * (_9998.y + (_9757.y * _9998.z)))) + 0.5f);\n        float2 _10033 = float2(float(_10018 % _9858) * 10.0f, 1024.0f + (float(_10018 / _9858) * 11.0f));\n        float2 param_4 = _10033 + float2(9.5f, 10.5f);\n        float4 _10041 = fa_gi_fetch(param_4);\n        bool _10044 = _10041.y < 0.5f;\n        bool _10053;\n        if (!_10044)\n        {\n            _10053 = _10041.x > _9767.y;\n        }\n        else\n        {\n            _10053 = _10044;\n        }\n        if (_10053)\n        {\n            continue;\n        }\n        float3 _10065 = _9853 - (_9792 + (_9998 * _9785));\n        float _10068 = length(_10065);\n        float3 _10074 = _10065 / max(_10068, 9.9999997473787516355514526367188e-05f).xxx;\n        float _10084 = max(9.9999997473787516355514526367188e-05f, (dot(-_10074, n) + 1.0f) * 0.5f);\n        float w = _9985 * (_10084 * _10084);\n        float3 param_5 = _10074;\n        float2 param_6 = (_10033 + 1.0f.xx) + (((fa_oct_encode(param_5) * 0.5f) + 0.5f.xx) * 8.0f);\n        float4 _10103 = fa_gi_fetch(param_6);\n        float _10110 = _10068 / max(_9762.z, 9.9999997473787516355514526367188e-05f);\n        float _10113 = _10103.x;\n        if (_10110 > _10113)\n        {\n            float _10126 = max(_10103.y - (_10113 * _10113), 0.0f);\n            float _10131 = _10110 - _10113;\n            float _10140 = _10126 / max(_10126 + (_10131 * _10131), 9.9999999600419720025001879548654e-13f);\n            w *= ((_10140 * _10140) * _10140);\n        }\n        if (!(w > 0.0f))\n        {\n            continue;\n        }\n        float2 param_7 = _10033 + float2(0.5f, 10.5f);\n        float2 param_8 = _10033 + float2(1.5f, 10.5f);\n        float2 param_9 = _10033 + float2(2.5f, 10.5f);\n        float2 param_10 = _10033 + float2(3.5f, 10.5f);\n        float2 param_11 = _10033 + float2(4.5f, 10.5f);\n        float2 param_12 = _10033 + float2(5.5f, 10.5f);\n        float2 param_13 = _10033 + float2(6.5f, 10.5f);\n        float2 param_14 = _10033 + float2(7.5f, 10.5f);\n        float2 param_15 = _10033 + float2(8.5f, 10.5f);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375f) + (fa_gi_fetch(param_8).xyz * _9863)) + (fa_gi_fetch(param_9).xyz * _9867)) + (fa_gi_fetch(param_10).xyz * _9871)) + (fa_gi_fetch(param_11).xyz * _9878)) + (fa_gi_fetch(param_12).xyz * _9885)) + (fa_gi_fetch(param_13).xyz * _9894)) + (fa_gi_fetch(param_14).xyz * _9901)) + (fa_gi_fetch(param_15).xyz * _9914)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06f))\n    {\n        return 0.0f.xxx;\n    }\n    cover = smoothstep(0.0f, 1.0f, clamp(_9814 * 2.0f, 0.0f, 1.0f)) * smoothstep(0.0f, 0.0199999995529651641845703125f, wsum);\n    float _10264;\n    if (_741_fa_gi.z > 0.5f)\n    {\n        _10264 = _9767.x;\n    }\n    else\n    {\n        _10264 = 1.0f;\n    }\n    return max(acc / wsum.xxx, 0.0f.xxx) * (_9762.w * _10264);\n}\n\nfloat3 fa_gi_light(float3 n, inout float left)\n{\n    left = 1.0f;\n    float3 acc = 0.0f.xxx;\n    bool _10285 = _741_fa_stereo_px.x > 0.0f;\n    bool _10293;\n    if (_10285)\n    {\n        _10293 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _10293 = _10285;\n    }\n    float4 _10294;\n    if (_10293)\n    {\n        _10294 = _741_fa_camera_pos_r;\n    }\n    else\n    {\n        _10294 = _741_fa_camera_pos;\n    }\n    float3 _10306 = normalize(_10294.xyz - fa_world_pos);\n    int _10311 = int(_741_fa_gi.x + 0.5f);\n    int _10316 = int(_741_fa_gi.y + 0.5f);\n    float param_3;\n    for (int k = 0; (k < _10316) && (k < 8); k++)\n    {\n        int param = _10311 + (4 * k);\n        float3 param_1 = n;\n        float3 param_2 = _10306;\n        float3 _10341 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10346 = param_3 * left;\n        acc += (_10341 * _10346);\n        left -= _10346;\n        if (left < 0.001000000047497451305389404296875f)\n        {\n            left = 0.0f;\n            break;\n        }\n    }\n    return acc;\n}\n\nfloat3 fa_realtime_or_ambient(float3 n)\n{\n    float3 gi = 0.0f.xxx;\n    float left = 1.0f;\n    if (_741_fa_gi.y > 0.5f)\n    {\n        float3 param = n;\n        float param_1;\n        float3 _10375 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10375;\n    }\n    if (left <= 0.0f)\n    {\n        return gi;\n    }\n    float3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nfloat3 fa_indirect_diffuse(float3 n)\n{\n    if (fa_lm.z > 0.5f)\n    {\n        return fa_lightmap.SampleLevel(fa_env_smp, fa_lm.xy, 0.0f).xyz;\n    }\n    if (_741_fa_gi_px.x > 0.5f)\n    {\n        float4 _10417 = float4(fa_world_pos, 1.0f);\n        float2 _10436 = float2(dot(_741_fa_ct_vpx, _10417), dot(_741_fa_ct_vpy, _10417)) / max(dot(_741_fa_ct_vpw, _10417), 9.9999997473787516355514526367188e-05f).xx;\n        float _10445;\n        if (_741_fa_ct_a.y > 0.5f)\n        {\n            _10445 = (_10436.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _10445 = 0.5f - (_10436.y * 0.5f);\n        }\n        return fa_lightmap.Load(int3(clamp(int2(float2((_10436.x * 0.5f) + 0.5f, _10445) * _741_fa_ct_a.zw), int2(0, 0), int2(_741_fa_ct_a.zw) - int2(1, 1)), 0)).xyz;\n    }\n    if (_741_fa_probe_sh[0].w > 0.0f)\n    {\n        float3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = _741_fa_probe_sh[k].xyz;\n        }\n        float3 param = n;\n        float3 param_1[9] = c;\n        float3 param_2 = n;\n        return lerp(fa_ambient_light(param), fa_sh_eval(param_1, param_2), clamp(_741_fa_probe_sh[0].w, 0.0f, 1.0f).xxx);\n    }\n    float3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(_741_fa_cl_info.x) + int(_741_fa_cl_info.w)) + ((slot + n) >> 2);\n    float4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((_741_fa_ambient.w > 4.5f) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5f;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7343;\n    if (fa_lm.z > 0.5f)\n    {\n        _7343 = 0.0f;\n    }\n    else\n    {\n        _7343 = 1.0f - clamp(_741_fa_probe_sh[0].w, 0.0f, 1.0f);\n    }\n    bool _7354 = _7343 < 1.0f;\n    bool _7360;\n    if (_7354)\n    {\n        int param = li;\n        _7360 = fa_light_baked(param);\n    }\n    else\n    {\n        _7360 = _7354;\n    }\n    return _7360 ? _7343 : 1.0f;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat3 fa_leaf_shadow_normal(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    float3 _7581 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    float3 _7587;\n    if (fa_light_type(param_2) < 0.5f)\n    {\n        _7587 = normalize(_7581);\n    }\n    else\n    {\n        _7587 = normalize(_7581 - world_pos);\n    }\n    float3 _7602;\n    if (dot(gn, _7587) < 0.0f)\n    {\n        _7602 = -gn;\n    }\n    else\n    {\n        _7602 = gn;\n    }\n    return _7602;\n}\n\nfloat4 fa_atlas_fetch(float2 texel)\n{\n    uint _809_dummy_parameter;\n    return fa_light_atlas.SampleLevel(fa_env_smp, texel / float2(int2(spvTextureSize(fa_light_atlas, uint(0), _809_dummy_parameter))), 0.0f);\n}\n\nfloat3 fa_cookie_sample(float2 tile_origin, float2 uv)\n{\n    float2 param = (tile_origin + 1.0f.xx) + (clamp(uv, 0.0f.xx, 1.0f.xx) * 254.0f);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat3 fa_area_point(float3 c, float3 axis, float3 ru, float3 uu, float hx, float hy, float shape, float3 p, float3 r)\n{\n    bool _927 = dot(r, r) > 0.5f;\n    if (shape > 1.5f)\n    {\n        float3 _940 = (c - (ru * hx)) - p;\n        float3 _946 = ru * (2.0f * hx);\n        float _952 = max(dot(_946, _946), 9.9999999392252902907785028219223e-09f);\n        float _956 = dot(_940, _946);\n        float t = clamp((-_956) / _952, 0.0f, 1.0f);\n        if (_927)\n        {\n            float _971 = dot(r, _946);\n            float _977 = _952 - (_971 * _971);\n            if (abs(_977) > (9.9999997473787516355514526367188e-06f * _952))\n            {\n                t = clamp(((dot(r, _940) * _971) - _956) / _977, 0.0f, 1.0f);\n            }\n        }\n        return (p + _940) + (_946 * t);\n    }\n    float3 q = p;\n    float _1009 = dot(r, axis);\n    bool _1017;\n    if (_927)\n    {\n        _1017 = abs(_1009) > 9.9999997473787516355514526367188e-05f;\n    }\n    else\n    {\n        _1017 = _927;\n    }\n    if (_1017)\n    {\n        float _1027 = dot(c - p, axis) / _1009;\n        if (_1027 > 0.0f)\n        {\n            q = p + (r * _1027);\n        }\n    }\n    float3 _1040 = q - c;\n    float2 xy = float2(dot(_1040, ru), dot(_1040, uu));\n    if (shape > 0.5f)\n    {\n        float _1055 = length(xy);\n        if (_1055 > hx)\n        {\n            xy *= (hx / _1055);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, float2(-hx, -hy), float2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(float3 d)\n{\n    float3 _691 = abs(d);\n    float _693 = _691.x;\n    float _695 = _691.y;\n    bool _696 = _693 >= _695;\n    bool _704;\n    if (_696)\n    {\n        _704 = _693 >= _691.z;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    int _705;\n    if (_704)\n    {\n        _705 = (d.x > 0.0f) ? 0 : 1;\n    }\n    else\n    {\n        int _718;\n        if (_695 >= _691.z)\n        {\n            _718 = (d.y > 0.0f) ? 2 : 3;\n        }\n        else\n        {\n            _718 = (d.z > 0.0f) ? 4 : 5;\n        }\n        _705 = _718;\n    }\n    return _705;\n}\n\nvoid fa_cube_face_basis(int f, out float3 fwd, out float3 up)\n{\n    if (f == 0)\n    {\n        fwd = float3(1.0f, 0.0f, 0.0f);\n        up = float3(0.0f, 1.0f, 0.0f);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = float3(-1.0f, 0.0f, 0.0f);\n            up = float3(0.0f, 1.0f, 0.0f);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = float3(0.0f, 1.0f, 0.0f);\n                up = float3(0.0f, 0.0f, 1.0f);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = float3(0.0f, -1.0f, 0.0f);\n                    up = float3(0.0f, 0.0f, -1.0f);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = float3(0.0f, 0.0f, 1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                    else\n                    {\n                        fwd = float3(0.0f, 0.0f, -1.0f);\n                        up = float3(0.0f, 1.0f, 0.0f);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(float2 tile_origin, float3 d, float3 axis, float3 right, float3 up)\n{\n    float _847 = dot(d, right);\n    float _851 = dot(d, up);\n    float _862;\n    if (((_847 * _847) + (_851 * _851)) > 1.0000000133514319600180897396058e-10f)\n    {\n        _862 = atan2(_851, _847) * 0.15915493667125701904296875f;\n    }\n    else\n    {\n        _862 = 0.0f;\n    }\n    float2 param = tile_origin + float2(1.0f + ((_862 - floor(_862)) * 64.0f), 1.0f + (acos(clamp(dot(d, axis), -1.0f, 1.0f)) * 10.18591594696044921875f));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, float3 world_pos, float3 n)\n{\n    int param = li;\n    int _1093 = fa_light_base(param);\n    bool _1097 = _741_fa_ambient.w > 4.5f;\n    int param_1 = _1093;\n    float4 _1101 = fa_light_texel(param_1);\n    int param_2 = _1093 + 1;\n    float4 _1106 = fa_light_texel(param_2);\n    float _1109 = _1106.w;\n    float atten = 1.0f;\n    float dist = 0.0f;\n    fa_light_tint = 1.0f.xxx;\n    bool _1119 = _1097 && (_1109 > 2.5f);\n    fa_light_is_area = _1119;\n    bool _1121 = _1109 < 0.5f;\n    float3 l;\n    if (_1121)\n    {\n        l = normalize(_1101.xyz);\n        if (_1097)\n        {\n            int param_3 = _1093 + 6;\n            float4 _1135 = fa_light_texel(param_3);\n            if (_1135.z > 0.5f)\n            {\n                int param_4 = _1093 + 4;\n                float4 _1145 = fa_light_texel(param_4);\n                int param_5 = _1093 + 5;\n                float4 _1150 = fa_light_texel(param_5);\n                float2 param_6 = _1135.xy;\n                float2 param_7 = frac(float2(dot(world_pos, _1145.xyz) * _1145.w, (-dot(world_pos, _1150.xyz)) * _1150.w) + 0.5f.xx);\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        float3 _1180 = _1101.xyz;\n        float3 _1182 = _1180 - world_pos;\n        float3 to_light = _1182;\n        float _1185 = length(_1182);\n        float reach = _1185;\n        bool front = true;\n        if (_1119)\n        {\n            int param_8 = _1093 + 7;\n            reach = max(_1185 - fa_light_texel(param_8).w, 0.0f);\n            int param_9 = _1093 + 4;\n            float4 _1209 = fa_light_texel(param_9);\n            int param_10 = _1093 + 5;\n            float4 _1214 = fa_light_texel(param_10);\n            int param_11 = _1093 + 6;\n            float4 _1219 = fa_light_texel(param_11);\n            float _1220 = _1219.w;\n            int param_12 = _1093 + 2;\n            float3 _1227 = normalize(fa_light_texel(param_12).xyz);\n            bool _1229 = _1220 > 1.5f;\n            bool _1237;\n            if (!_1229)\n            {\n                _1237 = dot(_1227, to_light) < 0.0f;\n            }\n            else\n            {\n                _1237 = _1229;\n            }\n            front = _1237;\n            float3 r = 0.0f.xxx;\n            bool _1244 = _741_fa_stereo_px.x > 0.0f;\n            bool _1255;\n            if (_1244)\n            {\n                _1255 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n            }\n            else\n            {\n                _1255 = _1244;\n            }\n            float4 _1256;\n            if (_1255)\n            {\n                _1256 = _741_fa_camera_pos_r;\n            }\n            else\n            {\n                _1256 = _741_fa_camera_pos;\n            }\n            float3 _1269 = _1256.xyz - world_pos;\n            bool _1273 = dot(n, n) > 0.5f;\n            bool _1281;\n            if (_1273)\n            {\n                _1281 = dot(_1269, _1269) > 9.9999999600419720025001879548654e-13f;\n            }\n            else\n            {\n                _1281 = _1273;\n            }\n            if (_1281)\n            {\n                r = reflect(-normalize(_1269), normalize(n));\n            }\n            float3 param_13 = _1180;\n            float3 param_14 = _1227;\n            float3 param_15 = _1209.xyz;\n            float3 param_16 = _1214.xyz;\n            float param_17 = _1209.w;\n            float param_18 = _1214.w;\n            float param_19 = _1220;\n            float3 param_20 = world_pos;\n            float3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1317 = length(to_light);\n        dist = _1317;\n        l = to_light / max(_1317, 9.9999997473787516355514526367188e-05f).xxx;\n        float _1331 = reach / max(_1101.w, 0.001000000047497451305389404296875f);\n        float _1337 = clamp(1.0f - (_1331 * _1331), 0.0f, 1.0f);\n        float _1339;\n        if (front)\n        {\n            _1339 = _1337 * _1337;\n        }\n        else\n        {\n            _1339 = 0.0f;\n        }\n        atten = _1339;\n        bool _1350 = _1109 < 2.5f;\n        if ((_1109 > 1.5f) && _1350)\n        {\n            int param_22 = _1093 + 2;\n            float4 _1358 = fa_light_texel(param_22);\n            float _1368 = _1358.w;\n            int param_23 = _1093 + 3;\n            float4 _1373 = fa_light_texel(param_23);\n            float _1374 = _1373.x;\n            float cos_inner = _1374;\n            if (_1374 > 1.5f)\n            {\n                cos_inner = lerp(_1368, 1.0f, 0.25f);\n            }\n            atten *= smoothstep(_1368, cos_inner, dot(-l, normalize(_1358.xyz)));\n        }\n        if (_1097 && (_1109 < 1.5f))\n        {\n            int param_24 = _1093 + 6;\n            float4 _1398 = fa_light_texel(param_24);\n            if (_1398.z > 0.5f)\n            {\n                float3 _1406 = -to_light;\n                int param_25 = _1093 + 4;\n                int param_26 = _1093 + 5;\n                float3 _1420 = fa_light_texel(param_25).xyz;\n                float3 _1424 = fa_light_texel(param_26).xyz;\n                float3 _1433 = float3(dot(_1406, _1420), dot(_1406, _1424), dot(_1406, cross(_1420, _1424)));\n                float3 param_27 = _1433;\n                int _1437 = fa_cube_face(param_27);\n                int param_28 = _1437;\n                float3 param_29;\n                float3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                float2 _1464 = float2(dot(_1433, cross(param_29, param_30)), dot(_1433, param_30)) / max(dot(_1433, param_29), 9.9999997473787516355514526367188e-05f).xx;\n                int _1468 = _1437 / 3;\n                float2 param_31 = _1398.xy + (float2(float(_1437 - (_1468 * 3)), float(_1468)) * 256.0f);\n                float2 param_32 = float2(0.5f + (0.5f * _1464.x), 0.5f - (0.5f * _1464.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1093 + 7;\n            float4 _1498 = fa_light_texel(param_33);\n            if (_1498.z > 0.5f)\n            {\n                int param_34 = _1093 + 2;\n                int param_35 = _1093 + 4;\n                int param_36 = _1093 + 5;\n                float2 param_37 = _1498.xy;\n                float3 param_38 = -l;\n                float3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                float3 param_40 = fa_light_texel(param_35).xyz;\n                float3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1097 && _1350)\n            {\n                int param_42 = _1093 + 6;\n                float4 _1545 = fa_light_texel(param_42);\n                int param_43 = _1093 + 7;\n                float4 _1550 = fa_light_texel(param_43);\n                bool _1553 = _1545.z > 0.5f;\n                bool _1560;\n                if (!_1553)\n                {\n                    _1560 = _1550.z > 0.5f;\n                }\n                else\n                {\n                    _1560 = _1553;\n                }\n                if (_1560)\n                {\n                    int param_44 = _1093 + 2;\n                    float4 _1567 = fa_light_texel(param_44);\n                    float3 _1571 = normalize(_1567.xyz);\n                    int param_45 = _1093 + 4;\n                    float4 _1576 = fa_light_texel(param_45);\n                    int param_46 = _1093 + 5;\n                    float4 _1581 = fa_light_texel(param_46);\n                    if (_1553)\n                    {\n                        float3 _1589 = -to_light;\n                        float _1596 = _1567.w;\n                        float _1612 = 0.5f / max(dot(_1589, _1571) * (sqrt(max(1.0f - (_1596 * _1596), 0.0f)) / max(_1596, 0.001000000047497451305389404296875f)), 9.9999997473787516355514526367188e-05f);\n                        float2 param_47 = _1545.xy;\n                        float2 param_48 = float2(0.5f + (dot(_1589, _1576.xyz) * _1612), 0.5f - (dot(_1589, _1581.xyz) * _1612));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1550.z > 0.5f)\n                    {\n                        float2 param_49 = _1550.xy;\n                        float3 param_50 = -l;\n                        float3 param_51 = _1571;\n                        float3 param_52 = _1576.xyz;\n                        float3 param_53 = _1581.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    float3 _11849 = _1106.xyz * atten;\n    if (_1097)\n    {\n        _11849 *= fa_light_tint;\n    }\n    int _1681;\n    if (_1121)\n    {\n        _1681 = 0;\n    }\n    else\n    {\n        _1681 = ((_1109 > 1.5f) && (_1109 < 2.5f)) ? 2 : 1;\n    }\n    LightSample _11860 = { l, _11849, atten, 1.0f, dist, _1681 };\n    return _11860;\n}\n\nfloat3 fa_rt_unpack(float v)\n{\n    return float3(mod(v, 256.0f), mod(floor(v * 0.00390625f), 256.0f), floor(v * 1.52587890625e-05f)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2425;\n    if (i == 0)\n    {\n        _2425 = _2435_fa_shadow_split.x;\n    }\n    else\n    {\n        float _2441;\n        if (i == 1)\n        {\n            _2441 = _2435_fa_shadow_split.y;\n        }\n        else\n        {\n            float _2449;\n            if (i == 2)\n            {\n                _2449 = _2435_fa_shadow_split.z;\n            }\n            else\n            {\n                _2449 = _2435_fa_shadow_split.w;\n            }\n            _2441 = _2449;\n        }\n        _2425 = _2441;\n    }\n    return _2425;\n}\n\nfloat fa_shadow_depth(inout float2 uv, float4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return fa_shadow_tex.SampleLevel(fa_shadow_smp, uv, 0.0f).x;\n}\n\nfloat fa_shadow_fetch(float2 uv, float4 rect, float3 conv)\n{\n    float2 param = uv;\n    float4 param_1 = rect;\n    float _2482 = fa_shadow_depth(param, param_1);\n    float _2486;\n    if (conv.x < 0.5f)\n    {\n        _2486 = _2482;\n    }\n    else\n    {\n        _2486 = (conv.y * conv.z) / (conv.z - (_2482 * (conv.z - conv.y)));\n    }\n    return _2486;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2386;\n    if (gl_FragCoord.x >= _741_fa_stereo_px.x)\n    {\n        _2386 = _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _2386 = 0.0f;\n    }\n    return frac(52.98291778564453125f * frac(dot(gl_FragCoord.xy - float2(_2386, 0.0f), float2(0.067110560834407806396484375f, 0.005837149918079376220703125f))));\n}\n\nfloat2 fa_shadow_vogel_turn(float2 d)\n{\n    return float2((d.x * (-0.737368881702423095703125f)) - (d.y * 0.675490319728851318359375f), (d.y * (-0.737368881702423095703125f)) + (d.x * 0.675490319728851318359375f));\n}\n\nfloat fa_shadow_filter(float2 uv, float4 rect, float zr, float texel_m, float unit, float reach, float plane, float3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        float2 param = uv;\n        float4 param_1 = rect;\n        float3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2532 = fa_shadow_noise() * 6.283185482025146484375f;\n    float2 _2538 = float2(cos(_2532), sin(_2532));\n    float2 dir = _2538;\n    float radius = 1.5f;\n    if (mode == 2)\n    {\n        float _2547;\n        if (k < 0.0f)\n        {\n            _2547 = (-k) / max(zr, 0.100000001490116119384765625f);\n        }\n        else\n        {\n            _2547 = k;\n        }\n        float _2566 = clamp((_2547 * reach) / texel_m, 3.0f, 12.0f);\n        float sum = 0.0f;\n        float cnt = 0.0f;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5f) * 0.0625f) * _2566;\n            float2 param_3 = uv + (dir * (_2435_fa_shadow_bias.zw * _2585));\n            float4 param_4 = rect;\n            float3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0f;\n            }\n            float2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5f)\n        {\n            return 1.0f;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0f)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125f);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        radius = clamp(((max(zr - _2627, 0.0f) * unit) * _2637) / texel_m, 1.5f, 16.0f);\n        dir = _2538;\n    }\n    float lit = 0.0f;\n    int _2663 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2663; i_1++)\n    {\n        float _2682 = sqrt((float(i_1) + 0.5f) / float(_2663)) * radius;\n        float2 param_7 = uv + (dir * (_2435_fa_shadow_bias.zw * _2682));\n        float4 param_8 = rect;\n        float3 param_9 = conv;\n        lit += float((zr - (_2682 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        float2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2663);\n}\n\nfloat fa_shadow_cascade(int ci, float3 world, float3 n, float3 l)\n{\n    float _2728 = max(_2435_fa_shadow_info[ci].y, 0.001000000047497451305389404296875f);\n    float _2733 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _2739 = sqrt(1.0f - (_2733 * _2733));\n    float _2747 = min(_2739 / max(_2733, 0.20000000298023223876953125f), 4.0f);\n    float _2752;\n    if (_2435_fa_shadow_bias.y > 0.0f)\n    {\n        _2752 = _2435_fa_shadow_bias.y;\n    }\n    else\n    {\n        _2752 = 1.5f * _2435_fa_shadow_info[ci].x;\n    }\n    float4 _2777 = mul(float4(world + (n * (_2752 * _2739)), 1.0f), _2435_fa_shadow_mat[ci]);\n    float _2784 = _2777.x;\n    bool _2787 = _2784 < _2435_fa_shadow_rect[ci].x;\n    bool _2796;\n    if (!_2787)\n    {\n        _2796 = _2784 > _2435_fa_shadow_rect[ci].z;\n    }\n    else\n    {\n        _2796 = _2787;\n    }\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2777.y < _2435_fa_shadow_rect[ci].y;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2814;\n    if (!_2805)\n    {\n        _2814 = _2777.y > _2435_fa_shadow_rect[ci].w;\n    }\n    else\n    {\n        _2814 = _2805;\n    }\n    bool _2821;\n    if (!_2814)\n    {\n        _2821 = _2777.z > 1.0f;\n    }\n    else\n    {\n        _2821 = _2814;\n    }\n    if (_2821)\n    {\n        return -1.0f;\n    }\n    float _2829;\n    if (_2435_fa_shadow_bias.x > 0.0f)\n    {\n        _2829 = _2435_fa_shadow_bias.x;\n    }\n    else\n    {\n        _2829 = 1.5f * _2435_fa_shadow_info[ci].x;\n    }\n    float2 param = _2777.xy;\n    float4 param_1 = _2435_fa_shadow_rect[ci];\n    float param_2 = _2777.z - ((_2829 * (1.0f + (0.5f * _2747))) / _2728);\n    float param_3 = _2435_fa_shadow_info[ci].x;\n    float param_4 = _2728;\n    float param_5 = _2728 * 0.25f;\n    float param_6 = ((_2435_fa_shadow_info[ci].x * min(_2747, 3.0f)) * 0.5f) / _2728;\n    float3 param_7 = 0.0f.xxx;\n    int param_8 = int(_2435_fa_shadow_cfg.z + 0.5f);\n    float param_9 = _2435_fa_shadow_cfg.w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(float3 world, float3 n, float3 l)\n{\n    if (_741_fa_pbr.z < 0.5f)\n    {\n        return 1.0f;\n    }\n    int _3207 = int(_2435_fa_shadow_cfg.x + 0.5f);\n    if (_3207 < 1)\n    {\n        return 1.0f;\n    }\n    float _3222 = dot(world - _2435_fa_shadow_eye.xyz, _2435_fa_shadow_fwd.xyz);\n    int param = _3207 - 1;\n    if (_3222 > fa_shadow_split_at(param))\n    {\n        return 1.0f;\n    }\n    int ci = 0;\n    bool _3234 = _3207 > 1;\n    bool _3241;\n    if (_3234)\n    {\n        _3241 = _3222 > _2435_fa_shadow_split.x;\n    }\n    else\n    {\n        _3241 = _3234;\n    }\n    if (_3241)\n    {\n        ci = 1;\n    }\n    bool _3245 = _3207 > 2;\n    bool _3252;\n    if (_3245)\n    {\n        _3252 = _3222 > _2435_fa_shadow_split.y;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        ci = 2;\n    }\n    bool _3256 = _3207 > 3;\n    bool _3263;\n    if (_3256)\n    {\n        _3263 = _3222 > _2435_fa_shadow_split.z;\n    }\n    else\n    {\n        _3263 = _3256;\n    }\n    if (_3263)\n    {\n        ci = 3;\n    }\n    float s = -1.0f;\n    float s2 = -1.0f;\n    float t = 0.0f;\n    int _3274 = min(_3207, 4);\n    float _3315;\n    for (int c = ci; c < _3274; c++)\n    {\n        int param_1 = c;\n        float3 param_2 = world;\n        float3 param_3 = n;\n        float3 param_4 = l;\n        float _3294 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0f)\n        {\n            s2 = _3294;\n            break;\n        }\n        if (_3294 < 0.0f)\n        {\n            continue;\n        }\n        s = _3294;\n        ci = c;\n        if (_2435_fa_shadow_cfg.y > 0.0f)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3315 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3315 = _2435_fa_shadow_fwd.w;\n            }\n            int param_6 = ci;\n            float _3334 = _2435_fa_shadow_cfg.y * max(fa_shadow_split_at(param_6) - _3315, 9.9999997473787516355514526367188e-05f);\n            int param_7 = ci;\n            t = clamp((_3222 - (fa_shadow_split_at(param_7) - _3334)) / _3334, 0.0f, 1.0f);\n        }\n        if (t <= 0.0f)\n        {\n            break;\n        }\n    }\n    if (s < 0.0f)\n    {\n        return 1.0f;\n    }\n    if (t > 0.0f)\n    {\n        float _3366;\n        if ((ci + 1) < _3207)\n        {\n            _3366 = (s2 < 0.0f) ? s : s2;\n        }\n        else\n        {\n            _3366 = 1.0f;\n        }\n        s = lerp(s, _3366, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(float3 n, float3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _3492 = _741_fa_ct_b.y > 0.5f;\n    bool _3498;\n    if (_3492)\n    {\n        _3498 = _741_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _3498 = _3492;\n    }\n    if (_3498)\n    {\n        float _3512 = dot(_741_fa_ct_fwd.xyz, fa_world_pos) + _741_fa_ct_fwd.w;\n        float4 _3520 = float4(fa_world_pos, 1.0f);\n        float _3526 = dot(_741_fa_ct_vpw, _3520);\n        if (_3526 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _3545 = float2(dot(_741_fa_ct_vpx, _3520), dot(_741_fa_ct_vpy, _3520)) / _3526.xx;\n            float _3550 = (_3545.x * 0.5f) + 0.5f;\n            float _3554;\n            if (_741_fa_ct_a.y > 0.5f)\n            {\n                _3554 = (_3545.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _3554 = 0.5f - (_3545.y * 0.5f);\n            }\n            bool _3570 = _3550 >= 0.0f;\n            bool _3576;\n            if (_3570)\n            {\n                _3576 = _3550 < 1.0f;\n            }\n            else\n            {\n                _3576 = _3570;\n            }\n            bool _3582;\n            if (_3576)\n            {\n                _3582 = _3554 >= 0.0f;\n            }\n            else\n            {\n                _3582 = _3576;\n            }\n            bool _3588;\n            if (_3582)\n            {\n                _3588 = _3554 < 1.0f;\n            }\n            else\n            {\n                _3588 = _3582;\n            }\n            if (_3588)\n            {\n                int2 _3604 = clamp(int2(float2(_3550, _3554) * _741_fa_ct_a.zw), int2(0, 0), int2(_741_fa_ct_a.zw) - int2(1, 1));\n                float4 _3612 = fa_screen_tex.Load(int3(_3604, 0));\n                bool _3615 = _3612.w > 0.5f;\n                bool _3631;\n                if (_3615)\n                {\n                    _3631 = abs(_3512 - _3612.x) <= (((0.00200000009499490261077880859375f * _3512) + 0.00999999977648258209228515625f) + fa_rt_slope);\n                }\n                else\n                {\n                    _3631 = _3615;\n                }\n                if (_3631)\n                {\n                    rt_hit = true;\n                    rt_vis = _3612.y;\n                    if (_741_fa_ct_b.y > 1.5f)\n                    {\n                        float4 _3651 = fa_screen_tex.Load(int3(_3604 + int2(int(_741_fa_ct_a.z), 0), 0));\n                        float _3652 = _3651.x;\n                        if (_3652 < 16777214.0f)\n                        {\n                            float param = _3652;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0f;\n    bool _3665 = _741_fa_ct_b.z > 0.5f;\n    if ((!rt_hit) || _3665)\n    {\n        float3 param_1 = fa_world_pos;\n        float3 param_2 = n;\n        float3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3683;\n        if (_3665)\n        {\n            _3683 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3683 = rt_vis;\n        }\n        return _3683;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(int2 p, int2 size, float d, float tol, float div, inout float best)\n{\n    int2 _3701 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3708 = fa_screen_tex.Load(int3(_3701, 0));\n    bool _3711 = _3708.w > 0.5f;\n    bool _3721;\n    if (_3711)\n    {\n        _3721 = abs(d - _3708.x) <= tol;\n    }\n    else\n    {\n        _3721 = _3711;\n    }\n    if (_3721)\n    {\n        best = min(best, mod(floor(_3708.z / div), 256.0f) * 0.0039215688593685626983642578125f);\n        fa_rt_tap_px = _3701;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool _2887 = _741_fa_pbr.z < 0.5f;\n    bool _2894;\n    if (!_2887)\n    {\n        _2894 = _2435_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _2894 = _2887;\n    }\n    if (_2894)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2435_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _2907 = fa_light_texel(param);\n    float _2908 = _2907.x;\n    if (_2908 < 0.0f)\n    {\n        return 1.0f;\n    }\n    int _2917 = int(_2908 + 0.5f);\n    int param_1 = _2917;\n    float4 _2921 = fa_light_texel(param_1);\n    int param_2 = _2917 + 1;\n    float4 _2926 = fa_light_texel(param_2);\n    float fade = 1.0f;\n    float _2929 = _2921.y;\n    if (_2929 > 0.0f)\n    {\n        float _2946 = 1.0f - smoothstep(0.75f * _2929, _2929, length(world - _2435_fa_shadow_eye.xyz));\n        fade = _2946;\n        if (_2946 <= 0.0f)\n        {\n            return 1.0f;\n        }\n    }\n    int face = 0;\n    if (_2921.x > 1.5f)\n    {\n        float3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2970 = (_2917 + 2) + (face * 6);\n    int param_4 = _2970;\n    int param_5 = _2970 + 1;\n    int param_6 = _2970 + 3;\n    float4 _2984 = fa_light_texel(param_6);\n    int param_7 = _2970 + 4;\n    float4 _2989 = fa_light_texel(param_7);\n    int param_8 = _2970 + 5;\n    float4 _2994 = fa_light_texel(param_8);\n    float _3006 = _2994.x * max(dot(_2984, float4(world, 1.0f)), 0.001000000047497451305389404296875f);\n    float _3011 = clamp(dot(n, l), 0.0f, 1.0f);\n    float _3034 = clamp(dot(n, _2984.xyz), -1.0f, 1.0f);\n    float _3053 = min(sqrt(1.0f - (_3034 * _3034)) / max(abs(dot(n, world - lpos)) / max(dot(_2984, float4(world, 1.0f)), 0.001000000047497451305389404296875f), 0.20000000298023223876953125f), 4.0f);\n    float _3056 = _2926.y;\n    float _3058;\n    if (_3056 > 0.0f)\n    {\n        _3058 = _3056;\n    }\n    else\n    {\n        _3058 = 1.5f * _3006;\n    }\n    float4 _3078 = float4(world + (n * (_3058 * sqrt(1.0f - (_3011 * _3011)))), 1.0f);\n    float _3082 = dot(_2984, _3078);\n    float _3085 = _2994.y;\n    if (_3082 < _3085)\n    {\n        return 1.0f;\n    }\n    float2 _3100 = float2(dot(fa_light_texel(param_4), _3078), dot(fa_light_texel(param_5), _3078)) / _3082.xx;\n    float _3102 = _3100.x;\n    bool _3105 = _3102 < _2989.x;\n    bool _3114;\n    if (!_3105)\n    {\n        _3114 = _3102 > _2989.z;\n    }\n    else\n    {\n        _3114 = _3105;\n    }\n    bool _3123;\n    if (!_3114)\n    {\n        _3123 = _3100.y < _2989.y;\n    }\n    else\n    {\n        _3123 = _3114;\n    }\n    bool _3132;\n    if (!_3123)\n    {\n        _3132 = _3100.y > _2989.w;\n    }\n    else\n    {\n        _3132 = _3123;\n    }\n    if (_3132)\n    {\n        return 1.0f;\n    }\n    float _3138 = _2926.x;\n    float _3140;\n    if (_3138 > 0.0f)\n    {\n        _3140 = _3138;\n    }\n    else\n    {\n        _3140 = 1.5f * _3006;\n    }\n    float2 param_9 = _3100;\n    float4 param_10 = _2989;\n    float param_11 = _3082 - (_3140 * (1.0f + (0.5f * _3053)));\n    float param_12 = _3006;\n    float param_13 = 1.0f;\n    float param_14 = _2994.z * 0.25f;\n    float param_15 = (_3006 * min(_3053, 3.0f)) * 0.5f;\n    float3 param_16 = float3(1.0f, _3085, _2994.z);\n    int param_17 = int(_2921.z + 0.5f);\n    float param_18 = _2921.w;\n    return lerp(1.0f, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, float3 lpos, float3 world, float3 n, float3 l)\n{\n    bool traced = false;\n    float best = 2.0f;\n    fa_rt_tint = 1.0f.xxx;\n    bool _4045 = _741_fa_ct_b.w > 0.5f;\n    bool _4051;\n    if (_4045)\n    {\n        _4051 = _741_fa_pbr.z > 0.5f;\n    }\n    else\n    {\n        _4051 = _4045;\n    }\n    bool _4057;\n    if (_4051)\n    {\n        _4057 = _2435_fa_shadow_lcfg.x > 0.5f;\n    }\n    else\n    {\n        _4057 = _4051;\n    }\n    if (_4057)\n    {\n        int param = (int(_2435_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n        float4 _4069 = fa_light_texel(param);\n        float _4070 = _4069.z;\n        if (_4070 > 0.5f)\n        {\n            traced = true;\n            float _4083 = dot(_741_fa_ct_fwd.xyz, world) + _741_fa_ct_fwd.w;\n            float _4088 = fa_rt_slope;\n            float _4089 = ((0.00200000009499490261077880859375f * _4083) + 0.00999999977648258209228515625f) + _4088;\n            float4 _4095 = float4(world, 1.0f);\n            float _4100 = dot(_741_fa_ct_vpw, _4095);\n            if (_4100 > 9.9999997473787516355514526367188e-05f)\n            {\n                float2 _4117 = float2(dot(_741_fa_ct_vpx, _4095), dot(_741_fa_ct_vpy, _4095)) / _4100.xx;\n                float _4122 = (_4117.x * 0.5f) + 0.5f;\n                float _4126;\n                if (_741_fa_ct_a.y > 0.5f)\n                {\n                    _4126 = (_4117.y * 0.5f) + 0.5f;\n                }\n                else\n                {\n                    _4126 = 0.5f - (_4117.y * 0.5f);\n                }\n                bool _4142 = _4122 >= 0.0f;\n                bool _4148;\n                if (_4142)\n                {\n                    _4148 = _4122 < 1.0f;\n                }\n                else\n                {\n                    _4148 = _4142;\n                }\n                bool _4154;\n                if (_4148)\n                {\n                    _4154 = _4126 >= 0.0f;\n                }\n                else\n                {\n                    _4154 = _4148;\n                }\n                bool _4160;\n                if (_4154)\n                {\n                    _4160 = _4126 < 1.0f;\n                }\n                else\n                {\n                    _4160 = _4154;\n                }\n                if (_4160)\n                {\n                    int2 _4167 = int2(_741_fa_ct_a.zw);\n                    int2 _4178 = clamp(int2(float2(_4122, _4126) * _741_fa_ct_a.zw), int2(0, 0), _4167 - int2(1, 1));\n                    bool _4181 = _4070 < 1.5f;\n                    float _4182;\n                    if (_4181)\n                    {\n                        _4182 = 1.0f;\n                    }\n                    else\n                    {\n                        _4182 = (_4070 < 2.5f) ? 256.0f : 65536.0f;\n                    }\n                    float4 _4196 = fa_screen_tex.Load(int3(_4178, 0));\n                    bool _4199 = _4196.w > 0.5f;\n                    bool _4209;\n                    if (_4199)\n                    {\n                        _4209 = abs(_4083 - _4196.x) <= _4089;\n                    }\n                    else\n                    {\n                        _4209 = _4199;\n                    }\n                    if (_4209)\n                    {\n                        best = mod(floor(_4196.z / _4182), 256.0f) * 0.0039215688593685626983642578125f;\n                        fa_rt_tap_px = _4178;\n                    }\n                    else\n                    {\n                        int2 param_1 = _4178 + int2(-1, -1);\n                        int2 param_2 = _4167;\n                        float param_3 = _4083;\n                        float param_4 = _4089;\n                        float param_5 = _4182;\n                        float param_6 = best;\n                        float _4234 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4234;\n                        int2 param_7 = _4178 + int2(0, -1);\n                        int2 param_8 = _4167;\n                        float param_9 = _4083;\n                        float param_10 = _4089;\n                        float param_11 = _4182;\n                        float param_12 = _4234;\n                        float _4248 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4248;\n                        int2 param_13 = _4178 + int2(1, -1);\n                        int2 param_14 = _4167;\n                        float param_15 = _4083;\n                        float param_16 = _4089;\n                        float param_17 = _4182;\n                        float param_18 = _4248;\n                        float _4262 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4262;\n                        int2 param_19 = _4178 + int2(-1, 0);\n                        int2 param_20 = _4167;\n                        float param_21 = _4083;\n                        float param_22 = _4089;\n                        float param_23 = _4182;\n                        float param_24 = _4262;\n                        float _4276 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4276;\n                        int2 param_25 = _4178 + int2(1, 0);\n                        int2 param_26 = _4167;\n                        float param_27 = _4083;\n                        float param_28 = _4089;\n                        float param_29 = _4182;\n                        float param_30 = _4276;\n                        float _4290 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4290;\n                        int2 param_31 = _4178 + int2(-1, 1);\n                        int2 param_32 = _4167;\n                        float param_33 = _4083;\n                        float param_34 = _4089;\n                        float param_35 = _4182;\n                        float param_36 = _4290;\n                        float _4304 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4304;\n                        int2 param_37 = _4178 + int2(0, 1);\n                        int2 param_38 = _4167;\n                        float param_39 = _4083;\n                        float param_40 = _4089;\n                        float param_41 = _4182;\n                        float param_42 = _4304;\n                        float _4318 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4318;\n                        int2 param_43 = _4178 + int2(1, 1);\n                        int2 param_44 = _4167;\n                        float param_45 = _4083;\n                        float param_46 = _4089;\n                        float param_47 = _4182;\n                        float param_48 = _4318;\n                        float _4332 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4332;\n                    }\n                    if ((_741_fa_ct_b.w > 1.5f) && (best <= 1.0f))\n                    {\n                        float4 _4351 = fa_screen_tex.Load(int3(fa_rt_tap_px + int2(_4167.x, 0), 0));\n                        float _4355;\n                        if (_4181)\n                        {\n                            _4355 = _4351.y;\n                        }\n                        else\n                        {\n                            float _4363;\n                            if (_4070 < 2.5f)\n                            {\n                                _4363 = _4351.z;\n                            }\n                            else\n                            {\n                                _4363 = _4351.w;\n                            }\n                            _4355 = _4363;\n                        }\n                        if (_4355 < 16777214.0f)\n                        {\n                            float param_49 = _4355;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0f;\n    bool _4382 = !traced;\n    bool _4389;\n    if (!_4382)\n    {\n        _4389 = _741_fa_ct_b.z > 0.5f;\n    }\n    else\n    {\n        _4389 = _4382;\n    }\n    if (_4389)\n    {\n        int param_50 = li;\n        float3 param_51 = lpos;\n        float3 param_52 = world;\n        float3 param_53 = n;\n        float3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0f))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, float3 world, float3 gn, float3 l, float dist)\n{\n    bool _6540 = _741_fa_ct_a.x < 0.5f;\n    bool _6547;\n    if (!_6540)\n    {\n        _6547 = _2435_fa_shadow_lcfg.x < 0.5f;\n    }\n    else\n    {\n        _6547 = _6540;\n    }\n    if (_6547)\n    {\n        return 1.0f;\n    }\n    int param = (int(_2435_fa_shadow_lcfg.x + 0.5f) - 1) + li;\n    float4 _6560 = fa_light_texel(param);\n    float _6561 = _6560.y;\n    float len = _6561;\n    if (_6561 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    bool _6571 = _741_fa_stereo_px.x > 0.0f;\n    bool _6579;\n    if (_6571)\n    {\n        _6579 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _6579 = _6571;\n    }\n    float4 _6580;\n    if (_6579)\n    {\n        _6580 = _741_fa_camera_pos_r;\n    }\n    else\n    {\n        _6580 = _741_fa_camera_pos;\n    }\n    float _6591 = length(world - _6580.xyz);\n    float _6600 = 1.0f - smoothstep(0.5f * _741_fa_ct_b.x, _741_fa_ct_b.x, _6591);\n    if (_6600 <= 0.0f)\n    {\n        return 1.0f;\n    }\n    float _6606 = len;\n    float _6609 = min(_6606, 0.89999997615814208984375f * dist);\n    len = _6609;\n    float _6614 = 0.004999999888241291046142578125f + (0.0030000000260770320892333984375f * _6591);\n    float _6619 = _6614 + (0.5f * _6609);\n    float3 _6625 = world + (gn * _6614);\n    float _6627 = fa_shadow_noise();\n    float occ = 0.0f;\n    float _6688;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6642 = (float(k) + _6627) * 0.083333335816860198974609375f;\n        float3 _6650 = _6625 + (l * (_6642 * len));\n        float4 _6656 = float4(_6650, 1.0f);\n        float _6661 = dot(_741_fa_ct_vpw, _6656);\n        if (_6661 < 9.9999997473787516355514526367188e-05f)\n        {\n            break;\n        }\n        float2 _6679 = float2(dot(_741_fa_ct_vpx, _6656), dot(_741_fa_ct_vpy, _6656)) / _6661.xx;\n        float _6683 = _6679.x * 0.5f;\n        float _6684 = _6683 + 0.5f;\n        if (_741_fa_ct_a.y > 0.5f)\n        {\n            _6688 = (_6679.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _6688 = 0.5f - (_6679.y * 0.5f);\n        }\n        bool _6704 = _6684 < 0.0f;\n        bool _6711;\n        if (!_6704)\n        {\n            _6711 = _6684 >= 1.0f;\n        }\n        else\n        {\n            _6711 = _6704;\n        }\n        bool _6718;\n        if (!_6711)\n        {\n            _6718 = _6688 < 0.0f;\n        }\n        else\n        {\n            _6718 = _6711;\n        }\n        bool _6725;\n        if (!_6718)\n        {\n            _6725 = _6688 >= 1.0f;\n        }\n        else\n        {\n            _6725 = _6718;\n        }\n        if (_6725)\n        {\n            break;\n        }\n        float4 _6749 = fa_screen_tex.Load(int3(clamp(int2(float2(_6684, _6688) * _741_fa_ct_a.zw), int2(0, 0), int2(_741_fa_ct_a.zw) - int2(1, 1)), 0));\n        if (_6749.w < 0.5f)\n        {\n            continue;\n        }\n        float _6767 = (dot(_741_fa_ct_fwd.xyz, _6650) + _741_fa_ct_fwd.w) - _6749.x;\n        if ((_6767 > _6614) && (_6767 < _6619))\n        {\n            occ = max(occ, (1.0f - (_6642 * _6642)) * smoothstep(0.0f, 0.0500000007450580596923828125f, min(min(_6684, 0.5f - _6683), min(_6688, 1.0f - _6688))));\n        }\n    }\n    return 1.0f - (occ * _6600);\n}\n\nLightSample fa_light_shadowed(int li, float3 world_pos, float3 gn)\n{\n    int param = li;\n    float _7427 = fa_baked_keep(param);\n    if (_7427 <= 0.0f)\n    {\n        int param_1 = li;\n        LightSample _11930 = { float3(0.0f, 1.0f, 0.0f), 0.0f.xxx, 0.0f, 1.0f, 0.0f, int(fa_light_type(param_1) + 0.5f) };\n        return _11930;\n    }\n    int param_2 = li;\n    float3 param_3 = world_pos;\n    float3 param_4 = gn;\n    LightSample _7453 = fa_light_sample_n(param_2, param_3, param_4);\n    float3 _11932 = _7453.color;\n    float _11933 = _7453.attenuation;\n    float _11934 = _7453.shadow;\n    fa_rt_tint = 1.0f.xxx;\n    bool _7456 = _7453.type == 0;\n    if (_7456 && (li == 0))\n    {\n        float3 param_5 = gn;\n        float3 param_6 = _7453.direction;\n        float _7467 = fa_shadow_factor(param_5, param_6);\n        _11934 = _7467;\n        _11932 = (_11932 * _7467) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7480 = _7453.type != 0;\n        bool _7486;\n        if (_7480)\n        {\n            _7486 = _11933 > 0.0f;\n        }\n        else\n        {\n            _7486 = _7480;\n        }\n        if (_7486)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            float3 param_10 = fa_light_texel(param_8).xyz;\n            float3 param_11 = world_pos;\n            float3 param_12 = gn;\n            float3 param_13 = _7453.direction;\n            float _7505 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11934 = _7505;\n            _11932 = (_11932 * _7505) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7520 = _741_fa_ct_a.x > 0.5f;\n    bool _7526;\n    if (_7520)\n    {\n        _7526 = _11933 > 0.0f;\n    }\n    else\n    {\n        _7526 = _7520;\n    }\n    if (_7526)\n    {\n        float _7533;\n        if (_7456)\n        {\n            _7533 = 1000000000.0f;\n        }\n        else\n        {\n            _7533 = _7453._distance;\n        }\n        int param_14 = li;\n        float3 param_15 = world_pos;\n        float3 param_16 = gn;\n        float3 param_17 = _7453.direction;\n        float param_18 = _7533;\n        float _7551 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11934 *= _7551;\n        _11932 *= _7551;\n    }\n    float _7564 = _11933;\n    float _7565 = _7564 * _7427;\n    _11933 = _7565;\n    float3 _7569 = _11932;\n    float3 _7570 = _7569 * _7427;\n    _11932 = _7570;\n    LightSample _11949 = { _7453.direction, _7570, _7565, _11934, _7453._distance, _7453.type };\n    return _11949;\n}\n\nfloat3 fa_ltc_tangent(float3 n, float3 v)\n{\n    float3 _7641 = v - (n * dot(v, n));\n    float3 t = _7641;\n    float _7645 = dot(_7641, _7641);\n    float l2 = _7645;\n    if (_7645 < 1.0000000133514319600180897396058e-10f)\n    {\n        float3 _7655;\n        if (abs(n.z) < 0.999000012874603271484375f)\n        {\n            _7655 = cross(n, float3(0.0f, 0.0f, 1.0f));\n        }\n        else\n        {\n            _7655 = cross(n, float3(1.0f, 0.0f, 0.0f));\n        }\n        t = _7655;\n        l2 = dot(_7655, _7655);\n    }\n    return t * rsqrt(l2);\n}\n\nfloat3 fa_ltc_local(float3 t1, float3 n, float3 p)\n{\n    return float3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nfloat2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((float2(clamp((roughness - 0.0500000007450580596923828125f) * 1.0526316165924072265625f, 0.0f, 1.0f), sqrt(clamp(1.0f - ndv, 0.0f, 1.0f))) * 63.0f) + 0.5f.xx) * 0.015625f.xx;\n}\n\nfloat3 fa_oct_vertex(int j, float3 pc, float3 ex, float3 ey)\n{\n    float _8042;\n    if ((j == 0) || (j == 7))\n    {\n        _8042 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8052;\n        if ((j == 3) || (j == 4))\n        {\n            _8052 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8052 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8042 = _8052;\n    }\n    float _8073;\n    if ((j == 1) || (j == 2))\n    {\n        _8073 = 0.92387950420379638671875f;\n    }\n    else\n    {\n        float _8082;\n        if ((j == 5) || (j == 6))\n        {\n            _8082 = -0.92387950420379638671875f;\n        }\n        else\n        {\n            _8082 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625f : (-0.3826834261417388916015625f);\n        }\n        _8073 = _8082;\n    }\n    return (pc + (ex * _8042)) + (ey * _8073);\n}\n\nfloat3 fa_ltc_edge_vector(float3 a, float3 b)\n{\n    float _7690 = dot(a, a);\n    float _7694 = dot(b, b);\n    if ((_7690 < 1.0000000195414813782625560981111e-24f) || (_7694 < 1.0000000195414813782625560981111e-24f))\n    {\n        return 0.0f.xxx;\n    }\n    float3 _7708 = a * rsqrt(_7690);\n    float3 _7713 = b * rsqrt(_7694);\n    float _7717 = dot(_7708, _7713);\n    float _7720 = abs(_7717);\n    float g = (((((((((((0.0416471660137176513671875f * _7720) - 0.1924748718738555908203125f) * _7720) + 0.4179156124591827392578125f) * _7720) - 0.616057217121124267578125f) * _7720) + 0.777722418308258056640625f) * _7720) - 0.999542415142059326171875f) * _7720) + 1.570791721343994140625f;\n    if (_7717 < 0.0f)\n    {\n        g = (3.1415927410125732421875f * rsqrt(max(1.0f - (_7717 * _7717), 1.0000000116860974230803549289703e-07f))) - g;\n    }\n    return cross(_7708, _7713) * g;\n}\n\nvoid fa_ltc_clip_edge(float3 a, float3 b, inout float3 sum, inout float3 leave, inout float3 enter, inout float2 seen)\n{\n    bool _7777 = a.z > 0.0f;\n    bool _7781 = b.z > 0.0f;\n    if (_7777 && _7781)\n    {\n        float3 param = a;\n        float3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7777 != _7781)\n        {\n            float3 _7816 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7816.z = 0.0f;\n            if (_7777)\n            {\n                float3 param_2 = a;\n                float3 param_3 = _7816;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7816;\n                seen.x = 1.0f;\n            }\n            else\n            {\n                float3 param_4 = _7816;\n                float3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7816;\n                seen.y = 1.0f;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(float4 abcd, float3 p0, float3 p1, float3 p2, float3 p3)\n{\n    float3 _7865 = float3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    float3 _7891 = float3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    float3 _7917 = float3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    float3 _7943 = float3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    float3 sum = 0.0f.xxx;\n    float3 leave = 0.0f.xxx;\n    float3 enter = 0.0f.xxx;\n    float3 param = _7865;\n    float3 param_1 = _7891;\n    float3 param_2 = 0.0f.xxx;\n    float3 param_3 = 0.0f.xxx;\n    float3 param_4 = 0.0f.xxx;\n    float2 param_5 = 0.0f.xx;\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    float3 param_6 = _7891;\n    float3 param_7 = _7917;\n    float3 param_8 = param_2;\n    float3 param_9 = param_3;\n    float3 param_10 = param_4;\n    float2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    float3 param_12 = _7917;\n    float3 param_13 = _7943;\n    float3 param_14 = param_8;\n    float3 param_15 = param_9;\n    float3 param_16 = param_10;\n    float2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    float3 param_18 = _7943;\n    float3 param_19 = _7865;\n    float3 param_20 = param_14;\n    float3 param_21 = param_15;\n    float3 param_22 = param_16;\n    float2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5f)\n    {\n        float3 param_24 = leave;\n        float3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875f;\n}\n\nfloat2 fa_area_forms(float4 m, float shape, float3 pc, float3 ex, float3 ey)\n{\n    int _8111 = ((shape < 0.5f) || (shape > 1.5f)) ? 1 : 3;\n    float2 sum = 0.0f.xx;\n    int _8129;\n    for (int k = 0; k < (2 * _8111); k++)\n    {\n        bool _8126 = k >= _8111;\n        if (_8126)\n        {\n            _8129 = k - _8111;\n        }\n        else\n        {\n            _8129 = k;\n        }\n        float3 p0 = (pc - ex) - ey;\n        float3 p1 = (pc + ex) - ey;\n        float3 p2 = (pc + ex) + ey;\n        float3 p3 = (pc - ex) + ey;\n        if (_8111 == 3)\n        {\n            int param = 0;\n            float3 param_1 = pc;\n            float3 param_2 = ex;\n            float3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8175 = 2 * _8129;\n            int param_4 = _8175 + 1;\n            float3 param_5 = pc;\n            float3 param_6 = ex;\n            float3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8175 + 2;\n            float3 param_9 = pc;\n            float3 param_10 = ex;\n            float3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8175 + 3;\n            float3 param_13 = pc;\n            float3 param_14 = ex;\n            float3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bool4 _8212 = _8126.xxxx;\n        float4 param_16 = float4(_8212.x ? m.x : float4(1.0f, 0.0f, 0.0f, 1.0f).x, _8212.y ? m.y : float4(1.0f, 0.0f, 0.0f, 1.0f).y, _8212.z ? m.z : float4(1.0f, 0.0f, 0.0f, 1.0f).z, _8212.w ? m.w : float4(1.0f, 0.0f, 0.0f, 1.0f).w);\n        float3 param_17 = p0;\n        float3 param_18 = p1;\n        float3 param_19 = p2;\n        float3 param_20 = p3;\n        float _8223 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8126)\n        {\n            float2 _12214 = sum;\n            _12214.y = _12214.y + _8223;\n            sum = _12214;\n        }\n        else\n        {\n            float2 _12217 = sum;\n            _12217.x = _12217.x + _8223;\n            sum = _12217;\n        }\n    }\n    return abs(sum);\n}\n\nfloat3 fa_area_shade(int li, float3 world_pos, float3 n, float3 v, float3 diffuse_color, float3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8247 = fa_light_base(param);\n    int param_1 = _8247;\n    int param_2 = _8247 + 1;\n    int param_3 = _8247 + 2;\n    int param_4 = _8247 + 4;\n    float4 _8269 = fa_light_texel(param_4);\n    int param_5 = _8247 + 5;\n    float4 _8274 = fa_light_texel(param_5);\n    int param_6 = _8247 + 6;\n    float4 _8279 = fa_light_texel(param_6);\n    float _8280 = _8279.w;\n    float3 _8285 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8287 = _8280 < 1.5f;\n    bool _8294;\n    if (_8287)\n    {\n        _8294 = dot(normalize(fa_light_texel(param_3).xyz), _8285) >= 0.0f;\n    }\n    else\n    {\n        _8294 = _8287;\n    }\n    if (_8294)\n    {\n        return 0.0f.xxx;\n    }\n    bool _8303 = (_8280 > 0.5f) && _8287;\n    float _8307 = _8303 ? 1.0539000034332275390625f : 1.0f;\n    float3 _8310 = _8269.xyz;\n    float _8312 = _8269.w;\n    float3 _8318 = _8274.xyz;\n    float _8320 = _8274.w;\n    float3 up = _8318 * (_8320 * _8307);\n    float _8326;\n    if (_8303)\n    {\n        _8326 = (3.1415927410125732421875f * _8312) * _8312;\n    }\n    else\n    {\n        _8326 = (4.0f * _8312) * _8320;\n    }\n    if (_8280 > 1.5f)\n    {\n        float3 _8352 = cross(_8310, -_8285);\n        float3 perp = _8352;\n        float _8356 = dot(_8352, _8352);\n        float3 _8359;\n        if (_8356 > 1.0000000133514319600180897396058e-10f)\n        {\n            _8359 = perp * rsqrt(_8356);\n        }\n        else\n        {\n            _8359 = _8318;\n        }\n        perp = _8359;\n        up = _8359 * _8320;\n    }\n    float _8380 = max(_8326, 9.9999999747524270787835121154785e-07f);\n    float3 param_7 = n;\n    float3 param_8 = v;\n    float3 _8390 = fa_ltc_tangent(param_7, param_8);\n    float3 param_9 = _8390;\n    float3 param_10 = n;\n    float3 param_11 = _8285;\n    float3 param_12 = _8390;\n    float3 param_13 = n;\n    float3 param_14 = _8310 * (_8312 * _8307);\n    float3 param_15 = _8390;\n    float3 param_16 = n;\n    float3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    float2 _8421 = fa_ltc_uv(param_18, param_19) * 64.0f;\n    float2 param_20 = _8421;\n    float2 param_21 = _8421 + float2(64.0f, 0.0f);\n    float4 _8431 = fa_atlas_fetch(param_21);\n    float4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8280;\n    float3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    float3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    float3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    float2 _8443 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8443.x) + (((f0 * _8431.x) + ((f90.xxx - f0) * _8431.y)) * _8443.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875f * dot(_8285, _8285)) + _8380) / _8380) * window);\n}\n\nfloat3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6151 = 1.0f / alpha;\n    return ((2.0f + _6151) * pow(sqrt(max(1.0f - (ndh * ndh), 9.9999997473787516355514526367188e-05f)), _6151)) * 0.15915493667125701904296875f;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25f / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n}\n\nfloat fa_layers_coat(FaLayers L, float3 l, float3 h, float vdh)\n{\n    float _6186 = max(dot(L.nc, l), 0.0f);\n    float _6192 = max(dot(L.nc, h), 0.0f);\n    float _6201 = ((_6192 * _6192) * (L.coat_a2 - 1.0f)) + 1.0f;\n    return (((L.coat * (0.039999999105930328369140625f + (0.959999978542327880859375f * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f)))) * (((L.coat_a2 / ((3.1415927410125732421875f * _6201) * _6201)) * (0.5f / max(lerp((2.0f * _6186) * L.coat_ndv, _6186 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _6186)) * _6186;\n}\n\nfloat3 fa_area_layers(FaLayers L, float3 base, int li, float3 n, float3 v, float3 l, float ndv, float window)\n{\n    float _8480;\n    if (L.sheen_on)\n    {\n        _8480 = L.sheen_scale;\n    }\n    else\n    {\n        _8480 = 1.0f;\n    }\n    float3 result = base * (L.keep * _8480);\n    float3 _8493 = normalize(l + v);\n    int param = li;\n    float3 _8504 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8513 = max(dot(n, l), 0.0f);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8493), 0.0f);\n        float param_3 = _8513;\n        float param_4 = ndv;\n        result += ((L.sheen * _8504) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875f) * step(9.9999997473787516355514526367188e-05f, _8513)) * _8513) * L.keep));\n    }\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_5 = L;\n        float3 param_6 = l;\n        float3 param_7 = _8493;\n        float param_8 = max(dot(v, _8493), 0.0f);\n        result += (_8504 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6054 = tdh / at;\n    float _6058 = bdh / ab;\n    float _6070 = ((_6054 * _6054) + (_6058 * _6058)) + (ndh * ndh);\n    return 1.0f / ((((3.1415927410125732421875f * at) * ab) * _6070) * _6070);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5f * (sqrt(1.0f + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09f))) - 1.0f);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0f / ((4.0f * max(ndl * ndv, 9.9999997473787516355514526367188e-05f)) * ((1.0f + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0f, 1.0f);\n}\n\nfloat3 fa_hair_spec(FaLayers L, float3 n, float3 h, float3 fres, float a2)\n{\n    float _6254 = clamp((2.0f / max(a2, 9.9999997473787516355514526367188e-05f)) - 2.0f, 1.0f, 512.0f);\n    float _6258 = max(_6254 * 0.25f, 1.0f);\n    float _6280 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6284 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0f, 0.0f, _6280) * pow(sqrt(max(1.0f - (_6280 * _6280), 0.0f)), _6254)) * (_6254 + 2.0f)) * 0.5f)) + ((fres * L.hair_color2) * (((smoothstep(-1.0f, 0.0f, _6284) * pow(sqrt(max(1.0f - (_6284 * _6284), 0.0f)), _6258)) * (_6258 + 2.0f)) * 0.5f));\n}\n\nfloat3 fa_layers_light(FaLayers L, float3 diffuse_color, float3 f0, float3 n, float3 v, float3 l, float3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6331 = step(9.9999997473787516355514526367188e-05f, ndl);\n    float3 _6344 = f0 + ((L.f90.xxx - f0) * pow(clamp(1.0f - vdh, 0.0f, 1.0f), 5.0f));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0f)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6410 = ((ndh * ndh) * (a2 - 1.0f)) + 1.0f;\n        d_ggx = a2 / ((3.1415927410125732421875f * _6410) * _6410);\n        vis = 0.5f / max(lerp((2.0f * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05f);\n    }\n    float3 base = diffuse_color + ((_6344 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6331);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0f + L.hair_wrap), 0.0f, 1.0f);\n        FaLayers param_13 = L;\n        float3 param_14 = n;\n        float3 param_15 = h;\n        float3 param_16 = _6344;\n        float param_17 = a2;\n        base = diffuse_color + lerp((_6344 * ((d_ggx * vis) * 3.1415927410125732421875f)) * _6331, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05f, lit_n), L.hair.xxx);\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875f) * _6331));\n    }\n    float3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0f)\n    {\n        FaLayers param_22 = L;\n        float3 param_23 = l;\n        float3 param_24 = h;\n        float param_25 = vdh;\n        result += fa_layers_coat(param_22, param_23, param_24, param_25).xxx;\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(int2 p, int2 size, float d)\n{\n    int2 _3742 = clamp(p, int2(0, 0), size - int2(1, 1));\n    float4 _3749 = fa_screen_tex.Load(int3(_3742, 0));\n    float _3755 = abs(d - _3749.x);\n    if ((_3749.w > 0.5f) && (_3755 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3755;\n        fa_rt_many_px = _3742;\n    }\n}\n\nfloat3 fa_rt_many(float3 world, float3 diffuse_color, float3 spec_color)\n{\n    float4 _3772 = float4(world, 1.0f);\n    float2 _3791 = float2(dot(_741_fa_ct_vpx, _3772), dot(_741_fa_ct_vpy, _3772)) / max(dot(_741_fa_ct_vpw, _3772), 9.9999997473787516355514526367188e-05f).xx;\n    float _3800;\n    if (_741_fa_ct_a.y > 0.5f)\n    {\n        _3800 = (_3791.y * 0.5f) + 0.5f;\n    }\n    else\n    {\n        _3800 = 0.5f - (_3791.y * 0.5f);\n    }\n    int2 _3818 = int2(_741_fa_ct_a.zw);\n    int2 _3829 = clamp(int2(float2((_3791.x * 0.5f) + 0.5f, _3800) * _741_fa_ct_a.zw), int2(0, 0), _3818 - int2(1, 1));\n    float _3838 = dot(_741_fa_ct_fwd.xyz, world) + _741_fa_ct_fwd.w;\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    int2 param = _3829;\n    int2 param_1 = _3818;\n    float param_2 = _3838;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625f + (0.0040000001899898052215576171875f * _3838)))\n    {\n        int2 param_3 = _3829 + int2(-1, 0);\n        int2 param_4 = _3818;\n        float param_5 = _3838;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        int2 param_6 = _3829 + int2(1, 0);\n        int2 param_7 = _3818;\n        float param_8 = _3838;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        int2 param_9 = _3829 + int2(0, -1);\n        int2 param_10 = _3818;\n        float param_11 = _3838;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        int2 param_12 = _3829 + int2(0, 1);\n        int2 param_13 = _3818;\n        float param_14 = _3838;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        int2 param_15 = _3829 + int2(-1, -1);\n        int2 param_16 = _3818;\n        float param_17 = _3838;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        int2 param_18 = _3829 + int2(1, -1);\n        int2 param_19 = _3818;\n        float param_20 = _3838;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        int2 param_21 = _3829 + int2(-1, 1);\n        int2 param_22 = _3818;\n        float param_23 = _3838;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        int2 param_24 = _3829 + int2(1, 1);\n        int2 param_25 = _3818;\n        float param_26 = _3838;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    int r = 2;\n    for (;;)\n    {\n        bool _3932 = r <= 3;\n        bool _3939;\n        if (_3932)\n        {\n            _3939 = fa_rt_many_px.x < 0;\n        }\n        else\n        {\n            _3939 = _3932;\n        }\n        if (_3939)\n        {\n            int _3942 = -r;\n            for (int k = _3942; k <= r; k++)\n            {\n                int2 param_27 = _3829 + int2(k, -r);\n                int2 param_28 = _3818;\n                float param_29 = _3838;\n                fa_rt_many_tap(param_27, param_28, param_29);\n                int2 param_30 = _3829 + int2(k, r);\n                int2 param_31 = _3818;\n                float param_32 = _3838;\n                fa_rt_many_tap(param_30, param_31, param_32);\n                int2 param_33 = _3829 + int2(-r, k);\n                int2 param_34 = _3818;\n                float param_35 = _3838;\n                fa_rt_many_tap(param_33, param_34, param_35);\n                int2 param_36 = _3829 + int2(r, k);\n                int2 param_37 = _3818;\n                float param_38 = _3838;\n                fa_rt_many_tap(param_36, param_37, param_38);\n            }\n            r++;\n            continue;\n        }\n        else\n        {\n            break;\n        }\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return 0.0f.xxx;\n    }\n    int _4013 = _3818.x;\n    return (diffuse_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(2 * _4013, 0), 0)).xyz) + (spec_color * fa_screen_tex.Load(int3(fa_rt_many_px + int2(_4013, 0), 0)).yzw);\n}\n\nfloat2 fa_env_brdf(float rough, float ndv)\n{\n    float4 _5317 = (float4(-1.0f, -0.0274999998509883880615234375f, -0.572000026702880859375f, 0.02199999988079071044921875f) * rough) + float4(1.0f, 0.0425000004470348358154296875f, 1.03999996185302734375f, -0.039999999105930328369140625f);\n    float _5320 = _5317.x;\n    return (float2(-1.03999996185302734375f, 1.03999996185302734375f) * ((min(_5320 * _5320, exp2((-9.27999973297119140625f) * ndv)) * _5320) + _5317.y)) + _5317.zw;\n}\n\nfloat3 fa_probe_box_dir(float3 d, float4 posw, float4 bx, float4 by, float4 bz)\n{\n    if (posw.w < 0.5f)\n    {\n        return d;\n    }\n    float _4748 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4755 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4762 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4768 = dot(bx.xyz, d);\n    float _4772 = dot(by.xyz, d);\n    float _4776 = dot(bz.xyz, d);\n    float _4782;\n    if (_4768 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4782 = (1.0f - _4748) / _4768;\n    }\n    else\n    {\n        float _4796;\n        if (_4768 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4796 = ((-1.0f) - _4748) / _4768;\n        }\n        else\n        {\n            _4796 = 1000000015047466219876688855040.0f;\n        }\n        _4782 = _4796;\n    }\n    float tx = _4782;\n    float _4813;\n    if (_4772 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4813 = (1.0f - _4755) / _4772;\n    }\n    else\n    {\n        float _4826;\n        if (_4772 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4826 = ((-1.0f) - _4755) / _4772;\n        }\n        else\n        {\n            _4826 = 1000000015047466219876688855040.0f;\n        }\n        _4813 = _4826;\n    }\n    float ty = _4813;\n    float _4842;\n    if (_4776 > 9.9999999747524270787835121154785e-07f)\n    {\n        _4842 = (1.0f - _4762) / _4776;\n    }\n    else\n    {\n        float _4855;\n        if (_4776 < (-9.9999999747524270787835121154785e-07f))\n        {\n            _4855 = ((-1.0f) - _4762) / _4776;\n        }\n        else\n        {\n            _4855 = 1000000015047466219876688855040.0f;\n        }\n        _4842 = _4855;\n    }\n    float _4867 = tx;\n    float _4870 = (_4867 > 0.0f) ? _4867 : 1000000015047466219876688855040.0f;\n    tx = _4870;\n    float _4871 = ty;\n    float _4874 = (_4871 > 0.0f) ? _4871 : 1000000015047466219876688855040.0f;\n    ty = _4874;\n    float _4884 = min(_4870, min(_4874, (_4842 > 0.0f) ? _4842 : 1000000015047466219876688855040.0f));\n    if (_4884 > 100000001504746621987668885504.0f)\n    {\n        return d;\n    }\n    float3 _4900 = (fa_world_pos + (d * _4884)) - posw.xyz;\n    float3 _4905;\n    if (dot(_4900, _4900) > 1.0000000133514319600180897396058e-10f)\n    {\n        _4905 = normalize(_4900);\n    }\n    else\n    {\n        _4905 = d;\n    }\n    return _4905;\n}\n\nfloat3 fa_probe_level(float2 origin, float res, int lv, float2 e)\n{\n    float _4580;\n    if (lv == 0)\n    {\n        _4580 = 0.0f;\n    }\n    else\n    {\n        _4580 = res + 2.0f;\n    }\n    float _4590;\n    if (lv == 0)\n    {\n        _4590 = 0.0f;\n    }\n    else\n    {\n        _4590 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0f * float(lv - 1));\n    }\n    return fa_probe_atlas.SampleLevel(fa_env_smp, (((origin + float2(_4580, _4590)) + 1.0f.xx) + (((e * 0.5f) + 0.5f.xx) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0f).xyz;\n}\n\nfloat3 fa_probe_radiance(float2 origin, float res, float3 d, float rough)\n{\n    float _4636;\n    if (res > 64.5f)\n    {\n        _4636 = 5.0f;\n    }\n    else\n    {\n        _4636 = (res > 32.5f) ? 4.0f : 3.0f;\n    }\n    float _4651 = clamp(rough, 0.0f, 1.0f) * (_4636 - 1.0f);\n    int _4658 = int(min(floor(_4651), _4636 - 2.0f));\n    float _4663 = _4651 - float(_4658);\n    float3 param = d;\n    float2 _4667 = fa_oct_encode(param);\n    float2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4658;\n    float2 param_4 = _4667;\n    float3 _4677 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4663 < 0.00200000009499490261077880859375f)\n    {\n        return _4677;\n    }\n    float2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4658 + 1;\n    float2 param_8 = _4667;\n    return lerp(_4677, fa_probe_level(param_5, param_6, param_7, param_8), _4663.xxx);\n}\n\nfloat3 fa_environment(float3 d, float rough)\n{\n    float _4931 = (1.0f - _741_fa_rpa_tile.w) - _741_fa_rpb_tile.w;\n    float3 outc = 0.0f.xxx;\n    bool _4935 = _4931 > 0.0005000000237487256526947021484375f;\n    bool _4942;\n    if (_4935)\n    {\n        _4942 = _741_fa_env_sky.w < 0.5f;\n    }\n    else\n    {\n        _4942 = _4935;\n    }\n    if (_4942)\n    {\n        float _4948 = rough * rough;\n        float _4979 = 0.60000002384185791015625f * _4948;\n        outc = lerp(lerp(_741_fa_env_horizon.xyz * 0.550000011920928955078125f, lerp(_741_fa_env_horizon.xyz, _741_fa_env_sky.xyz, pow(clamp(d.y * (1.0f - (0.699999988079071044921875f * _4948)), 0.0f, 1.0f), 0.550000011920928955078125f).xxx), smoothstep((-0.0500000007450580596923828125f) - _4979, 0.0500000007450580596923828125f + _4979, d.y).xxx), ((_741_fa_env_sky.xyz + _741_fa_env_horizon.xyz) * 0.5f) * 0.800000011920928955078125f, (_4948 * 0.60000002384185791015625f).xxx) * _4931;\n    }\n    float4 _5043;\n    float4 _5064;\n    float4 _5078;\n    float4 _5092;\n    float4 _5106;\n    for (int t = 0; t < 3; t++)\n    {\n        float2 origin = _741_fa_atlas.zw;\n        float res = 128.0f;\n        float wgt = _4931;\n        bool _5033;\n        if (_4935)\n        {\n            _5033 = _741_fa_env_sky.w > 0.5f;\n        }\n        else\n        {\n            _5033 = _4935;\n        }\n        bool run = _5033;\n        float3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5043 = _741_fa_rpa_tile;\n            }\n            else\n            {\n                _5043 = _741_fa_rpb_tile;\n            }\n            origin = _5043.xy;\n            res = _5043.z;\n            wgt = _5043.w;\n            run = _5043.w > 0.0f;\n            if (t == 1)\n            {\n                _5064 = _741_fa_rpa_pos;\n            }\n            else\n            {\n                _5064 = _741_fa_rpb_pos;\n            }\n            if (t == 1)\n            {\n                _5078 = _741_fa_rpa_bx;\n            }\n            else\n            {\n                _5078 = _741_fa_rpb_bx;\n            }\n            if (t == 1)\n            {\n                _5092 = _741_fa_rpa_by;\n            }\n            else\n            {\n                _5092 = _741_fa_rpb_by;\n            }\n            if (t == 1)\n            {\n                _5106 = _741_fa_rpa_bz;\n            }\n            else\n            {\n                _5106 = _741_fa_rpb_bz;\n            }\n            if (run)\n            {\n                float3 param = d;\n                float4 param_1 = _5064;\n                float4 param_2 = _5078;\n                float4 param_3 = _5092;\n                float4 param_4 = _5106;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            float2 param_5 = origin;\n            float param_6 = res;\n            float3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nfloat3 fa_layers_ibl(FaLayers L, float3 n, float3 v, float3 f0, float roughness, float occlusion)\n{\n    float3 rn = n;\n    if (L.hair_on)\n    {\n        float3 _5874 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5874, _5874) > 9.9999999392252902907785028219223e-09f)\n        {\n            rn = normalize(lerp(n, normalize(_5874), (L.hair * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0f)\n        {\n            float3 _5902;\n            if (L.aniso >= 0.0f)\n            {\n                _5902 = L.b;\n            }\n            else\n            {\n                _5902 = L.t;\n            }\n            rn = normalize(lerp(n, cross(cross(_5902, v), _5902), (abs(L.aniso) * smoothstep(0.0f, 0.25f, roughness)).xxx));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _5933 = fa_env_brdf(param, param_1);\n    float3 base = 0.0f.xxx;\n    float3 coat = 0.0f.xxx;\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        float3 d = reflect(-v, rn);\n        float rough = roughness;\n        float3 w = (f0 * _5933.x) + (L.f90.xxx * _5933.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0f;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                float2 _6003 = fa_env_brdf(param_2, param_3);\n                w = (L.coat * ((0.039999999105930328369140625f * _6003.x) + _6003.y)).xxx;\n            }\n        }\n        if (run)\n        {\n            float3 param_4 = d;\n            float param_5 = rough;\n            float3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat2 fa_xm_size(int k)\n{\n    return max(floor(_741_fa_ct_a.zw / float(1 << k).xx), 1.0f.xx);\n}\n\nfloat2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return 0.0f.xx;\n    }\n    float y = 0.0f;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return float2(_741_fa_ct_a.z, y);\n}\n\nfloat3 fa_xm_texel(float2 size, float2 origin, float2 p)\n{\n    return fa_screen_tex.Load(int3(int2(origin + clamp(p, 0.0f.xx, size - 1.0f.xx)), 0)).xyz;\n}\n\nfloat3 fa_xm_level(int k, float2 uv)\n{\n    int param = k;\n    float2 _6871 = fa_xm_size(param);\n    int param_1 = k;\n    float2 _6875 = fa_xm_origin(param_1);\n    float2 _6881 = (uv * _6871) - 0.5f.xx;\n    float2 _6884 = frac(_6881);\n    float2 _6887 = floor(_6881);\n    float2 param_2 = _6871;\n    float2 param_3 = _6875;\n    float2 param_4 = _6887;\n    float2 param_5 = _6871;\n    float2 param_6 = _6875;\n    float2 param_7 = _6887 + float2(1.0f, 0.0f);\n    float2 param_8 = _6871;\n    float2 param_9 = _6875;\n    float2 param_10 = _6887 + float2(0.0f, 1.0f);\n    float2 param_11 = _6871;\n    float2 param_12 = _6875;\n    float2 param_13 = _6887 + 1.0f.xx;\n    float3 _6929 = _6884.x.xxx;\n    return lerp(lerp(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6929), lerp(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6929), _6884.y.xxx);\n}\n\nfloat3 fa_xm_sample(float2 uv, float lod)\n{\n    float _6948 = max(_741_fa_tr_b.w - 1.0f, 0.0f);\n    float _6952 = clamp(lod, 0.0f, _6948);\n    int _6956 = int(floor(_6952));\n    int param = _6956;\n    float2 param_1 = uv;\n    float3 c = fa_xm_level(param, param_1);\n    float _6966 = float(_6956);\n    float _6967 = _6952 - _6966;\n    bool _6969 = _6967 > 0.001000000047497451305389404296875f;\n    bool _6976;\n    if (_6969)\n    {\n        _6976 = _6966 < _6948;\n    }\n    else\n    {\n        _6976 = _6969;\n    }\n    if (_6976)\n    {\n        int param_2 = _6956 + 1;\n        float2 param_3 = uv;\n        c = lerp(c, fa_xm_level(param_2, param_3), _6967.xxx);\n    }\n    return c;\n}\n\nfloat3 fa_transmitted(Surface s, float3 n, float3 v, float roughness, float3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05f);\n    float2 _7002 = fa_env_brdf(param, param_1);\n    float3 _7026 = ((1.0f.xxx - clamp((f0 * _7002.x) + (f90.xxx * _7002.y), 0.0f.xxx, 1.0f.xxx)) * s.albedo) * (tr * keep);\n    float3 through = _7026;\n    float _7032 = max(s.thickness, 0.0f);\n    bool _7037 = _7032 > 0.0f;\n    if ((s.attenuation_distance > 0.0f) && _7037)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, 9.9999997473787516355514526367188e-05f.xxx, 1.0f.xxx))) / s.attenuation_distance.xxx)) * _7032);\n    }\n    bool _7062 = _741_fa_tr_a.w > 1.5f;\n    bool _7068;\n    if (_7062)\n    {\n        _7068 = _741_fa_tr_a.w < 2.5f;\n    }\n    else\n    {\n        _7068 = _7062;\n    }\n    bool _7075;\n    if (!_7068)\n    {\n        _7075 = _741_fa_tr_a.w < 0.5f;\n    }\n    else\n    {\n        _7075 = _7068;\n    }\n    if (_7075)\n    {\n        blend = clamp(dot(through, 0.3333333432674407958984375f.xxx), 0.0f, 0.980000019073486328125f);\n        return 0.0f.xxx;\n    }\n    float4 _7090 = float4(fa_world_pos, 1.0f);\n    float _7095 = dot(_741_fa_ct_vpw, _7090);\n    float2 uv0 = 0.5f.xx;\n    if (_7095 > 9.9999997473787516355514526367188e-05f)\n    {\n        float2 _7113 = float2(dot(_741_fa_ct_vpx, _7090), dot(_741_fa_ct_vpy, _7090)) / _7095.xx;\n        float _7121;\n        if (_741_fa_ct_a.y > 0.5f)\n        {\n            _7121 = (_7113.y * 0.5f) + 0.5f;\n        }\n        else\n        {\n            _7121 = 0.5f - (_7113.y * 0.5f);\n        }\n        uv0 = float2((_7113.x * 0.5f) + 0.5f, _7121);\n    }\n    if (_741_fa_tr_a.w > 2.5f)\n    {\n        int param_2 = 0;\n        float2 _7142 = fa_xm_size(param_2);\n        float2 _7150 = floor(clamp(uv0, 0.0f.xx, 0.99989998340606689453125f.xx) * _7142);\n        if (fa_screen_tex.Load(int3(int2(_7150), 0)).w > 0.5f)\n        {\n            int _7170 = int(floor((clamp(roughness, 0.0f, 1.0f) * 2.0f) + 0.5f));\n            float3 acc = 0.0f.xxx;\n            float cnt = 0.0f;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7193 = abs(dx) > _7170;\n                    bool _7201;\n                    if (!_7193)\n                    {\n                        _7201 = abs(dy) > _7170;\n                    }\n                    else\n                    {\n                        _7201 = _7193;\n                    }\n                    if (_7201)\n                    {\n                        continue;\n                    }\n                    float4 _7222 = fa_screen_tex.Load(int3(int2(clamp(_7150 + float2(float(dx), float(dy)), 0.0f.xx, _7142 - 1.0f.xx)), 0));\n                    if (_7222.w > 0.5f)\n                    {\n                        acc += _7222.xyz;\n                        cnt += 1.0f;\n                    }\n                }\n            }\n            return _7026 * (acc / max(cnt, 1.0f).xxx);\n        }\n    }\n    float2 uv = uv0;\n    if (_7037)\n    {\n        float4 _7270 = float4(fa_world_pos + (refract(-v, n, 1.0f / max(s.ior, 1.0f)) * _7032), 1.0f);\n        float _7275 = dot(_741_fa_ct_vpw, _7270);\n        uv = 0.5f.xx;\n        if (_7275 > 9.9999997473787516355514526367188e-05f)\n        {\n            float2 _7292 = float2(dot(_741_fa_ct_vpx, _7270), dot(_741_fa_ct_vpy, _7270)) / _7275.xx;\n            float _7300;\n            if (_741_fa_ct_a.y > 0.5f)\n            {\n                _7300 = (_7292.y * 0.5f) + 0.5f;\n            }\n            else\n            {\n                _7300 = 0.5f - (_7292.y * 0.5f);\n            }\n            uv = float2((_7292.x * 0.5f) + 0.5f, _7300);\n        }\n    }\n    float2 param_3 = clamp(uv, 0.0f.xx, 1.0f.xx);\n    float param_4 = (clamp(roughness, 0.0f, 1.0f) * clamp((2.0f * s.ior) - 2.0f, 0.0f, 1.0f)) * max(_741_fa_tr_b.w - 1.0f, 0.0f);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nfloat3 fa_shadow_debug(float3 color, float3 world)\n{\n    if (_2435_fa_shadow_eye.w < 0.5f)\n    {\n        return color;\n    }\n    int _3394 = int(_2435_fa_shadow_cfg.x + 0.5f);\n    float _3404 = dot(world - _2435_fa_shadow_eye.xyz, _2435_fa_shadow_fwd.xyz);\n    float3 tint = 0.3499999940395355224609375f.xxx;\n    bool _3409 = _3394 > 0;\n    bool _3418;\n    if (_3409)\n    {\n        int param = _3394 - 1;\n        _3418 = _3404 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3418 = _3409;\n    }\n    if (_3418)\n    {\n        tint = float3(1.0f, 0.1500000059604644775390625f, 0.100000001490116119384765625f);\n        bool _3424 = _3394 > 1;\n        bool _3431;\n        if (_3424)\n        {\n            _3431 = _3404 > _2435_fa_shadow_split.x;\n        }\n        else\n        {\n            _3431 = _3424;\n        }\n        if (_3431)\n        {\n            tint = float3(0.100000001490116119384765625f, 0.89999997615814208984375f, 0.20000000298023223876953125f);\n        }\n        bool _3437 = _3394 > 2;\n        bool _3444;\n        if (_3437)\n        {\n            _3444 = _3404 > _2435_fa_shadow_split.y;\n        }\n        else\n        {\n            _3444 = _3437;\n        }\n        if (_3444)\n        {\n            tint = float3(0.1500000059604644775390625f, 0.300000011920928955078125f, 1.0f);\n        }\n        bool _3450 = _3394 > 3;\n        bool _3457;\n        if (_3450)\n        {\n            _3457 = _3404 > _2435_fa_shadow_split.z;\n        }\n        else\n        {\n            _3457 = _3450;\n        }\n        if (_3457)\n        {\n            tint = float3(1.0f, 0.89999997615814208984375f, 0.100000001490116119384765625f);\n        }\n    }\n    return lerp(color, tint, 0.550000011920928955078125f.xxx);\n}\n\nfloat fa_bayer4(float2 frag)\n{\n    int2 _8636 = int2(frag) & int2(3, 3);\n    int _8639 = _8636.x;\n    int _8642 = _8636.y;\n    int _8643 = _8642 & 1;\n    int _8656 = _8642 >> 1;\n    return (float((4 * ((2 * ((_8639 & 1) ^ _8643)) + _8643)) + ((2 * ((_8639 >> 1) ^ _8656)) + _8656)) + 0.5f) * 0.0625f;\n}\n\nfloat3 fa_retro_depth(inout float3 c)\n{\n    c = clamp(c, 0.0f.xxx, 1.0f.xxx);\n    bool _8679 = _741_fa_retro.z > 0.5f;\n    if (_8679)\n    {\n        float3 param = c;\n        float3 _8684 = fa_linear_to_srgb(param);\n        c = _8684;\n    }\n    float _8689 = exp2(_741_fa_retro.x) - 1.0f;\n    float _8694;\n    if (_741_fa_retro.y > 0.5f)\n    {\n        float _8704;\n        if (gl_FragCoord.x >= _741_fa_stereo_px.x)\n        {\n            _8704 = _741_fa_stereo_px.x;\n        }\n        else\n        {\n            _8704 = 0.0f;\n        }\n        float2 param_1 = gl_FragCoord.xy - float2(_8704, 0.0f);\n        _8694 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8694 = 0.5f;\n    }\n    c = floor((c * _8689) + _8694.xxx) / _8689.xxx;\n    if (_8679)\n    {\n        float3 param_2 = c;\n        float3 _8734 = fa_srgb_to_linear(param_2);\n        c = _8734;\n    }\n    return c;\n}\n\nvoid frag_main()\n{\n    fa_rt_slope = 0.0f;\n    fa_rt_tint = 1.0f.xxx;\n    fa_rt_tap_px = int2(0, 0);\n    fa_rt_many_px = int2(-1, -1);\n    fa_rt_many_err = 100000002004087734272.0f;\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _11453 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11453 = -_11453;\n    }\n    float2 param = fa_uv;\n    float2 _10551 = fa_retro_uv(param);\n    bool _10558 = _741_fa_stereo_px.x > 0.0f;\n    bool _10566;\n    if (_10558)\n    {\n        _10566 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n    }\n    else\n    {\n        _10566 = _10558;\n    }\n    float4 _10567;\n    if (_10566)\n    {\n        _10567 = _741_fa_camera_pos_r;\n    }\n    else\n    {\n        _10567 = _741_fa_camera_pos;\n    }\n    float3 _10579 = normalize(_10567.xyz - fa_world_pos);\n    float3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput _11466 = { fa_world_pos, _11453, fa_world_tangent, _10551, fa_vertex_color, _10579, gl_FrontFacing };\n    SurfaceInput param_2 = _11466;\n    Surface _10587 = fa_standard_surface(param_2);\n    float3 _11484 = _10587.albedo;\n    float _11485 = _10587.alpha;\n    float3 _11486 = _10587.normal;\n    float _11487 = _10587.metallic;\n    float _11488 = _10587.roughness;\n    float _11489 = _10587.occlusion;\n    float3 _11490 = _10587.emission;\n    float _11491 = _10587.clearcoat;\n    float _11492 = _10587.clearcoat_roughness;\n    float3 _11493 = _10587.sheen_color;\n    float _11494 = _10587.sheen_roughness;\n    float _11495 = _10587.anisotropy;\n    float _11496 = _10587.anisotropy_rotation;\n    float _11497 = _10587.specular;\n    float _11498 = _10587.ior;\n    float3 _11499 = _10587.specular_color;\n    float _11500 = _10587.transmission;\n    float _11501 = _10587.thickness;\n    float3 _11502 = _10587.attenuation_color;\n    float _11503 = _10587.attenuation_distance;\n    float _11504 = _10587.hair;\n    float _11505 = _10587.hair_shift;\n    float _11506 = _10587.hair_secondary_shift;\n    float3 _11507 = _10587.hair_secondary_color;\n    float _11508 = _10587.hair_wrap;\n    float2 _11509 = _10587.hair_flow;\n    SurfaceInput _11474 = { fa_world_pos, _11453, fa_world_tangent, _10551, fa_vertex_color, _10579, gl_FrontFacing };\n    SurfaceInput param_3 = _11474;\n    Surface param_4 = _10587;\n    surface(param_3, param_4);\n    _11484 = param_4.albedo;\n    _11485 = param_4.alpha;\n    _11486 = param_4.normal;\n    _11487 = param_4.metallic;\n    _11488 = param_4.roughness;\n    _11489 = param_4.occlusion;\n    _11490 = param_4.emission;\n    _11491 = param_4.clearcoat;\n    _11492 = param_4.clearcoat_roughness;\n    _11493 = param_4.sheen_color;\n    _11494 = param_4.sheen_roughness;\n    _11495 = param_4.anisotropy;\n    _11496 = param_4.anisotropy_rotation;\n    _11497 = param_4.specular;\n    _11498 = param_4.ior;\n    _11499 = param_4.specular_color;\n    _11500 = param_4.transmission;\n    _11501 = param_4.thickness;\n    _11502 = param_4.attenuation_color;\n    _11503 = param_4.attenuation_distance;\n    _11504 = param_4.hair;\n    _11505 = param_4.hair_shift;\n    _11506 = param_4.hair_secondary_shift;\n    _11507 = param_4.hair_secondary_color;\n    _11508 = param_4.hair_wrap;\n    _11509 = param_4.hair_flow;\n    float3 param_5 = fa_world_pos;\n    float3 param_6 = _11453;\n    float3 param_7 = param_4.albedo;\n    float3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11484 = param_7;\n    _11486 = param_8;\n    if (_741_fa_emissive.w < 0.5f)\n    {\n        Surface _11615 = { _11484, _11485, _11486, _11487, _11488, _11489, _11490, _11491, _11492, _11493, _11494, _11495, _11496, _11497, _11498, _11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509 };\n        Surface param_9 = _11615;\n        float3 param_10 = _11453;\n        fa_apply_weather(param_9, param_10);\n        _11484 = param_9.albedo;\n        _11485 = param_9.alpha;\n        _11486 = param_9.normal;\n        _11487 = param_9.metallic;\n        _11488 = param_9.roughness;\n        _11489 = param_9.occlusion;\n        _11490 = param_9.emission;\n        _11491 = param_9.clearcoat;\n        _11492 = param_9.clearcoat_roughness;\n        _11493 = param_9.sheen_color;\n        _11494 = param_9.sheen_roughness;\n        _11495 = param_9.anisotropy;\n        _11496 = param_9.anisotropy_rotation;\n        _11497 = param_9.specular;\n        _11498 = param_9.ior;\n        _11499 = param_9.specular_color;\n        _11500 = param_9.transmission;\n        _11501 = param_9.thickness;\n        _11502 = param_9.attenuation_color;\n        _11503 = param_9.attenuation_distance;\n        _11504 = param_9.hair;\n        _11505 = param_9.hair_shift;\n        _11506 = param_9.hair_secondary_shift;\n        _11507 = param_9.hair_secondary_color;\n        _11508 = param_9.hair_wrap;\n        _11509 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0f;\n    float3 result;\n    if (_741_fa_emissive.w > 0.5f)\n    {\n        result = _11484;\n    }\n    else\n    {\n        float3 _10639 = normalize(_11486);\n        float _10646 = clamp(_11487, 0.0f, 1.0f);\n        float _10650 = clamp(_11488, 0.0500000007450580596923828125f, 1.0f);\n        float _10654 = _10650 * _10650;\n        float _10658 = _10654 * _10654;\n        float _10663 = max(dot(_10639, _10579), 9.9999997473787516355514526367188e-05f);\n        float _10669 = 1.0f - _10646;\n        float _10670 = clamp(_11500, 0.0f, 1.0f) * _10669;\n        float3 _10679 = (_11484 * _10669) * (1.0f - _10670);\n        float3 _10686 = lerp(0.039999999105930328369140625f.xxx, _11484, _10646.xxx);\n        float3 f0 = _10686;\n        SurfaceInput _11482 = { fa_world_pos, _11453, fa_world_tangent, _10551, fa_vertex_color, _10579, gl_FrontFacing };\n        SurfaceInput param_11 = _11482;\n        Surface _11668 = { _11484, _11485, _11486, _11487, _11488, _11489, _11490, _11491, _11492, _11493, _11494, _11495, _11496, _11497, _11498, _11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509 };\n        Surface param_12 = _11668;\n        float3 param_13 = _10639;\n        float3 param_14 = _10579;\n        float param_15 = _10646;\n        float param_16 = _10650;\n        float3 param_17 = _10686;\n        FaLayers _10702 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        float3 param_18 = _10639;\n        float3 lit = (fa_indirect_diffuse(param_18) * _10679) * _11489;\n        if (_10702.on)\n        {\n            lit *= _10702.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (_741_fa_gi_px.y > 1.5f)\n        {\n            count = fa_cl_ndir;\n        }\n        float _10835;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_19 = ln;\n            int _10743 = fa_cl_light(param_19);\n            int param_20 = _10743;\n            if (fa_baked_keep(param_20) <= 0.0f)\n            {\n                continue;\n            }\n            bool _10757 = (_741_fa_gi_px.y > 0.5f) && (ln >= fa_cl_ndir);\n            bool _10764;\n            if (_10757)\n            {\n                int param_21 = _10743;\n                _10764 = !fa_light_baked(param_21);\n            }\n            else\n            {\n                _10764 = _10757;\n            }\n            if (_10764)\n            {\n                continue;\n            }\n            float3 sgn = _11453;\n            bool _10773 = _741_fa_leaf_a.x > 0.0f;\n            bool _10780;\n            if (_10773)\n            {\n                int param_22 = _10743;\n                _10780 = fa_light_type(param_22) < 2.5f;\n            }\n            else\n            {\n                _10780 = _10773;\n            }\n            if (_10780)\n            {\n                int param_23 = _10743;\n                float3 param_24 = fa_world_pos;\n                float3 param_25 = _11453;\n                sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n            }\n            int param_26 = _10743;\n            float3 param_27 = fa_world_pos;\n            float3 param_28 = sgn;\n            LightSample _10799 = fa_light_shadowed(param_26, param_27, param_28);\n            float _10806 = dot(_10639, _10799.direction);\n            float _10807 = max(_10806, 0.0f);\n            float _10813 = _10799.attenuation * _10799.shadow;\n            float3 _10818 = normalize(_10799.direction + _10579);\n            float _10823 = max(dot(_10639, _10818), 0.0f);\n            float _10828 = max(dot(_10579, _10818), 0.0f);\n            if (fa_light_is_area)\n            {\n                if (_10702.on)\n                {\n                    _10835 = _10702.f90;\n                }\n                else\n                {\n                    _10835 = 1.0f;\n                }\n                int param_29 = _10743;\n                float3 param_30 = fa_world_pos;\n                float3 param_31 = _10639;\n                float3 param_32 = _10579;\n                float3 param_33 = _10679;\n                float3 param_34 = f0;\n                float param_35 = _10835;\n                float param_36 = _10650;\n                float param_37 = _10663;\n                float param_38 = _10813;\n                float3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                if (_10702.on)\n                {\n                    FaLayers param_39 = _10702;\n                    float3 param_40 = area;\n                    int param_41 = _10743;\n                    float3 param_42 = _10639;\n                    float3 param_43 = _10579;\n                    float3 param_44 = _10799.direction;\n                    float param_45 = _10663;\n                    float param_46 = _10813;\n                    area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10702.on)\n                {\n                    FaLayers param_47 = _10702;\n                    float3 param_48 = _10679;\n                    float3 param_49 = f0;\n                    float3 param_50 = _10639;\n                    float3 param_51 = _10579;\n                    float3 param_52 = _10799.direction;\n                    float3 param_53 = _10818;\n                    float param_54 = _10807;\n                    float param_55 = _10663;\n                    float param_56 = _10823;\n                    float param_57 = _10828;\n                    float param_58 = _10654;\n                    float param_59 = _10658;\n                    int param_60 = _10743;\n                    lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10813));\n                }\n                else\n                {\n                    float _10939 = ((_10823 * _10823) * (_10658 - 1.0f)) + 1.0f;\n                    int param_61 = _10743;\n                    lit += (((_10679 + (((f0 + ((1.0f.xxx - f0) * pow(1.0f - _10828, 5.0f))) * (((_10658 / ((3.1415927410125732421875f * _10939) * _10939)) * (0.5f / max(lerp((2.0f * _10807) * _10663, _10807 + _10663, _10654), 9.9999997473787516355514526367188e-05f))) * 3.1415927410125732421875f)) * step(9.9999997473787516355514526367188e-05f, _10807))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10807 * _10813));\n                }\n            }\n            if (_10773 && (!fa_light_is_area))\n            {\n                float _11007 = clamp(-_10806, 0.0f, 1.0f);\n                if (_11007 > 0.0f)\n                {\n                    int param_62 = _10743;\n                    lit += (((_10679 * _741_fa_leaf_b.xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10813 * _11007) * pow(clamp(dot(_10579, -_10799.direction), 9.9999997473787516355514526367188e-05f, 1.0f), _741_fa_leaf_a.y)) * _741_fa_leaf_a.x));\n                }\n            }\n        }\n        if (_741_fa_gi_px.y > 0.5f)\n        {\n            float3 param_63 = fa_world_pos;\n            float3 param_64 = _10679;\n            float3 param_65 = max(f0, 0.039999999105930328369140625f.xxx);\n            float3 _11059 = fa_rt_many(param_63, param_64, param_65);\n            lit += _11059;\n        }\n        FaLayers param_66 = _10702;\n        float3 param_67 = _10639;\n        float3 param_68 = _10579;\n        float3 param_69 = f0;\n        float param_70 = _10650;\n        float param_71 = _11489;\n        lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n        if (_10670 > 0.0f)\n        {\n            float _11084;\n            if (_10702.on)\n            {\n                _11084 = _10702.f90;\n            }\n            else\n            {\n                _11084 = 1.0f;\n            }\n            float _11092;\n            if (_10702.on)\n            {\n                _11092 = _10702.base_scale;\n            }\n            else\n            {\n                _11092 = 1.0f;\n            }\n            Surface _11695 = { _11484, _11485, _11486, _11487, _11488, _11489, _11490, _11491, _11492, _11493, _11494, _11495, _11496, _11497, _11498, _11499, _11500, _11501, _11502, _11503, _11504, _11505, _11506, _11507, _11508, _11509 };\n            Surface param_72 = _11695;\n            float3 param_73 = _10639;\n            float3 param_74 = _10579;\n            float param_75 = _10650;\n            float3 param_76 = f0;\n            float param_77 = _11084;\n            float param_78 = _11092;\n            float param_79 = _10670;\n            float param_80 = fa_tr_blend;\n            float3 _11116 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n            fa_tr_blend = param_80;\n            lit += _11116;\n        }\n        result = lit;\n    }\n    float3 _11123 = result;\n    float3 _11124 = _11123 + _11490;\n    result = _11124;\n    float3 param_81 = _11124;\n    float3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _11133 = _741_fa_fog.w > 0.0f;\n    bool _11140;\n    if (!_11133)\n    {\n        _11140 = _741_fa_fog_b.y > 0.0f;\n    }\n    else\n    {\n        _11140 = _11133;\n    }\n    if (_11140)\n    {\n        bool _11156;\n        if (_10558)\n        {\n            _11156 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n        }\n        else\n        {\n            _11156 = _10558;\n        }\n        float4 _11157;\n        if (_11156)\n        {\n            _11157 = _741_fa_camera_pos_r;\n        }\n        else\n        {\n            _11157 = _741_fa_camera_pos;\n        }\n        float3 _11167 = fa_world_pos - _11157.xyz;\n        float _11173 = dot(_11167, _741_fa_fog_c.xyz);\n        bool _11177 = _741_fa_fog_c.w > 0.5f;\n        float _11178;\n        if (_11177)\n        {\n            _11178 = _11173;\n        }\n        else\n        {\n            _11178 = length(_11167);\n        }\n        float _11190 = _11178 - _741_fa_fog_b.x;\n        if (_11190 > 0.0f)\n        {\n            float _11199 = _741_fa_fog.w * _11190;\n            float tau = _11199 * _11199;\n            if (_741_fa_fog_b.y > 0.0f)\n            {\n                float _11215;\n                if (_11177)\n                {\n                    _11215 = fa_world_pos.y - (_741_fa_fog_c.y * _11173);\n                }\n                else\n                {\n                    bool _11235;\n                    if (_10558)\n                    {\n                        _11235 = gl_FragCoord.x >= _741_fa_stereo_px.x;\n                    }\n                    else\n                    {\n                        _11235 = _10558;\n                    }\n                    float4 _11236;\n                    if (_11235)\n                    {\n                        _11236 = _741_fa_camera_pos_r;\n                    }\n                    else\n                    {\n                        _11236 = _741_fa_camera_pos;\n                    }\n                    _11215 = _11236.y;\n                }\n                float _11255 = lerp(_11215, fa_world_pos.y, clamp(_741_fa_fog_b.x / _11178, 0.0f, 1.0f));\n                float _11259 = fa_world_pos.y - _11255;\n                float _11264 = _11255 - _741_fa_fog_b.z;\n                float _11269 = fa_world_pos.y - _741_fa_fog_b.z;\n                bool _11272 = _11264 <= 0.0f;\n                bool _11273 = !_11272;\n                bool _11279;\n                if (_11273)\n                {\n                    _11279 = _741_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11279 = _11272;\n                }\n                float _11280;\n                if (_11279)\n                {\n                    _11280 = _741_fa_fog_b.y;\n                }\n                else\n                {\n                    _11280 = _741_fa_fog_b.y * exp(-min(_741_fa_fog_b.w * _11264, 80.0f));\n                }\n                bool _11307;\n                if (_11273)\n                {\n                    _11307 = _741_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11307 = _11272;\n                }\n                float _11308;\n                if (_11307)\n                {\n                    _11308 = _741_fa_fog_b.y * _11264;\n                }\n                else\n                {\n                    _11308 = (_741_fa_fog_b.y * (1.0f - exp(-min(_741_fa_fog_b.w * _11264, 80.0f)))) / _741_fa_fog_b.w;\n                }\n                bool _11333 = _11269 <= 0.0f;\n                bool _11340;\n                if (!_11333)\n                {\n                    _11340 = _741_fa_fog_b.w < 9.9999997473787516355514526367188e-05f;\n                }\n                else\n                {\n                    _11340 = _11333;\n                }\n                float _11341;\n                if (_11340)\n                {\n                    _11341 = _741_fa_fog_b.y * _11269;\n                }\n                else\n                {\n                    _11341 = (_741_fa_fog_b.y * (1.0f - exp(-min(_741_fa_fog_b.w * _11269, 80.0f)))) / _741_fa_fog_b.w;\n                }\n                float _11368;\n                if (abs(_11259) < 0.001000000047497451305389404296875f)\n                {\n                    _11368 = _11280;\n                }\n                else\n                {\n                    _11368 = (_11341 - _11308) / _11259;\n                }\n                tau += (_11190 * max(_11368, 0.0f));\n            }\n            float f = 1.0f - exp(-clamp(tau, 0.0f, 80.0f));\n            if (_741_fa_retro.w > 0.5f)\n            {\n                f = clamp((_11178 - _741_fa_retro_b.x) / max(_741_fa_retro_b.y - _741_fa_retro_b.x, 9.9999997473787516355514526367188e-05f), 0.0f, 1.0f);\n            }\n            result = lerp(result, _741_fa_fog.xyz, clamp(f, 0.0f, 1.0f).xxx);\n        }\n    }\n    if (fa_tr_blend > 0.0f)\n    {\n        float _11421 = 1.0f - fa_tr_blend;\n        result /= _11421.xxx;\n        _11485 *= _11421;\n    }\n    if (_741_fa_retro.x > 0.0f)\n    {\n        float3 param_83 = result;\n        float3 _11438 = fa_retro_depth(param_83);\n        result = _11438;\n    }\n    fa_frag_color = float4(result, _11485);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_lm = stage_input.fa_lm;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    return stage_output;\n}\n",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
            "inst_name": "_741",
            "hlsl_register_b_n": 1
          },
          {
            "slot": 7,
            "stage": "fragment",
            "size": 480,
            "struct_name": "fa_shadows",
            "inst_name": "_2435",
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
      "vs": "struct VertexData\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 color;\n    float3 object_pos;\n};\n\ncbuffer fa_mesh_vs_params : register(b0)\n{\n    row_major float4x4 _83_fa_view_proj : packoffset(c0);\n    row_major float4x4 _83_fa_light_vp : packoffset(c4);\n    float4 _83_fa_uv_scale : packoffset(c8);\n    float4 _83_fa_time : packoffset(c9);\n    float4 _83_fa_lm_so : packoffset(c10);\n    float4 _83_fa_retro : packoffset(c11);\n    float4 _83_fa_weather : packoffset(c12);\n    float4 _83_fa_weather2 : packoffset(c13);\n    float4 _83_fa_wind_a : packoffset(c14);\n    float4 _83_fa_wind_b : packoffset(c15);\n    row_major float4x4 _83_fa_view_proj_r : packoffset(c16);\n    float4 _83_fa_stereo : packoffset(c20);\n};\n\ncbuffer fa_material_vs : register(b4)\n{\n    float _223_speed : packoffset(c0);\n    float _223_fa_pad0 : packoffset(c0.y);\n    float _223_fa_pad1 : packoffset(c0.z);\n    float _223_fa_pad2 : packoffset(c0.w);\n};\n\ncbuffer fa_vel_params : register(b2)\n{\n    row_major float4x4 _389_fa_vel_vp : packoffset(c0);\n    row_major float4x4 _389_fa_vel_prev_vp : packoffset(c4);\n    float4 _389_fa_vel_on : packoffset(c8);\n};\n\n\nstatic float4 gl_Position;\nstatic int gl_InstanceIndex;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float4 fa_vertex_color;\nstatic float2 fa_uv;\nstatic float fa_pre_depth;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float4 fa_inst_m2;\nstatic float4 fa_prev_r0;\nstatic float4 fa_prev_r1;\nstatic float4 fa_prev_r2;\nstatic float4 fa_inst_m0;\nstatic float4 fa_inst_m1;\nstatic float4 fa_inst_m3;\nstatic float3 fa_position;\nstatic float3 fa_normal;\nstatic float4 fa_tangent;\nstatic float2 fa_texcoord0;\nstatic float4 fa_color;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_position : TEXCOORD0;\n    float3 fa_normal : TEXCOORD1;\n    float2 fa_texcoord0 : TEXCOORD2;\n    float4 fa_tangent : TEXCOORD3;\n    float4 fa_color : TEXCOORD4;\n    float4 fa_inst_m0 : TEXCOORD5;\n    float4 fa_inst_m1 : TEXCOORD6;\n    float4 fa_inst_m2 : TEXCOORD7;\n    float4 fa_inst_m3 : TEXCOORD8;\n    float4 fa_prev_r0 : TEXCOORD9;\n    float4 fa_prev_r1 : TEXCOORD10;\n    float4 fa_prev_r2 : TEXCOORD11;\n    uint gl_InstanceIndex : SV_InstanceID;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_Position : SV_Position;\n};\n\nstatic float3 fa_inst_tint;\nstatic float4 fa_vtime;\n\nfloat3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5f)\n    {\n        return 1.0f.xxx;\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return float3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * 0.0039215688593685626983642578125f.xxx;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nfloat4 fa_time_now()\n{\n    return _83_fa_time;\n}\n\nVertexData fa_vertex_data(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color)\n{\n    float3 _258 = cross(model[1].xyz, model[2].xyz);\n    float _262 = (dot(model[0].xyz, _258) < 0.0f) ? (-1.0f) : 1.0f;\n    VertexData _658 = { mul(float4(position, 1.0f), model).xyz, (((_258 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _262, float4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _262), texcoord0 * _83_fa_uv_scale.xy, float4(color.xyz * fa_inst_tint, color.w), position };\n    return _658;\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * _223_speed);\n}\n\nfloat4x4 fa_view_proj_eye()\n{\n    bool _92 = _83_fa_stereo.x > 0.5f;\n    bool _102;\n    if (_92)\n    {\n        _102 = (gl_InstanceIndex & 1) != 0;\n    }\n    else\n    {\n        _102 = _92;\n    }\n    float4x4 _104;\n    if (_102)\n    {\n        _104 = _83_fa_view_proj_r;\n    }\n    else\n    {\n        _104 = _83_fa_view_proj;\n    }\n    return _104;\n}\n\nfloat4 fa_retro_snap(inout float4 p)\n{\n    bool _120 = _83_fa_retro.x > 0.0f;\n    bool _127;\n    if (_120)\n    {\n        _127 = p.w > 0.0f;\n    }\n    else\n    {\n        _127 = _120;\n    }\n    if (_127)\n    {\n        float2 _140 = float2(_83_fa_retro.x * _83_fa_retro.y, _83_fa_retro.x) * 0.5f;\n        float4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        float2 _156 = (floor(((_141.xy / _144.xx) * _140) + 0.5f.xx) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nfloat2 fa_retro_uv_out(float2 uv, float4 p)\n{\n    float2 _168;\n    if (_83_fa_retro.z > 0.5f)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nfloat4x4 fa_rows_to_mat4(float4 r0, float4 r1, float4 r2)\n{\n    return float4x4(float4(r0.x, r1.x, r2.x, 0.0f), float4(r0.y, r1.y, r2.y, 0.0f), float4(r0.z, r1.z, r2.z, 0.0f), float4(r0.w, r1.w, r2.w, 1.0f));\n}\n\nfloat4x4 fa_prev_model()\n{\n    float4 param = fa_prev_r0;\n    float4 param_1 = fa_prev_r1;\n    float4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(float4x4 model, float3 position, float3 normal, float4 tangent, float2 texcoord0, float4 color, bool has_prev)\n{\n    bool _393;\n    if (has_prev)\n    {\n        _393 = _389_fa_vel_on.x > 0.5f;\n    }\n    else\n    {\n        _393 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    float4x4 param = model;\n    float3 param_1 = position;\n    float3 param_2 = normal;\n    float4 param_3 = tangent;\n    float2 param_4 = texcoord0;\n    float4 param_5 = color;\n    VertexData _408 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    float3 _659 = _408.world_pos;\n    float2 _662 = _408.uv;\n    VertexData param_6 = _408;\n    vertex(param_6);\n    _659 = param_6.world_pos;\n    _662 = param_6.uv;\n    float4 _422 = float4(param_6.world_pos, 1.0f);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    float4 _440 = mul(_422, fa_view_proj_eye());\n    float4 clip = _440;\n    float4 param_7 = _440;\n    float4 _446 = fa_retro_snap(param_7);\n    clip = _446;\n    float2 param_8 = _662;\n    float4 param_9 = _446;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -mul(float4(_659, 1.0f), _83_fa_light_vp).z;\n    fa_pre_r0 = float3(_83_fa_light_vp[0].x, _83_fa_light_vp[1].x, _83_fa_light_vp[2].x);\n    fa_pre_r1 = float3(_83_fa_light_vp[0].y, _83_fa_light_vp[1].y, _83_fa_light_vp[2].y);\n    fa_pre_r2 = float3(_83_fa_light_vp[0].z, _83_fa_light_vp[1].z, _83_fa_light_vp[2].z);\n    gl_Position = clip;\n    fa_vel_cur = float3(0.0f, 0.0f, 1.0f);\n    fa_vel_prev = 0.0f.xxx;\n    if (_393)\n    {\n        fa_vtime.x = _389_fa_vel_on.y;\n        float4x4 param_10 = fa_prev_model();\n        float3 param_11 = position;\n        float3 param_12 = normal;\n        float4 param_13 = tangent;\n        float2 param_14 = texcoord0;\n        float4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = float3(mul(_422, _389_fa_vel_vp).xyw);\n        fa_vel_prev = float3(mul(float4(param_16.world_pos, 1.0f), _389_fa_vel_prev_vp).xyw);\n    }\n}\n\nvoid vert_main()\n{\n    fa_inst_tint = 1.0f.xxx;\n    fa_vtime = 0.0f.xxxx;\n    fa_inst_begin();\n    float4x4 param = float4x4(float4(fa_inst_m0.xyz, 0.0f), float4(fa_inst_m1.xyz, 0.0f), float4(fa_inst_m2.xyz, 0.0f), float4(fa_inst_m3.xyz, 1.0f));\n    float3 param_1 = fa_position;\n    float3 param_2 = fa_normal;\n    float4 param_3 = fa_tangent;\n    float2 param_4 = fa_texcoord0;\n    float4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_InstanceIndex = int(stage_input.gl_InstanceIndex);\n    fa_inst_m2 = stage_input.fa_inst_m2;\n    fa_prev_r0 = stage_input.fa_prev_r0;\n    fa_prev_r1 = stage_input.fa_prev_r1;\n    fa_prev_r2 = stage_input.fa_prev_r2;\n    fa_inst_m0 = stage_input.fa_inst_m0;\n    fa_inst_m1 = stage_input.fa_inst_m1;\n    fa_inst_m3 = stage_input.fa_inst_m3;\n    fa_position = stage_input.fa_position;\n    fa_normal = stage_input.fa_normal;\n    fa_tangent = stage_input.fa_tangent;\n    fa_texcoord0 = stage_input.fa_texcoord0;\n    fa_color = stage_input.fa_color;\n    vert_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.gl_Position = gl_Position;\n    stage_output.fa_world_pos = fa_world_pos;\n    stage_output.fa_world_normal = fa_world_normal;\n    stage_output.fa_world_tangent = fa_world_tangent;\n    stage_output.fa_vertex_color = fa_vertex_color;\n    stage_output.fa_uv = fa_uv;\n    stage_output.fa_pre_depth = fa_pre_depth;\n    stage_output.fa_pre_r0 = fa_pre_r0;\n    stage_output.fa_pre_r1 = fa_pre_r1;\n    stage_output.fa_pre_r2 = fa_pre_r2;\n    stage_output.fa_vel_cur = fa_vel_cur;\n    stage_output.fa_vel_prev = fa_vel_prev;\n    return stage_output;\n}\n",
      "fs": "struct SurfaceInput\n{\n    float3 world_pos;\n    float3 world_normal;\n    float4 world_tangent;\n    float2 uv;\n    float4 vertex_color;\n    float3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    float3 albedo;\n    float alpha;\n    float3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    float3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    float3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    float3 specular_color;\n    float transmission;\n    float thickness;\n    float3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    float3 hair_secondary_color;\n    float hair_wrap;\n    float2 hair_flow;\n};\n\ncbuffer fa_mesh_fs_params : register(b1)\n{\n    float4 _199_fa_camera_pos : packoffset(c0);\n    float4 _199_fa_ambient : packoffset(c1);\n    float4 _199_fa_base_color : packoffset(c2);\n    float4 _199_fa_emissive : packoffset(c3);\n    float4 _199_fa_model_emissive : packoffset(c4);\n    float4 _199_fa_pbr : packoffset(c5);\n    float4 _199_fa_maps : packoffset(c6);\n    float4 _199_fa_fog : packoffset(c7);\n    float4 _199_fa_fog_b : packoffset(c8);\n    float4 _199_fa_fog_c : packoffset(c9);\n    float4 _199_fa_counts : packoffset(c10);\n    float4 _199_fa_env_sky : packoffset(c11);\n    float4 _199_fa_env_horizon : packoffset(c12);\n    float4 _199_fa_time : packoffset(c13);\n    float4 _199_fa_cl_vpx : packoffset(c14);\n    float4 _199_fa_cl_vpy : packoffset(c15);\n    float4 _199_fa_cl_vpw : packoffset(c16);\n    float4 _199_fa_cl_fwd : packoffset(c17);\n    float4 _199_fa_cl_grid : packoffset(c18);\n    float4 _199_fa_cl_info : packoffset(c19);\n    float4 _199_fa_layers_a : packoffset(c20);\n    float4 _199_fa_layers_b : packoffset(c21);\n    float4 _199_fa_layers_c : packoffset(c22);\n    float4 _199_fa_layers_d : packoffset(c23);\n    float4 _199_fa_ct_a : packoffset(c24);\n    float4 _199_fa_ct_b : packoffset(c25);\n    float4 _199_fa_ct_vpx : packoffset(c26);\n    float4 _199_fa_ct_vpy : packoffset(c27);\n    float4 _199_fa_ct_vpw : packoffset(c28);\n    float4 _199_fa_ct_fwd : packoffset(c29);\n    float4 _199_fa_tr_a : packoffset(c30);\n    float4 _199_fa_tr_b : packoffset(c31);\n    float4 _199_fa_probe_sh[9] : packoffset(c32);\n    float4 _199_fa_atlas : packoffset(c41);\n    float4 _199_fa_rpa_tile : packoffset(c42);\n    float4 _199_fa_rpa_pos : packoffset(c43);\n    float4 _199_fa_rpa_bx : packoffset(c44);\n    float4 _199_fa_rpa_by : packoffset(c45);\n    float4 _199_fa_rpa_bz : packoffset(c46);\n    float4 _199_fa_rpb_tile : packoffset(c47);\n    float4 _199_fa_rpb_pos : packoffset(c48);\n    float4 _199_fa_rpb_bx : packoffset(c49);\n    float4 _199_fa_rpb_by : packoffset(c50);\n    float4 _199_fa_rpb_bz : packoffset(c51);\n    float4 _199_fa_gi : packoffset(c52);\n    float4 _199_fa_gi_px : packoffset(c53);\n    float4 _199_fa_retro : packoffset(c54);\n    float4 _199_fa_retro_b : packoffset(c55);\n    float4 _199_fa_layers_e : packoffset(c56);\n    float4 _199_fa_layers_f : packoffset(c57);\n    float4 _199_fa_leaf_a : packoffset(c58);\n    float4 _199_fa_leaf_b : packoffset(c59);\n    float4 _199_fa_weather : packoffset(c60);\n    float4 _199_fa_weather2 : packoffset(c61);\n    float4 _199_fa_weather3 : packoffset(c62);\n    float4 _199_fa_weather4 : packoffset(c63);\n    float4 _199_fa_camera_pos_r : packoffset(c64);\n    float4 _199_fa_stereo_px : packoffset(c65);\n};\n\nTexture2D<float4> fa_tex : register(t0);\nSamplerState fa_smp : register(s0);\nTexture2D<float4> fa_normal_tex : register(t1);\nTexture2D<float4> fa_mr_tex : register(t2);\nTexture2D<float4> fa_occlusion_tex : register(t3);\nTexture2D<float4> fa_emissive_tex : register(t4);\n\nstatic float4 gl_FragCoord;\nstatic bool gl_FrontFacing;\nstatic float3 fa_world_pos;\nstatic float3 fa_world_normal;\nstatic float4 fa_world_tangent;\nstatic float2 fa_uv;\nstatic float4 fa_vertex_color;\nstatic float3 fa_pre_r0;\nstatic float3 fa_pre_r1;\nstatic float3 fa_pre_r2;\nstatic float4 fa_frag_color;\nstatic float fa_pre_depth;\nstatic float3 fa_vel_cur;\nstatic float3 fa_vel_prev;\nstatic float2 fa_frag_velocity;\n\nstruct SPIRV_Cross_Input\n{\n    float3 fa_world_pos : TEXCOORD0;\n    float3 fa_world_normal : TEXCOORD1;\n    float4 fa_world_tangent : TEXCOORD2;\n    float2 fa_uv : TEXCOORD3;\n    float4 fa_vertex_color : TEXCOORD4;\n    float fa_pre_depth : TEXCOORD5;\n    float3 fa_pre_r0 : TEXCOORD6;\n    float3 fa_pre_r1 : TEXCOORD7;\n    float3 fa_pre_r2 : TEXCOORD8;\n    float3 fa_vel_cur : TEXCOORD9;\n    float3 fa_vel_prev : TEXCOORD10;\n    float4 gl_FragCoord : SV_Position;\n    bool gl_FrontFacing : SV_IsFrontFace;\n};\n\nstruct SPIRV_Cross_Output\n{\n    float4 fa_frag_color : SV_Target0;\n    float2 fa_frag_velocity : SV_Target1;\n};\n\nstatic float fa_footprint;\n\nfloat mod(float x, float y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat2 mod(float2 x, float2 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat3 mod(float3 x, float3 y)\n{\n    return x - y * floor(x / y);\n}\n\nfloat4 mod(float4 x, float4 y)\n{\n    return x - y * floor(x / y);\n}\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nfloat2 fa_retro_uv(float2 uv)\n{\n    float2 _205;\n    if (_199_fa_retro_b.z > 0.5f)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625f), 4.0f);\n}\n\nfloat3 fa_linear_to_srgb(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp((pow(c, 0.4166666567325592041015625f.xxx) * 1.05499994754791259765625f) - 0.054999999701976776123046875f.xxx, c * 12.9200000762939453125f, step(c, 0.003130800090730190277099609375f.xxx));\n}\n\nfloat3 fa_srgb_to_linear(inout float3 c)\n{\n    c = max(c, 0.0f.xxx);\n    return lerp(pow((c + 0.054999999701976776123046875f.xxx) * 0.947867333889007568359375f.xxx, 2.400000095367431640625f.xxx), c * 0.077399380505084991455078125f.xxx, step(c, 0.040449999272823333740234375f.xxx));\n}\n\nfloat3 fa_tex_fix(inout float3 c, float mode)\n{\n    if (mode > 1.5f)\n    {\n        float3 param = c;\n        float3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5f)\n        {\n            float3 param_1 = c;\n            float3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nfloat3 fa_tangent_normal(SurfaceInput i, float3 m)\n{\n    float3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    float3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    float3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    float3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    float4 base_t = fa_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param = _199_fa_maps.w;\n    float param_1 = 1.0f;\n    float3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    float3 _258 = fa_tex_fix(param_2, param_3);\n    float4 _973 = base_t;\n    _973.x = _258.x;\n    _973.y = _258.y;\n    _973.z = _258.z;\n    base_t = _973;\n    float4 _274 = (_973 * _199_fa_base_color) * i.vertex_color;\n    float3 _916 = i.world_normal;\n    float2 _939 = 0.0f.xx;\n    if (_199_fa_maps.z > 0.5f)\n    {\n        float param_4 = _199_fa_maps.w;\n        float param_5 = 16.0f;\n        float3 param_6 = fa_normal_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        float3 _313 = fa_tex_fix(param_6, param_7);\n        float3 m = (_313 * 2.0f) - 1.0f.xxx;\n        bool _321 = _199_fa_layers_f.w > 0.5f;\n        bool _328;\n        if (_321)\n        {\n            _328 = _199_fa_layers_e.x > 0.0f;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _939 = m.xy;\n        }\n        else\n        {\n            float3 _337 = m;\n            float2 _339 = _337.xy * _199_fa_maps.x;\n            float3 _981 = _337;\n            _981.x = _339.x;\n            _981.y = _339.y;\n            m = _981;\n            SurfaceInput param_8 = i;\n            float3 param_9 = _981;\n            _916 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    float4 mrt = fa_mr_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_10 = _199_fa_maps.w;\n    float param_11 = 64.0f;\n    float3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    float3 _370 = fa_tex_fix(param_12, param_13);\n    float4 _984 = mrt;\n    _984.x = _370.x;\n    _984.y = _370.y;\n    _984.z = _370.z;\n    mrt = _984;\n    float4 _402 = fa_occlusion_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w);\n    float param_14 = _199_fa_maps.w;\n    float param_15 = 256.0f;\n    float3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    float3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = _199_fa_maps.w;\n    float param_19 = 4.0f;\n    float3 param_20 = fa_emissive_tex.SampleBias(fa_smp, i.uv, _199_fa_env_horizon.w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    float3 _446 = fa_tex_fix(param_20, param_21);\n    float _921 = _199_fa_layers_a.x;\n    float _922 = _199_fa_layers_a.y;\n    float _925 = _199_fa_layers_a.z;\n    float _924 = _199_fa_layers_b.w;\n    float _927 = _199_fa_layers_c.x;\n    if (_199_fa_layers_c.z > 0.5f)\n    {\n        if (mod(_199_fa_layers_c.z, 2.0f) > 0.5f)\n        {\n            _921 *= _414.y;\n            _922 *= _414.z;\n            _924 *= _402.w;\n        }\n        if (_199_fa_layers_c.z > 1.5f)\n        {\n            _925 *= mrt.x;\n            _927 *= mrt.w;\n        }\n    }\n    Surface _966 = { _274.xyz, _274.w, _916, clamp(_199_fa_pbr.x * _370.z, 0.0f, 1.0f), clamp(_199_fa_pbr.y * _370.y, 0.0500000007450580596923828125f, 1.0f), 1.0f + (_199_fa_maps.y * (_414.x - 1.0f)), _199_fa_emissive.xyz + (_199_fa_model_emissive.xyz * _446), _921, _922, _199_fa_layers_b.xyz, _924, _925, _199_fa_layers_a.w, _927, _199_fa_layers_c.y, _199_fa_layers_d.xyz, _199_fa_tr_a.x, _199_fa_tr_a.y, _199_fa_tr_b.xyz, _199_fa_tr_a.z, _199_fa_layers_e.x, _199_fa_layers_e.y, _199_fa_layers_e.z, _199_fa_layers_f.xyz, _199_fa_layers_e.w, _939 };\n    return _966;\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid frag_main()\n{\n    fa_footprint = 0.0f;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    float3 _787 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _787 = -_787;\n    }\n    float2 param = fa_uv;\n    float2 _616 = fa_retro_uv(param);\n    bool _624 = _199_fa_stereo_px.x > 0.0f;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= _199_fa_stereo_px.x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    float4 _633;\n    if (_632)\n    {\n        _633 = _199_fa_camera_pos_r;\n    }\n    else\n    {\n        _633 = _199_fa_camera_pos;\n    }\n    float3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput _800 = { fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_1 = _800;\n    SurfaceInput _808 = { fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing };\n    SurfaceInput param_2 = _808;\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    float3 _661 = normalize(param_3.normal);\n    float3 _676 = normalize(float3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    float2 e = _676.xy / ((abs(_676.x) + abs(_676.y)) + abs(_688)).xx;\n    if (_688 < 0.0f)\n    {\n        e = (1.0f.xx - abs(e.yx)) * float2((e.x >= 0.0f) ? 1.0f : (-1.0f), (e.y >= 0.0f) ? 1.0f : (-1.0f));\n    }\n    fa_frag_color = float4(min(fa_pre_depth, 60000.0f), e, 1.0f);\n    float2 motion = 1024.0f.xx;\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06f;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06f;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((float2(fa_vel_prev.x, -fa_vel_prev.y) / fa_vel_prev.z.xx) * 0.5f) - ((float2(fa_vel_cur.x, -fa_vel_cur.y) / fa_vel_cur.z.xx) * 0.5f), (-4.0f).xx, 4.0f.xx);\n    }\n    fa_frag_velocity = motion;\n}\n\nSPIRV_Cross_Output main(SPIRV_Cross_Input stage_input)\n{\n    gl_FragCoord = stage_input.gl_FragCoord;\n    gl_FragCoord.w = 1.0 / gl_FragCoord.w;\n    gl_FrontFacing = stage_input.gl_FrontFacing;\n    fa_world_pos = stage_input.fa_world_pos;\n    fa_world_normal = stage_input.fa_world_normal;\n    fa_world_tangent = stage_input.fa_world_tangent;\n    fa_uv = stage_input.fa_uv;\n    fa_vertex_color = stage_input.fa_vertex_color;\n    fa_pre_r0 = stage_input.fa_pre_r0;\n    fa_pre_r1 = stage_input.fa_pre_r1;\n    fa_pre_r2 = stage_input.fa_pre_r2;\n    fa_pre_depth = stage_input.fa_pre_depth;\n    fa_vel_cur = stage_input.fa_vel_cur;\n    fa_vel_prev = stage_input.fa_vel_prev;\n    frag_main();\n    SPIRV_Cross_Output stage_output;\n    stage_output.fa_frag_color = fa_frag_color;\n    stage_output.fa_frag_velocity = fa_frag_velocity;\n    return stage_output;\n}\n",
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
            "inst_name": "_199",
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
            "inst_name": "_199",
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
            "inst_name": "_199",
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
            "inst_name": "_199",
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
